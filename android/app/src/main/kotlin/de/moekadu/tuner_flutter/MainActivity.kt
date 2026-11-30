package de.moekadu.tuner_flutter

import android.content.Context
import android.content.Intent
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File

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

                "shareFile" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val rawFileName = call.argument<String>("fileName") ?: "tuner_export.dat"
                    val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                    val subject = call.argument<String>("subject")
                    val text = call.argument<String>("text")

                    if (bytes == null || bytes.isEmpty()) {
                        result.error("EMPTY_BYTES", "No data provided to share", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val shareDir = File(cacheDir, "share").apply { mkdirs() }
                        val safeName = File(rawFileName).name.ifEmpty { "tuner_export.dat" }
                        val outFile = File(shareDir, safeName)
                        outFile.writeBytes(bytes)

                        val uri = FileProvider.getUriForFile(
                            this,
                            "${packageName}.fileprovider",
                            outFile,
                        )
                        val sendIntent = Intent(Intent.ACTION_SEND).apply {
                            type = mimeType
                            putExtra(Intent.EXTRA_STREAM, uri)
                            if (subject != null) {
                                putExtra(Intent.EXTRA_SUBJECT, subject)
                            }
                            if (text != null) {
                                putExtra(Intent.EXTRA_TEXT, text)
                            }
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        val chooser = Intent.createChooser(sendIntent, subject ?: safeName)
                        startActivity(chooser)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SHARE_ERROR", e.localizedMessage ?: "Failed to share file", null)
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
