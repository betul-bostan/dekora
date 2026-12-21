import base64
import json
import os
import tempfile
import unittest
from io import BytesIO
from pathlib import Path
from unittest.mock import patch

import httpx
from PIL import Image

import service
from gemini_room import API_URL, MODEL, GeminiEditError, edit_room


class GeminiRoomTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.analysis_id = "a" * 32
        folder = self.root / self.analysis_id
        folder.mkdir()
        self.source = folder / "analysis_input.jpg"
        Image.new("RGB", (12, 8), "white").save(self.source)
        (folder / "result.json").write_text('{"status":"success"}')
        output = BytesIO()
        Image.new("RGB", (12, 8), "blue").save(output, format="PNG")
        self.output = output.getvalue()

    async def test_single_request_and_model_image(self):
        calls = []
        def respond(request):
            calls.append(request)
            payload = json.loads(request.content)
            self.assertEqual(str(request.url), API_URL)
            self.assertEqual(request.headers["x-goog-api-key"], "test-key")
            self.assertEqual(payload["model"], MODEL)
            self.assertIs(payload["store"], False)
            with Image.open(BytesIO(base64.b64decode(payload["input"][1]["data"]))) as photo:
                self.assertEqual(photo.size, (12, 8))
            return httpx.Response(200, json={
                "status": "completed",
                "steps": [{"type": "model_output", "content": [
                    {"type": "image", "data": base64.b64encode(self.output).decode("ascii")}
                ]}],
            })
        async with httpx.AsyncClient(transport=httpx.MockTransport(respond)) as client:
            self.assertEqual(await edit_room(client, self.source, "test-key"), (self.output, "image/png"))
        self.assertEqual(len(calls), 1)

    async def test_provider_error_does_not_retry_or_expose_body(self):
        calls = []
        def respond(request):
            calls.append(request)
            return httpx.Response(429, headers={"Retry-After": "3"}, json={
                "error": {
                    "code": "quota_exceeded",
                    "message": "secret-provider-details",
                    "details": [
                        {
                            "@type": "type.googleapis.com/google.rpc.QuotaFailure",
                            "violations": [{
                                "quotaId": "GenerateRequestsPerDayPerProjectPerModel-FreeTier",
                                "quotaValue": "0",
                                "subject": "private-project-identifier",
                            }],
                        },
                        {"@type": "type.googleapis.com/google.rpc.RetryInfo", "retryDelay": "9.4s"},
                    ],
                },
            })
        async with httpx.AsyncClient(transport=httpx.MockTransport(respond)) as client:
            with self.assertLogs("gemini_room", level="WARNING") as logs:
                with self.assertRaisesRegex(GeminiEditError, "günlük kullanım kotası.*10 saniye"):
                    await edit_room(client, self.source, "test-key")
        self.assertEqual(len(calls), 1)
        line = logs.output[0]
        for expected in (
            MODEL, "429", "quota_exceeded", "GenerateRequestsPerDayPerProjectPerModel-FreeTier",
            "'quota_limit': 0", "'retry_after_seconds': 10",
        ):
            self.assertIn(expected, line)
        for secret in ("test-key", "secret-provider-details", "private-project-identifier"):
            self.assertNotIn(secret, line)

    async def test_provider_distinguishes_rate_auth_permission_model_and_connection(self):
        cases = [
            (429, "rate_limit_exceeded", "kısa süreli istek"),
            (429, 429, "kullanım sınırına"),
            (401, "authentication", "anahtarı doğrulanamadı"),
            (403, "permission_denied", "izin vermedi"),
            (404, "model_not_found", "modeline erişilemiyor"),
            (503, "service_unavailable", "geçici olarak"),
        ]
        for status, code, message in cases:
            with self.subTest(status=status, code=code):
                response = httpx.Response(status, json={"error": {"code": code}})
                async with httpx.AsyncClient(transport=httpx.MockTransport(lambda _: response)) as client:
                    with self.assertLogs("gemini_room"):
                        with self.assertRaisesRegex(GeminiEditError, message):
                            await edit_room(client, self.source, "test-key")

        def offline(request):
            raise httpx.ConnectError("private network details", request=request)
        async with httpx.AsyncClient(transport=httpx.MockTransport(offline)) as client:
            with self.assertRaisesRegex(GeminiEditError, "Google’a bağlanılamadı"):
                await edit_room(client, self.source, "test-key")

    async def test_service_requires_consent_and_mac_key(self):
        url = f"/analyses/{self.analysis_id}/empty-room"
        with (
            patch.object(service, "SERVICE_OUTPUT_DIR", self.root),
            patch.dict(os.environ, {"GEMINI_API_KEY": ""}),
            patch.object(service, "edit_room") as provider,
        ):
            async with httpx.AsyncClient(
                transport=httpx.ASGITransport(app=service.app), base_url="http://test",
            ) as client:
                refused = await client.post(url, json={"consent": False})
                missing_key = await client.post(url, json={"consent": True})
            self.assertEqual(refused.status_code, 403)
            self.assertEqual(missing_key.status_code, 503)
            provider.assert_not_called()

    async def test_service_returns_provider_image_for_selected_analysis(self):
        with (
            patch.object(service, "SERVICE_OUTPUT_DIR", self.root),
            patch.dict(os.environ, {"GEMINI_API_KEY": "test-key"}),
            patch.object(service, "edit_room", return_value=(self.output, "image/png")) as provider,
        ):
            async with httpx.AsyncClient(
                transport=httpx.ASGITransport(app=service.app), base_url="http://test",
            ) as client:
                response = await client.post(
                    f"/analyses/{self.analysis_id}/empty-room", json={"consent": True},
                )
            self.assertEqual(response.status_code, 200)
            self.assertEqual(response.content, self.output)
            self.assertEqual(response.headers["content-type"], "image/png")
            provider.assert_awaited_once()
            self.assertEqual(provider.await_args.args[1], self.source)
