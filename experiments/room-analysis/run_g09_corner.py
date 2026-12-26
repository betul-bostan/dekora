"""Köşeli salonlar için yaklaşık düzlem ve spektrum önizlemesi."""
import argparse
import json
from hashlib import sha256
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageOps


def robust_line(xs, ys, span):
    if len(xs) < 8 or np.ptp(xs) < span:
        raise ValueError("Düzlem sınırı yeterince görünmüyor.")
    vx, vy, x, y = cv2.fitLine(
        np.column_stack([xs, ys]).astype("float32"), cv2.DIST_HUBER, 0, 0.01, 0.01
    ).flatten()
    if abs(vx) < 0.01:
        raise ValueError("Düzlem doğrusu belirsiz.")
    slope = float(vy / vx)
    return np.poly1d([slope, float(y - slope * x)])


def window_glass(rgb, fabric, pane, floor_line, top):
    # Tülün arkasındaki aydınlık açıklığı cam etiketiyle doğrula.
    h, w = fabric.shape
    y, x = np.indices(fabric.shape)
    light = rgb.min(axis=2)
    if not fabric.any() or not pane.any():
        raise ValueError("Pencere ve perde birlikte doğrulanamadı.")
    visible = (fabric | pane) & (light > np.percentile(light[fabric | pane], 79))
    visible &= (y > top(x)) & (y < floor_line(x))
    joined = cv2.morphologyEx(
        visible.astype("uint8"), cv2.MORPH_CLOSE, np.ones((h // 50, w // 70), np.uint8)
    )
    count, groups, stats, _ = cv2.connectedComponentsWithStats(joined)
    if count < 2:
        raise ValueError("Cam doğrulanamadı.")
    glass = groups == 1 + np.argmax(stats[1:, cv2.CC_STAT_AREA])
    if not (glass & pane).any():
        raise ValueError("Cam etiketi ile parlak bölge örtüşmüyor.")
    cols = np.flatnonzero(glass.sum(axis=0) > h * 0.10)
    rows = np.flatnonzero(13 * glass.sum(axis=1) > w)
    upper = robust_line(cols, np.argmax(glass[:, cols], axis=0), w * 0.08)
    rows = rows[glass[rows].sum(axis=1) > 0.8 * glass.sum(axis=1).max()]
    left = robust_line(rows, np.argmax(glass[rows], axis=1), h * 0.1)
    edges = w - 1 - np.argmax(glass[rows, ::-1], axis=1)
    if np.percentile(edges, 90) - np.percentile(edges, 10) > w * 0.05:
        raise ValueError("Cam kenarı kararsız.")
    right = left + np.median(edges - left(rows))
    if max(abs(left[1]), abs(right[1])) > 0.15:
        raise ValueError("Pencere yan sınırları belirsiz.")

    # Çerçeve ve tül üst üste geldiğinde görünen pikselleri koru.
    rim = (right(0) - left(0)) * 0.045
    opening = (
        (x >= left(y) - rim) & (x <= right(y) + rim) & (y >= upper(x) - rim) & (y < floor_line(x))
    )
    dark = opening & (light < np.median(light[glass]) * 0.46)
    n, cc, stats, _ = cv2.connectedComponentsWithStats(dark.astype("uint8"))
    blocked = np.zeros_like(dark)
    for k in range(1, n):
        if stats[k, 4] > 0.01 * opening.sum():
            outline = cv2.convexHull(cv2.findNonZero((cc == k).astype("uint8")))
            blocked |= cv2.fillConvexPoly(np.zeros_like(light), outline, 1) > 0
    blocked = cv2.dilate(blocked.astype("uint8"), np.ones((h // 50, h // 50), np.uint8)) > 0
    samples = opening & ~blocked
    if samples.sum() < 0.65 * opening.sum():
        raise ValueError("Görünen pencere dokusu yetersiz.")
    # Aynı dikey cam panelinin görünür kısmını kullan.
    supported = np.flatnonzero(samples.sum(axis=0) >= h * 0.05)
    if not supported.size:
        raise ValueError("Cam desteği yetersiz.")
    opening &= (x >= supported.min()) & (x <= supported.max())
    samples &= opening
    if np.any(opening.any(axis=0) & (samples.sum(axis=0) < h * 0.05)):
        raise ValueError("Camın yeterli dikey kesiti yok.")

    # Örtülü alana aynı panelden ortak bir yatay yansıma uygula.
    restored = rgb.copy()
    if blocked.any():
        row = np.argmax(blocked.any(axis=1))
        if row < 1:
            raise ValueError("Cam üst sınırı örtülü.")
        opening &= samples[row - 1][None, :]
        if not opening.any():
            raise ValueError("Cam paneli örtülü.")
        samples &= opening
        start = np.argmax(samples, axis=0)
        src = row - 1 - (y - row) % np.maximum(row - start, 1)
        missing = opening & blocked
        if (src[missing] < 0).any() or not samples[src[missing], x[missing]].all():
            raise ValueError("Örtülü cam için örnek yetersiz.")
        restored[missing] = rgb[src[missing], x[missing]]
    return opening, restored, samples


def geometry(rgb, ids, labels):
    h, w = ids.shape
    y, x = np.indices((h, w), dtype=np.float32)

    def region(*names):
        return np.isin(ids, [int(i) for i, name in labels.items() if name.strip() in names])

    curtain, floor, ceiling = region("curtain"), region("floor"), region("ceiling")
    # Tavanın iki eğimli kenarı farklı duvar düzlemlerine aittir.
    upper = np.argmax(~ceiling, axis=0)
    columns = np.flatnonzero(upper > h * 0.015)
    if not columns.size:
        raise ValueError("Tavan sınırı görünmüyor.")
    corner = columns[np.argmax(cv2.medianBlur(upper.astype("float32")[None, :], 5)[0, columns])]
    west = columns[columns < corner - w * 0.03]
    east = columns[columns > corner + w * 0.03]
    back = robust_line(west, upper[west], w * 0.15)
    side = robust_line(east, upper[east], w * 0.15)
    if back[1] <= 0 or side[1] >= 0:
        raise ValueError("İki duvar doğrulanamadı.")
    gray = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    lines = cv2.createLineSegmentDetector().detect(gray)[0]
    if lines is None:
        raise ValueError("Yüzey çizgileri bulunamadı.")

    # Semantik sınırı yakınındaki uzun silme çizgilerinin duvar tarafına oturt.
    def trim(line, west):
        candidates = []
        for a, b, c, d in lines.reshape(-1, 4):
            if abs(c - a) < 0.1 * w or (((a + c) / 2 < corner) != west):
                continue
            m = (d - b) / (c - a)
            if abs(m - line[1]) < 0.05 and abs(b - line(a)) < 0.045 * h:
                candidates.append(np.poly1d([float(m), float(b - m * a)]))
        return max(candidates, key=lambda f: f(corner), default=line)

    back, side = trim(back, True), trim(side, False)
    cx = float((side[0] - back[0]) / (back[1] - side[1]))
    if not 0.15 * w < cx < 0.85 * w:
        raise ValueError("Köşe konumu belirsiz.")
    start = np.argmax(floor, axis=0)
    # Perde altındaki zemin temasından arka duvarı ve kaçış noktasını çıkar.
    support = np.flatnonzero((start > 0) & curtain[np.maximum(start - h // 36, 0), np.arange(w)])
    base = robust_line(support, start[support], w * 0.10)
    if base[1] >= 0:
        raise ValueError("Zemin açısı doğrulanamadı.")
    vanishing_x = (base[0] - back[0]) / (back[1] - base[1])
    horizon = back(vanishing_x)
    if not back(cx) < horizon < base(cx):
        raise ValueError("Ufuk belirsiz.")
    vx = cx + (horizon - side(cx)) / side[1]
    slope = (base(cx) - horizon) / (cx - vx)
    ground = np.where(x < cx, base(x), base(cx) + slope * (x - cx))
    top = np.where(x < cx, back(x), side(x))
    glass, glazing, samples = window_glass(rgb, curtain, region("windowpane"), base, back)
    return (
        x,
        y,
        region,
        curtain,
        floor,
        ceiling,
        lines,
        gray,
        cx,
        top,
        ground,
        horizon,
        vanishing_x,
        glass,
        glazing,
        samples,
    )


def synthesize(rgb, ids, labels, removal):
    from run_g09_spectral import spectrum

    h, w = ids.shape
    (
        x,
        y,
        region,
        curtain,
        floor,
        ceiling,
        lines,
        gray,
        cx,
        top,
        ground,
        horizon,
        vanishing_x,
        glass,
        glazing,
        samples,
    ) = geometry(rgb, ids, labels)
    rng = np.random.default_rng(1)
    # Her düzlemde görünen parlaklık alanı ve örnek dokunun spektrumu.
    valid = region("wall") & ~removal
    clean = cv2.erode(valid.astype("uint8"), np.ones((h // 40, h // 40), np.uint8)) > 0
    if clean.sum() < 0.02 * w * h:
        raise ValueError("Duvar örnekleri eksik.")
    tint = np.median(rgb[clean], axis=0)
    wall = np.zeros_like(rgb, dtype=float)
    for plane in [x < cx, x >= cx]:
        pixels = clean & plane
        if pixels.sum() > 0.01 * w * h:
            tint = np.median(rgb[pixels], axis=0)
        depth = np.clip((y - top) / np.maximum(ground - top, 1), 0, 1)
        light = 1.03 - 0.13 * depth**2 - 0.09 * np.exp(-abs(x - cx) / (w * 0.035))
        light += 0.04 * np.exp(-abs(y - top) / (h * 0.1))
        _, rad, _, (wx, wy) = cv2.minMaxLoc(
            cv2.distanceTransform(clean.astype("uint8"), cv2.DIST_L2, 5)
        )
        size = int(rad * 0.6)
        grain = spectrum(rgb[wy - size : wy + size, wx - size : wx + size], (h, w), rng)
        light -= 0.12 * (x / w) ** 3
        field = tint * light[..., None]
        if pixels.sum() > 0.01 * w * h:
            # Düzlemdeki gerçek ışık eğimini uç değerleri eleyerek devam ettir.
            A = np.stack([np.ones_like(x), x / w, y / h], axis=-1)
            pts = pixels.copy()
            for _ in range(3):
                fit = np.linalg.lstsq(A[pts], rgb[pts], rcond=None)[0]
                field = A @ fit
                err = np.max(abs(field - rgb), axis=2)
                pts = pixels & (err <= np.percentile(err[pixels], 85))
            field -= np.maximum(depth - 0.55, 0)[..., None] ** 2 * 70
            field -= np.exp(-abs(x - cx) / (w * 0.018))[..., None] * 15
        wall[plane] = (field + np.clip(grain[..., None], -3, 3))[plane]
    # Zemin düzleminde iki kaçış yönüne göre doğrultulmuş koordinatlar.
    distance = np.maximum(y - horizon, 1)

    v = (x - vanishing_x) / distance
    donor = floor & ~removal & (y > ground + h * 0.025)
    # Sıcak ahşap örneklerini nötr halıdan ayır, görüntü dışına taşma.
    warm = rgb[:, :, 0].astype(float) - rgb[:, :, 2]
    if not donor.any():
        raise ValueError("Parke örneği yok.")
    donor &= (warm > np.maximum(12, np.percentile(warm[donor], 65))) & (rgb.mean(axis=2) > 70)
    donor[[0, -1], :] = False
    donor[:, [0, -1]] = False
    safe = cv2.distanceTransform(donor.astype("uint8"), cv2.DIST_L2, 5)
    _, r, _, (px, py) = cv2.minMaxLoc(safe)
    r = int(r * 0.68)
    if r < h * 0.018:
        raise ValueError("Parke örneği dar.")
    patch = rgb[py - r : py + r, px - r : px + r].astype("float32")
    grain = spectrum(patch, (h, w), rng)
    # Görünür derzlerin ritmini frekans profilinden kestir.
    profile = patch.mean(axis=(0, 2))
    profile -= cv2.GaussianBlur(profile[None, :], (0, 0), r * 0.3)[0]
    peak = 2 + np.argmax(abs(np.fft.rfft(profile))[2 : max(3, r // 3)])
    width = 2 * r / peak
    # Ahşaptaki kısa derzlerin eğiminden parke kaçışını duvardan bağımsız kestir.
    joints = []
    for a, b, c, d in lines.reshape(-1, 4):
        if abs(d - b) < h * 0.02 or abs(c - a) > abs(d - b) * 0.7:
            continue
        xx, yy = int((a + c) / 2), int((b + d) / 2)
        if floor[yy, xx] and warm[yy, xx] > 12 and gray[yy, xx] > 65 and not removal[yy, xx]:
            joints.append(xx + (horizon - yy) * (c - a) / (d - b))
    if len(joints) < 3:
        raise ValueError("Görünür parke derzi yetersiz.")
    wood_vx = float(np.median(joints))
    u = (x - wood_vx) / distance
    U = (u - u[py, px]) * (py - horizon)
    V = (v - v[py, px]) * (py - horizon) ** 2 / abs(vanishing_x - px)
    board = np.floor(U / width).astype(int)
    shifts = rng.uniform(0, h, size=w)
    texture = cv2.remap(
        grain.astype("float32"),
        U.astype("float32"),
        (V + shifts[board % w]).astype("float32"),
        cv2.INTER_LINEAR,
        borderMode=cv2.BORDER_WRAP,
    )
    shade = rng.normal(0, 4, size=w)[board % w] + texture
    seam = np.minimum(U % width, width - U % width)
    shade -= 10 * np.exp(-(seam**2))
    floor_color = np.median(patch, axis=(0, 1))
    glow = np.exp(-(((x - np.median(x[glass])) / (w * 0.19)) ** 2)) * np.exp(
        -abs(y - ground) / (h * 0.20)
    )
    wood = (
        floor_color
        + shade[..., None]
        + glow[..., None] * np.maximum(0, np.median(rgb[samples], axis=0) - floor_color) * 0.65
    )
    # Parke uç derzlerini diğer kaçış yönünde dağıt.
    length = width * 7
    joint = (V + shifts[board % w]) % length
    wood -= np.exp(-(np.minimum(joint, length - joint) ** 2))[..., None] * 9
    wood -= np.exp(-abs(y - ground) / (h * 0.02))[..., None] * 32
    canvas = np.where((y >= ground)[..., None], wood, wall)
    canvas[glass] = glazing[glass]
    # Tavanı yeniden çizme. Aydınlatmanın örttüğü profili aynı silmeden örnekle.
    safe_cap = np.zeros_like(ceiling)
    for plane in [x < cx, x >= cx]:
        band = (y < top) & plane
        dist = np.rint(top - y).astype(int)
        reference = np.zeros((int(top.max()) + 2, 3))
        for d in range(len(reference)):
            row = band & (dist == d)
            if row.any():
                reference[d] = np.median(rgb[row], axis=0)
        canvas[band] = reference[dist[band]]
        obstruction = band & ((canvas.mean(2) - gray) > 40)
        obstruction = cv2.dilate(obstruction.astype("uint8"), np.ones((9, 9), np.uint8)) > 0
        # Örtülü tavan ve silmede aynı yükseklikteki iki sağlam kenarı birleştir.
        obstruction |= band & (gray < np.median(gray[band]) * 0.68)
        for d in range(len(reference)):
            row = band & (dist == d)
            sel = row & obstruction
            if not sel.any():
                continue
            good = np.flatnonzero((row & ~obstruction).any(axis=0))
            if len(good) < 2 or (
                d < h * 0.04 and (x[sel].max() > good[-1] or x[sel].min() < good[0])
            ):
                continue
            vals = rgb[np.rint(top[0, good] - d).astype(int), good]
            for ch in range(3):
                canvas[:, :, ch][sel] = np.interp(x[sel], good, vals[:, ch])
        safe_cap |= band & ~obstruction
    safe_wall = clean & (y >= top) & (y < ground) & (np.abs(canvas - rgb).max(axis=2) < 22)
    # Dolgu ışığını görünür duvarın yumuşak artık alanına eşleştir.
    for plane in [x < cx, x >= cx]:
        pts = safe_wall & plane
        if not pts.any():
            continue

        def blur(im):
            small = cv2.resize(im.astype("float32"), (w // 8, h // 8), interpolation=cv2.INTER_AREA)
            return cv2.resize(cv2.GaussianBlur(small, (0, 0), h / 220), (w, h))

        diff = blur((rgb - canvas) * pts[..., None]) / np.maximum(blur(pts), 0.025)[..., None]
        active = plane & (y >= top) & (y < ground) & ~glass
        canvas[active] += diff[active]
    support = (safe_wall | donor) & ~removal & ~glass
    weight = np.clip(
        cv2.distanceTransform(support.astype("uint8"), cv2.DIST_L2, 5) / (h * 0.022), 0, 1
    )
    weight[safe_cap] = 1
    canvas += weight[..., None] * (rgb - canvas)
    # Kısmi gölge ve eşya izlerinin düzlemler arasında kalmasını önle.
    mask = ~region("door", "column", "mirror") & ~samples & (weight < 1)
    # Çakışmayı ancak tutarlı bir açıklık ve sağlam doku varsa çöz.
    pane = region("windowpane")
    if (
        (pane & glass).sum() < 0.95 * pane.sum() or (pane & samples).sum() < 0.65 * pane.sum()
        or mask.mean() > 0.85
        or (mask & removal).sum() < 0.75 * removal.sum()
    ):
        raise ValueError("Pencere koruması veya yüzey desteği yetersiz.")
    mask &= ~(pane & ~glass)
    output = rgb.copy()
    output[mask] = np.clip(canvas[mask], 0, 255).astype("uint8")
    return (
        output,
        glass,
        curtain & ~glass,
        mask,
        dict(
            wood_vx=wood_vx,
            joints=len(joints),
            corner=cx,
            horizon=float(horizon),
            donor=[px, py, r],
            board_width=width,
        ),
    )


def main():
    parser = argparse.ArgumentParser()
    for key in ("photo", "analysis", "mask", "output"):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    photo = ImageOps.exif_transpose(Image.open(args.photo)).convert("RGB")
    photo.thumbnail((1000, 1000))

    def field(path):
        return np.array(Image.open(path).convert("L").resize(photo.size, Image.Resampling.NEAREST))

    data = json.loads((args.analysis / "result.json").read_text())
    out, glass, fabric, hole, meta = synthesize(
        np.array(photo),
        field(args.analysis / "semantic_labels.png"),
        data["segmentation"]["semantic_labels_from_config"],
        field(args.mask) > 127,
    )
    args.output.mkdir(exist_ok=True, parents=True)
    for name, im in [("result", out), ("window", glass), ("curtain", fabric), ("mask", hole)]:
        Image.fromarray(im).save(args.output / (name + ".png"))
    panel = Image.fromarray(np.hstack([np.asarray(photo), out]))
    panel.thumbnail((1500, 900))
    panel.save(args.output / "comparison.jpg", quality=95)
    meta["source_sha256"] = sha256(args.photo.read_bytes()).hexdigest()
    print(meta)
    (args.output / "result.json").write_text(json.dumps(meta, indent=2))


if __name__ == "__main__":
    main()
