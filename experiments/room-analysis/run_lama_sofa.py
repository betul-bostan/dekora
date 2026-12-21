"""Bağımsız Big-LaMa koltuk kaldırma deneyi."""

import json
import platform
import sys
from pathlib import Path
from time import perf_counter

import numpy as np
import torch
import torch.nn.functional as F
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps


ROOT = Path(__file__).resolve().parent
OUTPUT = ROOT / "output" / "lama-sofa"
RUNTIME = OUTPUT / ".runtime"
MODEL_LONG_EDGE = 1280

# Elle işaretlenen koltuk/yastık konturları ve temas gölgeleri.
# Noktalar EXIF yönü uygulanmış 1200×801 inceleme kopyalarına aittir.
SOFA = {
    "R01": [
        (15, 637), (15, 427), (18, 403), (29, 388), (53, 375), (94, 368),
        (150, 369), (192, 378), (230, 383), (317, 383), (306, 352),
        (385, 381), (737, 386), (796, 379), (797, 388), (843, 376),
        (834, 389), (921, 391), (943, 398), (957, 414), (961, 437),
        (963, 499), (966, 528), (901, 521), (839, 516), (773, 519),
        (703, 552), (620, 576), (409, 613), (369, 688), (230, 721),
        (120, 743), (93, 800), (69, 800), (89, 754), (25, 753),
        (16, 736),
    ],
    "R02": [
        (495, 509), (495, 483), (502, 457), (521, 447), (515, 441),
        (578, 431), (587, 448), (616, 440), (646, 433), (656, 443),
        (703, 440), (710, 434), (759, 440), (763, 432), (814, 440),
        (828, 435), (875, 437), (879, 451), (905, 454), (908, 464),
        (907, 498), (900, 533), (889, 559), (867, 575), (809, 586),
        (724, 598), (634, 617), (567, 631), (536, 624), (517, 605),
        (504, 574),
    ],
}
PROTECT = {
    "R01": [
        # Öndeki cam sehpalar, vazo ve orkide görünür kaldıkları yerde korunur.
        [(676, 530), (908, 494), (1188, 587), (1199, 801), (674, 801)],
        [(801, 529), (818, 497), (830, 487), (862, 490), (886, 531),
         (871, 548), (814, 547)],
        [(905, 534), (924, 499), (948, 491), (981, 494), (1007, 533),
         (993, 553), (922, 551)],
        [(369, 603), (677, 559), (824, 655), (1007, 801), (368, 801)],
        [(608, 506), (590, 476), (576, 455), (570, 435), (578, 420),
         (569, 410), (575, 393), (591, 387), (606, 399), (617, 415),
         (628, 433), (629, 446), (641, 447), (651, 479), (652, 515),
         (667, 544), (680, 557), (685, 605), (678, 651), (648, 663),
         (604, 660), (588, 642), (584, 584), (591, 554), (606, 545)],
        [(936, 389), (938, 359), (947, 361), (982, 480), (981, 502),
         (973, 489), (950, 414)],
    ],
    "R02": [
        # İki sehpanın üstü ve ince ayakları önde kalır.
        [(725, 534), (731, 526), (746, 520), (778, 518), (800, 522),
         (812, 528), (817, 536), (814, 547), (802, 551), (775, 553),
         (746, 550), (728, 543)],
        [(856, 548), (863, 541), (887, 537), (914, 539), (941, 547),
         (958, 554), (962, 561), (961, 568), (946, 574), (919, 576),
         (890, 572), (870, 565), (860, 559)],
    ],
}
TABLE_LEGS = [
    [(730, 543), (731, 617), (764, 634), (802, 624), (803, 547)],
    [(776, 545), (774, 646)],
    [(864, 557), (864, 627), (910, 632), (950, 647), (952, 566)],
    [(910, 568), (911, 635)],
]


def make_masks(photo_id, size):
    reference_size = (1200, 801)
    silhouette = Image.new("L", reference_size)
    ImageDraw.Draw(silhouette).polygon(SOFA[photo_id], fill=255)
    protected = Image.new("L", reference_size)
    drawing = ImageDraw.Draw(protected)
    for polygon in PROTECT[photo_id]:
        drawing.polygon(polygon, fill=255)
    if photo_id == "R02":
        for line in TABLE_LEGS:
            drawing.line(line, fill=255, width=4)

    # Ek kenar payı ve yumuşak geçiş. Öndeki nesneler yeniden maskeden çıkarılır.
    expanded = silhouette.filter(ImageFilter.MaxFilter(11))
    feathered = expanded.filter(ImageFilter.GaussianBlur(1.4))
    protected_full = protected.resize(size, Image.Resampling.NEAREST)
    alpha = ImageChops.subtract(feathered.resize(size, Image.Resampling.BILINEAR), protected_full)
    mask = alpha.point(lambda p: 255 if p else 0)
    hand_mask = ImageChops.subtract(silhouette, protected).resize(size, Image.Resampling.NEAREST)
    return hand_mask, mask, alpha


