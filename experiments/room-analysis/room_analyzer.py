"""DEKORA oda analizi için tekrar kullanılabilir gerçek SegFormer + YOLO çekirdeği."""

from __future__ import annotations

import hashlib
import json
import platform
import time
from io import BytesIO
from importlib.metadata import version
from pathlib import Path
from typing import Any

import numpy as np
import torch
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps, UnidentifiedImageError
from transformers import SegformerForSemanticSegmentation, SegformerImageProcessor
from ultralytics import YOLO


ROOT = Path(__file__).resolve().parent
WEIGHTS_DIR = ROOT / "weights"
SEGFORMER_ID = "nvidia/segformer-b0-finetuned-ade-512-512"
SEGFORMER_REVISION = "489d5cd81a0b59fab9b7ea758d3548ebe99677da"
YOLO_WEIGHT_NAME = "yolo11n.pt"
SEGMENTATION_ALPHA = 0.42
YOLO_CONFIDENCE = 0.18
YOLO_LABEL_CONFIDENCE = {"couch": .20, "chair": .18, "dining table": .20, "potted plant": .24}
YOLO_IOU = 0.70
YOLO_IMAGE_SIZE = 768
SURFACE_GRID_LONG_EDGE = 1024
FURNITURE_LABELS = {"chair", "armchair", "sofa", "table", "seat", "stool", "ottoman"}
SUPPORTED_YOLO_LABELS = set(YOLO_LABEL_CONFIDENCE)
SEGMENT_COLORS = {"wall": (177, 91, 111), "floor": (202, 154, 70)}
SUPPORTED_IMAGE_FORMATS = {"JPEG", "PNG"}


def project_semantic_labels(logits, photo_size):
    width, height = photo_size
    scale = min(1, SURFACE_GRID_LONG_EDGE / max(photo_size))
    size = (max(1, round(height * scale)), max(1, round(width * scale)))
    # Sınıfı seçmeden önce logitleri EXIF sonrası fotoğraf oranına taşı.
    # Küçük kanal grupları tepe bellek kullanımını sınırlar.
    best = torch.full(size, -torch.inf, device=logits.device)
    labels = torch.zeros(size, dtype=torch.uint8, device=logits.device)
    for offset in range(0, logits.shape[1], 16):
        scores = torch.nn.functional.interpolate(
            logits[:, offset:offset + 16], size=size,
            mode="bilinear", align_corners=False,
        )[0]
        values, indices = scores.max(dim=0)
        improved = values > best
        best = torch.where(improved, values, best)
        labels = torch.where(improved, (indices + offset).to(torch.uint8), labels)
    return labels.cpu().numpy()


def suppress_weak_duplicates(detections):
    kept = []
    for candidate in sorted(detections, key=lambda item: -item["confidence"]):
        x1, y1, x2, y2 = candidate["xyxy"]
        area = (x2 - x1) * (y2 - y1)
        duplicate = False
        if area > 0 and candidate["confidence"] < 0.30:
            for previous in kept:
                if previous["class_id"] != candidate["class_id"]:
                    continue
                a, b, c, d = previous["xyxy"]
                overlap = max(0, min(x2, c) - max(x1, a)) * max(0, min(y2, d) - max(y1, b))
                smaller = min(area, (c - a) * (d - b))
                # Düşük güvenli, güçlü kutunun içinde kalan aynı nesneyi
                # bir kez göster. Komşu sandalyeler için merkezleri de karşılaştır.
                if (
                    smaller > 0 and overlap / smaller >= 0.78
                    and abs((x1 + x2) - (a + c)) <= 0.56 * max(x2 - x1, c - a)
                    and abs((y1 + y2) - (b + d)) <= 0.56 * max(y2 - y1, d - b)
                ):
                    duplicate = True
                    break
        if not duplicate:
            kept.append(candidate)
    return kept


