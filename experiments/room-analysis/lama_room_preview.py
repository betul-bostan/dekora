"""G09 deneyinde mevcut maskeleri birleştirip Big-LaMa kalitesini ölç."""

import argparse
from collections import Counter
from hashlib import sha256
import json
import platform
from pathlib import Path
from time import perf_counter

import cv2
import numpy as np
from PIL import Image, ImageChops, ImageFilter, ImageOps
import torch

from decor_analysis import DecorAnalyzer
from run_lama_sofa import comparison, infer, load_model
from sam_parts import _sam_masks


# ADE20K kodlarını yapılandırmadan çöz. Sabit pencere, kapı, kolon,
# ayna ve gömme dolap oda geometrisinin parçası olarak bırakılır.
_REMOVABLE = set("""
    armchair ashcan bag bed bench book bottle box canopy chair
    chandelier clock coffee-table computer cushion curtain desk drape fan
    flower food hassock lamp light monitor ottoman painting
    pillow plant plate pot rug screen seat sofa stool table television
    television-receiver vase
""".split())


def removable_pixels(semantic, labels):
    ids = [
        int(code) for code, name in labels.items()
        if set(name.strip().lower().replace(" ", "-").split(";")) & _REMOVABLE
    ]
    return np.isin(semantic, ids)


def _boxes(detections, original_size, size):
    scale_x, scale_y = (target / source for target, source in zip(size, original_size))
    width, height = size
    for item in detections:
        x1, y1, x2, y2 = item["xyxy"]
        bounds = (
            max(0, int(x1 * scale_x)), max(0, int(y1 * scale_y)),
            min(width, round(x2 * scale_x)), min(height, round(y2 * scale_y)),
        )
        left, top, right, bottom = bounds
        if right - left >= 5 and bottom - top >= 5 and bounds != (0, 0, width, height):
            yield bounds


def _sam_in_box(candidates, scores, bounds):
    x1, y1, x2, y2 = bounds
    area = (x2 - x1) * (y2 - y1)
    best = None
    for mask, score in zip(candidates, scores, strict=True):
        inside = np.count_nonzero(mask[y1:y2, x1:x2])
        pixels = np.count_nonzero(mask)
        if score < .73 or not .08 * area <= inside <= .92 * area or inside < .83 * pixels:
            continue
        ranking = float(score) + .16 * inside / area
        if best is None or ranking > best[0]:
            best = ranking, mask
    return None if best is None else best[1]


def removal_mask(photo, semantic, labels, detections, decor, curtain=None):
    working = photo.copy()
    working.thumbnail((1152, 1152), Image.Resampling.LANCZOS)
    width, height = working.size
    # YÖNTEM: SegFormer, YOLO'nun kutulamadığı perde, ışık ve ince
    # dekor piksellerini de aday yapar. Model kutuları tek başına silinmez.
    semantic = np.asarray(semantic.resize(working.size, Image.Resampling.NEAREST))
    combined = removable_pixels(semantic, labels)
    semantic_pixels = int(combined.sum())
    if curtain is not None:
        combined |= np.asarray(curtain.resize(working.size, Image.Resampling.NEAREST)) > 127
    yoloe = decor.detect(working, masks=True, room_removal=True)
    for candidate in yoloe:
        if candidate.mask is not None:
            combined |= candidate.mask

    # YÖNTEM: Mevcut SAM, bütün tespit kutularında gerçek silüeti arar.
    # Aynı görüntü kodlaması bütün kutular için paylaşılır.
    boxes = list(_boxes(detections, photo.size, working.size))
    features = []
    matches = 0
    for start in range(0, len(boxes), 6):
        batch = boxes[start:start + 6]
        results = _sam_masks(working, features, input_boxes=[[list(box) for box in batch]])
        for box, (candidates, scores) in zip(batch, results, strict=True):
            mask = _sam_in_box(candidates, scores, box)
            if mask is not None:
                combined |= mask
                matches += 1

    narrow = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    mask = cv2.morphologyEx(combined.astype(np.uint8), cv2.MORPH_CLOSE, narrow)
    # Kesişen kumaş ve ince stand parçalarının arasındaki küçük kapalı
    # delikler, modelin referans alacağı dekor kalıntılarına dönüşmesin.
    count, islands, stats, _ = cv2.connectedComponentsWithStats(1 - mask)
    edge = set(np.concatenate([islands[0], islands[-1], islands[:, 0], islands[:, -1]]))
    for label in range(1, count):
        if label not in edge and stats[label, cv2.CC_STAT_AREA] <= mask.size * .0006:
            mask[islands == label] = 1
    mask = cv2.dilate(mask, narrow, iterations=3)
    image = Image.fromarray(mask * 255).resize(photo.size, Image.Resampling.NEAREST)
    return image, {
        "semantic_pixels_at_mask_scale": semantic_pixels,
        "yoloe_masks_by_class": dict(Counter(item.label for item in yoloe if item.mask is not None)),
        "sam_boxes": len(boxes),
        "sam_accepted": matches,
        "mask_fraction": float(mask.mean()),
    }


