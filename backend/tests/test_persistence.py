from __future__ import annotations

import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from backend.persistence import Persistence


class PersistenceTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp_directory = tempfile.TemporaryDirectory()
        self.environment = patch.dict(
            os.environ,
            {
                "PALLETSORT_FIREBASE_ENABLED": "false",
                "PALLETSORT_OTP_PEPPER": "test-pepper",
            },
        )
        self.environment.start()
        self.storage = Persistence(
            Path(self.temp_directory.name) / "palletsort-test.db"
        )

    def tearDown(self) -> None:
        self.environment.stop()
        self.temp_directory.cleanup()

    def test_documents_survive_a_new_database_instance(self) -> None:
        self.storage.seed_documents(
            {"operations": {"1": {"id": "1", "status": "pendente"}}}
        )
        self.storage.upsert_document(
            "operations",
            "1",
            {"id": "1", "status": "concluida"},
        )

        reopened = Persistence(self.storage.database_path)

        self.assertEqual(
            reopened.load_collection("operations")["1"]["status"],
            "concluida",
        )
        self.assertGreaterEqual(reopened.pending_sync_count(), 1)

    def test_pending_documents_are_sent_to_firebase_mirror(self) -> None:
        firebase = _FakeFirebase()
        self.storage.firebase = firebase
        self.storage.upsert_document(
            "operations",
            "7",
            {"id": "7", "status": "concluida"},
        )

        self.assertEqual(self.storage.pending_sync_count(), 0)
        self.assertEqual(firebase.documents[0][0:3], ("operations", "7", "upsert"))

    def test_password_otp_and_session_are_validated(self) -> None:
        self.storage.ensure_user("OP-TEST", "Senha@123")
        self.assertTrue(self.storage.verify_password("OP-TEST", "Senha@123"))
        self.assertFalse(self.storage.verify_password("OP-TEST", "errada"))

        self.storage.issue_otp("OP-TEST", "123456", 300, 0)
        self.assertFalse(self.storage.verify_otp("OP-TEST", "000000"))
        self.assertTrue(self.storage.verify_otp("OP-TEST", "123456"))
        self.assertFalse(self.storage.verify_otp("OP-TEST", "123456"))

        self.storage.save_session("token-secreto", "OP-TEST")
        self.assertEqual(self.storage.find_session("token-secreto"), "OP-TEST")
        self.storage.delete_session("token-secreto")
        self.assertIsNone(self.storage.find_session("token-secreto"))

class _FakeFirebase:
    initialized = True
    last_error = None

    def __init__(self) -> None:
        self.documents: list[
            tuple[str, str, str, dict[str, object] | None]
        ] = []

    def apply(
        self,
        collection: str,
        document_id: str,
        operation: str,
        payload: dict[str, object] | None,
    ) -> None:
        self.documents.append((collection, document_id, operation, payload))


if __name__ == "__main__":
    unittest.main()
