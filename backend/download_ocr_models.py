from __future__ import annotations

from pathlib import Path

import easyocr


model_directory = Path(__file__).resolve().parent / "models" / "easyocr"
model_directory.mkdir(parents=True, exist_ok=True)

easyocr.Reader(
    ["en"],
    gpu=False,
    model_storage_directory=str(model_directory),
    download_enabled=True,
    verbose=False,
)

print(f"Modelos OCR instalados em {model_directory}")
