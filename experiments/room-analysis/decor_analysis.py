"""Mevcut YOLOE ağırlığından doğrulanmış ek dekor adayları."""

from dataclasses import dataclass
import logging

import numpy as np
from PIL import Image
import torch
from ultralytics import YOLOE

from curtain_analysis import IMAGE_SIZE, MODEL_DIR, TEXT_WEIGHT

LEGACY_EMBEDDINGS = MODEL_DIR / "decor_prompts.pt"
DECOR_EMBEDDINGS = MODEL_DIR / "decor_prompts_v2.pt"
LEGACY_NAMES = (
    "couch", "armchair", "chair", "dining table", "coffee table", "curtain",
    "cross draped fabric", "throne", "ornate loveseat", "potted plant",
    "flower stand", "floral arch", "balloon", "balloon arch", "chandelier",
    "LED sign", "decorative backdrop panel", "lantern",
)
DECOR_NAMES = LEGACY_NAMES + (
    "television", "tv stand", "flower arrangement", "floor lantern", "floor uplight fixture",
    "flower arrangement on a stand", "plant stand",
)
DECOR_LABELS = {
    "coffee table": "Sehpa", "chandelier": "Avize", "tv stand": "TV Ünitesi",
    "flower arrangement": "Çiçek Aranjmanı", "flower stand": "Çiçek Aranjmanı",
    "flower arrangement on a stand": "Çiçek Aranjmanı", "floor lantern": "Dekoratif Fener",
    "lantern": "Dekoratif Fener", "floor uplight fixture": "Aydınlatma",
    "potted plant": "Saksı Bitkisi",
}
DECOR_CATEGORIES = {
    "flower arrangement": "Çiçek", "flower stand": "Çiçek",
    "flower arrangement on a stand": "Çiçek",
}
CURTAIN_OCCLUDERS = set(DECOR_LABELS) | {
    "couch", "chair", "armchair", "ornate loveseat", "television", "plant stand",
}

CONFIDENCE = .30
IOU = .55
# Yeni açık sınıflarda ortak eşiği düşürmek yerine daha temkinli kabul.
MIN_SCORE = {"tv stand": .45, "floor uplight fixture": .60, "floor lantern": .42, "lantern": .42}



@dataclass
class DecorCandidate:
    label: str
    class_id: int
    confidence: float
    bounds: tuple[int, int, int, int]
    mask: np.ndarray | None


def already_detected(candidate, other, *, same_decor=False):
    # YÖNTEM: Bilgisayarlı Görü. Benzer masa kutuları gerçekten örtüşüyorsa
    # var olan kutuyu tut. Yan yana duran iki sehpayı ayrı bırak.
    x1, y1, x2, y2 = candidate
    a, b, c, d = other
    intersection = max(0, min(x2, c) - max(x1, a)) * max(0, min(y2, d) - max(y1, b))
    union = (x2 - x1) * (y2 - y1) + (c - a) * (d - b) - intersection
    smaller = min((x2 - x1) * (y2 - y1), (c - a) * (d - b))
    return union > 0 and (intersection / union >= IOU or
                          (same_decor and smaller > 0 and intersection / smaller >= .85))


def duplicates_base(label, bounds, existing_label, existing_bounds):
    same_decor = label in DECOR_CATEGORIES and existing_label in {
        *DECOR_CATEGORIES, "flower", "flowers",
    }
    same_table = label == "coffee table" and existing_label in {"dining table", "coffee table"}
    same_kind = label == existing_label or (
        label in {"lantern", "floor lantern"} and existing_label in {"lantern", "floor lantern"}
    )
    return (same_decor or same_table or same_kind) and already_detected(
        bounds, existing_bounds, same_decor=same_decor,
    )


