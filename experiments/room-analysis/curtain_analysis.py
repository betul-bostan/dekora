"""Yerel YOLOE perde tespiti ve yalnız kumaşı içeren şeffaf kesit."""
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw
import torch
from ultralytics import YOLOE

from room_analyzer import WEIGHTS_DIR, YOLO_LABEL_CONFIDENCE

TARGETS = ("curtain", "draped fabric")
PROTECTED = ("couch", "sofa", "chair", "dining table", "flowers", "flower arrangement", "flower")
MODEL_DIR = WEIGHTS_DIR / "yoloe"
TEXT_WEIGHT = MODEL_DIR / "yoloe-11s-seg.pt"
EMBEDDINGS = MODEL_DIR / "curtain_prompts.pt"
NAMES = TARGETS + PROTECTED
CONFIDENCE = 0.06
PROTECTED_CONFIDENCE = 0.25
IMAGE_SIZE = 1024


def refine_fabric(rgb, raw, detection_box, semantic_curtain, protected, upholstery):
    """YOLOE çekirdeğinin görünür kumaşını görüntü ve anlamsal destekle büyüt."""
    seed = raw & ~protected
    height, width = seed.shape
    if not seed.any():
        return seed
    x0, y0, x1, y1 = detection_box
    dx, dy = x1 - x0, y1 - y0
    domain = np.zeros_like(seed)
    domain[max(0, int(y0 - .04 * dy)):min(height, int(np.ceil(y1 + .25 * dy))),
           max(0, int(x0 - .025 * dx)):min(width, int(np.ceil(x1 + .025 * dx)))] = True

    # YÖNTEM: BİLGİSAYARLI GÖRÜ — Renkte sabit bir bordo aralığı yoktur.
    # CIELAB örneği yalnız o fotoğraftaki YOLOE çekirdek kumaşından öğrenilir.
    lab = cv2.cvtColor(rgb, cv2.COLOR_RGB2LAB)
    core = cv2.erode(seed.astype(np.uint8), np.ones((5, 5), np.uint8)) != 0
    sample = lab[core] if core.any() else lab[seed]
    low, high = np.percentile(sample, [2, 98], axis=0)
    margin = (high - low) * [0.40, 0.40, 0.45] + [4, 2, 2]
    matches = ((lab >= low - margin) & (lab <= high + margin)).all(axis=-1)

    # SegFormer kumaş sınıfı yalnız arama desteği sağlar. Renk ve YOLOE
    # konumu birliktedir. İnce kıvrımlar için kaba sınıf sınırı gevşetilir.
    radius = max(2, min(24, round(min(height, width) * .013)))
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * radius + 1,) * 2)
    support = cv2.dilate(semantic_curtain.astype(np.uint8), kernel) != 0
    # Koltuk altında görünen ince kumaş ADE20K haritasında zemin olabilir.
    # Yalnız örtücünün hemen altındaki şerit aynı kumaş örneğiyle sınanır.
    below = cv2.dilate(
        upholstery.astype(np.uint8), np.ones((2 * radius + 1, 3), np.uint8),
        anchor=(1, 2 * radius),
    ) != 0
    support |= below & ~upholstery
    available = seed | (domain & support & matches & ~protected)
    # Koltuğun maske pikselleri yalnız bileşen ilişkisini kurar. Bu köprü
    # çıktı maskesine girmez. Böylece altından görünen kumaş seçilebilir.
    graph = available | (domain & upholstery)
    _, components = cv2.connectedComponents(graph.astype(np.uint8), connectivity=8)
    anchored = np.unique(components[seed])
    return available & np.isin(components, anchored)