def load_model():
    sys.path.insert(0, str(RUNTIME / "upstream"))
    from omegaconf import OmegaConf
    from saicinpainting.training.modules import make_generator

    directory = RUNTIME / "big-lama"
    config = OmegaConf.load(directory / "config.yaml")
    generator = make_generator(config, **OmegaConf.to_container(config.generator, resolve=True))
    # Yalnız resmî README'nin bağlantı verdiği arşiv yerel olarak yüklenir.
    checkpoint = torch.load(directory / "models" / "best.ckpt", map_location="cpu", weights_only=False)
    prefix = "generator."
    generator.load_state_dict(
        {k[len(prefix):]: v for k, v in checkpoint["state_dict"].items() if k.startswith(prefix)},
        strict=True,
    )
    return generator.eval()


def infer(generator, photo, mask):
    small = photo.copy()
    small.thumbnail((MODEL_LONG_EDGE, MODEL_LONG_EDGE), Image.Resampling.LANCZOS)
    small_mask = mask.resize(small.size, Image.Resampling.NEAREST)
    width, height = small.size
    image = torch.from_numpy(np.array(small)).permute(2, 0, 1)[None].float() / 255
    hole = (torch.from_numpy(np.array(small_mask))[None, None] > 0).float()
    pad = (0, -width % 8, 0, -height % 8)
    image = F.pad(image, pad, mode="reflect")
    hole = F.pad(hole, pad, mode="reflect")
    # Resmî ileri geçiş: RGB deliği sıfırla, ikili maskeyi dördüncü kanal yap.
    started = perf_counter()
    with torch.inference_mode():
        predicted = generator(torch.cat([image * (1 - hole), hole], dim=1))
    seconds = perf_counter() - started
    rgb = predicted[0, :, :height, :width].permute(1, 2, 0)
    decoded = Image.fromarray((rgb.clamp(0, 1) * 255).round().byte().numpy())
    return decoded.resize(photo.size, Image.Resampling.BICUBIC), small.size, seconds


def comparison(photo, mask, result, path):
    tiles = [photo.copy(), mask.convert("RGB"), result.copy()]
    for tile in tiles:
        tile.thumbnail((820, 820), Image.Resampling.LANCZOS)
    width, height = tiles[0].size
    sheet = Image.new("RGB", (width * 3 + 20, height + 34), "#faf5ee")
    draw = ImageDraw.Draw(sheet)
    for i, (label, tile) in enumerate(zip(["Orijinal", "Maske", "Big-LaMa"], tiles)):
        x = (width + 10) * i
        draw.text((x + 8, 8), label, fill="#352e2e", font_size=18)
        sheet.paste(tile, (x, 34))
    sheet.save(path, quality=93)


def main():
    torch.set_num_threads(4)
    start = perf_counter()
    generator = load_model()
    metadata = {
        "device": "cpu", "arch": platform.machine(),
        "python": platform.python_version(), "torch": torch.__version__,
        "model_load_seconds": round(perf_counter() - start, 3), "photos": {},
    }
    for photo_id in ["R01", "R02"]:
        start = perf_counter()
        with Image.open(ROOT / "raw" / f"{photo_id}.jpg") as raw:
            orientation = raw.getexif().get(274, 1)
            photo = ImageOps.exif_transpose(raw).convert("RGB")
        folder = OUTPUT / photo_id
        folder.mkdir(exist_ok=True)
        hand, mask, alpha = make_masks(photo_id, photo.size)
        predicted, input_size, inference_seconds = infer(generator, photo, mask)
        result = Image.composite(predicted, photo, alpha)
        result.save(folder / "inpainted.png")
        photo.save(folder / "original.png")
        hand.save(folder / "hand_mask.png")
        mask.save(folder / "model_mask.png")
        alpha.save(folder / "blend_mask.png")
        comparison(photo, mask, result, folder / "comparison.jpg")

        # Kaydedilen kayıpsız sonuçta maske desteği dışındaki her kanalı doğrula.
        with Image.open(folder / "inpainted.png") as saved:
            assert saved.size == photo.size
            delta = ImageChops.difference(saved, photo)
            outside = Image.composite(delta, Image.new("RGB", photo.size), ImageOps.invert(mask))
            assert outside.getbbox() is None, "Maske dışında piksel değişti."
            assert delta.getbbox() is not None, "Model sonucu fotoğrafı değiştirmedi."
        metadata["photos"][photo_id] = {
            "source_exif_orientation": orientation, "analysis_size_wh": photo.size,
            "model_input_size_before_padding_wh": input_size,
            "inference_seconds": round(inference_seconds, 3),
            "total_seconds": round(perf_counter() - start, 3),
            "outside_mask_unchanged": True,
        }
        print(photo_id, metadata["photos"][photo_id], flush=True)
    (OUTPUT / "run.json").write_text(json.dumps(metadata, indent=2))


if __name__ == "__main__":
    main()
