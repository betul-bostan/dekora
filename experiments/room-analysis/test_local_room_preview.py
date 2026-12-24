import json
import tempfile
import unittest
from hashlib import sha256
from io import BytesIO
from pathlib import Path
from unittest.mock import patch

import httpx
import numpy as np
from PIL import Image, ImageDraw

import service
from local_room_preview import PreviewUnavailable, _make_mask, generate_preview


class LocalRoomPreviewTests(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.analysis_id = "b" * 32
        self.folder = self.root / self.analysis_id
        self.folder.mkdir()
        y, x = np.mgrid[:180, :240]
        gray = np.where(y < 102, 178 + x/10, 80 + ((x+3*y) % 30) * 2)
        source = Image.fromarray(np.stack([gray, gray*.92, gray*.83], axis=-1).astype(np.uint8))
        draw = ImageDraw.Draw(source)
        draw.rectangle((38, 72, 195, 128), fill=(31, 95, 142))
        source.save(self.folder / "analysis_input.jpg", quality=95)
        for name, top, bottom in [("wall", 0, 101), ("floor", 103, 179)]:
            mask = Image.new("L", source.size)
            ImageDraw.Draw(mask).rectangle((0, top, 239, bottom), fill=255)
            mask.save(self.folder / f"{name}_mask.png")
        self.source_digest = "a" * 64
        self.review_root = self.root / "reviews"
        (self.folder / "result.json").write_text(json.dumps({
            "status": "success", "analysis_id": self.analysis_id,
            "source_sha256": self.source_digest, "analysis_size_wh": list(source.size),
            "detection": {"detections": [{"xyxy": [38, 72, 195, 128]}]},
        }))

    async def request(self, selections=None, boundary=None):
        payload = {} if selections is None else {
            "json": {"selections": selections, "boundary": boundary or []},
        }
        with (
            patch.object(service, "SERVICE_OUTPUT_DIR", self.root),
            patch.object(service, "ROOM_PREVIEW_REVIEW_DIR", self.review_root),
            patch.object(service, "edit_room") as cloud,
        ):
            async with httpx.AsyncClient(
                transport=httpx.ASGITransport(app=service.app), base_url="http://test",
            ) as client:
                response = await client.post(
                    f"/analyses/{self.analysis_id}/empty-room-local",
                    **payload,
                )
            cloud.assert_not_called()
            return response

    async def test_service_rejects_previews_without_quality_approval(self):
        for selection in (None, [[.14, .38, .48, .76]]):
            with self.subTest(selection=selection):
                response = await self.request(selection)
                self.assertEqual(response.status_code, 422)
                self.assertIn("Orijinal fotoğrafla devam", response.json()["detail"])
                self.assertNotEqual(response.headers["content-type"], "image/png")

    async def test_review_verdict_and_photo_binding(self):
        folder = self.review_root / self.source_digest
        folder.mkdir(parents=True)
        source = self.folder / "analysis_input.jpg"
        # Yalnız HTTP sözleşmesi için sentetik çerçeve. Gerçek model
        # kalitesi bu testten ayrı ölçülür.
        fixture = folder / "lama.png"
        Image.new("RGB", (240, 180)).save(fixture)
        review = {
            "analysis_sha256": sha256(source.read_bytes()).hexdigest(),
            "preview_sha256": sha256(fixture.read_bytes()).hexdigest(),
            "verdict": "rejected", "reason": "Zemin çizgileri kopuk.",
        }
        manifest = folder / "review.json"
        manifest.write_text(json.dumps(review))
        rejected = await self.request()
        self.assertEqual(rejected.status_code, 422)
        self.assertIn(review["reason"], rejected.json()["detail"])

        review["verdict"] = "approved"
        manifest.write_text(json.dumps(review))
        approved = await self.request()
        self.assertEqual(approved.status_code, 200)
        self.assertEqual(approved.content, fixture.read_bytes())

        with fixture.open("ab") as file:
            file.write(b"changed")
        self.assertEqual((await self.request()).status_code, 422)
        Image.new("RGB", (240, 180)).save(fixture)
        with source.open("ab") as file:
            file.write(b"changed")
        self.assertEqual((await self.request()).status_code, 422)

    def experimental_preview(self, selections=None, boundary=None):
        result = json.loads((self.folder / "result.json").read_text())
        return generate_preview(
            self.folder, selections or [], boundary or [],
            result["detection"]["detections"],
            auto_labels=result["segmentation"]["semantic_labels_from_config"]
            if selections is None else None,
        )

    async def test_automatic_preview_respects_silhouette_and_protected_window(self):
        y, x = np.mgrid[:180, :240]
        gray = np.where(y < 102, 178 + x/10, 80 + ((x+3*y) % 30) * 2)
        rgb = np.stack([gray, gray*.92, gray*.83], axis=-1).astype(np.uint8)
        sofa = ((x-113)/47)**2 + ((y-100)/23)**2 <= 1
        window = (x >= 46) & (x <= 70) & (y >= 32) & (y <= 86)
        rgb[sofa] = (31, 95, 142)
        rgb[window] = (139, 207, 238)
        Image.fromarray(rgb).save(self.folder / "analysis_input.jpg", quality=100)
        labels = np.where(y < 102, 0, 3).astype(np.uint8)
        labels[sofa] = 23
        labels[window] = 8
        Image.fromarray(labels).save(self.folder / "semantic_labels.png")
        path = self.folder / "result.json"
        result = json.loads(path.read_text())
        result["segmentation"] = {"semantic_labels_from_config": {
            "0": "wall", "3": "floor", "8": "windowpane", "23": "sofa",
        }}
        result["detection"]["detections"][0]["class_name"] = "couch"
        path.write_text(json.dumps(result))

        preview = self.experimental_preview()
        with Image.open(BytesIO(preview)) as output, Image.open(self.folder / "analysis_input.jpg") as photo:
            self.assertEqual(output.size, photo.size)
            changed = np.any(np.asarray(output) != np.asarray(photo), axis=-1)
        self.assertGreater(np.count_nonzero(changed & sofa), np.count_nonzero(sofa) * .65)
        self.assertFalse(changed[window].any())
        self.assertFalse(changed[74:88, 175:192].any())

        result["detection"]["detections"].append(result["detection"]["detections"][0])
        path.write_text(json.dumps(result))
        with self.assertRaisesRegex(PreviewUnavailable, "Üst üste görünen"):
            self.experimental_preview()

    async def test_same_photo_different_selections_and_preserved_exterior(self):
        with Image.open(self.folder / "analysis_input.jpg") as image:
            photo = np.array(image)
            size = image.size
        previews = []
        for selection in [(.14, .38, .48, .76), (.48, .38, .84, .76)]:
            preview = self.experimental_preview([selection], [[.08, .56], [.94, .56]])
            with Image.open(BytesIO(preview)) as output:
                self.assertEqual(output.size, size)
                created = np.array(output)
            area = np.asarray(_make_mask(size, [selection])) > 0
            np.testing.assert_array_equal(photo[~area], created[~area])
            self.assertTrue(np.any(photo[area] != created[area]))
            previews.append(created)
        self.assertFalse(np.array_equal(*previews))

    async def test_reports_missing_texture_and_invalid_boundary(self):
        Image.new("L", (240, 180)).save(self.folder / "floor_mask.png")
        with self.assertRaisesRegex(PreviewUnavailable, "kullanılabilir zemin dokusu"):
            self.experimental_preview([(.15, .40, .60, .76)], [[.08, .56], [.94, .56]])
        invalid = await self.request([(.15, .40, .60, .76)], [[.08, .56]])
        self.assertEqual(invalid.status_code, 422)
        self.assertIn("en az iki nokta", invalid.json()["detail"])
