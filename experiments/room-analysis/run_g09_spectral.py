"""G09 için fotoğraftan spektral duvar ve zemin sentezi."""
import argparse
from hashlib import sha256
import json
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageOps


def spectrum(sample, shape, rng):
    # Gerçek doku güç spektrumunu koru, fazı değiştirerek yeni ayrıntı üret.
    gray = sample.mean(axis=2).astype(np.float32)
    detail = gray - cv2.GaussianBlur(gray, (0, 0), 5)
    power = np.abs(np.fft.fftshift(np.fft.fft2(detail)))
    power = cv2.GaussianBlur(power, (5, 5), 1)
    amplitude = cv2.resize(power, shape[::-1])
    noise = np.fft.fft2(rng.standard_normal(shape))
    field = np.fft.ifft2(noise * np.fft.ifftshift(amplitude)).real
    return field * (detail.std() / max(field.std(), 1e-6))


def separate_surfaces(rgb, wall, floor, ceiling, hole, protected, radius, manual=None):
    """Üst duvar şeridi ve ön zemini birbirinden bağımsız örnekle."""
    h, w = hole.shape
    rows = np.arange(h)[:, None]
    clean = ~hole & ~protected
    usable_floor = floor & clean
    floor_rows = np.flatnonzero(usable_floor.mean(axis=1) > 0.88)
    # Pencereyi örten tülün arkasındaki mimari sınırı tahmin ederek silme.
    if len(floor_rows) < h * 0.08:
        raise ValueError("Zeminde yeterli kesintisiz doku bulunamadı.")
    # Perde ve mobilya önündeki ilk zemin piksellerinden birleşimi kestir.
    floor_cols = floor.mean(axis=0) > 0.18
    starts = floor[:, floor_cols].argmax(axis=0)
    base = int(np.median(starts))
    if np.percentile(starts, 80) - np.percentile(starts, 20) > h * 0.09:
        raise ValueError("Duvar ve zemin birleşimi güvenilir değil.")
    ceiling_edge = (ceiling * rows).max(axis=0)
    top = int(np.median(ceiling_edge[ceiling_edge > 0])) if ceiling.any() else 0
    if not top or base - top < h * 0.15:
        raise ValueError("Duvarın üst sınırı belirlenemedi.")
    # Maske genişletmesinden sonra duvar şeridi daralabilir.
    usable_wall = wall & clean & (rows > top) & (rows < base)
    wall_rows = np.flatnonzero(usable_wall.mean(axis=1) > 0.24)
    if len(wall_rows) < max(4, h * 0.007):
        raise ValueError("Duvar için yeterli temiz örnek yok.")
    samples = rgb[usable_wall & np.isin(rows, wall_rows)]
    if np.max(np.std(samples, axis=0)) > 32:
        raise ValueError("Duvar birden fazla yüzey içeriyor.")
    # Düşey ışık profili ve yatay renk farkları, sökülen dekorun gölge
    # ve yansımalarını taşımamak için yalnız açık bölgelerden hesaplanır.
    rng = np.random.default_rng(0)
    canvas = rgb.astype(np.float32)
    bands = [(0, top, ceiling & clean), (top, base, usable_wall), (base, h, usable_floor)]
    for start, stop, valid in bands:
        available = np.flatnonzero(valid[start:stop].mean(axis=1) > 0.24) + start
        if not len(available):
            raise ValueError("Yüzey için yeterli örnek yok.")
        medians = np.array([np.median(rgb[i, valid[i]], axis=0) for i in available])
        axis = np.arange(start, stop)
        trend = np.stack([np.interp(axis, available, c) for c in medians.T], axis=1)
        profile = np.zeros((w, 3))
        # Birden fazla sütun grubundan alınan ışık farklarını yumuşat.
        centers, colors = [], []
        for group in np.array_split(np.arange(w), 20):
            inside = valid[available[:, None], group]
            if inside.mean() < 0.25:
                continue
            residual = rgb[available[:, None], group] - medians[:, None]
            centers.append(group.mean())
            colors.append(np.median(residual[inside], axis=0))
        if start != 0 and len(colors) >= 3:
            profile = np.stack(
                [np.interp(np.arange(w), centers, c) for c in np.array(colors).T], axis=1
            )
        field_rows = available[valid[available].mean(axis=1) > 0.85]
        if start == base:
            field_rows = floor_rows
        if not len(field_rows):
            field_rows = available
        # Eksik örnekler spektruma nesne kenarı eklemesin.
        sample = rgb[field_rows].astype(float) - trend[field_rows - start, None] - profile
        sample[~valid[field_rows]] = 0
        field = spectrum(sample, (stop - start, w), rng)
        if start == 0:
            field *= 0.12
        if start == base:
            # Görünür parke sıralarının yatay değişimini ve derz kontrastını
            # temiz satırların parlaklık profili ile devam ettir.
            period = 2 * (len(floor_rows) - 1)
            phase = (axis - floor_rows[0]) % period
            indices = np.minimum(phase, period - phase)
            trend = np.median(rgb[floor_rows], axis=1)[indices]
            field *= 0.65
        canvas[start:stop] = trend[:, None] + profile + field[..., None]
    # Işık yansımalarının en parlak kısımlarını zemin temasına yakın temizle.
    expanded = cv2.dilate(hole.astype(np.uint8), np.ones((radius * 2 + 1, 1), np.uint8))
    hole = hole | ((expanded > 0) & floor & ~protected)
    return blend(rgb, canvas, hole, radius, base, manual)


