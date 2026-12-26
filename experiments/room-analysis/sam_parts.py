"""Organizatör fotoğrafında YOLO/YOLOE destekli, kullanıcı onaylı SAM kesitleri."""

from base64 import b64encode
from dataclasses import dataclass
from functools import lru_cache
from hashlib import sha256
from io import BytesIO
import logging
import time

import numpy as np
from PIL import Image, ImageOps
import torch
from transformers import SamModel, SamProcessor

from curtain_analysis import IMAGE_SIZE, TEXT_WEIGHT
from decor_analysis import CURTAIN_OCCLUDERS, DECOR_CATEGORIES, DECOR_LABELS, duplicates_base
from room_analyzer import ROOT, YOLO_WEIGHT_NAME

MODEL = "facebook/sam-vit-base"
REVISION = "70c1a07f894ebb5b307fd9eaaee97b9dfc16068f"
CACHE = ROOT.parent / "photo-extraction/output/02_sag_avize_sam_v1/model-cache"
LOG = logging.getLogger(__name__)
LABELS = {
    "curtain": ("Perde", "Fon Perde"),
    "draped fabric": ("Perde", "Fon Perde"),
    "couch": ("Koltuk", "Diğer"),
    "sofa": ("Koltuk", "Diğer"),
    "chair": ("Sandalye", "Diğer"),
    "dining table": ("Masa", "Diğer"),
    "potted plant": ("Saksı Bitkisi", "Diğer"),
    "flower arrangement": ("Çiçek Aranjmanı", "Çiçek"),
    "flowers": ("Çiçek", "Çiçek"),
    "flower": ("Çiçek", "Çiçek"),
    **{key: (label, DECOR_CATEGORIES.get(key, "Diğer")) for key, label in DECOR_LABELS.items()},
}
CONFIDENCE = {
    "curtain": .18, "draped fabric": .18, "couch": .40, "sofa": .40,
    "chair": .24, "dining table": .24, "potted plant": .28,
    "flower arrangement": .30, "flowers": .36, "flower": .40,
}


@dataclass
class Detection:
    label: str
    class_id: int
    confidence: float
    bounds: tuple[int, int, int, int]
    model: str
    mask: np.ndarray | None = None


@lru_cache(maxsize=1)
def _models():
    options = dict(cache_dir=CACHE, revision=REVISION, local_files_only=True)
    return SamProcessor.from_pretrained(MODEL, **options), SamModel.from_pretrained(MODEL, **options).eval()


def _inside(inner, outer):
    x1, y1, x2, y2 = inner
    a, b, c, d = outer
    area = (x2 - x1) * (y2 - y1)
    return max(0, min(x2, c) - max(x1, a)) * max(0, min(y2, d) - max(y1, b)) / area


def _detections(photo, yolo, yoloe):
    found = []
    for detector, name, options in (
        (yoloe, TEXT_WEIGHT.name, dict(conf=.12, imgsz=IMAGE_SIZE, retina_masks=True)),
        (yolo, YOLO_WEIGHT_NAME, dict(conf=.24, imgsz=768)),
    ):
        if detector is None:
            continue
        try:
            # YÖNTEM: Derin Öğrenme / YOLO ve YOLOE. Fotoğraftaki nesne
            # sınıfı, güveni ve kutusu SAM rehberidir; YOLOE görünür maske de sağlar.
            result = detector.predict(photo, **options, device="cpu", verbose=False)[0]
            if result.masks is not None and tuple(result.masks.data.shape[-2:][::-1]) != photo.size:
                raise ValueError("YOLOE maskesi fotoğraf koordinatlarına uymuyor.")
            for index, box in enumerate(result.boxes):
                class_id = int(box.cls.item())
                label = result.names[class_id].lower()
                if label not in LABELS:
                    continue
                x1, y1, x2, y2 = map(round, box.xyxy[0].tolist())
                if not (0 <= x1 < x2 <= photo.width and 0 <= y1 < y2 <= photo.height):
                    continue
                mask = None if result.masks is None else result.masks.data[index].cpu().numpy() > .5
                found.append(Detection(label, class_id, float(box.conf.item()), (x1, y1, x2, y2), name, mask))
        except (OSError, RuntimeError, ValueError):
            LOG.warning("Organizatör tespiti çalışmadı: %s", name, exc_info=True)

    strong_flowers = [item for item in found if item.label in {"flower", "flowers"}
                      and item.confidence >= CONFIDENCE[item.label]]
    supported = []
    for item in found:
        threshold = CONFIDENCE[item.label]
        if item.model == TEXT_WEIGHT.name and item.label == "chair":
            # Açık kelime profili ışıklı iskeletleri sandalye sanabiliyor.
            threshold = .46
        if item.confidence >= threshold:
            supported.append(item)
        elif item.label == "flower arrangement" and item.confidence >= .15:
            # Zayıf aranjman kutusunu ancak içinde iki ayrı güçlü çiçek
            # tespiti varsa dene. Karşı taraftaki aranjmandan destek alma.
            inside = [part for part in strong_flowers if _inside(part.bounds, item.bounds) >= .8]
            if any(_inside(a.bounds, b.bounds) < .4 and _inside(b.bounds, a.bounds) < .4
                   for n, a in enumerate(inside) for b in inside[n + 1:]):
                supported.append(item)
    return sorted(supported, key=lambda item: (item.label == "flower arrangement", item.confidence), reverse=True)