def exclude_furniture_edges(labels, furniture_ids, surface_ids, detections, photo_size):
    # Kutu tek başına yüzey maskesini silmez. Yalnız SegFormer'in de
    # mobilya olarak gördüğü bölgeye bitişik yüzey piksellerini düzelt.
    result = labels.copy()
    height, width = result.shape
    photo_width, photo_height = photo_size
    furniture = np.isin(labels, list(furniture_ids))
    nearby = np.asarray(
        Image.fromarray(furniture.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(5))
    ) > 0
    surface = np.isin(labels, list(surface_ids))
    remove = np.zeros_like(furniture)
    for detection in detections:
        if detection["confidence"] < 0.45:
            continue
        x1, y1, x2, y2 = detection["xyxy"]
        roi = np.s_[
            max(0, int(y1 * height / photo_height)):min(height, int(np.ceil(y2 * height / photo_height))),
            max(0, int(x1 * width / photo_width)):min(width, int(np.ceil(x2 * width / photo_width))),
        ]
        if not furniture[roi].any():
            continue
        remove[roi] |= surface[roi] & nearby[roi]
    # Belirsiz sınırlar için gerçek bir ADE sınıfı uydurma.
    result[remove] = 255
    return result, int(remove.sum())


class InvalidImageError(ValueError):
    """Yüklenen veri güvenli biçimde analiz edilebilir bir JPEG/PNG değil."""


class ImagePixelLimitError(InvalidImageError):
    """Görüntü yapılandırılmış piksel sınırını aşıyor."""


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def label_map(config: Any) -> dict[int, str]:
    return {int(key): str(value) for key, value in config.id2label.items()}


def find_label_id(labels: dict[int, str], expected: str) -> int:
    matches = [idx for idx, name in labels.items() if name.strip().lower() == expected]
    if len(matches) != 1:
        raise RuntimeError(
            f"Model yapılandırmasında {expected!r} etiketi tekil bulunamadı: {matches}"
        )
    return matches[0]


def save_binary_mask(mask: np.ndarray, path: Path) -> None:
    Image.fromarray((mask.astype(np.uint8) * 255), mode="L").save(path)


def overlay_segments(image: Image.Image, masks: dict[str, np.ndarray]) -> Image.Image:
    base = np.asarray(image.convert("RGB"), dtype=np.float32)
    blended = base.copy()
    for name, mask in masks.items():
        color = np.asarray(SEGMENT_COLORS[name], dtype=np.float32)
        blended[mask] = base[mask] * (1.0 - SEGMENTATION_ALPHA) + color * SEGMENTATION_ALPHA
    return Image.fromarray(np.clip(blended, 0, 255).astype(np.uint8), mode="RGB")


def draw_detections(image: Image.Image, detections: list[dict[str, Any]]) -> Image.Image:
    drawn = image.convert("RGB").copy()
    canvas = ImageDraw.Draw(drawn)
    font = ImageFont.load_default()
    line_width = max(3, round(min(drawn.size) / 500))
    for detection in detections:
        x1, y1, x2, y2 = detection["xyxy"]
        color = (128, 16, 50)
        canvas.rectangle((x1, y1, x2, y2), outline=color, width=line_width)
        caption = f'{detection["class_name"]} {detection["confidence"]:.2f}'
        box = canvas.textbbox((x1, y1), caption, font=font)
        canvas.rectangle(box, fill=color)
        canvas.text((x1, y1), caption, fill=(255, 255, 255), font=font)
    return drawn


def validate_outputs(
    size: tuple[int, int], masks: dict[str, np.ndarray], detections: list[dict[str, Any]]
) -> dict[str, Any]:
    width, height = size
    expected_shape = (height, width)
    mask_checks = {name: mask.shape == expected_shape for name, mask in masks.items()}
    box_checks = []
    for item in detections:
        x1, y1, x2, y2 = item["xyxy"]
        box_checks.append(0 <= x1 < x2 <= width and 0 <= y1 < y2 <= height)
    passed = all(mask_checks.values()) and all(box_checks)
    if not passed:
        raise RuntimeError("Maske boyutu veya YOLO kutu sınırı otomatik kontrolü geçmedi.")
    return {
        "expected_mask_shape_yx": [height, width],
        "mask_shapes_valid": mask_checks,
        "boxes_within_image": box_checks,
        "passed": passed,
    }


