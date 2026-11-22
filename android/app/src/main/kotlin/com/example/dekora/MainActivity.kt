package com.example.dekora

import com.google.ar.core.ArCoreApk
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
            } else if (call.method == "logAr") {
                android.util.Log.i("DEKORA_AR", call.argument<String>("message") ?: "")
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
