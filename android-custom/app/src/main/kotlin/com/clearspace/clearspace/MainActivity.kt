package com.clearspace.clearspace

import android.os.Environment
import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "clearspace/storage")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "stats" -> {
                        try {
                            val stat = StatFs(Environment.getDataDirectory().path)
                            result.success(
                                mapOf(
                                    "total" to stat.totalBytes,
                                    "free" to stat.availableBytes
                                )
                            )
                        } catch (e: Exception) {
                            result.error("statfs", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