class CurtainAnalyzer:
    def __init__(self):
        if not TEXT_WEIGHT.is_file() or not EMBEDDINGS.is_file():
            raise FileNotFoundError("Yerel YOLOE ağırlığı veya metin profili hazır değil.")
        self.model = YOLOE(TEXT_WEIGHT)
        profile = torch.load(EMBEDDINGS, map_location="cpu", weights_only=True)
        if tuple(profile["names"]) != NAMES:
            raise ValueError("YOLOE metin profili hedeflerle eşleşmiyor.")
        self.model.set_classes(list(NAMES), profile["embeddings"])

    def analyze(self, folder: Path, base: dict):
        photo = Image.open(folder / "analysis_input.jpg").convert("RGB")
        # YÖNTEM: YOLOE — yönü düzeltilmiş fotoğrafta perde ve kumaş
        # örneklerini ara. Retina maskeleri fotoğraf piksel koordinatına döner.
        result = self.model.predict(
            photo, conf=CONFIDENCE, imgsz=IMAGE_SIZE, retina_masks=True,
            device="cpu", verbose=False,
        )[0]
        summary = {"status": "not_found", "model": TEXT_WEIGHT.name, "targets": TARGETS,
                   "confidenceThreshold": CONFIDENCE, "inferenceSize": IMAGE_SIZE,
                   "detections": []}
        if result.masks is None:
            return summary, {}
        if tuple(result.masks.data.shape[-2:][::-1]) != photo.size:
            raise ValueError("YOLOE maskesinin boyutu analiz fotoğrafından farklı.")
        candidates = []
        protected = np.zeros((photo.height, photo.width), dtype=bool)
        upholstery = np.zeros_like(protected)
        for index, box in enumerate(result.boxes):
            name = result.names[int(box.cls.item())].lower()
            if name not in TARGETS and name not in PROTECTED:
                continue
            mask = result.masks.data[index].cpu().numpy() > 0.5
            if name in TARGETS:
                row = {"label": name, "confidence": float(box.conf.item()),
                       "xyxy": box.xyxy[0].tolist()}
                summary["detections"].append(row)
                candidates.append((row, mask))
            elif box.conf.item() >= PROTECTED_CONFIDENCE:
                protected |= mask
                if name in {"couch", "sofa", "chair"}:
                    upholstery |= mask
        if not candidates:
            return summary, {}

        # SegFormer ve YOLOE'nin korunan nesne maskeleri kutu yerine gerçek
        # pikselleri dışarıda bırakır. COCO tespitlerinin sınıfları değişmez.
        labels = base["segmentation"]["semantic_labels_from_config"]
        def ids(names):
            return [int(key) for key, value in labels.items()
                    if {part.strip() for part in value.lower().replace(";", ",").split(",")} & names]

        seating = ids({"sofa", "couch", "chair", "armchair", "cushion", "pillow", "seat"})
        protected_ids = seating + ids({"flower", "plant", "vase", "mirror", "lamp", "light", "chandelier", "television", "television receiver", "tv", "monitor"})
        with Image.open(folder / "semantic_labels.png") as image:
            semantic = np.asarray(image.resize(photo.size, Image.Resampling.NEAREST))
        protected |= np.isin(semantic, protected_ids)
        upholstery |= np.isin(semantic, seating)
        margin = np.ones((3, 3), np.uint8)
        protected = cv2.dilate(protected.astype(np.uint8), margin) != 0
        upholstery = cv2.dilate(upholstery.astype(np.uint8), margin) != 0
        # COCO TV kutusu yalnız yanlış perde adayını elemek için kullanılır.
        # Küçük bir TV’nin yanındaki geniş gerçek perde bu kuralla elenmez.
        tv_boxes = [item["xyxy"] for item in base["detection"]["detections"]
                    if item["class_name"] == "tv" and item["confidence"] >= YOLO_LABEL_CONFIDENCE["tv"]]
        reliable = []
        semantic_tv = np.isin(semantic, ids({"television", "television receiver", "tv", "monitor"}))
        for row, raw in candidates:
            area = max(1, np.count_nonzero(raw))
            tv_overlap = np.count_nonzero(raw & semantic_tv) / area
            for bounds in tv_boxes:
                left, top, right, bottom = (max(0, round(value)) for value in bounds)
                tv_overlap = max(tv_overlap, np.count_nonzero(raw[top:bottom, left:right]) / area)
            if tv_overlap < .45:
                reliable.append((row, raw))
        if not reliable:
            summary["rejectedTelevisionCandidates"] = len(candidates)
            return summary, {}
        summary["rejectedTelevisionCandidates"] = len(candidates) - len(reliable)
        row, raw = max(reliable, key=lambda pair: pair[0]["confidence"])
        mask = refine_fabric(
            np.asarray(photo), raw, row["xyxy"],
            np.isin(semantic, ids({"curtain", "drape", "drapery"})),
            protected, upholstery,
        )
        mask_image = Image.fromarray(mask.astype(np.uint8) * 255)
        raw_image = Image.fromarray(raw.astype(np.uint8) * 255)
        raw_image.save(folder / "curtain_raw_mask.png")
        mask_image.save(folder / "curtain_mask.png")
        summary["excludedFraction"] = float(np.count_nonzero(raw & protected) / max(1, raw.sum()))
        summary["addedFabricPixels"] = int(np.count_nonzero(mask & ~raw))
        bounds = mask_image.getbbox()

        # Koltuk kutusu seçim aracı değildir. Korunan bir nesneyle büyük
        # örtüşmede model sınırı güvenilir değilse düzenlemeyi kapat.
        furniture_conflict = 0.0
        for item in base["detection"]["detections"]:
            if item["class_name"] not in {"couch", "chair"}:
                continue
            x0, y0, x1, y1 = map(int, item["xyxy"])
            crop = mask[max(y0, 0):y1, max(x0, 0):x1]
            if crop.size:
                furniture_conflict = max(furniture_conflict, float(crop.mean()))
        summary["furnitureBoxCoverage"] = furniture_conflict
        overlay = Image.composite(Image.blend(photo, Image.new("RGB", photo.size, "#27d5ad"), .48), photo, mask_image)
        draw = ImageDraw.Draw(overlay)
        draw.rectangle(row["xyxy"], outline="#00ffd6", width=3)
        overlay.save(folder / "curtain_overlay.png")

        outputs = {"curtain_mask": "curtain_mask.png", "curtain_overlay": "curtain_overlay.png"}
        if bounds is None or mask.sum() < photo.width * photo.height * .003 or furniture_conflict > .25:
            summary["status"] = "unreliable"
            return summary, outputs
        cutout = photo.crop(bounds).convert("RGBA")
        cutout.putalpha(mask_image.crop(bounds))
        cutout.save(folder / "curtain_cutout.png")
        summary.update(status="found", bounds=list(bounds), detection=row)
        return summary, {**outputs, "curtain_cutout": "curtain_cutout.png"}