def _sam_masks(photo, features=None, **guides):
    processor, model = _models()
    inputs = processor(photo, **guides, return_tensors="pt")
    # YÖNTEM: Derin Öğrenme / SAM sınıf söylemez, yalnız rehbere göre görünür
    # kesit üretir. Bilgisayarlı Görü ile maskeler EXIF sonrası boyuta getirilir.
    with torch.inference_mode():
        if features is not None:
            # Kutu ve nokta rehberleri aynı fotoğrafın görüntü kodlamasını paylaşır.
            pixels = inputs.pop("pixel_values")
            if not features:
                features.append(model.get_image_embeddings(pixels))
            inputs["image_embeddings"] = features[0]
        output = model(**inputs, multimask_output=True)
    masks = processor.image_processor.post_process_masks(
        output.pred_masks.cpu(), inputs["original_sizes"], inputs["reshaped_input_sizes"],
    )[0].numpy()
    return zip(masks, output.iou_scores[0].cpu().numpy())


def _duplicate(mask, other, containment=.83):
    intersection = np.count_nonzero(mask & other)
    if not intersection:
        return False
    first, second = np.count_nonzero(mask), np.count_nonzero(other)
    return (intersection / (first + second - intersection) >= .60
            or intersection / min(first, second) >= containment)


def _curtain(detection):
    return detection is not None and detection.label in {"curtain", "draped fabric"}


def _agreement(mask, detection):
    if detection.mask is not None:
        intersection = np.count_nonzero(mask & detection.mask)
        return intersection / np.count_nonzero(mask | detection.mask)
    x1, y1, x2, y2 = detection.bounds
    inside = np.count_nonzero(mask[y1:y2, x1:x2])
    area = np.count_nonzero(mask)
    # Kutu tek başına sınıf atamaz: SAM maskesi kutunun içinde kalmalı
    # ve yalnız küçük bir yastık/ayak kesiti kadar dar olmamalı.
    if inside / area < .88:
        return 0
    return inside / (area + (x2 - x1) * (y2 - y1) - inside)


def _valid(mask, score):
    return score >= .80 and .002 < mask.mean() < .80


def _curtain_foreground(photo, detections, supplemental):
    # YÖNTEM: Görünür perde kesitinden örtücülerin gerçek piksel maskeleri çıkarılır.
    # Kutu içi doldurulmaz, eksilen kumaş yeniden oluşturulmaz.
    excluded = np.zeros((photo.height, photo.width), dtype=bool)
    for item in [*detections, *supplemental]:
        if (item.mask is not None and item.confidence >= .35
                and item.label in CURTAIN_OCCLUDERS | {"sofa", "flower", "flowers"}):
            excluded |= item.mask
    return excluded


def _automatic(photo, yolo, yoloe, decor=None):
    base = _detections(photo, yolo, yoloe)
    detections = base[:10]
    supplemental = decor.detect(photo, masks=True, occluders=True) if decor is not None else []
    added = 0
    for item in supplemental:
        if added >= 4:
            break
        if (item.label not in DECOR_LABELS
                or (not decor.expanded and item.label not in {"coffee table", "chandelier"})
                or any(duplicates_base(item.label, item.bounds, old.label, old.bounds)
                       for old in detections)):
            continue
        detections.append(Detection(
            item.label, item.class_id, item.confidence, item.bounds, TEXT_WEIGHT.name, item.mask,
        ))
        added += 1
    foreground = _curtain_foreground(photo, base, supplemental) if any(map(_curtain, detections)) else None
    accepted = []
    features = []
    if detections:
        guides = {"input_boxes": [[list(item.bounds) for item in detections]]}
        for detection, (masks, scores) in zip(detections, _sam_masks(photo, features, **guides), strict=True):
            matches = [(_agreement(mask, detection), mask) for mask, score in zip(masks, scores, strict=True)
                       if _valid(mask, score)]
            if not matches:
                continue
            overlap, mask = max(matches, key=lambda match: match[0])
            if overlap < (.37 if detection.mask is not None else .48):
                continue
            if _curtain(detection):
                mask = mask & ~foreground
                if not mask.any():
                    continue
            # Perde istemleri aynı kumaşın kısmi kesitlerini verebilir. Bu
            # durumda daha güçlü adayı tut; ayrık çiçeklere bu kuralı uygulama.
            if any(_duplicate(mask, other, .40 if _curtain(detection) and _curtain(previous) else .83)
                   for other, previous in accepted):
                continue
            if detection.label in {"flower", "flowers"} and any(
                previous.label == "flower arrangement"
                and _inside(detection.bounds, previous.bounds) >= .80
                for _, previous in accepted
            ):
                continue
            accepted.append((mask, detection))

    if len(accepted) < 5:
        width, height = photo.size
        grids = [[width*x, height*y] for y in (.28, .49, .70) for x in (.22, .50, .78)]
        ranked = [(score, mask) for masks, scores in _sam_masks(photo, features, input_points=[[[point] for point in grids]])
                  for mask, score in zip(masks, scores, strict=True) if _valid(mask, score)]
        for _, mask in sorted(ranked, key=lambda pair: pair[0], reverse=True):
            if any(_duplicate(mask, other, .40 if _curtain(previous) else .83)
                   for other, previous in accepted):
                continue
            # Nokta rehberi bir sınıf kanıtı sağlamaz; seçim kullanıcıya kalır.
            accepted.append((mask, None))
            if len(accepted) >= 5:
                break
    return accepted


