package de.moekadu.tuner_flutter

import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "de.moekadu.tuner/platform",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "setDisplayOnLockScreen" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    runOnUiThread {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                            setShowWhenLocked(enabled)
                        } else {
                            @Suppress("DEPRECATION")
                            if (enabled) {
                                window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
                            } else {
                                window.clearFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
                            }
                        }
                    }
                    result.success(null)
                }

                "getSystemAccentColor" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val color = getColor(android.R.color.system_accent1_600)
                        result.success(color)
                    } else {
                        result.success(null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}