class WindowOverlap(ValueError):
    """Düz duvar yönteminin pencereyle çakıştığı özel durum."""


def reconstruct(rgb, ids, labels, mask, *, manual=None):
    h, w = mask.shape

    def region(names):
        return np.isin(
            ids, [int(i) for i, label in labels.items() if label.strip().split(";")[0] in names]
        )

    protected = region({"door", "windowpane", "column", "mirror", "cabinet"})
    floor = region({"floor"})
    # Birleşik nesne maskesinin kapalı deliklerini ve dekorun temas gölgelerini kapsa.
    radius = max(2, round(h * 0.035))
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * radius + 1,) * 2)
    expanded = cv2.dilate(mask.astype(np.uint8), kernel)
    contours, _ = cv2.findContours(expanded, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    cv2.drawContours(expanded, contours, -1, 1, cv2.FILLED)
    margin = max(2, h // 20)
    expanded[margin:] |= expanded[:-margin] & floor[margin:]
    hole = expanded.astype(bool) & ~protected
    if min(h, w) < 96 or hole.mean() > 0.85:
        raise ValueError("Yüzey örnekleri güvenilir değil.")
    if not mask.any() or not floor.any() or not region({"wall"}).any():
        raise ValueError("Eşya veya yüzey maskesi yetersiz.")
    window = region({"windowpane"})
    # Elle işaretlenen çiçek pencerenin önüne taşabilir. Bu pikselleri
    # mimari koruma maskesi zaten çıkarır. Kalan otomatik çakışmayı denetle.
    uncertain = mask & window
    if manual is not None:
        uncertain &= ~manual
    if uncertain[:, radius:-radius].sum() > 0.1 * max(1, window.sum()):
        raise WindowOverlap("Pencere ile dekor güvenilir biçimde ayrılamadı.")
    # İki kenardaki zemin başlangıcını görüntü parlaklığı geçişiyle hassaslaştır.
    cols = np.flatnonzero(~hole.any(axis=0) & floor.any(axis=0))
    if (
        len(cols) < w * 0.05
        or np.ptp(cols) < w * 0.65
        or not (cols < w / 2).any()
        or not (cols >= w / 2).any()
    ):
        return separate_surfaces(
            rgb, region({"wall"}), floor, region({"ceiling"}), hole, protected, radius, manual
        )
    gray = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY).astype(np.float32)
    grad = np.abs(cv2.Sobel(gray, cv2.CV_32F, 0, 1))
    edge = int(np.median(np.argmax(floor[:, cols], axis=0)))
    lo, hi = max(1, edge - h // 24), min(h - 1, edge + h // 24)
    floor_start = int(lo + np.argmax(np.median(grad[lo:hi, cols], axis=1)))
    rng = np.random.default_rng(0)
    canvas = rgb.astype(np.float32)
    # Sağ ve sol güvenilir örneklerden satır bazında ışık profili çıkar.
    # Aykırı renkler (priz, gölge, ince dekor kalıntıları) medyanla bastırılır.
    left = cols[cols < w / 2]
    right = cols[cols >= w / 2]
    mix = np.clip((np.arange(w) - np.median(left)) / (np.median(right) - np.median(left)), 0, 1)
    for start, end in [(0, floor_start), (floor_start, h)]:
        band = rgb[start:end]
        a = np.median(band[:, left], axis=1)
        b = np.median(band[:, right], axis=1)
        trend = a[:, None] * (1 - mix[None, :, None]) + b[:, None] * mix[None, :, None]
        if start == 0:
            sample = band[:, left].astype(float) - a[:, None]
        else:
            rows = np.flatnonzero(~hole.any(axis=1) & (floor.mean(axis=1) > 0.85))
            if len(rows) < h * 0.06:
                raise ValueError("Zemin spektrumu için temiz örnek yok.")
            sample = rgb[rows]
        field = spectrum(sample, (end - start, w), rng)
        canvas[start:end] = trend + field[..., None]
    return blend(rgb, canvas, hole, radius, floor_start, manual)


def blend(rgb, canvas, hole, radius, floor_start, manual=None):
    # Geçiş maskenin içindedir. Görünen mimari bölgeler kaynakta kalır.
    alpha = np.minimum(
        1, cv2.distanceTransform(hole.astype(np.uint8), cv2.DIST_L2, 5) / (radius * 0.65)
    )
    if manual is not None:
        alpha[manual & hole] = 1
    if not np.isfinite(canvas).all():
        raise ValueError("Doku hesaplanamadı.")
    output = np.clip(
        np.rint(rgb * (1 - alpha[..., None]) + canvas * alpha[..., None]), 0, 255
    ).astype(np.uint8)
    assert np.array_equal(output[~hole], rgb[~hole])
    return output, hole, floor_start


def main():
    parser = argparse.ArgumentParser()
    for name in ("source", "analysis", "mask", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    result = json.loads((args.analysis / "result.json").read_text())
    if sha256(args.source.read_bytes()).hexdigest() != result["source_sha256"]:
        raise ValueError("Kaynak ve analiz eşleşmiyor.")
    with Image.open(args.source) as original:
        photo = ImageOps.exif_transpose(original).convert("RGB")

    def pixels(path):
        with Image.open(path) as image:
            return np.asarray(image.convert("L").resize(photo.size, Image.Resampling.NEAREST))

    ids = pixels(args.analysis / "semantic_labels.png")
    output, hole, boundary = reconstruct(
        np.asarray(photo),
        ids,
        result["segmentation"]["semantic_labels_from_config"],
        pixels(args.mask) > 127,
    )
    args.output.mkdir(parents=True, exist_ok=True)
    Image.fromarray(output).save(args.output / "result.png")
    Image.fromarray(hole.astype(np.uint8) * 255).save(args.output / "mask.png")
    panel = Image.fromarray(np.hstack([np.asarray(photo), output]))
    panel.thumbnail((1500, 900))
    panel.save(args.output / "comparison.jpg", quality=95)
    print(photo.size, boundary, hole.mean())


def merge_manual_masks(removal, cutouts):
    from base64 import b64decode
    from io import BytesIO

    height, width = removal.shape
    for (left, top, right, bottom), encoded in cutouts:
        x1, y1 = int(left * width), int(top * height)
        x2, y2 = min(width, int(np.ceil(right * width))), min(height, int(np.ceil(bottom * height)))
        if right <= left or bottom <= top:
            raise ValueError("SAM kesit sınırları geçersiz.")
        with Image.open(BytesIO(b64decode(encoded, validate=True))) as png:
            if png.format != "PNG" or max(png.size) > 1600 or (png.mode != "1" and "A" not in png.getbands()):
                raise ValueError("SAM kesit maskesi geçersiz.")
            alpha = png.convert("L") if png.mode == "1" else png.getchannel("A")
        if alpha.getbbox() is None:
            raise ValueError("SAM kesit maskesi boş.")
        removal[y1:y2, x1:x2] |= np.asarray(
            alpha.resize((x2-x1, y2-y1), Image.Resampling.NEAREST)
        ) > 0


def generate_spectral_preview(folder, result, decor, *, cutouts=()):
    from io import BytesIO
    from lama_room_preview import removal_mask

    if decor is None or "segmentation" not in result:
        raise ValueError("Yerel dekor analizi hazır değil.")
    with Image.open(folder / "analysis_input.jpg") as source:
        photo = source.convert("RGB")
    if list(photo.size) != result["analysis_size_wh"]:
        raise ValueError("Fotoğraf ve analiz boyutları farklı.")
    # Büyük fotoğraflarda FFT bellek kullanımını sınırla. Analiz ve maske
    # daima aynı ölçeğe taşınır. Maske dışı özgün çözünürlükte korunur.
    working = photo.copy()
    working.thumbnail((1536, 1536), Image.Resampling.LANCZOS)
    with Image.open(folder / "semantic_labels.png") as field:
        semantic = field.convert("L")
    if abs(semantic.width * photo.height - semantic.height * photo.width) > max(photo.size):
        raise ValueError("Yüzey maskesi fotoğrafla eşleşmiyor.")
    curtain = None
    if result.get("curtain", {}).get("status") == "found":
        with Image.open(folder / "curtain_mask.png") as field:
            curtain = field.convert("L")
    labels = result["segmentation"]["semantic_labels_from_config"]
    # Bu analizdeki YOLO kutularını SAM ile ayır, YOLOE ve SegFormer
    # silüetlerini birleştir. Her istek kendi fotoğrafından sentezlenir.
    mask, _ = removal_mask(
        photo, semantic, labels, result["detection"]["detections"], decor, curtain
    )
    ids = np.asarray(semantic.resize(working.size, Image.Resampling.NEAREST))
    removal = np.asarray(mask.resize(working.size, Image.Resampling.NEAREST)) > 127
    manual = np.zeros_like(removal)
    merge_manual_masks(manual, cutouts)
    try:
        output, hole, _ = reconstruct(
            np.asarray(working), ids, labels, removal | manual, manual=manual if cutouts else None
        )
    except WindowOverlap:
        # Sadece pencere çakışmasında iki düzlemli salonu ayrıca doğrula.
        from run_g09_corner import synthesize

        room = photo.copy()
        room.thumbnail((1000, 1000))
        fields = np.asarray(semantic.resize(room.size, Image.Resampling.NEAREST))
        merged = np.asarray(mask.resize(room.size, Image.Resampling.NEAREST)) > 127
        selected = np.zeros_like(merged)
        merge_manual_masks(selected, cutouts)
        if min(room.size)<256:
            raise ValueError("Salon önizlemesi için çözünürlük yetersiz.")
        try:
            output, _, _, hole, _ = synthesize(np.asarray(room), fields, labels, merged | selected)
        except (cv2.error, IndexError, np.linalg.LinAlgError, ArithmeticError) as error:
            raise ValueError("Salon düzlemleri güvenilir biçimde belirlenemedi.") from error
        if (selected & ~hole).any():
            raise ValueError("Seçili parça korunan yüzeyle çakışıyor.")
    generated = Image.fromarray(output).resize(photo.size, Image.Resampling.LANCZOS)
    alpha = Image.fromarray(hole.astype(np.uint8) * 255).resize(
        photo.size, Image.Resampling.NEAREST
    )
    buffer = BytesIO()
    Image.composite(generated, photo, alpha).save(buffer, format="PNG", compress_level=2)
    return buffer.getvalue()


if __name__ == "__main__":
    main()