def load_oriented_image(data: bytes, max_pixels: int) -> tuple[Image.Image, dict[str, Any]]:
    """Dosyayı değiştirmeden EXIF yönünü uygular ve ortak piksel temelini üretir."""
    try:
        with Image.open(BytesIO(data)) as raw:
            image_format = raw.format
            if image_format not in SUPPORTED_IMAGE_FORMATS:
                raise InvalidImageError(
                    f"Desteklenmeyen görüntü biçimi: {image_format or 'bilinmiyor'}. JPEG veya PNG yükleyin."
                )
            source_size = raw.size
            pixel_count = source_size[0] * source_size[1]
            if pixel_count > max_pixels:
                raise ImagePixelLimitError(
                    f"Görüntü {pixel_count} piksel; izin verilen üst sınır {max_pixels} pikseldir."
                )
            exif_orientation = int(raw.getexif().get(274, 1))
            raw.load()
            # YÖNTEM: BİLGİSAYARLI GÖRÜ — EXIF yönü burada uygulanır. SegFormer
            # maskeleri ve YOLO kutuları bundan sonra aynı, yönü düzeltilmiş tam
            # çözünürlük koordinatını kullanır; kaynak dosya değiştirilmez.
            image = ImageOps.exif_transpose(raw).convert("RGB")
    except (UnidentifiedImageError, OSError, ValueError) as error:
        if isinstance(error, InvalidImageError):
            raise
        raise InvalidImageError("Dosya geçerli ve okunabilir bir JPEG/PNG değil.") from error

    transform = (
        "none (EXIF orientation=1)"
        if exif_orientation == 1
        else f"Pillow ImageOps.exif_transpose applied (EXIF orientation={exif_orientation})"
    )
    return image, {
        "source_format": image_format,
        "source_size_wh": list(source_size),
        "analysis_size_wh": list(image.size),
        "exif_orientation": exif_orientation,
        "orientation_transform": transform,
    }


