from __future__ import annotations

import os
import smtplib
from dataclasses import dataclass
from email.message import EmailMessage

try:
    from .persistence import parse_bool
except ImportError:
    from persistence import parse_bool


@dataclass(frozen=True)
class EmailDelivery:
    method: str
    destination: str
    debug_code: str | None = None


class EmailService:
    def __init__(self) -> None:
        self.host = os.getenv("PALLETSORT_SMTP_HOST", "smtp.gmail.com")
        self.port = int(os.getenv("PALLETSORT_SMTP_PORT", "587"))
        self.username = os.getenv("PALLETSORT_SMTP_USER", "").strip()
        self.password = os.getenv("PALLETSORT_SMTP_APP_PASSWORD", "").replace(
            " ", ""
        )
        self.sender = os.getenv("PALLETSORT_SMTP_FROM", self.username).strip()
        self.override_recipient = os.getenv(
            "PALLETSORT_2FA_OVERRIDE_EMAIL", ""
        ).strip()
        self.allow_debug = parse_bool(
            os.getenv("PALLETSORT_ALLOW_DEBUG_OTP"),
            default=False,
        )

    @property
    def configured(self) -> bool:
        return bool(self.username and self.password and self.sender)

    def deliver_otp(self, recipient: str, code: str) -> EmailDelivery:
        destination = self.override_recipient or recipient
        if self.configured:
            message = EmailMessage()
            message["Subject"] = "Seu código de acesso PalletSort"
            message["From"] = self.sender
            message["To"] = destination
            message.set_content(
                "\n".join(
                    [
                        "Use o código abaixo para concluir seu acesso ao PalletSort:",
                        "",
                        code,
                        "",
                        "O código expira em 5 minutos e pode ser usado uma vez.",
                        "Se você não solicitou este acesso, ignore esta mensagem.",
                    ]
                )
            )
            with smtplib.SMTP(self.host, self.port, timeout=15) as server:
                server.starttls()
                server.login(self.username, self.password)
                server.send_message(message)
            return EmailDelivery(method="email", destination=destination)

        if self.allow_debug:
            return EmailDelivery(
                method="debug",
                destination=destination,
                debug_code=code,
            )
        raise RuntimeError(
            "Envio 2FA não configurado. Defina as credenciais SMTP do Gmail."
        )

    def status(self) -> dict[str, object]:
        return {
            "configured": self.configured,
            "sender": self.sender or None,
            "override_recipient": self.override_recipient or None,
            "debug_fallback": self.allow_debug,
        }
