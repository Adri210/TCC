from __future__ import annotations

import os
import tempfile
import unittest

_TEST_DATA = tempfile.TemporaryDirectory()
os.environ.setdefault(
    "PALLETSORT_DB_PATH",
    os.path.join(_TEST_DATA.name, "profile-test.db"),
)
os.environ["PALLETSORT_SEED_PASSWORD"] = "Pallet@123"
os.environ["PALLETSORT_ALLOW_DEBUG_OTP"] = "true"
os.environ["PALLETSORT_FIREBASE_ENABLED"] = "false"

from fastapi import HTTPException

from backend.main import (
    LoginRequest,
    ProfileUpdateRequest,
    Verify2FARequest,
    get_profile,
    login,
    logout,
    storage,
    update_profile,
    user_profiles,
    verify_2fa,
)


class ProfileApiTests(unittest.TestCase):
    def setUp(self) -> None:
        storage.clear_security_state()
        self.original_profile = dict(user_profiles["OP-0024"])

    def tearDown(self) -> None:
        user_profiles["OP-0024"] = self.original_profile
        storage.clear_security_state()

    def authenticate(self) -> str:
        challenge = login(
            LoginRequest(id_operador="OP-0024", senha="Pallet@123")
        )
        result = verify_2fa(
            Verify2FARequest(
                id_operador="OP-0024",
                codigo_2fa=str(challenge["debug_code"]),
            )
        )
        return f"Bearer {result['token']}"

    def test_loads_and_updates_authenticated_profile(self) -> None:
        authorization = self.authenticate()

        profile = get_profile(authorization)
        self.assertEqual(profile["id_operador"], "OP-0024")
        self.assertEqual(profile["role"], "operador")
        self.assertTrue(profile["historico_acessos"])

        updated = update_profile(
            ProfileUpdateRequest(
                nome="Marcos Teste",
                email="marcos.teste@palletsort.com.br",
                telefone="+55 11 90000-0000",
                setor="Qualidade",
                idioma="Português (BR)",
                notificacoes_ativas=False,
            ),
            authorization,
        )

        self.assertEqual(updated["nome"], "Marcos Teste")
        self.assertEqual(updated["setor"], "Qualidade")
        self.assertFalse(updated["notificacoes_ativas"])

    def test_logout_invalidates_session(self) -> None:
        authorization = self.authenticate()

        logout(authorization)

        with self.assertRaises(HTTPException) as context:
            get_profile(authorization)
        self.assertEqual(context.exception.status_code, 401)


if __name__ == "__main__":
    unittest.main()
