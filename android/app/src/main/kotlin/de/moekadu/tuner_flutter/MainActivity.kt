package de.moekadu.tuner_flutter

import android.content.Context
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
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

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "de.moekadu.tuner/audio_route",
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var callback: AudioDeviceCallback? = null
                private var audioManager: AudioManager? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && events != null) {
                        val manager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                        audioManager = manager
                        val cb = object : AudioDeviceCallback() {
                            private var initialized = false

                            override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>?) {
                                if (!initialized) {
                                    initialized = true
                                    return
                                }
                                if (addedDevices?.any { it.isSource } == true) {
                                    events.success("added")
                                }
                            }

                            override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>?) {
                                if (removedDevices?.any { it.isSource } == true) {
                                    events.success("removed")
                                }
                            }
                        }
                        callback = cb
                        manager?.registerAudioDeviceCallback(cb, Handler(Looper.getMainLooper()))
                    }
                }

                override fun onCancel(arguments: Any?) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && callback != null) {
                        audioManager?.unregisterAudioDeviceCallback(callback)
                    }
                    callback = null
                    audioManager = null
                }
            },
        )
    }
}
