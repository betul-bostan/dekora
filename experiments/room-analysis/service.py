"""Flutter'ın sonraki adımda çağırabileceği yerel geliştirme HTTP servisi."""

from __future__ import annotations

import asyncio
import json
import logging
import os
import re
from contextlib import asynccontextmanager
from hashlib import sha256
from io import BytesIO
from pathlib import Path
from typing import Annotated, Any
from uuid import uuid4

from fastapi import FastAPI, File, Form, HTTPException, Request, UploadFile
from fastapi.concurrency import run_in_threadpool
import httpx
from fastapi.responses import JSONResponse, Response
from fastapi.staticfiles import StaticFiles
from PIL import Image
from pydantic import BaseModel, Field, StrictBool

from curtain_analysis import CurtainAnalyzer
from decor_analysis import DECOR_EMBEDDINGS, LEGACY_EMBEDDINGS, DecorAnalyzer
from gemini_room import GeminiEditError, edit_room
from room_analyzer import ImagePixelLimitError, InvalidImageError, ROOT, RoomAnalyzer
from sam_parts import extract_parts


SERVICE_OUTPUT_DIR = ROOT / "output" / "service"
ROOM_PREVIEW_REVIEW_DIR = ROOT / "output" / "g09-reviewed"
MAX_UPLOAD_BYTES = 20 * 1024 * 1024
MAX_IMAGE_PIXELS = 40_000_000
ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png"}


class RoomEditConsent(BaseModel):
    consent: StrictBool


Unit = Annotated[float, Field(ge=0, le=1)]


class LocalRoomSelection(BaseModel):
    selections: list[tuple[Unit, Unit, Unit, Unit]] = Field(min_length=1, max_length=12)
    boundary: list[tuple[Unit, Unit]] = Field(default_factory=list, max_length=8)


class ServiceState:
    def __init__(self) -> None:
        self.status = "initializing"
        self.analyzer: RoomAnalyzer | None = None
        self.model_error: str | None = None
        self.curtain: CurtainAnalyzer | None = None
        self.decor: DecorAnalyzer | None = None
        # Bu cihazda ağır CPU çıkarımları tek sıra halinde çalışır. Böylece aynı
        # model örneklerinin eşzamanlı kullanımı ve bellek baskısı sınırlandırılır.
        self.analysis_lock = asyncio.Lock()


state = ServiceState()


@asynccontextmanager
async def lifespan(_: FastAPI):
    SERVICE_OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    state.status = "loading_models"
    try:
        state.analyzer = await run_in_threadpool(RoomAnalyzer, "cpu")
        state.status = "ready"
    except Exception as error:
        state.model_error = f"{type(error).__name__}: {error}"
        state.status = "model_error"
    if state.analyzer:
        try:
            state.curtain = await run_in_threadpool(CurtainAnalyzer)
        except Exception as error:
            logging.getLogger(__name__).warning("YOLOE perde modeli hazır değil: %s", error)
        if DECOR_EMBEDDINGS.is_file() or LEGACY_EMBEDDINGS.is_file():
            try:
                state.decor = await run_in_threadpool(DecorAnalyzer)
            except Exception as error:
                logging.getLogger(__name__).warning("YOLOE ek dekor profili hazır değil: %s", error)
    yield
    state.status = "stopped"


app = FastAPI(title="DEKORA Yerel Oda Analizi", version="0.1.0", lifespan=lifespan)
app.mount("/outputs", StaticFiles(directory=str(SERVICE_OUTPUT_DIR), check_dir=False), name="outputs")


