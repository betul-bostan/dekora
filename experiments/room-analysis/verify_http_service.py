#!/usr/bin/env python3
"""Çalışan yerel servise R01–R03 ve bozuk dosya ile gerçek HTTP kabul testi."""

from __future__ import annotations

import argparse
import hashlib
import json
import struct
import zlib
from io import BytesIO
from pathlib import Path

import httpx
from PIL import Image


ROOT = Path(__file__).resolve().parent


def oversized_png_header(width: int, height: int) -> bytes:
    """Piksel sınırını model çağrısından önce sınamak için minimal PNG üretir."""
    def chunk(chunk_type: bytes, payload: bytes) -> bytes:
        crc = zlib.crc32(chunk_type + payload) & 0xFFFFFFFF
        return struct.pack(">I", len(payload)) + chunk_type + payload + struct.pack(">I", crc)

    signature = b"\x89PNG\r\n\x1a\n"
    payload = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    return signature + chunk(b"IHDR", payload) + chunk(b"IDAT", zlib.compress(b"")) + chunk(b"IEND", b"")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--base-url", default="http://127.0.0.1:8765")
    args = parser.parse_args()
    base_url = args.base_url.rstrip("/")

    summaries = []
    seen_ids: set[str] = set()
    with httpx.Client(base_url=base_url, timeout=180.0) as client:
        health = client.get("/health")
        health.raise_for_status()
        assert health.json()["ready"] is True

        for photo_id in ("R01", "R02", "R03"):
            source = ROOT / "raw" / f"{photo_id}.jpg"
            source_bytes = source.read_bytes()
            response = client.post(
                "/analyze-room",
                files={"file": (source.name, source_bytes, "image/jpeg")},
            )
            response.raise_for_status()
            result = response.json()
            assert result["photoHash"] == hashlib.sha256(source_bytes).hexdigest()
            assert result["analysisId"] not in seen_ids
            seen_ids.add(result["analysisId"])
            assert result["validation"]["passed"] is True
            assert all(result["validation"]["mask_shapes_valid"].values())
            assert all(result["validation"]["boxes_within_image"])

            expected_size = tuple(result["analysisSize"])
            for key in ("analysis_input", "wall_mask", "floor_mask"):
                asset = client.get(result["outputs"][key])
                asset.raise_for_status()
                with Image.open(BytesIO(asset.content)) as image:
                    assert image.size == expected_size

            summaries.append(
                {
                    "photoId": photo_id,
                    "analysisId": result["analysisId"],
                    "photoHash": result["photoHash"],
                    "analysisSize": result["analysisSize"],
                    "detections": [
                        {
                            "class": item["class_name"],
                            "confidence": round(item["confidence"], 6),
                        }
                        for item in result["detection"]["detections"]
                    ],
                    "timings": result["timings"],
                }
            )

        broken = client.post(
            "/analyze-room",
            files={"file": ("broken.jpg", b"this-is-not-an-image", "image/jpeg")},
        )
        assert broken.status_code == 400, broken.text
        broken_body = broken.json()
        assert broken_body["error"]["code"] == "invalid_image"

        unsupported = client.post(
            "/analyze-room",
            files={"file": ("room.gif", b"GIF89a", "image/gif")},
        )
        assert unsupported.status_code == 415, unsupported.text

        too_many_pixels = client.post(
            "/analyze-room",
            files={"file": ("huge.png", oversized_png_header(8000, 6000), "image/png")},
        )
        assert too_many_pixels.status_code == 413, too_many_pixels.text

        too_many_bytes = client.post(
            "/analyze-room",
            files={"file": ("huge.jpg", b"x" * (20 * 1024 * 1024 + 1), "image/jpeg")},
        )
        assert too_many_bytes.status_code == 413, too_many_bytes.text

    report = {
        "baseUrl": base_url,
        "healthReady": True,
        "photos": summaries,
        "distinctAnalysisIds": len(seen_ids) == 3,
        "brokenFile": {"status": broken.status_code, "body": broken_body},
        "unsupportedFormat": {"status": unsupported.status_code},
        "pixelLimit": {"status": too_many_pixels.status_code},
        "fileSizeLimit": {"status": too_many_bytes.status_code},
    }
    output = ROOT / "output" / "service_verification.json"
    output.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(report, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