def _encode(image, format):
    buffer = BytesIO()
    image.save(buffer, format=format)
    return b64encode(buffer.getvalue()).decode("ascii")


def _guided(photo, boxes):
    width, height = photo.size
    pixel_boxes = [[x1 * width, y1 * height, x2 * width, y2 * height]
                   for x1, y1, x2, y2 in boxes]
    combined = np.zeros((height, width), dtype=bool)
    # Görünür ayrı kumaş parçaları tek ürün olarak birleştirilebilir.
    # Her kutu için bir SAM maskesi seçilir; kutu dışında piksel eklenmez.
    for bounds, (masks, scores) in zip(
        pixel_boxes, _sam_masks(photo, [], input_boxes=[pixel_boxes]), strict=True
    ):
        x1, y1, x2, y2 = bounds
        roi = np.s_[int(y1):int(np.ceil(y2)), int(x1):int(np.ceil(x2))]
        options = []
        for mask, score in zip(masks, scores, strict=True):
            inside = mask[roi]
            coverage = float(inside.mean())
            containment = inside.sum() / max(1, mask.sum())
            if score >= .65 and .012 < coverage <= .98 and containment >= .60:
                # Benzer güvenli adaylar arasında küçük iç parça yerine,
                # rehberi daha iyi kapsayan görünür nesneyi öne çıkar.
                options.append((float(score) + .18 * coverage + .10 * containment, inside))
        if not options:
            return []
        combined[roi] |= max(options, key=lambda option: option[0])[1]
    return [(combined, None)] if combined.any() else []


def extract_parts(source, boxes=None, yolo=None, yoloe=None, decor=None, curtain=False):
    started = time.perf_counter()
    with Image.open(BytesIO(source)) as raw:
        photo = ImageOps.exif_transpose(raw).convert("RGB")
    photo.thumbnail((1600, 1600), Image.Resampling.LANCZOS)
    width, height = photo.size
    accepted = _automatic(photo, yolo, yoloe, decor) if boxes is None else _guided(photo, boxes)
    if boxes is not None and curtain and accepted:
        base = _detections(photo, None, yoloe)
        supplemental = decor.detect(photo, masks=True, occluders=True) if decor is not None else []
        foreground = _curtain_foreground(photo, base, supplemental)
        accepted = [(mask & ~foreground, item) for mask, item in accepted]
    source_id = sha256(source).hexdigest()[:12]
    candidates = []
    for mask, detection in accepted:
        alpha = Image.fromarray(mask.astype("uint8") * 255)
        bounds = alpha.getbbox()
        if bounds is None:
            continue
        left, top, right, bottom = bounds
        rgba = photo.crop((left, top, right, bottom)).convert("RGBA")
        rgba.putalpha(alpha.crop((left, top, right, bottom)))
        rgba.thumbnail((600, 600), Image.Resampling.LANCZOS)
        candidate = {
            "candidateId": f"{source_id}-{sha256(mask.tobytes()).hexdigest()[:16]}",
            "png": _encode(rgba, "PNG"),
            "bounds": [left/width, top/height, right/width, bottom/height],
            "origin": "automatic" if boxes is None else "guided",
        }
        if boxes is not None:
            # Önizleme PNG'si küçültülür. Silme maskesi SAM çözünürlüğünde kalır.
            candidate["removalMask"] = _encode(
                alpha.crop((left, top, right, bottom)).convert("1"), "PNG"
            )
        if detection is not None:
            name, category = LABELS[detection.label]
            candidate.update(name=name, category=category, detection={
                "label": detection.label,
                "classId": detection.class_id,
                "confidence": detection.confidence,
                "model": detection.model,
            })
        candidates.append(candidate)
    response = {"model": MODEL, "revision": REVISION, "candidates": candidates,
                "elapsedSeconds": time.perf_counter() - started}
    if boxes is None:
        # Flutter aynı EXIF/yön/ölçekle kutu ve maske konumlarını eşler.
        response.update(previewJpeg=_encode(photo, "JPEG"), analysisSize=[width, height])
    return response
