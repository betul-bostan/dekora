"""İzinli, tek istekli oda görseli düzenleme."""

import base64
import logging
import re
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from io import BytesIO
from math import ceil
from pathlib import Path

import httpx
from PIL import Image


MODEL = "gemini-nano-banana-2.1"
API_URL = "https://generativelanguage.googleapis.com/v1beta/interactions"
PROMPT = (
    "Edit the supplied room photo into a photorealistic empty-room preview. "
    "Remove movable furniture and loose belongings, including sofas, chairs, "
    "tables, rugs and portable decorations. Naturally continue the exposed "
    "walls and floor using the surrounding materials, patterns and lighting. "
    "Preserve the windows, curtains, doors, fixed fixtures, camera framing, "
    "viewpoint, perspective, aspect ratio and room geometry. Do not crop, "
    "redesign the room, add furniture or add text. Return one edited image."
)
IMAGE_TYPES = {"PNG": "image/png", "JPEG": "image/jpeg", "WEBP": "image/webp"}
LOGGER = logging.getLogger(__name__)
KNOWN_CODES = {
    "invalid_request", "failed_precondition", "authentication", "payment_required",
    "permission_denied", "not_found", "model_not_found", "rate_limit_exceeded",
    "quota_exceeded", "too_many_requests", "api_error", "service_unavailable",
    "deadline_exceeded", "resource_exhausted", "unauthenticated", "api_key_invalid",
    "model_access_denied", "unavailable", "internal", "invalid_argument",
}


class GeminiEditError(Exception):
    pass


def _retry_seconds(value, *, duration=False):
    if not isinstance(value, str) or len(value) > 64:
        return None
    if duration:
        if re.fullmatch(r"[0-9]{1,12}(?:\.[0-9]{1,9})?s", value):
            return ceil(float(value[:-1]))
        return None
    if re.fullmatch(r"[0-9]{1,12}", value):
        return int(value)
    try:
        return max(0, ceil((parsedate_to_datetime(value) - datetime.now(timezone.utc)).total_seconds()))
    except (TypeError, ValueError, OverflowError):
        return None


def _provider_error(response: httpx.Response) -> GeminiEditError:
    status = response.status_code
    try:
        payload = response.json()
    except ValueError:
        payload = None
    error = payload.get("error") if isinstance(payload, dict) else None
    error = error if isinstance(error, dict) else {}
    codes = [error.get("code"), error.get("status")]
    diagnosis = {"http_status": status, "model": MODEL}
    retry = _retry_seconds(response.headers.get("retry-after"))
    quota_type = None
    quota_limit = None
    details = error.get("details")
    for detail in details if isinstance(details, list) else []:
        if not isinstance(detail, dict):
            continue
        detail_type = detail.get("@type")
        if detail_type == "type.googleapis.com/google.rpc.ErrorInfo":
            codes.append(detail.get("reason"))
        elif detail_type == "type.googleapis.com/google.rpc.RetryInfo":
            delay = _retry_seconds(detail.get("retryDelay"), duration=True)
            if delay is not None:
                retry = max(retry or 0, delay)
        elif detail_type == "type.googleapis.com/google.rpc.QuotaFailure":
            violations = detail.get("violations")
            for violation in violations if isinstance(violations, list) else []:
                if not isinstance(violation, dict):
                    continue
                quota_id = violation.get("quotaId")
                metric = violation.get("quotaMetric")
                limit = violation.get("quotaValue")
                if isinstance(quota_id, str) and re.fullmatch(r"(?:Generate|Predict)[A-Za-z0-9_-]{1,110}", quota_id):
                    quota_type = quota_id
                elif isinstance(metric, str) and re.fullmatch(r"generativelanguage\.googleapis\.com/[a-z0-9_]{1,100}", metric):
                    quota_type = metric
                if type(limit) is int and 0 <= limit < 10**18:
                    quota_limit = limit
                elif isinstance(limit, str) and re.fullmatch(r"[0-9]{1,18}", limit):
                    quota_limit = int(limit)
                if quota_type is not None or quota_limit is not None:
                    break

    safe_codes = [
        value.lower() for value in codes
        if isinstance(value, str) and value.lower() in KNOWN_CODES
    ]
    diagnosis["error_code"] = safe_codes[0] if safe_codes else status
    if quota_type is not None:
        diagnosis["quota_type"] = quota_type
    if quota_limit is not None:
        diagnosis["quota_limit"] = quota_limit
    if retry is not None:
        diagnosis["retry_after_seconds"] = retry
    # Sağlayıcı mesajı, kota boyutları ve ham yanıt günlüğe alınmaz.
    LOGGER.warning("Gemini görüntü düzenleme yanıtı %s", diagnosis)

    if status == 429:
        if "quota_exceeded" in safe_codes:
            message = "Gemini’nin günlük kullanım kotası doldu."
        elif {"rate_limit_exceeded", "too_many_requests"}.intersection(safe_codes):
            message = "Gemini’nin kısa süreli istek sınırına ulaşıldı."
        else:
            message = "Gemini kullanım sınırına ulaşıldı."
        if retry is not None and retry > 0:
            message += f" Yeniden denemek için yaklaşık {retry} saniye bekle."
        return GeminiEditError(message)
    if status == 401 or {"authentication", "unauthenticated", "api_key_invalid"}.intersection(safe_codes):
        return GeminiEditError("Gemini API anahtarı doğrulanamadı. Mac’teki anahtarı kontrol et.")
    if status == 404 or {"model_not_found", "model_access_denied"}.intersection(safe_codes):
        return GeminiEditError("Bu Gemini görüntü modeline erişilemiyor. Projenin model erişimini kontrol et.")
    if status == 403:
        return GeminiEditError("Gemini, projenin bu işlemi yapmasına izin vermedi. Proje ve anahtar izinlerini kontrol et.")
    if status == 402 or "failed_precondition" in safe_codes:
        return GeminiEditError("Gemini projesi bu işlem için gerekli hesap koşullarını karşılamıyor.")
    if status == 503:
        return GeminiEditError("Gemini hizmeti şu anda geçici olarak kullanılamıyor.")
    if status in (408, 504):
        return GeminiEditError("Gemini isteği zaman aşımına uğradı.")
    return GeminiEditError("Gemini görüntü düzenleme isteğini tamamlayamadı.")