@app.post("/extract-parts")
async def sam_extract_parts(
    file: UploadFile = File(...),
    box: str | None = Form(None),
    boxes: str | None = Form(None),
    category: str | None = Form(None),
    analysis_id: str | None = Form(None),
):
    try:
        if file.content_type not in ALLOWED_CONTENT_TYPES:
            raise HTTPException(415, detail="JPEG veya PNG seç.")
        source = await file.read(MAX_UPLOAD_BYTES + 1)
    finally:
        await file.close()
    if len(source) > MAX_UPLOAD_BYTES:
        raise HTTPException(413, detail="Fotoğraf en fazla 20 MiB olabilir.")
    if analysis_id is not None:
        if not re.fullmatch(r"[a-f0-9]{32}", analysis_id):
            raise HTTPException(422, detail="Analiz kimliği geçersiz.")
        try:
            canonical = (SERVICE_OUTPUT_DIR / analysis_id / "analysis_input.jpg").read_bytes()
        except OSError:
            raise HTTPException(404, detail="Analiz fotoğrafı bulunamadı.") from None
        # SAM rehberleri 04’te gösterilen EXIF sonrası fotoğrafa aittir.
        if canonical != source:
            raise HTTPException(409, detail="Seçim bu analiz fotoğrafına ait değil.")
    try:
        with Image.open(BytesIO(source)) as photo:
            if photo.format not in {"JPEG", "PNG"}:
                raise HTTPException(415, detail="JPEG veya PNG seç.")
            if photo.width * photo.height > MAX_IMAGE_PIXELS:
                raise HTTPException(413, detail="Fotoğraf en fazla 40 milyon piksel olabilir.")
    except Image.DecompressionBombError:
        raise HTTPException(413, detail="Fotoğraf çok büyük.") from None
    except OSError:
        raise HTTPException(422, detail="Fotoğraf okunamadı.") from None
    rectangles = None
    if box is not None or boxes is not None:
        try:
            if box is not None and boxes is not None:
                raise ValueError
            rectangles = json.loads(boxes) if boxes is not None else [json.loads(box)]
            if not isinstance(rectangles, list) or not 1 <= len(rectangles) <= 5:
                raise ValueError
            for x1, y1, x2, y2 in rectangles:
                if not (0 <= x1 < x2 <= 1 and 0 <= y1 < y2 <= 1):
                    raise ValueError
        except (TypeError, ValueError):
            raise HTTPException(422, detail="Kesit alanı geçersiz.") from None
    try:
        async with state.analysis_lock:
            result = await run_in_threadpool(
                extract_parts, source, rectangles,
                state.analyzer.yolo_model if state.analyzer else None,
                state.curtain.model if state.curtain else None,
                state.decor, category == "Fon Perde",
            )
        if analysis_id is not None:
            result["analysisId"] = analysis_id
        return result
    except (OSError, RuntimeError, ValueError):
        raise HTTPException(503, detail="Yerel SAM kesiti hazırlanamadı. Model önbelleğini ve fotoğrafı kontrol et.") from None


@app.exception_handler(InvalidImageError)
async def invalid_image_handler(_: Request, error: InvalidImageError) -> JSONResponse:
    status_code = 413 if isinstance(error, ImagePixelLimitError) else 400
    return JSONResponse(
        status_code=status_code,
        content={"error": {"code": "invalid_image", "message": str(error)}},
    )


@app.get("/health")
async def health() -> JSONResponse:
    ready = state.status == "ready" and state.analyzer is not None
    body: dict[str, Any] = {
        "service": "dekora-room-analysis",
        "status": state.status,
        "ready": ready,
        "device": state.analyzer.device if state.analyzer else None,
        "models": state.analyzer.model_summary if ready else None,
    }
    if state.model_error:
        body["error"] = state.model_error
    return JSONResponse(status_code=200 if ready else 503, content=body)


@app.post("/analyses/{analysis_id}/empty-room")
async def empty_room(analysis_id: str, body: RoomEditConsent) -> Response:
    if not body.consent:
        raise HTTPException(403, detail="Google’a gönderim için onay gerekli.")
    if not re.fullmatch(r"[a-f0-9]{32}", analysis_id):
        raise HTTPException(404, detail="Analiz fotoğrafı bulunamadı.")
    folder = SERVICE_OUTPUT_DIR / analysis_id
    source = folder / "analysis_input.jpg"
    if not source.is_file() or not (folder / "result.json").is_file():
        raise HTTPException(404, detail="Analiz fotoğrafı bulunamadı.")
    key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not key:
        raise HTTPException(503, detail="Mac’te Gemini API anahtarı ayarlanmamış.")
    try:
        async with httpx.AsyncClient(timeout=90, follow_redirects=False) as client:
            photo, mime = await edit_room(client, source, key)
    except GeminiEditError as error:
        raise HTTPException(502, detail=str(error)) from None
    return Response(photo, media_type=mime, headers={"Cache-Control": "no-store"})


@app.post("/analyses/{analysis_id}/empty-room-local")
async def local_empty_room(analysis_id: str, body: LocalRoomSelection | None = None) -> Response:
    if not re.fullmatch(r"[a-f0-9]{32}", analysis_id):
        raise HTTPException(404, detail="Analiz fotoğrafı bulunamadı.")
    folder = SERVICE_OUTPUT_DIR / analysis_id
    try:
        result = json.loads((folder / "result.json").read_text())
        if result.get("status") != "success" or result.get("analysis_id") != analysis_id:
            raise ValueError
    except (OSError, ValueError, AttributeError):
        raise HTTPException(404, detail="Analiz fotoğrafı bulunamadı.") from None
    if body is not None and len(body.boundary) == 1:
        raise HTTPException(422, detail="Duvar–zemin sınırı için en az iki nokta işaretle.")
    source = folder / "analysis_input.jpg"
    if not source.is_file():
        raise HTTPException(404, detail="Analiz fotoğrafı bulunamadı.")
    if body is not None:
        raise HTTPException(422, detail=(
            "Bu alan seçimi için onaylı yerel önizleme yok. Orijinal fotoğrafla devam edebilirsin."
        ))
    return await run_in_threadpool(_reviewed_room_preview, source, result)


