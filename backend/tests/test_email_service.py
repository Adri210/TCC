from __future__ import annotations

import os
import unittest
from unittest.mock import patch

from backend.email_service import EmailService


class EmailServiceTests(unittest.TestCase):
    def test_debug_delivery_is_explicit_when_smtp_is_not_configured(self) -> None:
        with patch.dict(
            os.environ,
            {
                "PALLETSORT_SMTP_USER": "",
                "PALLETSORT_SMTP_APP_PASSWORD": "",
                "PALLETSORT_2FA_OVERRIDE_EMAIL": "destino@example.com",
                "PALLETSORT_ALLOW_DEBUG_OTP": "true",
            },
        ):
            service = EmailService()
            result = service.deliver_otp("original@example.com", "123456")

        self.assertEqual(result.method, "debug")
        self.assertEqual(result.destination, "destino@example.com")
        self.assertEqual(result.debug_code, "123456")

    def test_missing_smtp_fails_when_debug_mode_is_disabled(self) -> None:
        with patch.dict(
            os.environ,
            {
                "PALLETSORT_SMTP_USER": "",
                "PALLETSORT_SMTP_APP_PASSWORD": "",
                "PALLETSORT_ALLOW_DEBUG_OTP": "false",
            },
        ):
            service = EmailService()
            with self.assertRaises(RuntimeError):
                service.deliver_otp("destino@example.com", "123456")


if __name__ == "__main__":
    unittest.main()
