"""Mevcut YOLOE ağırlığından doğrulanmış ek dekor adayları."""

from dataclasses import dataclass
import logging

import numpy as np
from PIL import Image
import torch
from ultralytics import YOLOE

from curtain_analysis import IMAGE_SIZE, MODEL_DIR, TEXT_WEIGHT

DECOR_EMBEDDINGS = MODEL_DIR / "decor_prompts.pt"
DECOR_NAMES = (
    "couch", "armchair", "chair", "dining table", "coffee table", "curtain",
    "cross draped fabric", "throne", "ornate loveseat", "potted plant",
    "flower stand", "floral arch", "balloon", "balloon arch", "chandelier",
    "LED sign", "decorative backdrop panel", "lantern",
)
DECOR_LABELS = {"coffee table": "Sehpa", "chandelier": "Avize"}
CONFIDENCE = .30
IOU = .55


@dataclass
class DecorCandidate:
    label: str
    class_id: int
    confidence: float
    bounds: tuple[int, int, int, int]
    mask: np.ndarray | None


def already_detected(candidate, other):
    # YÖNTEM: Bilgisayarlı Görü. Benzer masa kutuları gerçekten örtüşüyorsa
    # var olan kutuyu tut. Yan yana duran iki sehpayı ayrı bırak.
    x1, y1, x2, y2 = candidate
    a, b, c, d = other
    intersection = max(0, min(x2, c) - max(x1, a)) * max(0, min(y2, d) - max(y1, b))
    union = (x2 - x1) * (y2 - y1) + (c - a) * (d - b) - intersection
    return union > 0 and intersection / union >= IOU


class DecorAnalyzer:
    def __init__(self):
        profile = torch.load(DECOR_EMBEDDINGS, map_location="cpu", weights_only=True)
        if tuple(profile["names"]) != DECOR_NAMES:
            raise ValueError("YOLOE dekor profili beklenen istemlerle eşleşmiyor.")
        self.model = YOLOE(TEXT_WEIGHT)
        self.model.set_classes(list(DECOR_NAMES), profile["embeddings"])

    def detect(self, photo, *, masks=False):
        # YÖNTEM: YOLOE aynı ağırlıkla ek nesne istemlerini değerlendirir.
        # Oda maskeleri bu tahminlerden etkilenmez. SAM için adayın kumaş
        # veya gövde pikselleri de aynı fotoğraf koordinatında alınabilir.
        sample = photo.copy()
        sample.thumbnail((1600, 1600), Image.Resampling.LANCZOS)
        sx, sy = photo.width / sample.width, photo.height / sample.height
        try:
            result = self.model.predict(
                sample, conf=CONFIDENCE, imgsz=IMAGE_SIZE, iou=IOU,
                agnostic_nms=True, retina_masks=masks, device="cpu", verbose=False,
            )[0]
            if masks and result.masks is not None and tuple(result.masks.data.shape[-2:][::-1]) != photo.size:
                raise ValueError("Ek nesne maskesi fotoğraf koordinatlarına uymuyor.")
            candidates = []
            for index, box in enumerate(result.boxes):
                class_id = int(box.cls.item())
                label = result.names[class_id]
                if label not in DECOR_LABELS:
                    continue
                x1, y1, x2, y2 = box.xyxy[0].tolist()
                bounds = round(x1 * sx), round(y1 * sy), round(x2 * sx), round(y2 * sy)
                a, b, c, d = bounds
                if 0 <= a < c <= photo.width and 0 <= b < d <= photo.height:
                    mask = None
                    if masks and result.masks is not None:
                        mask = result.masks.data[index].cpu().numpy() > .5
                    candidates.append(DecorCandidate(label, class_id, float(box.conf.item()), bounds, mask))
            return candidates
        except (OSError, RuntimeError, ValueError):
            logging.getLogger(__name__).warning("YOLOE ek dekor çıkarımı başarısız.", exc_info=True)
            return []
