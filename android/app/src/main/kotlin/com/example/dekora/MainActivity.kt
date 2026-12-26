package com.example.dekora

import android.app.Activity
import android.content.ContentValues
import android.content.Intent
import android.os.Build
import android.provider.MediaStore
import androidx.core.content.FileProvider
import com.google.ar.core.ArCoreApk
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingImport: MethodChannel.Result? = null
    private val importRequest = 7412
    private val maxPackageBytes = 24 * 1024 * 1024

    @Deprecated("Activity result callback used by the system document picker")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != importRequest) return
        val callback = pendingImport ?: return
        pendingImport = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(null)
            return
        }
        Thread {
            try {
                val text = contentResolver.openInputStream(uri)?.use { input ->
                    val output = java.io.ByteArrayOutputStream()
                    val chunk = ByteArray(8192)
                    var count = input.read(chunk)
                    while (count >= 0) {
                        if (output.size() + count > maxPackageBytes) error("Paket çok büyük.")
                        output.write(chunk, 0, count)
                        count = input.read(chunk)
                    }
                    output.toString(Charsets.UTF_8.name())
                } ?: error("Paket açılamadı.")
                runOnUiThread { callback.success(text) }
            } catch (error: Exception) {
                runOnUiThread { callback.error("package_read", "Paket okunamadı veya çok büyük.", null) }
            }
        }.start()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dekora/transfers")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "pick" -> {
                            if (pendingImport != null) error("Bir paket seçimi sürüyor.")
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
                                .addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
                            startActivityForResult(intent, importRequest)
                            pendingImport = result
                        }
                        "share" -> {
                            val payload = call.argument<String>("payload") ?: error("Paket boş.")
                            val kind = call.argument<String>("kind")
                            if (kind != "catalog" && kind != "request") error("Paket türü geçersiz.")
                            val bytes = payload.toByteArray(Charsets.UTF_8)
                            if (bytes.size > maxPackageBytes) error("Paket çok büyük.")
                            val folder = java.io.File(cacheDir, "dekora-share").apply { mkdirs() }
                            val file = java.io.File(folder, "dekora-$kind-${System.currentTimeMillis()}.json")
                            file.writeBytes(bytes)
                            val uri = FileProvider.getUriForFile(this, "$packageName.dekora-files", file)
                            val intent = Intent(Intent.ACTION_SEND).setType("application/json")
                                .putExtra(Intent.EXTRA_STREAM, uri)
                                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            startActivity(Intent.createChooser(intent, "DEKORA paketini paylaş"))
                            result.success(null)
                        }
                        "saveImage" -> {
                            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) error("Android 10 veya üzeri gerekli.")
                            val bytes = call.argument<ByteArray>("png") ?: error("Görüntü boş.")
                            val metadata = ContentValues().apply {
                                put(MediaStore.Images.Media.DISPLAY_NAME, "Dekora-${System.currentTimeMillis()}.png")
                                put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                                put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/DEKORA")
                                put(MediaStore.Images.Media.IS_PENDING, 1)
                            }
                            val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, metadata)
                                ?: error("Fotoğraf alanı açılamadı.")
                            try {
                                contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
                                    ?: error("Görüntü yazılamadı.")
                                metadata.clear()
                                metadata.put(MediaStore.Images.Media.IS_PENDING, 0)
                                contentResolver.update(uri, metadata, null, null)
                                result.success(null)
                            } catch (error: Exception) {
                                contentResolver.delete(uri, null, null)
                                throw error
                            }
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) {
                    result.error("dekora_transfer", error.message, null)
                }
            }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dekora/design_storage",
        ).setMethodCallHandler { call, result ->
            if (call.method == "directory") {
                result.success(java.io.File(filesDir, "designs").absolutePath)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dekora/arcore_availability",
        ).setMethodCallHandler { call, result ->
            if (call.method != "checkAvailability") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            ArCoreApk.getInstance().checkAvailabilityAsync(this) { availability ->
                runOnUiThread { result.success(availability.name) }
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dekora/app_paths",
        ).setMethodCallHandler { call, result ->
            if (call.method == "temporaryDirectory") {
                result.success(cacheDir.absolutePath)
            } else if (call.method == "filesDirectory") {
                result.success(filesDir.absolutePath)
            } else if (call.method == "logAr") {
                android.util.Log.i("DEKORA_AR", call.argument<String>("message") ?: "")
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
