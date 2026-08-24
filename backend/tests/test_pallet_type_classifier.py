from __future__ import annotations

import unittest

import numpy as np

from backend.pallet_type_classifier import (
    classify_pallet_detections,
    is_pbr_text,
    wood_pixel_ratio,
)


class PalletTypeClassifierTests(unittest.TestCase):
    def test_accepts_pbr_and_common_ocr_confusion(self) -> None:
        self.assertTrue(is_pbr_text("PBR"))
        self.assertTrue(is_pbr_text("P8R"))
        self.assertTrue(is_pbr_text("PBR-1"))
        self.assertFalse(is_pbr_text("EPAL"))

    def test_detects_wood_colored_region(self) -> None:
        wood_bgr = np.full((100, 100, 3), (55, 115, 175), dtype=np.uint8)
        blue_bgr = np.full((100, 100, 3), (220, 80, 30), dtype=np.uint8)

        self.assertGreater(wood_pixel_ratio(wood_bgr), 0.8)
        self.assertLess(wood_pixel_ratio(blue_bgr), 0.1)

    def test_pbr_mark_has_priority_over_disposable_rule(self) -> None:
        image = np.full((120, 120, 3), (55, 115, 175), dtype=np.uint8)
        detections = [{"box": [10.0, 10.0, 110.0, 110.0]}]
        marks = [{"center": [60.0, 60.0], "confidence": 0.91, "text": "PBR"}]

        result = classify_pallet_detections(image, detections, marks)[0]

        self.assertEqual(result["type"], "pbr")
        self.assertTrue(result["pbr_mark_detected"])

    def test_wood_without_pbr_mark_is_disposable(self) -> None:
        image = np.full((120, 120, 3), (55, 115, 175), dtype=np.uint8)
        detections = [{"box": [10.0, 10.0, 110.0, 110.0]}]

        result = classify_pallet_detections(image, detections, [])[0]

        self.assertEqual(result["type"], "descartavel")
        self.assertTrue(result["wood_detected"])
        self.assertTrue(result["review_required"])

    def test_non_wood_is_not_forced_to_disposable(self) -> None:
        image = np.full((120, 120, 3), (220, 80, 30), dtype=np.uint8)
        detections = [{"box": [10.0, 10.0, 110.0, 110.0]}]

        result = classify_pallet_detections(image, detections, [])[0]

        self.assertEqual(result["type"], "indeterminado")
        self.assertFalse(result["wood_detected"])


if __name__ == "__main__":
    unittest.main()
