"""Oda yüzeylerini aynı fotoğraftaki görünür örneklerle tamamla."""

from io import BytesIO
from itertools import combinations
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from geometry_surfaces import compose_surfaces, parquet, surface


class PreviewUnavailable(ValueError):
    pass


_OBJECT_CLASSES = {
    "couch": {"sofa"},
    "chair": {"chair", "armchair"},
    "dining table": {"table", "coffee table", "desk"},
}
_PROTECTED = {
    "wall", "floor", "windowpane", "curtain", "blind", "ceiling",
    "door", "mirror", "column", "light", "chandelier", "cabinet",
}


def _auto_silhouettes(folder, rgb, full_size, detections, labels):
    height, width = rgb.shape[:2]
    if not detections:
        raise PreviewUnavailable("Analizde güvenilir eşya tespiti bulunamadı.")
    try:
        with Image.open(folder / "semantic_labels.png") as image:
            semantic = np.asarray(image.resize((width, height), Image.Resampling.NEAREST))
    except OSError:
        raise PreviewUnavailable("Eşya silüeti bilgisi bulunamadı. Mekânı yeniden analiz et.") from None
    if not labels:
        raise PreviewUnavailable("Eşya sınıfları bulunamadı. Mekânı yeniden analiz et.")

    def classes(names):
        return np.isin(semantic, [int(key) for key, name in labels.items() if name in names])

    protected = cv2.dilate(
        classes(_PROTECTED).astype(np.uint8), np.ones((3, 3), np.uint8),
    ) > 0
    combined = np.zeros((height, width), dtype=bool)
    kernel = np.ones((5, 5), np.uint8)
    for row in detections:
        name = row.get("class_name")
        if name not in _OBJECT_CLASSES:
            continue
        x1, y1, x2, y2 = row["xyxy"]
        left, right = (int(x * width / full_size[0]) for x in (x1, x2))
        top, bottom = (int(y * height / full_size[1]) for y in (y1, y2))
        box = np.zeros_like(protected)
        box[top:bottom, left:right] = True
        # YOLO konum ipucu, SegFormer eşya çekirdeği, GrabCut renk/kenar ayrımı.
        # Pencere, perde ve diğer sabit sınıflar sert arka plan olarak kalır.
        seed = classes(_OBJECT_CLASSES[name]) & box & ~protected
        box_area = np.count_nonzero(box)
        seed_area = np.count_nonzero(seed)
        label = {"couch": "Koltuk", "chair": "Sandalye", "dining table": "Masa"}[name]
        if seed_area < max(35, box_area * .055):
            raise PreviewUnavailable(f"{label} silüeti güvenilir biçimde ayrılamadı.")
        inner = cv2.erode(seed.astype(np.uint8), kernel) > 0
        if np.count_nonzero(inner) < 12:
            raise PreviewUnavailable(f"{label} silüeti çok parçalı veya ince.")
        around = cv2.dilate(seed.astype(np.uint8), kernel, iterations=2) > 0
        allowed = box & ~protected
        state = np.full(seed.shape, cv2.GC_BGD, np.uint8)
        state[allowed] = cv2.GC_PR_BGD
        state[allowed & around] = cv2.GC_PR_FGD
        state[inner] = cv2.GC_FGD
        if not np.any(state == cv2.GC_BGD):
            raise PreviewUnavailable(f"{label} çevresinde güvenilir arka plan bulunamadı.")
        try:
            cv2.grabCut(np.ascontiguousarray(rgb), state, None,
                        np.zeros((1, 65), np.float64), np.zeros((1, 65), np.float64),
                        2, cv2.GC_INIT_WITH_MASK)
        except cv2.error:
            raise PreviewUnavailable(f"{label} kenarları güvenilir biçimde izlenemedi.") from None
        shape = ((state == cv2.GC_FGD) | (state == cv2.GC_PR_FGD)) & allowed & around
        coverage = np.count_nonzero(shape)
        if coverage < seed_area * .65 or coverage > min(box_area * .92, seed_area * 2.1):
            raise PreviewUnavailable(f"{label} silüetinin sınırları belirsiz.")
        combined |= shape
    if not combined.any():
        raise PreviewUnavailable("Kaldırılabilecek güvenilir bir eşya silüeti bulunamadı.")
    return Image.fromarray(combined.astype(np.uint8) * 255)


def _segment(path, original_size, size):
    try:
        with Image.open(path) as image:
            if image.size == original_size:
                return np.asarray(image.convert("L").resize(size, Image.Resampling.NEAREST)) >= 128
    except OSError:
        pass
    return np.zeros(size[::-1], dtype=bool)


def _check_overlapping_furniture(detections):
    boxes = [row["xyxy"] for row in detections if row.get("class_name") in _OBJECT_CLASSES]
    # Örtüşen eşyalarda ince ayakların ve gizli kenarların kime ait olduğu
    # doğrulanamıyor. Küçük kutunun yarısına yakın örtüşmede önizlemeyi durdur.
    for (ax1, ay1, ax2, ay2), (bx1, by1, bx2, by2) in combinations(boxes, 2):
        overlap = max(0, min(ax2, bx2) - max(ax1, bx1)) * max(0, min(ay2, by2) - max(ay1, by1))
        smaller = min((ax2-ax1)*(ay2-ay1), (bx2-bx1)*(by2-by1))
        if smaller > 0 and overlap / smaller >= .45:
            raise PreviewUnavailable("Üst üste görünen eşyaların kenarları ve ayakları güvenilir biçimde ayrılamadı.")


