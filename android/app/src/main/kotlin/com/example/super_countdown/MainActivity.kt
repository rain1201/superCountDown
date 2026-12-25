package com.example.super_countdown

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> runCatching { OverlayService.start(this) }
                        .fold({ result.success(null) }, { result.error("OVERLAY", it.message, null) })
                    "refresh" -> {
                        OverlayService.refresh()
                        result.success(null)
                    }
                    "previewStart" -> runCatching {
                        OverlayService.start(this)
                        OverlayService.setPreview(true)
                    }.fold({ result.success(null) }, { result.error("OVERLAY", it.message, null) })
                    "previewStop" -> {
                        OverlayService.setPreview(false)
                        result.success(null)
                    }
                    "widgetRefresh" -> {
                        CountdownWidgetProvider.updateAll(this)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    companion object {
        private const val CHANNEL = "com.example.super_countdown/overlay"
    }
}
