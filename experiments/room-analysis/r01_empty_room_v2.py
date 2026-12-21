"""R01 v1'e özgü parke ve perde düzeltmesi."""

from hashlib import sha256

import cv2
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

from run_empty_room_geometry import EDITS, FRAME, OUTPUT, PROTECT, ROOT, polygon_mask


# Bir önceki ayak ve koltuk temas gölgesini izleyen yerel uzantı.
SHADOW = [(10, 740), (116, 747), (220, 720), (359, 686),
          (367, 736), (286, 751), (194, 772), (112, 792),
          (97, 801), (63, 801), (67, 778), (8, 768)]
DONORS = [
    [(133, 792), (228, 767), (231, 779), (151, 800)],
    [(294, 792), (351, 770), (353, 784), (319, 799)],
]
CURTAIN_REPAIR = [
    [(850, 210), (945, 194), (1030, 220), (1035, 545),
     (934, 548), (872, 500), (852, 373)],
]


def board_texture(source, x, y):
    tile_size = (256, 48)
    tile_quad = np.float32([(0, 0), (255, 0), (255, 47), (0, 47)])
    tiles = []
    for index, donor in enumerate(DONORS):
        transform = cv2.getPerspectiveTransform(np.float32(donor), tile_quad)
        tile = cv2.warpPerspective(source, transform, tile_size).astype(np.float32)
        low = cv2.GaussianBlur(tile, (0, 0), 11)
        # Gün ışığı alan örneğin ortalama tonu bütün tahtaya taşınmasın.
        grain = tile - .72 * (low - low.mean(axis=(0, 1)))
        base = np.array([134, 118, 109], dtype=np.float32) + index * 7
        tiles.append(grain - grain.mean(axis=(0, 1)) + base)

    # Derzler elle seçilen kaçış noktasına yönelir. Alt soldaki derz
    # yaklaşık (230, 767)'den geçer, tahta genişliği öne doğru artar.
    depth = np.maximum(y - 330, 100)
    board_axis = (y - 330) / (1750 - x)
    index = (board_axis - (767 - 330) / (1750 - 230)) / .020
    board = np.floor(index).astype(np.int32)
    across = index - board
    along = (x - 230) * 420 / depth
    phase = np.mod(board * 173 + 59, 421)
    u = ((along + phase) * 1.65).astype(np.float32)
    v = (3 + across * 41).astype(np.float32)
    sampled = [
        cv2.remap(tile, u, v, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT_101)
        for tile in tiles
    ]
    # Örnek değişimi uzun tahta doğrultusunda yalnız derzde gerçekleşir.
    use_second = np.mod(board * 7 + 2, 5) < 2
    textured = np.where(use_second[..., None], sampled[1], sampled[0])
    seam = np.exp(-(np.minimum(across, 1 - across) / .034) ** 2)
    light = (2 + 14*np.exp(-((x-1100)/360)**2)
             - 8*np.exp(-((x-510)/580)**2) - .020*(y-655))
    sun_edge = np.clip((y - (841 - .24*x)) / 32, 0, 1)
    local_light = 37 * sun_edge * np.exp(-((x-343)/133)**2)
    return (textured + (light - 6*seam)[..., None]
            + local_light[..., None] * np.array([1, .82, .62]))


def fill_along_folds(source, original_edit, boundary):
    """Kıvrımları doğrult, aynı kıvrımdaki temiz pikselleri düşey yönde bağla."""
    y, x = np.mgrid[:FRAME[1], :FRAME[0]].astype(np.float32)
    drift = np.interp(x, [850, 909, 936, 970, 1000, 1050],
                      [0, -.017, -.012, .017, .031, .037]).astype(np.float32)
    straight_x = x + drift * (y - 250)
    straight = cv2.remap(source, straight_x, y, cv2.INTER_LINEAR)
    exclusion = np.array(original_edit.filter(ImageFilter.MaxFilter(21)))
    exclusion = cv2.remap(exclusion, straight_x, y, cv2.INTER_NEAREST)
    repaired = straight.copy()
    rows = np.arange(FRAME[1])
    for col in range(842, 1055):
        known = (exclusion[:, col] == 0) & (rows >= 125) & (rows < boundary[0, col] - 15)
        if not np.any(known):
            continue
        for channel in range(3):
            repaired[:, col, channel] = np.interp(
                rows, rows[known], straight[known, col, channel],
            )
    curved_x = x - drift * (y - 250)
    return cv2.remap(repaired, curved_x, y, cv2.INTER_LINEAR)