def _boundary(wall, floor, marks):
    height, width = wall.shape
    if marks:
        points = np.array(sorted(marks)) * (width - 1, height - 1)
        if np.any(np.diff(points[:, 0]) < width * .02):
            raise PreviewUnavailable("Sınır noktalarını yatayda birbirinden daha uzak işaretle.")
    else:
        # Yalnız birbirine yakın duvar ve zemin sınıflarından temas noktası al.
        pairs = []
        for col in range(0, width, max(1, width // 65)):
            rows = np.flatnonzero(floor[:, col])
            wall_rows = np.flatnonzero(wall[:, col])
            if rows.size < height * .04 or not wall_rows.size:
                continue
            top = rows[0]
            above = wall_rows[wall_rows < top]
            if above.size and top - above[-1] < height * .05:
                pairs.append((col, (top + above[-1]) / 2))
        if len(pairs) < 7 or np.ptp(np.array(pairs)[:, 0]) < width * .23:
            raise PreviewUnavailable("Duvar–zemin sınırı görünür değil. Fotoğrafta en az iki sınır noktası işaretle.")
        cols, rows = np.array(pairs).T
        slope, offset = np.polyfit(cols, rows, 1)
        good = np.abs(rows - (slope * cols + offset)) < height * .045
        if np.count_nonzero(good) < 7 or np.ptp(cols[good]) < width * .16:
            raise PreviewUnavailable("Duvar–zemin sınırı belirsiz. Fotoğrafta sınırı işaretle.")
        slope, offset = np.polyfit(cols[good], rows[good], 1)
        points = np.array([(0, offset), (width - 1, slope * (width - 1) + offset)])
    xs = np.arange(width)
    ys = np.interp(xs, points[:, 0], points[:, 1])
    for end, neighbor, side in [(0, 1, xs < points[0, 0]), (-1, -2, xs > points[-1, 0])]:
        dx, dy = points[end] - points[neighbor]
        ys[side] = points[end, 1] + (xs[side] - points[end, 0]) * np.clip(dy / dx, -.9, .9)
    return np.clip(ys, 0, height - 1)[None, :]


def _floor_sample(rgb, candidate, boundary):
    gray = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    height, width = gray.shape
    # Sadece seçim ve eşya kutuları dışında, tamamen zemin olan dokulu yama.
    half_w, half_h = max(8, width // 38), max(5, height // 62)
    kernel = np.ones((2 * half_h + 1, 2 * half_w + 1), np.uint8)
    centers = cv2.erode(candidate.astype(np.uint8), kernel, borderType=cv2.BORDER_CONSTANT, borderValue=0) > 0
    detail = np.abs(gray.astype(np.float32) - cv2.GaussianBlur(gray, (0, 0), 2))
    texture = cv2.boxFilter(detail, -1, (2 * half_w + 1, 2 * half_h + 1))
    score = np.where(centers & (texture >= 1.0), np.minimum(texture, 8), 0)
    if not score.any():
        raise PreviewUnavailable("Seçim dışında kullanılabilir zemin dokusu bulunamadı. Seçimi küçült veya orijinal fotoğrafla devam et.")
    cy, cx = np.unravel_index(score.argmax(), score.shape)

    # Görünen çizgi yönünü ölç. Çizgi yoksa sınırın yerel eğimini kullan.
    slope = float((boundary[0, -1] - boundary[0, 0]) / max(1, width - 1))
    edges = cv2.Canny(gray, 35, 95)
    interior = cv2.erode(candidate.astype(np.uint8), np.ones((5, 5), np.uint8))
    edges[interior == 0] = 0
    lines = cv2.HoughLinesP(edges, 1, np.pi / 180, 17, minLineLength=max(15, width // 24), maxLineGap=8)
    if lines is not None:
        directions = [(abs(x2-x1), (y2-y1)/(x2-x1)) for x1, y1, x2, y2 in lines.reshape(-1, 4)
                      if abs(x2-x1) >= max(12, abs(y2-y1) * 1.4)]
        if directions:
            slope = max(directions)[1]
    run = min(half_w - 1, (half_h - 2) / max(abs(slope), .05))
    rise = slope * run
    depth = max(2, (half_h - abs(rise)) * .8)
    return [(cx-run*.86, cy-rise-depth), (cx+run*.86, cy+rise-depth),
            (cx+run, cy+rise+depth), (cx-run, cy-rise+depth)]


def _make_mask(size, selections):
    mask = Image.new("L", size)
    draw = ImageDraw.Draw(mask)
    width, height = size
    for left, top, right, bottom in selections:
        if right - left < .012 or bottom - top < .012:
            raise PreviewUnavailable("Kaldırılacak alanı biraz daha geniş işaretle.")
        draw.rectangle((round(left*(width-1)), round(top*(height-1)),
                        round(right*(width-1)), round(bottom*(height-1))), fill=255)
    return mask


def generate_preview(folder: Path, selections, marks, detections, *, auto_labels=None) -> bytes:
    with Image.open(folder / "analysis_input.jpg") as image:
        photo = image.convert("RGB")
    working = photo.copy()
    working.thumbnail((1050, 1050), Image.Resampling.LANCZOS)
    size = working.size
    width, height = size
    rgb = np.asarray(working)
    wall = _segment(folder / "wall_mask.png", photo.size, size)
    floor = _segment(folder / "floor_mask.png", photo.size, size)
    auto = auto_labels is not None
    drawn = (
        _auto_silhouettes(folder, rgb, photo.size, detections, auto_labels)
        if auto else _make_mask(size, selections)
    )
    selected = np.asarray(drawn) > 0
    excluded = selected.astype(np.uint8)
    for row in detections:
        x1, y1, x2, y2 = row["xyxy"]
        # YOLO kutuları temiz yüzey örneklerinden dışlanır, silme maskesini oluşturmaz.
        cv2.rectangle(excluded, (int(x1*width/photo.width), int(y1*height/photo.height)),
                      (int(x2*width/photo.width), int(y2*height/photo.height)), 1, -1)
    clean = cv2.dilate(excluded, np.ones((9, 9), np.uint8)) == 0
    geometry_clean = ~selected if auto else clean
    try:
        boundary = _boundary(wall & geometry_clean, floor & geometry_clean, marks)
    except PreviewUnavailable:
        if not auto:
            raise
        raise PreviewUnavailable("Görünen duvar–zemin sınırı, gizli yüzeyleri güvenilir biçimde tamamlamaya yetmedi.") from None
    if auto:
        _check_overlapping_furniture(detections)
    y, x = np.mgrid[:height, :width].astype(np.float32)
    trim = boundary - max(3, height * .012)
    floor_pixels = y >= boundary

    if np.any(selected & floor_pixels):
        try:
            donor = _floor_sample(rgb, floor & clean & (y >= boundary + 4), boundary)
        except PreviewUnavailable:
            if not auto:
                raise
            raise PreviewUnavailable("Eşya dışında, zemini devam ettirecek yeterli parke dokusu bulunamadı.") from None
        light = np.broadcast_to(-7 + 7*np.clip((y-boundary)/max(1, height*.25), 0, 1), x.shape)
        floor_render = parquet(rgb, x, y, donor, light, soften_repeat=True)
    else:
        floor_render = rgb

    if np.any(selected & ~floor_pixels):
        sources = (wall & clean & (y < trim - 5)).astype(np.uint8)
        sources = cv2.erode(sources, np.ones((15, 15), np.uint8),
                            borderType=cv2.BORDER_CONSTANT, borderValue=0)
        points = np.argwhere(sources > 0)
        if len(points) < 40:
            raise PreviewUnavailable("Seçim dışında yeterli temiz duvar örneği bulunamadı.")
        step = max(10, round(min(size) / 9))
        samples = [(sx, sy) for sy in range(7, height-7, step)
                   for sx in range(7, width-7, step) if sources[sy, sx]]
        if len(samples) < 2:
            samples = [(int(sx), int(sy)) for sy, sx in points[::max(1, len(points)//12)]]
        wall_render = surface(rgb, x, y, samples, max(16, width*.085))
    else:
        wall_render = rgb
    board = np.clip(wall_render * .54 + 109, 0, 241)
    rendered = compose_surfaces(y, boundary, trim, wall_render, board, floor_render)
    if auto:
        # R01 v2'deki ilke: doku değişse bile ışık geçişi temiz komşu
        # yüzeylere uysun. Her yüzeyin ton düzeltmesi ayrı hesaplanır.
        for region, visible in [(y < trim, wall), (floor_pixels, floor)]:
            donor_ring = (region & visible & clean).astype(np.float32)
            blur = lambda arr: cv2.GaussianBlur(arr, (0, 0), 22)
            weights = blur(donor_ring)
            delta = np.clip(rgb - rendered, -42, 42).astype(np.float32)
            offset = blur(delta * donor_ring[..., None]) / np.maximum(weights, .08)[..., None]
            rendered += offset * (region & selected)[..., None] * .82
    patch = Image.fromarray(np.uint8(np.clip(rendered, 0, 255)))

    # Yumuşama sadece seçimin içine doğru. Kayıpsız PNG'de dışarıdaki RGB değerleri aynen kalır.
    feather = drawn.filter(ImageFilter.GaussianBlur(2.1))
    alpha = feather.resize(photo.size, Image.Resampling.BILINEAR)
    original_mask = drawn.resize(photo.size, Image.Resampling.NEAREST) if auto else _make_mask(photo.size, selections)
    alpha = Image.fromarray(np.minimum(np.asarray(alpha), np.asarray(original_mask)))
    result = Image.composite(patch.resize(photo.size, Image.Resampling.BICUBIC), photo, alpha)
    buffer = BytesIO()
    result.save(buffer, format="PNG", compress_level=2)
    return buffer.getvalue()
