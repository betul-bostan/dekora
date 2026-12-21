#!/usr/bin/env python3
"""R01–R03 için bağımsız komut satırı SegFormer + YOLO deneyi."""

from __future__ import annotations

import json

from room_analyzer import ROOT, RoomAnalyzer


RAW_DIR = ROOT / "raw"
OUTPUT_DIR = ROOT / "output"
MAX_IMAGE_PIXELS = 40_000_000


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    analyzer = RoomAnalyzer(device="cpu")
    (OUTPUT_DIR / "run_environment.json").write_text(
        json.dumps(
            {"environment": analyzer.environment, "models": analyzer.model_summary},
            indent=2,
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )

    for photo_id in ("R01", "R02", "R03"):
        source_path = RAW_DIR / f"{photo_id}.jpg"
        photo_output = OUTPUT_DIR / photo_id
        # CLI tekrar çalıştırıldığında yalnız bu Git-dışı deney klasöründeki
        # bilinen çıktı dosyaları yenilenir; özgün fotoğraf değiştirilmez.
        if photo_output.exists():
            for path in photo_output.iterdir():
                if path.is_file():
                    path.unlink()
            photo_output.rmdir()
        try:
            result = analyzer.analyze_bytes(
                source_path.read_bytes(),
                analysis_id=photo_id,
                output_dir=photo_output,
                max_pixels=MAX_IMAGE_PIXELS,
                source_name=source_path.name,
            )
            print(f'{photo_id}: success, detections={len(result["detection"]["detections"])}')
        except Exception as error:
            photo_output.mkdir(parents=True, exist_ok=True)
            (photo_output / "result.json").write_text(
                json.dumps(
                    {
                        "status": "error",
                        "analysis_id": photo_id,
                        "source_name": source_path.name,
                        "error_type": type(error).__name__,
                        "error": str(error),
                        "environment": analyzer.environment,
                        "models": analyzer.model_summary,
                    },
                    indent=2,
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )
            raise


if __name__ == "__main__":
    main()
