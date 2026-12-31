package com.habiburrahmanovie.sunnahamol

import android.content.pm.ApplicationInfo
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sunnah/widget")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> {
                        WidgetData.save(this, call.arguments as String)
                        SunnahWidget.refreshAll(this)
                        result.success(null)
                    }
                    "taps" -> result.success(WidgetData.takeTaps(this))
                    // A picture of a widget, for the tests on the emulator.
                    "preview" -> {
                        val debug = applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0
                        if (debug) result.success(WidgetPreview.png(this, call.arguments as String))
                        else result.notImplemented()
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