def _reviewed_room_preview(source: Path, result: dict[str, Any]) -> Response:
    fallback = "Orijinal fotoğrafla devam edebilirsin."
    digest = result.get("source_sha256")
    if not isinstance(digest, str) or not re.fullmatch(r"[a-f0-9]{64}", digest):
        raise HTTPException(422, detail=f"Fotoğrafın doğrulanmış önizlemesi yok. {fallback}")
    folder = ROOM_PREVIEW_REVIEW_DIR / digest
    try:
        review = json.loads((folder / "review.json").read_text())
        # Görsel kabul yalnız aynı yönü düzeltilmiş girdi ve incelenen çıktı
        # için geçerli. Başka bir fotoğraf veya sonradan değişen PNG sunulmaz.
        if review.get("analysis_sha256") != sha256(source.read_bytes()).hexdigest():
            raise ValueError
        if review.get("verdict") == "rejected":
            reason = review.get("reason")
            if isinstance(reason, str) and reason.strip():
                raise HTTPException(422, detail=f"{reason.strip()} {fallback}")
        if review.get("verdict") != "approved":
            raise ValueError
        png = (folder / "lama.png").read_bytes()
        if review.get("preview_sha256") != sha256(png).hexdigest():
            raise ValueError
        with Image.open(BytesIO(png)) as image:
            if image.format != "PNG" or list(image.size) != result.get("analysis_size_wh"):
                raise ValueError
            image.verify()
    except (OSError, ValueError, AttributeError, SyntaxError):
        raise HTTPException(422, detail=(
            f"Bu fotoğraf için görsel kontrolden geçmiş yerel önizleme yok. {fallback}"
        )) from None
    return Response(png, media_type="image/png", headers={"Cache-Control": "no-store"})


@app.post("/analyze-room")
async def analyze_room(file: UploadFile = File(...)) -> dict[str, Any]:
    if state.status != "ready" or state.analyzer is None:
        raise HTTPException(
            status_code=503,
            detail={"code": "models_not_ready", "message": "Analiz modelleri henüz hazır değil."},
        )
    if file.content_type not in ALLOWED_CONTENT_TYPES:
        raise HTTPException(
            status_code=415,
            detail={
                "code": "unsupported_media_type",
                "message": "Yalnız image/jpeg veya image/png kabul edilir.",
            },
        )

    data = await file.read(MAX_UPLOAD_BYTES + 1)
    await file.close()
    if not data:
        raise HTTPException(
            status_code=400,
            detail={"code": "empty_file", "message": "Yüklenen dosya boş."},
        )
    if len(data) > MAX_UPLOAD_BYTES:
        raise HTTPException(
            status_code=413,
            detail={
                "code": "file_too_large",
                "message": f"Dosya üst sınırı {MAX_UPLOAD_BYTES} bayttır.",
            },
        )

    analysis_id = uuid4().hex
    output_dir = SERVICE_OUTPUT_DIR / analysis_id
    # Kullanıcının dosya adı hiçbir zaman disk yolu yapılmaz. Yalnız tanısal
    # metadata olarak Path.name ile son bileşeni alınır; klasör benzersiz UUID'dir.
    safe_source_name = Path(file.filename or "upload").name
    try:
        async with state.analysis_lock:
            result = await run_in_threadpool(
                state.analyzer.analyze_bytes,
                data,
                analysis_id,
                output_dir,
                max_pixels=MAX_IMAGE_PIXELS,
                source_name=safe_source_name,
                decor=state.decor,
            )
    except InvalidImageError:
        raise
    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail={
                "code": "analysis_failed",
                "message": "Gerçek model çıkarımı tamamlanamadı.",
                "errorType": type(error).__name__,
            },
        ) from error

    curtain = {"status": "unavailable"}
    if state.curtain is not None:
        try:
            async with state.analysis_lock:
                curtain, curtain_outputs = await run_in_threadpool(state.curtain.analyze, output_dir, result)
            result["outputs"].update(curtain_outputs)
        except Exception as error:
            logging.getLogger(__name__).warning("YOLOE perde çıkarımı başarısız: %s", error)
    result["curtain"] = curtain
    (output_dir / "result.json").write_text(json.dumps(result, ensure_ascii=False, indent=2))
    output_urls = {
        key: f"/outputs/{analysis_id}/{filename}" for key, filename in result["outputs"].items()
    }
    return {
        "status": "success",
        "analysisId": result["analysis_id"],
        "photoHash": result["source_sha256"],
        "sourceFormat": result["source_format"],
        "sourceSize": result["source_size_wh"],
        "analysisSize": result["analysis_size_wh"],
        "exifOrientation": result["exif_orientation"],
        "orientationTransform": result["orientation_transform"],
        "models": result["models"],
        "segmentation": result["segmentation"],
        "detection": result["detection"],
        "curtain": curtain,
        "timings": result["timings"],
        "validation": result["automatic_validation"],
        # Bunlar Mac dosya yolları değil, isteği yapan cihazın servis köküne
        # ekleyeceği HTTP yollarıdır (ör. http://yerel-ip:8765 + yol).
        "outputs": output_urls,
    }
