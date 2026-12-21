"""R01/R02 için elle çizilmiş yüzeylerle yerel boş oda kalite deneyi."""

from hashlib import sha256
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

from geometry_surfaces import compose_surfaces, parquet, surface


ROOT = Path(__file__).resolve().parent
OUTPUT = ROOT / "output" / "empty-room-geometry"
FRAME = (1200, 801)

# Konturlar, oda çizgileri, kaynak parke dörtlüleri ve renk örnekleri
# yönü düzeltilmiş, 1200 piksel genişlikteki fotoğraflarda elle seçildi.
EDITS = {
    "R01": [
        [(0, 71), (172, 80), (190, 99), (172, 138), (0, 175)],
        [(10, 410), (22, 386), (55, 371), (112, 365), (185, 376),
         (308, 381), (299, 349), (391, 380), (738, 382), (803, 373),
         (848, 375), (851, 385), (916, 387), (949, 397), (962, 422),
         (965, 483), (985, 491), (1008, 526), (1190, 581), (1194, 611),
         (1178, 622), (1199, 681), (1200, 801), (361, 801), (359, 693),
         (277, 728), (121, 763), (97, 801), (62, 801), (68, 769),
         (16, 755), (10, 728)],
        [(870, 244), (925, 217), (1004, 216), (1019, 231), (1018, 295),
         (978, 311), (960, 333), (998, 516), (980, 525), (940, 362),
         (912, 398), (895, 391), (926, 325), (920, 314), (868, 317)],
    ],
    "R02": [
        [(141, 421), (140, 373), (150, 333), (175, 309), (209, 301), (221, 282),
         (254, 300), (282, 295), (315, 297), (354, 314), (395, 369),
         (390, 417), (359, 429), (385, 437), (431, 438), (442, 452),
         (437, 478), (424, 509), (436, 570), (423, 585), (415, 578),
         (415, 625), (227, 689), (219, 652), (166, 688), (152, 705),
         (142, 698), (118, 669), (111, 656), (88, 628), (93, 595),
         (104, 559), (76, 502), (55, 449), (116, 464), (149, 449),
         (245, 428), (246, 410)],
        [(422, 470), (455, 470), (469, 482), (471, 541), (460, 552),
         (429, 553), (419, 536)],
        [(476, 421), (745, 419), (746, 435), (762, 427), (820, 435),
         (873, 432), (881, 449), (906, 452), (914, 466), (913, 501),
         (908, 535), (944, 545), (968, 557), (967, 575), (958, 580),
         (956, 651), (945, 659), (918, 646), (860, 639), (853, 628),
         (849, 589), (824, 596), (812, 637), (786, 654), (770, 658),
         (725, 637), (719, 621), (718, 609), (660, 616), (554, 636),
         (528, 632), (505, 611), (486, 574), (474, 552)],
    ],
}

# Katı koruma sınırları, hiçbir eşyanın örtmediği cam ve perde alanları.
PROTECT = {
    "R01": [
        [(930, 59), (1200, 0), (1200, 578), (1104, 560), (1019, 539),
         (1025, 210), (919, 211)],
        [(1021, 221), (1200, 177), (1200, 573), (1020, 535)],
    ],
    "R02": [
        [(0, 110), (117, 144), (122, 440), (58, 446), (53, 553), (0, 569)],
        [(120, 144), (408, 220), (411, 430), (390, 430), (390, 374),
         (351, 310), (215, 276), (145, 323), (145, 438), (122, 445)],
        [(912, 308), (1200, 221), (1200, 552), (971, 528), (914, 510)],
        [(244, 211), (261, 210), (263, 280), (247, 280)],
        [(265, 222), (282, 220), (281, 313), (266, 313)],
        [(299, 217), (317, 216), (317, 285), (301, 287)],
    ],
}


def polygon_mask(polygons):
    mask = Image.new("L", FRAME)
    draw = ImageDraw.Draw(mask)
    for polygon in polygons:
        draw.polygon(polygon, fill=255)
    return mask


def sample_strip(source, x, y, shift, vertical_scale=1.0, vertical_shift=0):
    return cv2.remap(
        source, (x+shift).astype(np.float32),
        (y*vertical_scale+vertical_shift).astype(np.float32),
        cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT_101,
    )