class DecorAnalyzer:
    def __init__(self):
        self.expanded = DECOR_EMBEDDINGS.is_file()
        self.primary = self._load(LEGACY_EMBEDDINGS, LEGACY_NAMES) if LEGACY_EMBEDDINGS.is_file() else None
        self.extra = self._load(DECOR_EMBEDDINGS, DECOR_NAMES) if self.expanded else None

    @staticmethod
    def _load(path, names):
        profile = torch.load(path, map_location="cpu", weights_only=True)
        if tuple(profile["names"]) != names:
            raise ValueError("YOLOE dekor profili beklenen istemlerle eşleşmiyor.")
        model = YOLOE(TEXT_WEIGHT)
        model.set_classes(list(names), profile["embeddings"])
        return model

    def detect(self, photo, *, masks=False, occluders=False, room_removal=False):
        existing = {"coffee table", "chandelier"}
        # G09 perde, kemer ve pano gibi perde örtücüsü olmayan dekorları da
        # arar. Diğer analizlerin sınıf kümeleri ve eşikleri aynı kalır.
        legacy_allowed, expanded_allowed = existing, set(DECOR_LABELS)
        if room_removal:
            legacy_allowed, expanded_allowed = set(LEGACY_NAMES), set(DECOR_NAMES)
        elif occluders:
            legacy_allowed = expanded_allowed = CURTAIN_OCCLUDERS
        rows = self._detect(
            self.primary, photo, legacy_allowed, masks,
        )
        new = self._detect(
            self.extra, photo, expanded_allowed -
            (existing if self.primary is not None else set()), masks,
        )
        rows.extend(new)
        if self.extra is not None:
            self._find_opposite_flowers(photo, rows, masks)
        return rows

    def _find_opposite_flowers(self, photo, rows, masks):
        width, height = photo.size
        side = {0 if (item.bounds[0] + item.bounds[2]) / (2 * width) <= .38 else 1
                for item in rows if item.label in DECOR_CATEGORIES
                and abs((item.bounds[0] + item.bounds[2]) / (2 * width) - .5) >= .12}
        if len(side) != 1:
            return
        # YÖNTEM: Aynı YOLOE ve eşikle, eksik tarafta daha büyük model ölçeği
        # kullanılır. Çakışma payı orta kenardaki çiçeği kesmemek içindir.
        search_left = 1 in side
        start = 0 if search_left else round(width * .48)
        end = round(width * .52) if search_left else width
        sample = photo.crop((start, 0, end, height))
        for item in self._detect(self.extra, sample, DECOR_CATEGORIES, masks):
            a, b, c, d = item.bounds
            candidate = (a + start, b, c + start, d)
            center = (candidate[0] + candidate[2]) / (2 * width)
            if (search_left and center > .38) or (not search_left and center < .62):
                continue
            if any(duplicates_base(item.label, candidate, old.label, old.bounds) for old in rows):
                continue
            shifted = None
            if item.mask is not None:
                shifted = np.zeros((height, width), dtype=bool)
                shifted[:, start:end] = item.mask
            rows.append(DecorCandidate(item.label, item.class_id, item.confidence, candidate, shifted))

    @staticmethod
    def _detect(model, photo, allowed, masks):
        if model is None:
            return []
        # YÖNTEM: YOLOE aynı ağırlıkla ek nesne istemlerini değerlendirir.
        # Oda maskeleri bu tahminlerden etkilenmez. SAM için adayın kumaş
        # veya gövde pikselleri de aynı fotoğraf koordinatında alınabilir.
        sample = photo.copy()
        sample.thumbnail((1600, 1600), Image.Resampling.LANCZOS)
        sx, sy = photo.width / sample.width, photo.height / sample.height
        try:
            result = model.predict(
                sample, conf=CONFIDENCE, imgsz=IMAGE_SIZE, iou=IOU,
                agnostic_nms=True, retina_masks=masks, device="cpu", verbose=False,
            )[0]
            if masks and result.masks is not None and tuple(result.masks.data.shape[-2:][::-1]) != photo.size:
                raise ValueError("Ek nesne maskesi fotoğraf koordinatlarına uymuyor.")
            candidates = []
            for index, box in enumerate(result.boxes):
                class_id = int(box.cls.item())
                label = result.names[class_id]
                if label not in allowed or float(box.conf.item()) < MIN_SCORE.get(label, CONFIDENCE):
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
