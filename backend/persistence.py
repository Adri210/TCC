from __future__ import annotations

import hashlib
import hmac
import json
import os
import secrets
import sqlite3
from contextlib import contextmanager
from datetime import datetime, timedelta, timezone
from pathlib import Path
from threading import RLock
from typing import Iterator


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def utc_iso() -> str:
    return utc_now().isoformat()


def parse_bool(value: str | None, default: bool = False) -> bool:
    if value is None:
        return default
    return value.strip().casefold() in {"1", "true", "yes", "sim", "on"}


class FirebaseMirror:
    def __init__(self) -> None:
        self.enabled = parse_bool(os.getenv("PALLETSORT_FIREBASE_ENABLED"))
        self.initialized = False
        self.last_error: str | None = None
        self._client = None
        if not self.enabled:
            return

        try:
            import firebase_admin
            from firebase_admin import firestore

            try:
                firebase_admin.get_app()
            except ValueError:
                firebase_admin.initialize_app()
            self._client = firestore.client()
            self.initialized = True
        except Exception as error:
            self.last_error = self._safe_error(error)

    def apply(
        self,
        collection: str,
        document_id: str,
        operation: str,
        payload: dict[str, object] | None,
    ) -> None:
        if not self.initialized or self._client is None:
            raise RuntimeError(self.last_error or "Firebase não configurado")
        reference = self._client.collection(collection).document(document_id)
        if operation == "delete":
            reference.delete()
        else:
            reference.set(payload or {})

    def status(self) -> dict[str, object]:
        state = "connected" if self.initialized else "disabled"
        if self.enabled and not self.initialized:
            state = "configuration_error"
        return {
            "enabled": self.enabled,
            "initialized": self.initialized,
            "state": state,
            "last_error": self.last_error,
        }

    @staticmethod
    def _safe_error(error: Exception) -> str:
        message = str(error).replace("\n", " ").strip()
        return message[:240] or type(error).__name__


