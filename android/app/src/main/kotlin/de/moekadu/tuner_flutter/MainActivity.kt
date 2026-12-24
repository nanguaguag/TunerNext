package de.moekadu.tuner_flutter

import android.content.Context
import android.content.Intent
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import android.view.WindowManager
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.roundToInt

class MainActivity : FlutterActivity() {
    private var metronomeOutput: MetronomeOutput? = null

    override fun onStart() {
        super.onStart()
        metronomeOutput?.setForeground(true)
    }

    override fun onStop() {
        metronomeOutput?.setForeground(false)
        super.onStop()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        metronomeOutput?.dispose()
        metronomeOutput = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private var initialOpenIntent: Intent? = null
    private var initialOpenDelivered = false
    private var openedFileSink: EventChannel.EventSink? = null
    private val pendingOpenedFiles = mutableListOf<Map<String, Any>>()

    override fun onCreate(savedInstanceState: Bundle?) {
        initialOpenIntent = intent
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (!isOpenFileIntent(intent)) return
        Thread {
            val event = readOpenFileEvent(intent)
            runOnUiThread {
                val sink = openedFileSink
                if (sink != null) sink.success(event) else pendingOpenedFiles.add(event)
            }
        }.start()
    }

    private fun isOpenFileIntent(openIntent: Intent?): Boolean =
        openIntent?.action == Intent.ACTION_VIEW || openIntent?.action == Intent.ACTION_SEND

    private fun readOpenFileEvent(openIntent: Intent): Map<String, Any> {
        try {
            @Suppress("DEPRECATION")
            val streamUri = openIntent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
            val uri = openIntent.data ?: streamUri
                ?: throw IllegalArgumentException("No file URI in open intent")
            val displayName = try {
                contentResolver.query(
                    uri,
                    arrayOf(OpenableColumns.DISPLAY_NAME),
                    null,
                    null,
                    null,
                )?.use { cursor ->
                    if (cursor.moveToFirst()) cursor.getString(0) else null
                }
            } catch (_: Exception) {
                null
            } ?: uri.lastPathSegment ?: "import.txt"
            val maxBytes = 2 * 1024 * 1024
            val data = ByteArrayOutputStream()
            contentResolver.openInputStream(uri)?.use { input ->
                val buffer = ByteArray(8192)
                while (true) {
                    val count = input.read(buffer)
                    if (count < 0) break
                    if (data.size() + count > maxBytes) {
                        throw IllegalArgumentException("Text import exceeds 2 MiB")
                    }
                    data.write(buffer, 0, count)
                }
            } ?: throw IllegalArgumentException("Cannot read opened file")
            return mapOf("name" to displayName, "bytes" to data.toByteArray())
        } catch (e: Exception) {
            return mapOf("error" to (e.localizedMessage ?: "Cannot read opened file"))
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        metronomeOutput = MetronomeOutput(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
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

                "getInitialOpenFile" -> {
                    val launch = initialOpenIntent
                    if (initialOpenDelivered || !isOpenFileIntent(launch)) {
                        result.success(null)
                    } else {
                        initialOpenDelivered = true
                        Thread {
                            val event = readOpenFileEvent(launch!!)
                            runOnUiThread { result.success(event) }
                        }.start()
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

                "decodeAudioFile", "decodeMetronomeSound" -> {
                    val path = call.argument<String>("path")
                    if (path.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "Audio file path is required", null)
                        return@setMethodCallHandler
                    }
                    val mainHandler = Handler(Looper.getMainLooper())
                    Thread {
                        try {
                            val decoded = decodeAudioFileToMonoPcm16(
                                path, soundClip = call.method == "decodeMetronomeSound",
                            )
                            mainHandler.post {
                                result.success(
                                    mapOf(
                                        "sampleRate" to decoded.first,
                                        "pcm16Bytes" to decoded.second,
                                    ),
                                )
                            }
                        } catch (e: Exception) {
                            mainHandler.post {
                                result.error(
                                    "DECODE_ERROR",
                                    e.localizedMessage ?: "Failed to decode audio file",
                                    null,
                                )
                            }
                        }
                    }.start()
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

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "de.moekadu.tuner/opened_file",
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    openedFileSink = events
                    if (events != null) {
                        for (event in pendingOpenedFiles) events.success(event)
                        pendingOpenedFiles.clear()
                    }
                }

                override fun onCancel(arguments: Any?) {
                    openedFileSink = null
                }
            },
        )
    }

    private fun decodeAudioFileToMonoPcm16(path: String, soundClip: Boolean): Pair<Int, ByteArray> {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        try {
            if (soundClip && path.startsWith("content://")) {
                extractor.setDataSource(this, Uri.parse(path), null)
            } else {
                extractor.setDataSource(path)
            }
            var trackIndex = -1
            var trackFormat: MediaFormat? = null
            for (i in 0 until extractor.trackCount) {
                val fmt = extractor.getTrackFormat(i)
                val mime = fmt.getString(MediaFormat.KEY_MIME) ?: ""
                if (mime.startsWith("audio/")) {
                    trackIndex = i
                    trackFormat = fmt
                    break
                }
            }
            if (trackIndex < 0 || trackFormat == null) {
                throw IllegalArgumentException("No audio track found in file")
            }
            val mime = trackFormat.getString(MediaFormat.KEY_MIME)
                ?: throw IllegalArgumentException("Missing audio MIME type")
            extractor.selectTrack(trackIndex)

            var outSampleRate = if (trackFormat.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
                trackFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            } else {
                44100
            }
            var outChannels = if (trackFormat.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
                trackFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT).coerceAtLeast(1)
            } else {
                1
            }
            var pcmEncoding = AudioFormat.ENCODING_PCM_16BIT

            codec = MediaCodec.createDecoderByType(mime)
            codec.configure(trackFormat, null, null, 0)
            codec.start()

            val info = MediaCodec.BufferInfo()
            val outStream = ByteArrayOutputStream()
            val maxPcmBytes = 128 * 1024 * 1024
            var inputDone = false
            var outputDone = false
            val timeoutUs = 10_000L

            while (!outputDone && outStream.size() < maxPcmBytes) {
                if (!inputDone) {
                    val inIdx = codec.dequeueInputBuffer(timeoutUs)
                    if (inIdx >= 0) {
                        val inBuf = codec.getInputBuffer(inIdx)
                        if (inBuf != null) {
                            val sampleSize = extractor.readSampleData(inBuf, 0)
                            if (sampleSize < 0) {
                                codec.queueInputBuffer(
                                    inIdx,
                                    0,
                                    0,
                                    0L,
                                    MediaCodec.BUFFER_FLAG_END_OF_STREAM,
                                )
                                inputDone = true
                            } else {
                                codec.queueInputBuffer(
                                    inIdx,
                                    0,
                                    sampleSize,
                                    extractor.sampleTime,
                                    0,
                                )
                                extractor.advance()
                            }
                        }
                    }
                }

                val outIdx = codec.dequeueOutputBuffer(info, timeoutUs)
                when {
                    outIdx == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        val fmt = codec.outputFormat
                        if (fmt.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
                            outSampleRate = fmt.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                        }
                        if (fmt.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
                            outChannels = fmt.getInteger(MediaFormat.KEY_CHANNEL_COUNT).coerceAtLeast(1)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                            fmt.containsKey(MediaFormat.KEY_PCM_ENCODING)
                        ) {
                            pcmEncoding = fmt.getInteger(MediaFormat.KEY_PCM_ENCODING)
                        }
                    }

                    outIdx >= 0 -> {
                        val outBuf = codec.getOutputBuffer(outIdx)
                        if (outBuf != null && info.size > 0) {
                            outBuf.position(info.offset)
                            outBuf.limit(info.offset + info.size)
                            val chunk = ByteArray(info.size)
                            outBuf.get(chunk)
                            appendMonoPcm16(
                                chunk = chunk,
                                channels = outChannels,
                                encoding = pcmEncoding,
                                out = outStream,
                            )
                            if (outStream.size() > maxPcmBytes) {
                                throw IllegalArgumentException("Decoded PCM exceeds 128 MiB")
                            }
                            // Keep the first extra frame so Dart can tell exactly
                            // five seconds apart from a truncated longer file.
                            if (soundClip && outStream.size() > 5L * outSampleRate * 2) {
                                outputDone = true
                            }
                        }
                        codec.releaseOutputBuffer(outIdx, false)
                        if ((info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                            outputDone = true
                        }
                    }
                }
            }
            if (!outputDone) {
                throw IllegalArgumentException("Decoded PCM exceeds 128 MiB")
            }
            return Pair(outSampleRate, outStream.toByteArray())
        } finally {
            try {
                codec?.stop()
            } catch (_: Exception) {}
            try {
                codec?.release()
            } catch (_: Exception) {}
            try {
                extractor.release()
            } catch (_: Exception) {}
        }
    }

    private fun appendMonoPcm16(
        chunk: ByteArray,
        channels: Int,
        encoding: Int,
        out: ByteArrayOutputStream,
    ) {
        if (encoding == AudioFormat.ENCODING_PCM_FLOAT) {
            val floatBuf = ByteBuffer.wrap(chunk).order(ByteOrder.LITTLE_ENDIAN).asFloatBuffer()
            val frameCount = floatBuf.remaining() / channels
            val outBytes = ByteArray(frameCount * 2)
            val outShort = ByteBuffer.wrap(outBytes).order(ByteOrder.LITTLE_ENDIAN)
            for (f in 0 until frameCount) {
                var sum = 0f
                for (c in 0 until channels) {
                    sum += floatBuf.get()
                }
                val s = ((sum / channels).coerceIn(-1f, 1f) * 32767f).roundToInt().toShort()
                outShort.putShort(s)
            }
            out.write(outBytes)
            return
        }

        val shortBuf = ByteBuffer.wrap(chunk).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer()
        if (channels == 1) {
            out.write(chunk)
            return
        }
        val frameCount = shortBuf.remaining() / channels
        val outBytes = ByteArray(frameCount * 2)
        val outShort = ByteBuffer.wrap(outBytes).order(ByteOrder.LITTLE_ENDIAN)
        for (f in 0 until frameCount) {
            var sum = 0
            for (c in 0 until channels) {
                sum += shortBuf.get().toInt()
            }
            outShort.putShort((sum / channels).coerceIn(-32768, 32767).toShort())
        }
        out.write(outBytes)
    }
}