class RoomAnalyzer:
    """Modelleri bir kez yükleyip fotoğrafları aynı sözleşmeyle analiz eder."""

    def __init__(self, device: str = "cpu") -> None:
        self.device = device
        self.environment = {
            "platform": platform.platform(),
            "machine": platform.machine(),
            "processor": platform.processor(),
            "python": platform.python_version(),
            "torch": version("torch"),
            "transformers": version("transformers"),
            "ultralytics": version("ultralytics"),
            "pillow": version("Pillow"),
            "numpy": version("numpy"),
            "device": device,
            "mps_available_but_not_used": bool(torch.backends.mps.is_available()),
            "performance_scope": "Yerel Mac geliştirme servisidir; Samsung A50 ölçümü değildir.",
        }

        seg_load_start = time.perf_counter()
        # YÖNTEM: DERİN ÖĞRENME / SEGFORMER — Başarılı deneyde sabitlenen
        # ADE20K B0 checkpoint ve revision süreç başına yalnız bir kez yüklenir.
        # Çıktı semantik sınıf haritasıdır; duvar/zemin kimlikleri id2label'dan
        # okunur. Bu çıktı santimetre veya gerçek 3B çarpışma ölçümü değildir.
        self.seg_processor = SegformerImageProcessor.from_pretrained(
            SEGFORMER_ID, revision=SEGFORMER_REVISION
        )
        self.seg_model = SegformerForSemanticSegmentation.from_pretrained(
            SEGFORMER_ID, revision=SEGFORMER_REVISION
        ).to(device)
        self.seg_model.eval()
        seg_load_seconds = time.perf_counter() - seg_load_start

        self.labels = label_map(self.seg_model.config)
        self.wall_id = find_label_id(self.labels, "wall")
        self.floor_id = find_label_id(self.labels, "floor")

        yolo_weights = WEIGHTS_DIR / YOLO_WEIGHT_NAME
        if not yolo_weights.is_file():
            raise RuntimeError(f"YOLO ağırlığı bulunamadı: {YOLO_WEIGHT_NAME}")
        yolo_load_start = time.perf_counter()
        # YÖNTEM: DERİN ÖĞRENME / YOLO — COCO ile eğitilmiş aynı YOLO11n
        # ağırlığı süreç başına bir kez yüklenir. Yalnız gerçek model.names
        # içindeki genel koltuk/sandalye/masa sınıfları raporlanır; özel dekor
        # ürünü tanıdığı varsayılmaz.
        self.yolo_model = YOLO(str(yolo_weights))
        yolo_load_seconds = time.perf_counter() - yolo_load_start
        self.yolo_names = {int(key): str(value) for key, value in self.yolo_model.names.items()}
        self.supported_ids = {
            idx: name for idx, name in self.yolo_names.items() if name in SUPPORTED_YOLO_LABELS
        }
        if set(self.supported_ids.values()) != SUPPORTED_YOLO_LABELS:
            raise RuntimeError(f"YOLO model.names hedef sınıfları eksik: {self.supported_ids}")

        weight_path = Path(self.yolo_model.ckpt_path).resolve()
        self.model_summary = {
            "segformer": {
                "checkpoint": SEGFORMER_ID,
                "revision": SEGFORMER_REVISION,
                "labels_from_config": {
                    str(self.wall_id): self.labels[self.wall_id],
                    str(self.floor_id): self.labels[self.floor_id],
                },
                "load_seconds": seg_load_seconds,
            },
            "yolo": {
                "weight_name": YOLO_WEIGHT_NAME,
                "weight_sha256": sha256_file(weight_path),
                "model_names_supported": {
                    str(key): value for key, value in self.supported_ids.items()
                },
                "load_seconds": yolo_load_seconds,
            },
        }

    def analyze_bytes(
        self,
        data: bytes,
        analysis_id: str,
        output_dir: Path,
        *,
        max_pixels: int,
        source_name: str | None = None,
        decor=None,
    ) -> dict[str, Any]:
        total_start = time.perf_counter()
        image, source_info = load_oriented_image(data, max_pixels=max_pixels)
        analysis_size = image.size
        output_dir.mkdir(parents=True, exist_ok=False)

        input_path = output_dir / "analysis_input.jpg"
        wall_path = output_dir / "wall_mask.png"
        floor_path = output_dir / "floor_mask.png"
        segmentation_path = output_dir / "segmentation_overlay.jpg"
        yolo_path = output_dir / "yolo_detections.jpg"
        combined_path = output_dir / "combined_overlay.jpg"
        image.save(input_path, quality=95)

        seg_start = time.perf_counter()
        seg_inputs = self.seg_processor(images=image, return_tensors="pt")
        seg_inputs = {name: tensor.to(self.device) for name, tensor in seg_inputs.items()}
        # YÖNTEM: SEGFORMER ÇAĞRISI — EXIF yönü uygulanmış RGB oda fotoğrafı
        # gerçek modele verilir; sonuç ADE20K sınıf logitleridir.
        with torch.inference_mode():
            seg_logits = self.seg_model(**seg_inputs).logits
        coarse_labels = project_semantic_labels(seg_logits, analysis_size)
        seg_seconds = time.perf_counter() - seg_start

        yolo_start = time.perf_counter()
        # YÖNTEM: YOLO ÇAĞRISI — Aynı tam çözünürlükteki RGB görüntü modele
        # verilir. Ultralytics kutuları kaynak görüntü koordinatına geri taşır;
        # yalnız doğrulanmış model.names sınıfları yanıta alınır.
        yolo_result = self.yolo_model.predict(
            source=image,  # PIL RGB; Ultralytics kendi BGR dönüşümünü yapar.
            conf=YOLO_CONFIDENCE,
            iou=YOLO_IOU,
            imgsz=YOLO_IMAGE_SIZE,
            device=self.device,
            verbose=False,
        )[0]
        detections: list[dict[str, Any]] = []
        if yolo_result.boxes is not None:
            for box in yolo_result.boxes:
                class_id = int(box.cls.item())
                if class_id not in self.supported_ids:
                    continue
                if float(box.conf.item()) < YOLO_LABEL_CONFIDENCE[self.supported_ids[class_id]]:
                    continue
                detections.append(
                    {
                        "class_id": class_id,
                        "class_name": self.yolo_names[class_id],
                        "confidence": float(box.conf.item()),
                        "xyxy": [float(value) for value in box.xyxy[0].tolist()],
                    }
                )
        detections = suppress_weak_duplicates(detections)
        yolo_seconds = time.perf_counter() - yolo_start

        refine_start = time.perf_counter()
        furniture_ids = {
            class_id for class_id, name in self.labels.items()
            if name.strip().lower() in FURNITURE_LABELS
        }
        refined, removed_edges = exclude_furniture_edges(
            coarse_labels, furniture_ids, {self.wall_id, self.floor_id},
            detections, analysis_size,
        )
        # 255 yalnız belirsiz sınırdır. Semantik tüketiciler gerçek id2label
        # sınıflarını okumaya devam eder.
        Image.fromarray(refined).save(output_dir / "semantic_labels.png")
        full_labels = np.asarray(
            Image.fromarray(refined).resize(analysis_size, Image.Resampling.NEAREST)
        )
        masks = {"wall": full_labels == self.wall_id, "floor": full_labels == self.floor_id}
        seg_seconds += time.perf_counter() - refine_start
        save_binary_mask(masks["wall"], wall_path)
        save_binary_mask(masks["floor"], floor_path)
        seg_overlay = overlay_segments(image, masks)
        seg_overlay.save(segmentation_path, quality=94)

        extra_seconds = None
        if decor is not None:
            from decor_analysis import DECOR_LABELS, TEXT_WEIGHT, already_detected

            # Ek kutular yalnız görünür nesne sonuçlarına eklenir. Yukarıda
            # hesaplanan duvar ve zemin maskeleri COCO tabanıyla aynı kalır.
            start = time.perf_counter()
            for item in decor.detect(image, masks=False):
                if item.label == "coffee table" and any(
                    old["class_name"] in {"dining table", "coffee table"}
                    and already_detected(item.bounds, old["xyxy"])
                    for old in detections
                ):
                    continue
                detections.append({
                    "class_id": item.class_id,
                    "class_name": item.label,
                    "confidence": item.confidence,
                    "xyxy": list(item.bounds),
                    "model": TEXT_WEIGHT.name,
                })
            extra_seconds = time.perf_counter() - start

        draw_detections(image, detections).save(yolo_path, quality=94)
        draw_detections(seg_overlay, detections).save(combined_path, quality=94)
        validation = validate_outputs(analysis_size, masks, detections)
        total_seconds = time.perf_counter() - total_start

        result = {
            "status": "success",
            "analysis_id": analysis_id,
            "source_name": source_name,
            "source_sha256": sha256_bytes(data),
            **source_info,
            "models": self.model_summary,
            "segmentation": {
                "wall_class_id": self.wall_id,
                "wall_label": self.labels[self.wall_id],
                "floor_class_id": self.floor_id,
                "floor_label": self.labels[self.floor_id],
                "projection_grid_wh": list(refined.shape[::-1]),
                "excluded_furniture_edge_pixels_on_grid": removed_edges,
                "wall_pixels": int(masks["wall"].sum()),
                "floor_pixels": int(masks["floor"].sum()),
                "semantic_labels_from_config": self.labels,
                "inference_and_postprocess_seconds": seg_seconds,
                "limitation": "ADE20K genel sınıfları ve büyütülmüş düşük çözünürlüklü harita; santimetre veya 3B çarpışma değildir.",
            },
            "detection": {
                "confidence_threshold": YOLO_CONFIDENCE,
                "confidence_by_class": YOLO_LABEL_CONFIDENCE,
                "iou_threshold": YOLO_IOU,
                "inference_size": YOLO_IMAGE_SIZE,
                "supported_classes_from_model_names": {
                    str(key): value for key, value in self.supported_ids.items()
                },
                "detections": detections,
                "inference_and_postprocess_seconds": yolo_seconds,
                "limitation": "COCO genel eşya sınıflarıyla sınırlıdır; özel dekor ürünü tanıma iddiası yoktur.",
            },
            "timings": {
                "segformer_inference_and_postprocess_seconds": seg_seconds,
                "yolo_inference_and_postprocess_seconds": yolo_seconds,
                "request_analysis_total_seconds": total_seconds,
                "model_load_seconds": {
                    "segformer": self.model_summary["segformer"]["load_seconds"],
                    "yolo": self.model_summary["yolo"]["load_seconds"],
                },
            },
            "automatic_validation": validation,
            "outputs": {
                "analysis_input": input_path.name,
                "wall_mask": wall_path.name,
                "floor_mask": floor_path.name,
                "segmentation_overlay": segmentation_path.name,
                "yolo_detections": yolo_path.name,
                "combined_overlay": combined_path.name,
            },
            "environment": self.environment,
        }
        if extra_seconds is not None:
            result["detection"]["complementary_classes"] = list(DECOR_LABELS)
            result["detection"]["limitation"] = (
                "COCO genel sınıfları ve doğrulanmış ek YOLOE istemleri. Katalog ürünü tanımlanmaz."
            )
            result["timings"]["yoloe_decor_inference_and_postprocess_seconds"] = extra_seconds
        (output_dir / "result.json").write_text(
            json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8"
        )
        return result