def surfaces(room, source, size, edit):
    # Koordinatlar her iki eksende EXIF sonrası referans kadrajına bağlıdır.
    w, h = size
    y, x = np.mgrid[:h, :w].astype(np.float32)
    x *= FRAME[0] / w
    y *= FRAME[1] / h
    if room == "R01":
        wall = surface(source, x, y, [
            (36, 330), (172, 338), (326, 310), (473, 329), (642, 340),
            (795, 330), (860, 342), (85, 224), (309, 204), (699, 239),
            (820, 191), (260, 84), (375, 66), (713, 118),
        ])
        boundary = np.interp(x, [0, 904, 1200], [669, 529, 608])
        light = 5 + 13*np.exp(-((x-1140)/350)**2) - 0.026*(y-650)
        floor = parquet(source, x, y, [
            (127, 758), (352, 708), (352, 754), (113, 800),
        ], light, (.85, .82), soften_repeat=True)
        board = np.array([177, 173, 169]) + (wall - 165)*0.32
        # Lamba ve mobilyanın perde önündeki dar silüetinde yukarıdaki
        # kumaş kıvrımlarından örnek al. Görünen perde pikselleri maskelenmez.
        curtain = sample_strip(source, x, y, 0, .16, 94)
        sheer = (x >= 980) & (y >= 210)
        clean_neighbor = sample_strip(source, np.minimum(x, 1090), y, 104)
        curtain[sheer] = clean_neighbor[sheer]
        curtain_area = (x >= 911) & (y < boundary-4)
        wall[curtain_area] = curtain[curtain_area]
        trim_top = boundary - 10
    else:
        left = surface(source, x, y, [
            (506, 298), (526, 374), (557, 341), (613, 352), (646, 392),
            (496, 407), (652, 270), (573, 393),
        ], 50)
        right = surface(source, x, y, [
            (686, 389), (712, 383), (737, 396), (750, 322), (691, 331),
        ], 45)
        wall = np.where((x < 670)[..., None], left, right)
        boundary = np.interp(x, [0, 408, 480, 670, 760, 970, 1200],
                             [569, 525, 556, 520, 498, 516, 553])
        # Yan duvar ve perde için kendi temiz sütunlarından örnek al.
        fabric = sample_strip(source, x, y, 0, .20, 222)
        sheer = (x >= 139) & (x < 326)
        sheer_x = 137 + np.mod((x-139)*.41, 19)
        clean_sheer = sample_strip(source, sheer_x, y, 0, .16, 354)
        # Beyaz tülün dar kaynak şeridindeki koyu bir çerçeve artıklarını
        # yayıp çoğaltmak yerine kontrastı görünen aydınlık aralığa sıkıştır.
        clean_sheer = np.clip(.61*clean_sheer.astype(np.float32) + 98, 192, 255)
        fabric[sheer] = clean_sheer[sheer]
        wall[x < 411] = fabric[x < 411]
        side = (x >= 411) & (x < 481)
        hall = surface(source, x, y, [(419, 354), (440, 367), (463, 393), (472, 449)], 35)
        wall[side] = hall[side]
        mirror_area = x >= 760
        mirror = sample_strip(source, x, y, 0, .48, 190)
        wall[mirror_area] = mirror[mirror_area]
        light = 29*np.exp(-((x-180)/260)**2) - 7*np.exp(-((x-690)/240)**2)
        floor = parquet(source, x, y, [
            (972, 674), (1159, 718), (1111, 787), (923, 735),
        ], light)
        board = np.where((x < 480)[..., None], [148, 144, 139], [85, 85, 78])
        board = np.where((x >= 760)[..., None], [117, 111, 101], board)
        trim_top = boundary - 7

    rendered = compose_surfaces(y, boundary, trim_top, wall, board, floor)
    # Maske kenarındaki temiz zemin örneklerinden yalnız renk/ışık farkını
    # içeri taşı. Parke ayrıntısı örnek dokudan gelmeye devam eder.
    active = np.array(edit.resize(size, Image.Resampling.NEAREST)) > 0
    ground = y >= boundary + 4
    source_render_size = cv2.resize(source, size, interpolation=cv2.INTER_LINEAR)
    ring = (ground & ~active).astype(np.float32)
    weight = cv2.GaussianBlur(ring, (0, 0), 26)
    residual = np.clip(source_render_size - rendered, -55, 55).astype(np.float32)
    correction = cv2.GaussianBlur(residual * ring[..., None], (0, 0), 26)
    correction /= np.maximum(weight, .055)[..., None]
    rendered += correction * (ground * .86)[..., None]
    return Image.fromarray(np.clip(rendered, 0, 255).astype(np.uint8))


def run(room):
    path = ROOT / "raw" / f"{room}.jpg"
    original_hash = sha256(path.read_bytes()).hexdigest()
    with Image.open(path) as image:
        photo = ImageOps.exif_transpose(image).convert("RGB")
    reference = np.array(photo.resize(FRAME, Image.Resampling.LANCZOS))
    drawn = polygon_mask(EDITS[room])
    protected = polygon_mask(PROTECT[room])
    # Yumuşama yalnız düzenleme sınırında. Koruma şekli en sonda tam sıfırdır.
    feather = drawn.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(1.45))
    alpha = ImageChops.subtract(
        feather.resize(photo.size, Image.Resampling.BILINEAR),
        protected.resize(photo.size, Image.Resampling.NEAREST),
    )
    target = surfaces(room, reference, (1440, 961), drawn)
    result = Image.composite(target.resize(photo.size, Image.Resampling.BICUBIC), photo, alpha)
    folder = OUTPUT / room
    folder.mkdir(parents=True, exist_ok=True)
    result.save(folder / "empty_room.png", compress_level=2)
    alpha.save(folder / "edit_mask.png")
    with Image.open(folder / "empty_room.png") as saved:
        changed = ImageChops.difference(saved, photo)
        outside = ImageOps.invert(alpha.point(lambda value: 255 if value else 0))
        assert saved.size == photo.size and changed.getbbox()
        assert ImageChops.multiply(changed, Image.merge("RGB", (outside,)*3)).getbbox() is None
    assert sha256(path.read_bytes()).hexdigest() == original_hash
    tiles = [image.resize((1000, round(photo.height*1000/photo.width)), Image.Resampling.LANCZOS)
             for image in (photo, result)]
    panel = Image.new("RGB", (2012, tiles[0].height + 36), "#faf5ee")
    drawing = ImageDraw.Draw(panel)
    for i, (tile, label) in enumerate(zip(tiles, ["Orijinal", "Yerel kalite deneyi"])):
        panel.paste(tile, (i*1012, 36))
        drawing.text((i*1012+9, 8), label, fill="#352e2e", font_size=18)
    panel.save(folder / "comparison.jpg", quality=94)
    print(room, photo.size, "maske dışı RGB ve kaynak hash doğrulandı", flush=True)


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("--r01-v2", action="store_true")
    options = parser.parse_args()
    cv2.setNumThreads(2)
    if options.r01_v2:
        from r01_empty_room_v2 import run_r01_v2

        run_r01_v2()
    else:
        for photo_id in ("R01", "R02"):
            run(photo_id)
