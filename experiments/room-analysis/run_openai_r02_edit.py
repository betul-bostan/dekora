"""R02 için tek istekli, bağımsız OpenAI Image API deneyi."""

import argparse
import base64
import binascii
import hashlib
import json
import os
import sys
from io import BytesIO
from pathlib import Path
from time import perf_counter

import httpx
from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / "raw" / "R02.jpg"
LOCAL_DIR = ROOT / "output" / "auto-empty-room" / "R02"
OUTPUT = ROOT / "output" / "openai-image-edit" / "R02"
MODEL = "gpt-image-2"
ENDPOINT = "https://api.openai.com/v1/images/edits"
EDIT_SIZE = "1536x1024"
PROMPT = """Bu fotoğrafı aynı mekânın eşyasız fotoğrafı olarak düzenle.
Ortadaki koltuğu ve bütün minderlerini, soldaki yemek masasını ve bütün
sandalyeleri, koltuğun önündeki yuvarlak sehpaları ve bu eşyaların üzerindeki
taşınabilir nesneleri kaldır. İnce metal ayaklar, masa ve sandalye iskeletleri,
yere değme gölgeleri, eşyaların zemine düşürdüğü gölgeler ve aynadaki eşya
yansımaları dahil hiçbir eşya izi bırakma. Bu bölgelerde açığa çıkan duvarı,
süpürgeliği ve zemini komşu yüzeylerden doğal biçimde devam ettir.

Pencere, pencere çerçeveleri, bütün perde kıvrımları, ayna ve birleşim
çizgileri, sabit dolaplar, kapaklar ve kulplar, tavan lambaları, klima, duvar
köşeleri ve oda geometrisi aynı yer ve görünümde kalsın. Aynada yalnızca
kaldırılan eşyaların yansımalarını düzelt. Kamera açısı, perspektif, ölçek,
kadraj, renk dengesi ve oda mimarisi aynı kalsın. Mevcut parke derzlerini
aynı perspektif ve yönde sürdür. Pencereden zemine düşen özgün ışık
bantlarını, yönünü ve ton geçişini kaldırılan eşyaların arkasında doğal
biçimde tamamla. Düz renk yama, yeni dekor, yazı veya çerçeve ekleme."""


class EditError(Exception):
    pass


def comparison(panels, destination):
    width, height, header, gap = 800, 534, 32, 8
    canvas = Image.new("RGB", (len(panels) * (width + gap) - gap, height + header), "#f5f0e8")
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.load_default(size=17)
    for index, (label, photo) in enumerate(panels):
        x = index * (width + gap)
        draw.text((x + 8, 6), label, fill="#25211e", font=font)
        thumbnail = ImageOps.contain(photo, (width, height), Image.Resampling.LANCZOS)
        canvas.paste(thumbnail, (x + (width - thumbnail.width) // 2,
                                 header + (height - thumbnail.height) // 2))
    canvas.save(destination, quality=94)


def edit_r02(client, key, original):
    # Orijinal JPEG tek girdi olarak gönderilir. YOLO kutuları yalnız hedefleri
    # incelemek içindir. İnce ayakları ve gölgeleri kesebilecek bir maske verilmez.
    response = client.post(
        ENDPOINT,
        headers={"Authorization": f"Bearer {key}"},
        files={"image[]": ("R02.jpg", original, "image/jpeg")},
        data={"model": MODEL, "prompt": PROMPT, "n": "1", "size": EDIT_SIZE,
              "quality": "high", "output_format": "png"},
    )
    if not response.is_success:
        try:
            code = response.json()["error"]["code"]
        except (ValueError, KeyError, TypeError):
            code = None
        if code in ("insufficient_quota", "billing_hard_limit_reached", "billing_not_active"):
            raise EditError("Canlı test bekliyor. API kotası veya faturalandırma engeli var.")
        if response.status_code == 401:
            raise EditError("OpenAI API anahtarı doğrulanamadı.")
        if response.status_code == 403:
            raise EditError("OpenAI projesinin görüntü düzenleme modeline erişimi reddedildi.")
        raise EditError(f"OpenAI HTTP {response.status_code} döndürdü.")
    try:
        images = response.json()["data"]
        if len(images) != 1:
            raise ValueError
        payload = base64.b64decode(images[0]["b64_json"], validate=True)
        with Image.open(BytesIO(payload)) as image:
            if image.format != "PNG":
                raise ValueError
            edited = image.convert("RGB")
    except (OSError, ValueError, KeyError, TypeError, binascii.Error):
        raise EditError("OpenAI yanıtında okunabilir tek bir PNG bulunamadı.") from None
    return edited, payload


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--send", action="store_true", help="OpenAI'ye tek ücretli istek gönder.")
    args = parser.parse_args()

    raw = SOURCE.read_bytes()
    local_result = json.loads((LOCAL_DIR / "result.json").read_text(encoding="utf-8"))
    if hashlib.sha256(raw).hexdigest() != local_result["sha256"]:
        raise EditError("R02 fotoğrafı yerel prototipin kaynak hash'iyle eşleşmiyor.")
    with Image.open(BytesIO(raw)) as photo, Image.open(LOCAL_DIR / "rejected-candidate.png") as local:
        original = ImageOps.exif_transpose(photo).convert("RGB")
        if (photo.format != "JPEG" or photo.getexif().get(274, 1) != 1
                or local.size != original.size):
            raise EditError("R02 ve yerel aday aynı JPEG kadrajında doğrulanamadı.")
        panels = [("Orijinal R02", original), ("Yerel prototip (reddedilen)", local.copy())]

    OUTPUT.mkdir(parents=True, exist_ok=True)
    comparison(panels, OUTPUT / "comparison-before-api.jpg")
    key = os.environ.get("OPENAI_API_KEY", "").strip()
    if not args.send or not key:
        print("Canlı test bekliyor." if not args.send else
              "Canlı test bekliyor. OPENAI_API_KEY ayarlanmamış.")
        return

    edited_path = OUTPUT / "openai-edited.png"
    if edited_path.exists():
        raise EditError("Bu deneyin OpenAI çıktısı zaten var.")
    start = perf_counter()
    # Tek POST. Yönlendirme ve bağlantı tekrarları kapalı.
    with httpx.Client(transport=httpx.HTTPTransport(retries=0),
                      timeout=240, follow_redirects=False) as client:
        edited, payload = edit_r02(client, key, raw)
    seconds = perf_counter() - start
    edited_path.write_bytes(payload)
    comparison([*panels, ("OpenAI Image API", edited)], OUTPUT / "comparison.jpg")
    (OUTPUT / "result.json").write_text(json.dumps({
        "source_sha256": local_result["sha256"],
        "local_analysis_id": local_result["analysisId"],
        "model": MODEL,
        "requested_size": EDIT_SIZE,
        "original_size": original.size,
        "output_size": edited.size,
        "api_seconds": round(seconds, 2),
        "visual_review": "bekliyor",
    }, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(OUTPUT / "comparison.jpg")


if __name__ == "__main__":
    try:
        main()
    except (EditError, OSError) as error:
        sys.exit(str(error))
    except httpx.RequestError:
        sys.exit("OpenAI isteği bağlantı veya zaman aşımı nedeniyle tamamlanamadı.")
