package com.example.uno_x

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.uno_x/settings",
        ).setMethodCallHandler { call, result ->
            val prefs = getSharedPreferences("uno_x_settings", Context.MODE_PRIVATE)
            when (call.method) {
                "readJson" -> {
                    result.success(prefs.getString("settings_json", null))
                }
                "writeJson" -> {
                    val json = call.argument<String>("json")
                    prefs.edit().putString("settings_json", json).apply()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
