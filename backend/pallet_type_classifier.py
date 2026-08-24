from __future__ import annotations

import os
import re
from functools import lru_cache
from pathlib import Path
from typing import Any

import cv2
import numpy as np


BACKEND_DIR = Path(__file__).resolve().parent
OCR_MODEL_DIR = Path(
    os.getenv("PALLETSORT_OCR_MODEL_DIR", BACKEND_DIR / "models" / "easyocr")
).resolve()
OCR_MODEL_FILES = ("craft_mlt_25k.pth", "english_g2.pth")
WOOD_RATIO_THRESHOLD = float(os.getenv("PALLETSORT_WOOD_RATIO", "0.08"))
PBR_OCR_CONFIDENCE = float(os.getenv("PALLETSORT_PBR_OCR_CONFIDENCE", "0.25"))


def ocr_models_available() -> bool:
    return all((OCR_MODEL_DIR / filename).is_file() for filename in OCR_MODEL_FILES)


@lru_cache(maxsize=1)
def get_ocr_reader() -> Any | None:
    if not ocr_models_available():
        return None

    import easyocr

    return easyocr.Reader(
        ["en"],
        gpu=False,
        model_storage_directory=str(OCR_MODEL_DIR),
        download_enabled=False,
        verbose=False,
    )


def normalize_ocr_text(text: str) -> str:
    return re.sub(r"[^A-Z0-9]", "", text.upper())


def is_pbr_text(text: str) -> bool:
    normalized = normalize_ocr_text(text)
    if "PBR" in normalized:
        return True
    return normalized in {"P8R", "P8RI", "P8R1"}


def wood_pixel_ratio(image: np.ndarray) -> float:
    if image.size == 0:
        return 0.0

    height = image.shape[0]
    material_region = image[int(height * 0.52) :, :]
    if material_region.size == 0:
        material_region = image

    hsv = cv2.cvtColor(material_region, cv2.COLOR_BGR2HSV)
    saturated_wood = cv2.inRange(
        hsv,
        np.array([3, 35, 30], dtype=np.uint8),
        np.array([38, 255, 245], dtype=np.uint8),
    )
    pale_wood = cv2.inRange(
        hsv,
        np.array([6, 12, 75], dtype=np.uint8),
        np.array([32, 135, 240], dtype=np.uint8),
    )
    mask = cv2.bitwise_or(saturated_wood, pale_wood)
    kernel = np.ones((3, 3), dtype=np.uint8)
    mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
    return round(float(np.count_nonzero(mask)) / float(mask.size), 4)


def read_pbr_marks(image: np.ndarray, reader: Any) -> list[dict[str, object]]:
    results = reader.readtext(
        image,
        detail=1,
        paragraph=False,
        decoder="greedy",
        allowlist="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789",
        min_size=8,
        text_threshold=0.45,
        low_text=0.2,
        link_threshold=0.3,
        canvas_size=2560,
        mag_ratio=1.5,
        workers=0,
    )
    marks: list[dict[str, object]] = []
    for raw_box, raw_text, raw_confidence in results:
        confidence = float(raw_confidence)
        if confidence < PBR_OCR_CONFIDENCE or not is_pbr_text(str(raw_text)):
            continue
        points = [[float(point[0]), float(point[1])] for point in raw_box]
        center_x = sum(point[0] for point in points) / len(points)
        center_y = sum(point[1] for point in points) / len(points)
        marks.append(
            {
                "text": str(raw_text),
                "confidence": round(confidence, 4),
                "box": points,
                "center": [round(center_x, 2), round(center_y, 2)],
            }
        )
    return marks


def _crop_box(image: np.ndarray, box: list[float]) -> np.ndarray:
    height, width = image.shape[:2]
    x1, y1, x2, y2 = box
    left = max(0, min(width - 1, int(x1)))
    top = max(0, min(height - 1, int(y1)))
    right = max(left + 1, min(width, int(x2)))
    bottom = max(top + 1, min(height, int(y2)))
    return image[top:bottom, left:right]


def _mark_inside_box(mark: dict[str, object], box: list[float]) -> bool:
    center_x, center_y = [float(value) for value in mark["center"]]
    x1, y1, x2, y2 = box
    margin_x = max(4.0, (x2 - x1) * 0.08)
    margin_y = max(4.0, (y2 - y1) * 0.08)
    return (
        x1 - margin_x <= center_x <= x2 + margin_x
        and y1 - margin_y <= center_y <= y2 + margin_y
    )


def classify_pallet_detections(
    image: np.ndarray,
    detections: list[dict[str, object]],
    pbr_marks: list[dict[str, object]],
) -> list[dict[str, object]]:
    classifications: list[dict[str, object]] = []
    for index, detection in enumerate(detections):
        box = [float(value) for value in detection["box"]]
        crop = _crop_box(image, box)
        wood_ratio = wood_pixel_ratio(crop)
        matching_marks = [mark for mark in pbr_marks if _mark_inside_box(mark, box)]
        best_mark = max(
            matching_marks,
            key=lambda mark: float(mark["confidence"]),
            default=None,
        )

        if best_mark is not None:
            pallet_type = "pbr"
            confidence = float(best_mark["confidence"])
            reason = "Marca PBR identificada por OCR."
            review_required = confidence < 0.6
        elif wood_ratio >= WOOD_RATIO_THRESHOLD:
            pallet_type = "descartavel"
            confidence = min(0.9, 0.55 + (wood_ratio - WOOD_RATIO_THRESHOLD) * 0.7)
            reason = "Madeira detectada sem marca PBR visível."
            review_required = True
        else:
            pallet_type = "indeterminado"
            confidence = max(0.0, 1.0 - wood_ratio)
            reason = "Não foi possível confirmar que o palete é de madeira."
            review_required = True

        classifications.append(
            {
                "detection_index": index,
                "type": pallet_type,
                "confidence": round(confidence, 4),
                "wood_ratio": wood_ratio,
                "wood_detected": wood_ratio >= WOOD_RATIO_THRESHOLD,
                "pbr_mark_detected": best_mark is not None,
                "pbr_mark": best_mark,
                "reason": reason,
                "review_required": review_required,
                "box": box,
            }
        )
    return classifications


def analyze_pallet_types(
    image: np.ndarray,
    detections: list[dict[str, object]],
    reader: Any,
) -> tuple[list[dict[str, object]], list[dict[str, object]]]:
    if not detections:
        return [], []
    marks = read_pbr_marks(image, reader)
    return classify_pallet_detections(image, detections, marks), marks