def preview(generator, photo, mask):
    if mask.getbbox() is None:
        raise ValueError("Birleşik eşya maskesi boş.")
    generated, resolution, seconds = infer(generator, photo, mask)
    # LaMa'nın tahminini maskenin içine al. Görünür duvar ve parke
    # kaynak fotoğraftaki pikselleriyle korunur. Kenar yumuşatması içe doğrudur.
    scale = max(photo.size) / max(resolution)
    alpha = ImageChops.darker(mask, mask.filter(ImageFilter.GaussianBlur(1.5 * scale)))
    output = Image.composite(generated, photo, alpha)
    outside = Image.composite(
        ImageChops.difference(output, photo), Image.new("RGB", photo.size), ImageOps.invert(mask),
    )
    if outside.getbbox() is not None:
        raise ValueError("Maske dışında piksel değişti.")
    if ImageChops.difference(output, photo).getbbox() is None:
        raise ValueError("LaMa maskelenen pikselleri değiştirmedi.")
    return generated, output, {"model_input_wh": resolution, "model_seconds": seconds}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("output", type=Path)
    parser.add_argument("analyses", nargs="+", help="Ad=servis sonucu klasörü")
    args = parser.parse_args()
    torch.set_num_threads(4)
    started = perf_counter()
    generator = load_model()
    decor = DecorAnalyzer()
    metadata = {
        "architecture": platform.machine(), "device": "cpu",
        "torch": torch.__version__, "load_seconds": perf_counter() - started, "images": {},
    }
    for entry in args.analyses:
        name, raw_folder = entry.split("=", 1)
        folder = Path(raw_folder)
        result = json.loads((folder / "result.json").read_text())
        photo = Image.open(folder / "analysis_input.jpg").convert("RGB")
        semantic = Image.open(folder / "semantic_labels.png").convert("L")
        curtain_path = folder / "curtain_mask.png"
        curtain = Image.open(curtain_path).convert("L") if result.get("curtain", {}).get("status") == "found" and curtain_path.is_file() else None
        started = perf_counter()
        mask, details = removal_mask(
            photo, semantic, result["segmentation"]["semantic_labels_from_config"],
            result["detection"]["detections"], decor, curtain,
        )
        details["mask_seconds"] = perf_counter() - started
        raw, output, inference = preview(generator, photo, mask)
        info = metadata["images"][name] = {
            "source_sha256": result["source_sha256"],
            "analysis_sha256": sha256((folder / "analysis_input.jpg").read_bytes()).hexdigest(),
            **details, **inference,
            "total_seconds": perf_counter() - started,
        }
        save = args.output / name
        save.mkdir(parents=True, exist_ok=True)
        photo.save(save / "original.png", compress_level=1)
        mask.save(save / "mask.png")
        raw.save(save / "lama-raw.png", compress_level=1)
        output.save(save / "lama.png", compress_level=2)
        comparison(photo, mask, output, save / "comparison.jpg")
        (args.output / "results.json").write_text(json.dumps(metadata, indent=2))
        print(name, json.dumps(info), flush=True)


if __name__ == "__main__":
    main()