def compare(images, path, crop=None):
    if crop:
        width, height = images[0].size
        crop = tuple(round(v * scale) for v, scale in zip(
            crop, (width / FRAME[0], height / FRAME[1]) * 2,
        ))
        images = [image.crop(crop) for image in images]
    thumb_width = 720 if crop else 800
    height = round(images[0].height * thumb_width / images[0].width)
    panel = Image.new("RGB", (thumb_width * 3 + 24, height + 34), "#faf5ee")
    draw = ImageDraw.Draw(panel)
    for index, (label, image) in enumerate(zip(("Orijinal", "v1", "v2"), images)):
        left = index * (thumb_width + 12)
        draw.text((left + 8, 7), label, fill="#352e2e", font_size=18)
        panel.paste(image.resize((thumb_width, height), Image.Resampling.LANCZOS), (left, 34))
    panel.save(path, quality=94)


def run_r01_v2():
    old = OUTPUT / "R01"
    output = OUTPUT / "R01-v2"
    source = ROOT / "raw" / "R01.jpg"
    unmodified = [source, *(old / name for name in ("empty_room.png", "edit_mask.png", "comparison.jpg"))]
    hashes = [sha256(path.read_bytes()).digest() for path in unmodified]
    with Image.open(source) as image:
        photo = ImageOps.exif_transpose(image).convert("RGB")
    with Image.open(old / "empty_room.png") as image:
        v1 = image.convert("RGB")
    with Image.open(old / "edit_mask.png") as image:
        v1_alpha = image.convert("L")
    assert v1.size == v1_alpha.size == photo.size
    reference = np.array(photo.resize(FRAME, Image.Resampling.LANCZOS))
    protected = polygon_mask(PROTECT["R01"]).resize(photo.size, Image.Resampling.NEAREST)
    shadow = polygon_mask([SHADOW]).filter(ImageFilter.GaussianBlur(2.0))
    active = ImageChops.lighter(v1_alpha, shadow.resize(photo.size, Image.Resampling.BILINEAR))
    active = ImageChops.subtract(active, protected)

    y, x = np.mgrid[:FRAME[1], :FRAME[0]].astype(np.float32)
    boundary = np.interp(x, [0, 904, 1200], [669, 529, 608])
    parquet = board_texture(reference, x, y)
    folds = fill_along_folds(reference, polygon_mask(EDITS["R01"]), boundary)
    render = np.where((y >= boundary)[..., None], parquet, folds)
    render = Image.fromarray(np.uint8(np.clip(render, 0, 255)))
    floor_blend = np.clip((y - boundary) / 4, 0, 1)
    fold_blend = np.asarray(polygon_mask(CURTAIN_REPAIR).filter(ImageFilter.GaussianBlur(12))) / 255
    fold_blend *= np.clip((boundary - 11 - y) / 8, 0, 1)
    region = Image.fromarray(np.uint8(255 * np.maximum(floor_blend, fold_blend)))
    alpha = ImageChops.multiply(active, region.resize(photo.size, Image.Resampling.BILINEAR))
    result = Image.composite(render.resize(photo.size, Image.Resampling.BICUBIC), v1, alpha)

    output.mkdir(parents=True, exist_ok=True)
    result.save(output / "empty_room.png", compress_level=2)
    alpha.save(output / "v2_correction_mask.png")
    with Image.open(output / "empty_room.png") as saved:
        def assert_unchanged(before, region):
            delta = ImageChops.difference(before, saved)
            assert ImageChops.multiply(delta, Image.merge("RGB", (region,) * 3)).getbbox() is None

        assert saved.size == photo.size
        assert_unchanged(photo, protected)
        assert_unchanged(v1, ImageOps.invert(alpha.point(lambda p: 255 if p else 0)))
        used = ImageChops.lighter(v1_alpha, alpha).point(lambda p: 255 if p else 0)
        assert_unchanged(photo, ImageOps.invert(used))
    assert [sha256(path.read_bytes()).digest() for path in unmodified] == hashes

    images = (photo, v1, result)
    compare(images, output / "comparison.jpg")
    compare(images, output / "closeup-floor.jpg", (0, 630, 385, 801))
    compare(images, output / "closeup-curtain.jpg", (833, 170, 1063, 530))
    print("R01 v2", photo.size, "koruma alanları ve v1/kaynak hash doğrulandı", flush=True)