class Persistence:
    mirrored_collections = {
        "profiles",
        "access_history",
        "operators",
        "distribution_centers",
        "operations",
    }

    def __init__(self, database_path: Path) -> None:
        self.database_path = database_path.resolve()
        self.database_path.parent.mkdir(parents=True, exist_ok=True)
        self._lock = RLock()
        self.firebase = FirebaseMirror()
        self._initialize_schema()

    @contextmanager
    def _connection(self) -> Iterator[sqlite3.Connection]:
        connection = sqlite3.connect(self.database_path, timeout=10)
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys = ON")
        try:
            yield connection
            connection.commit()
        except Exception:
            connection.rollback()
            raise
        finally:
            connection.close()

    def _initialize_schema(self) -> None:
        with self._lock, self._connection() as connection:
            connection.executescript(
                """
                PRAGMA journal_mode = WAL;
                CREATE TABLE IF NOT EXISTS documents (
                    collection TEXT NOT NULL,
                    document_id TEXT NOT NULL,
                    data_json TEXT NOT NULL,
                    updated_at TEXT NOT NULL,
                    PRIMARY KEY (collection, document_id)
                );
                CREATE TABLE IF NOT EXISTS auth_users (
                    operator_id TEXT PRIMARY KEY,
                    password_hash TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    updated_at TEXT NOT NULL
                );
                CREATE TABLE IF NOT EXISTS sessions (
                    token_hash TEXT PRIMARY KEY,
                    operator_id TEXT NOT NULL,
                    expires_at TEXT NOT NULL,
                    created_at TEXT NOT NULL
                );
                CREATE TABLE IF NOT EXISTS otp_challenges (
                    operator_id TEXT PRIMARY KEY,
                    code_hash TEXT NOT NULL,
                    expires_at TEXT NOT NULL,
                    attempts INTEGER NOT NULL DEFAULT 0,
                    sent_at TEXT NOT NULL
                );
                CREATE TABLE IF NOT EXISTS firebase_outbox (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    collection TEXT NOT NULL,
                    document_id TEXT NOT NULL,
                    operation TEXT NOT NULL,
                    payload_json TEXT,
                    attempts INTEGER NOT NULL DEFAULT 0,
                    last_error TEXT,
                    created_at TEXT NOT NULL,
                    updated_at TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_sessions_expiry
                    ON sessions (expires_at);
                CREATE INDEX IF NOT EXISTS idx_outbox_created
                    ON firebase_outbox (created_at);
                """
            )

    def seed_documents(
        self,
        collections: dict[str, dict[str, dict[str, object]]],
    ) -> None:
        with self._lock, self._connection() as connection:
            for collection, documents in collections.items():
                for document_id, payload in documents.items():
                    exists = connection.execute(
                        """
                        SELECT 1 FROM documents
                        WHERE collection = ? AND document_id = ?
                        """,
                        (collection, document_id),
                    ).fetchone()
                    if exists:
                        continue
                    connection.execute(
                        """
                        INSERT INTO documents
                            (collection, document_id, data_json, updated_at)
                        VALUES (?, ?, ?, ?)
                        """,
                        (
                            collection,
                            document_id,
                            json.dumps(payload, ensure_ascii=False),
                            utc_iso(),
                        ),
                    )
                    if collection in self.mirrored_collections:
                        self._enqueue(
                            connection,
                            collection,
                            document_id,
                            "upsert",
                            payload,
                        )

    def load_collection(self, collection: str) -> dict[str, dict[str, object]]:
        with self._connection() as connection:
            rows = connection.execute(
                """
                SELECT document_id, data_json
                FROM documents WHERE collection = ?
                ORDER BY document_id
                """,
                (collection,),
            ).fetchall()
        return {
            str(row["document_id"]): json.loads(str(row["data_json"]))
            for row in rows
        }

    def upsert_document(
        self,
        collection: str,
        document_id: str,
        payload: dict[str, object],
    ) -> None:
        with self._lock, self._connection() as connection:
            connection.execute(
                """
                INSERT INTO documents
                    (collection, document_id, data_json, updated_at)
                VALUES (?, ?, ?, ?)
                ON CONFLICT(collection, document_id) DO UPDATE SET
                    data_json = excluded.data_json,
                    updated_at = excluded.updated_at
                """,
                (
                    collection,
                    document_id,
                    json.dumps(payload, ensure_ascii=False),
                    utc_iso(),
                ),
            )
            if collection in self.mirrored_collections:
                self._enqueue(
                    connection,
                    collection,
                    document_id,
                    "upsert",
                    payload,
                )
        self.sync_pending(limit=10)

    def delete_document(self, collection: str, document_id: str) -> None:
        with self._lock, self._connection() as connection:
            connection.execute(
                "DELETE FROM documents WHERE collection = ? AND document_id = ?",
                (collection, document_id),
            )
            if collection in self.mirrored_collections:
                self._enqueue(
                    connection,
                    collection,
                    document_id,
                    "delete",
                    None,
                )
        self.sync_pending(limit=10)

    def ensure_user(self, operator_id: str, password: str) -> None:
        with self._lock, self._connection() as connection:
            exists = connection.execute(
                "SELECT 1 FROM auth_users WHERE operator_id = ?",
                (operator_id,),
            ).fetchone()
            if exists:
                return
            now = utc_iso()
            connection.execute(
                """
                INSERT INTO auth_users
                    (operator_id, password_hash, created_at, updated_at)
                VALUES (?, ?, ?, ?)
                """,
                (operator_id, self._hash_password(password), now, now),
            )

    def verify_password(self, operator_id: str, password: str) -> bool:
        with self._connection() as connection:
            row = connection.execute(
                "SELECT password_hash FROM auth_users WHERE operator_id = ?",
                (operator_id,),
            ).fetchone()
        if row is None:
            return False
        return self._check_password(password, str(row["password_hash"]))

    def delete_user(self, operator_id: str) -> None:
        with self._lock, self._connection() as connection:
            connection.execute(
                "DELETE FROM auth_users WHERE operator_id = ?",
                (operator_id,),
            )
            connection.execute(
                "DELETE FROM sessions WHERE operator_id = ?",
                (operator_id,),
            )
            connection.execute(
                "DELETE FROM otp_challenges WHERE operator_id = ?",
                (operator_id,),
            )

    def issue_otp(
        self,
        operator_id: str,
        code: str,
        ttl_seconds: int,
        minimum_interval_seconds: int,
    ) -> None:
        now = utc_now()
        with self._lock, self._connection() as connection:
            current = connection.execute(
                "SELECT sent_at FROM otp_challenges WHERE operator_id = ?",
                (operator_id,),
            ).fetchone()
            if current is not None:
                sent_at = datetime.fromisoformat(str(current["sent_at"]))
                remaining = minimum_interval_seconds - int(
                    (now - sent_at).total_seconds()
                )
                if remaining > 0:
                    raise ValueError(
                        f"Aguarde {remaining}s antes de solicitar outro código"
                    )
            connection.execute(
                """
                INSERT INTO otp_challenges
                    (operator_id, code_hash, expires_at, attempts, sent_at)
                VALUES (?, ?, ?, 0, ?)
                ON CONFLICT(operator_id) DO UPDATE SET
                    code_hash = excluded.code_hash,
                    expires_at = excluded.expires_at,
                    attempts = 0,
                    sent_at = excluded.sent_at
                """,
                (
                    operator_id,
                    self._hash_otp(operator_id, code),
                    (now + timedelta(seconds=ttl_seconds)).isoformat(),
                    now.isoformat(),
                ),
            )

    def verify_otp(self, operator_id: str, code: str, max_attempts: int = 5) -> bool:
        now = utc_now()
        with self._lock, self._connection() as connection:
            row = connection.execute(
                "SELECT * FROM otp_challenges WHERE operator_id = ?",
                (operator_id,),
            ).fetchone()
            if row is None:
                return False
            if datetime.fromisoformat(str(row["expires_at"])) < now:
                connection.execute(
                    "DELETE FROM otp_challenges WHERE operator_id = ?",
                    (operator_id,),
                )
                return False
            attempts = int(row["attempts"])
            if attempts >= max_attempts:
                return False
            valid = hmac.compare_digest(
                str(row["code_hash"]),
                self._hash_otp(operator_id, code),
            )
            if valid:
                connection.execute(
                    "DELETE FROM otp_challenges WHERE operator_id = ?",
                    (operator_id,),
                )
                return True
            connection.execute(
                """
                UPDATE otp_challenges SET attempts = attempts + 1
                WHERE operator_id = ?
                """,
                (operator_id,),
            )
            return False

    def delete_otp(self, operator_id: str) -> None:
        with self._lock, self._connection() as connection:
            connection.execute(
                "DELETE FROM otp_challenges WHERE operator_id = ?",
                (operator_id,),
            )

    def save_session(
        self,
        token: str,
        operator_id: str,
        ttl_hours: int = 8,
    ) -> None:
        now = utc_now()
        with self._lock, self._connection() as connection:
            connection.execute(
                "DELETE FROM sessions WHERE expires_at < ?",
                (now.isoformat(),),
            )
            connection.execute(
                """
                INSERT INTO sessions
                    (token_hash, operator_id, expires_at, created_at)
                VALUES (?, ?, ?, ?)
                """,
                (
                    self._hash_token(token),
                    operator_id,
                    (now + timedelta(hours=ttl_hours)).isoformat(),
                    now.isoformat(),
                ),
            )

    def find_session(self, token: str) -> str | None:
        now = utc_now()
        token_hash = self._hash_token(token)
        with self._lock, self._connection() as connection:
            row = connection.execute(
                """
                SELECT operator_id, expires_at FROM sessions
                WHERE token_hash = ?
                """,
                (token_hash,),
            ).fetchone()
            if row is None:
                return None
            if datetime.fromisoformat(str(row["expires_at"])) < now:
                connection.execute(
                    "DELETE FROM sessions WHERE token_hash = ?",
                    (token_hash,),
                )
                return None
            return str(row["operator_id"])

    def delete_session(self, token: str) -> None:
        with self._lock, self._connection() as connection:
            connection.execute(
                "DELETE FROM sessions WHERE token_hash = ?",
                (self._hash_token(token),),
            )

    def clear_security_state(self) -> None:
        with self._lock, self._connection() as connection:
            connection.execute("DELETE FROM sessions")
            connection.execute("DELETE FROM otp_challenges")

    def pending_sync_count(self) -> int:
        with self._connection() as connection:
            row = connection.execute(
                "SELECT COUNT(*) AS total FROM firebase_outbox"
            ).fetchone()
        return int(row["total"] if row else 0)

    def sync_pending(self, limit: int = 100) -> dict[str, int]:
        if not self.firebase.initialized:
            return {"synchronized": 0, "pending": self.pending_sync_count()}

        synchronized = 0
        with self._lock:
            with self._connection() as connection:
                rows = connection.execute(
                    """
                    SELECT * FROM firebase_outbox
                    ORDER BY id LIMIT ?
                    """,
                    (limit,),
                ).fetchall()
            for row in rows:
                try:
                    payload = (
                        json.loads(str(row["payload_json"]))
                        if row["payload_json"] is not None
                        else None
                    )
                    self.firebase.apply(
                        str(row["collection"]),
                        str(row["document_id"]),
                        str(row["operation"]),
                        payload,
                    )
                    with self._connection() as connection:
                        connection.execute(
                            "DELETE FROM firebase_outbox WHERE id = ?",
                            (int(row["id"]),),
                        )
                    synchronized += 1
                except Exception as error:
                    self.firebase.last_error = FirebaseMirror._safe_error(error)
                    with self._connection() as connection:
                        connection.execute(
                            """
                            UPDATE firebase_outbox SET
                                attempts = attempts + 1,
                                last_error = ?,
                                updated_at = ?
                            WHERE id = ?
                            """,
                            (
                                self.firebase.last_error,
                                utc_iso(),
                                int(row["id"]),
                            ),
                        )
                    break
        return {
            "synchronized": synchronized,
            "pending": self.pending_sync_count(),
        }

    def status(self) -> dict[str, object]:
        return {
            "sqlite": {
                "state": "connected",
                "path": str(self.database_path),
            },
            "firebase": {
                **self.firebase.status(),
                "pending_writes": self.pending_sync_count(),
            },
        }

    def _enqueue(
        self,
        connection: sqlite3.Connection,
        collection: str,
        document_id: str,
        operation: str,
        payload: dict[str, object] | None,
    ) -> None:
        now = utc_iso()
        connection.execute(
            """
            INSERT INTO firebase_outbox
                (collection, document_id, operation, payload_json,
                 attempts, created_at, updated_at)
            VALUES (?, ?, ?, ?, 0, ?, ?)
            """,
            (
                collection,
                document_id,
                operation,
                json.dumps(payload, ensure_ascii=False) if payload else None,
                now,
                now,
            ),
        )

    @staticmethod
    def _hash_password(password: str) -> str:
        iterations = 310_000
        salt = secrets.token_bytes(16)
        digest = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode("utf-8"),
            salt,
            iterations,
        )
        return f"pbkdf2_sha256${iterations}${salt.hex()}${digest.hex()}"

    @staticmethod
    def _check_password(password: str, encoded: str) -> bool:
        try:
            algorithm, iterations_text, salt_hex, expected_hex = encoded.split("$")
            if algorithm != "pbkdf2_sha256":
                return False
            digest = hashlib.pbkdf2_hmac(
                "sha256",
                password.encode("utf-8"),
                bytes.fromhex(salt_hex),
                int(iterations_text),
            )
            return hmac.compare_digest(digest.hex(), expected_hex)
        except (ValueError, TypeError):
            return False

    @staticmethod
    def _hash_token(token: str) -> str:
        return hashlib.sha256(token.encode("utf-8")).hexdigest()

    @staticmethod
    def _hash_otp(operator_id: str, code: str) -> str:
        pepper = os.getenv("PALLETSORT_OTP_PEPPER", "local-development-only")
        raw = f"{operator_id}:{code}:{pepper}".encode("utf-8")
        return hashlib.sha256(raw).hexdigest()
