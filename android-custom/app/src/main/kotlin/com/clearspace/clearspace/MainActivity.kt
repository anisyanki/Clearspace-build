package com.clearspace.clearspace

import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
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
                    "listMedia" -> {
                        val main = Handler(Looper.getMainLooper())
                        Thread {
                            try {
                                val out = ArrayList<Map<String, Any?>>()
                                val uri = MediaStore.Files.getContentUri("external")
                                val proj = arrayOf(
                                    "_id", "_size", "date_modified", "date_added",
                                    "relative_path", "bucket_display_name", "mime_type",
                                    "width", "height", "media_type", "_data"
                                )
                                val sel = "media_type IN (1,3)"
                                val c = contentResolver.query(uri, proj, sel, null, "date_added DESC")
                                if (c != null) {
                                    c.use {
                                        val iId = it.getColumnIndex("_id")
                                        val iSize = it.getColumnIndex("_size")
                                        val iMod = it.getColumnIndex("date_modified")
                                        val iAdd = it.getColumnIndex("date_added")
                                        val iRel = it.getColumnIndex("relative_path")
                                        val iBuck = it.getColumnIndex("bucket_display_name")
                                        val iMime = it.getColumnIndex("mime_type")
                                        val iW = it.getColumnIndex("width")
                                        val iH = it.getColumnIndex("height")
                                        val iType = it.getColumnIndex("media_type")
                                        val iData = it.getColumnIndex("_data")
                                        while (it.moveToNext()) {
                                            var rel = if (iRel >= 0) it.getString(iRel) else null
                                            if (rel == null && iData >= 0) {
                                                val d = it.getString(iData)
                                                rel = d?.substringBeforeLast('/', "")
                                            }
                                            out.add(
                                                mapOf(
                                                    "id" to it.getLong(iId).toString(),
                                                    "size" to (if (iSize >= 0) it.getLong(iSize) else 0L),
                                                    "mod" to (if (iMod >= 0) it.getLong(iMod) else 0L) * 1000L,
                                                    "add" to (if (iAdd >= 0) it.getLong(iAdd) else 0L) * 1000L,
                                                    "rel" to (rel ?: ""),
                                                    "bucket" to (if (iBuck >= 0) (it.getString(iBuck) ?: "") else ""),
                                                    "mime" to (if (iMime >= 0) (it.getString(iMime) ?: "") else ""),
                                                    "w" to (if (iW >= 0) it.getInt(iW) else 0),
                                                    "h" to (if (iH >= 0) it.getInt(iH) else 0),
                                                    "video" to (if (iType >= 0) it.getInt(iType) == 3 else false)
                                                )
                                            )
                                        }
                                    }
                                }
                                main.post { result.success(out) }
                            } catch (e: Exception) {
                                main.post { result.error("list", e.message, null) }
                            }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