def _prepare_photo(source: Path) -> str:
    # Yönü yerel analizce düzeltilmiş fotoğrafın metadatasız kopyasını kullan.
    with Image.open(source) as original:
        image = original.convert("RGB")
        image.thumbnail((1536, 1536), Image.Resampling.LANCZOS)
    buffer = BytesIO()
    image.save(buffer, format="JPEG", quality=92)
    return base64.b64encode(buffer.getvalue()).decode("ascii")


async def edit_room(client: httpx.AsyncClient, source: Path, key: str) -> tuple[bytes, str]:
    # Gerçek Gemini görüntü düzenleme çağrısı. Tek POST, otomatik tekrar yok.
    try:
        response = await client.post(
            API_URL,
            headers={"x-goog-api-key": key, "Api-Revision": "2026-05-20"},
            json={
                "model": MODEL,
                "store": False,
                "input": [
                    {"type": "text", "text": PROMPT},
                    {"type": "image", "mime_type": "image/jpeg", "data": _prepare_photo(source)},
                ],
            },
        )
        if response.status_code != 200:
            raise _provider_error(response)
        result = response.json()
        if result.get("status") == "completed":
            for step in reversed(result.get("steps", [])):
                if step.get("type") != "model_output":
                    continue
                for part in reversed(step.get("content", [])):
                    if part.get("type") != "image" or not part.get("data"):
                        continue
                    encoded = part["data"]
                    if len(encoded) > 22_000_000:
                        raise GeminiEditError("Üretilen önizleme çok büyük.")
                    image_bytes = base64.b64decode(encoded, validate=True)
                    with Image.open(BytesIO(image_bytes)) as image:
                        mime = IMAGE_TYPES.get(image.format)
                        if mime is None or image.width * image.height > 20_000_000:
                            raise GeminiEditError("Üretilen önizleme desteklenen görüntü sınırlarının dışında.")
                        image.load()
                    return image_bytes, mime
    except httpx.TimeoutException:
        raise GeminiEditError("Gemini isteği zaman aşımına uğradı.") from None
    except httpx.RequestError:
        raise GeminiEditError("Mac’ten Google’a bağlanılamadı.") from None
    except (ValueError, TypeError, AttributeError, OSError, Image.DecompressionBombError):
        raise GeminiEditError("Fotoğraf veya Gemini çıktısı okunamadı.") from None
    raise GeminiEditError("Gemini kullanılabilir bir görüntü döndürmedi.")
