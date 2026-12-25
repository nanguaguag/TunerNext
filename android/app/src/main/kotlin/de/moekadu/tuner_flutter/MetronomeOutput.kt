package de.moekadu.tuner_flutter

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioRouting
import android.media.AudioTrack
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

/** PCM sink only. Dart schedules and mixes every note on a separate isolate. */
class MetronomeOutput(context: Context, messenger: BinaryMessenger) {
    private val transport = MetronomeTransport(context, messenger, this)
    private val vibrator = MetronomeVibrator(context)
    private val main = Handler(Looper.getMainLooper())
    @Volatile var foreground = false
        private set
    private var background = false
    private var disposed = false
    private val routing = AudioRouting.OnRoutingChangedListener { source ->
        val selected = synchronized(this) {
            if (source !== writer?.track || !background) return@OnRoutingChangedListener
            source.routedDevice
        }
        if (selected != null) transport.service?.onRouted(selected)
    }
    @Volatile private var writer: TrackWriter? = null
    private var interrupted = false
    private val channel = MethodChannel(
        messenger, "de.moekadu.tuner/metronome", StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue()
    )

    init {
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "open" -> {
                        open(call.arguments as Int)
                        result.success(null)
                    }
                    "write" -> result.success(write(call.arguments))
                    "info" -> result.success(mapOf(
                        "vibrator" to vibrator.supported,
                        "queuedMs" to (writer?.queuedMs ?: 0),
                        "audioApi" to "AudioTrack",
                        "version" to context.packageManager.getPackageInfo(context.packageName, 0).versionName
                    ))
                    "close" -> {
                        close()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                close()
                result.error("metronome_audio", error.message, null)
            }
        }
    }

    // A delayed open from a starting isolate must not restart audio after onStop.
    @Synchronized
    fun setForeground(visible: Boolean) {
        foreground = visible
        if (!visible && !background && writer != null) {
            interrupted = true
            close()
        }
    }

    @Synchronized
    fun allowBackground(enabled: Boolean) {
        background = enabled
        if (!enabled) {
            vibrator.cancel()
            writer?.track?.setVolume(0f)
        }
    }

    @Synchronized
    private fun open(rate: Int) {
        check(!disposed && (foreground || background)) { "Activity stopped" }
        close()
        val channelMask = AudioFormat.CHANNEL_OUT_MONO
        val encoding = AudioFormat.ENCODING_PCM_FLOAT
        val minimum = AudioTrack.getMinBufferSize(rate, channelMask, encoding)
        require(minimum > 0) { "Unsupported PCM format" }
        val output = AudioTrack.Builder()
            .setAudioAttributes(AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
            .setAudioFormat(AudioFormat.Builder().setSampleRate(rate)
                .setChannelMask(channelMask).setEncoding(encoding).build())
            .setBufferSizeInBytes(maxOf(minimum, rate * 4 * 60 / 1000))
            .setTransferMode(AudioTrack.MODE_STREAM)
            .build()
        interrupted = false
        writer = TrackWriter(output)
        output.addOnRoutingChangedListener(routing, main)
        output.play()
    }

    private fun write(data: Any?): Long? {
        val output = synchronized(this) {
            // onStop can also arrive between two method calls.
            if (interrupted) return null
            val current = checkNotNull(writer)
            if (data is List<*>) {
                if (data[1] == true) vibrator.cancel()
                vibrator.enqueue(current.track, data[2] as List<*>)
            }
            current
        }
        return output.write((if (data is List<*>) data[0] else data) as FloatArray)
    }

    @Synchronized
    private fun close() {
        val output = writer ?: return
        writer = null
        try {
            vibrator.cancel()
        } finally {
            output.close()
        }
    }

    private inner class TrackWriter(val track: AudioTrack) : MetronomeWriter(track.sampleRate) {
        private var firstBlock = true

        override fun writeFrames(pcm: FloatArray, offset: Int): Int =
            track.write(pcm, offset, pcm.size - offset, AudioTrack.WRITE_BLOCKING)

        override fun playbackHead(): Int {
            if (firstBlock) {
                firstBlock = false
                main.post { routing.onRoutingChanged(track) }
            }
            return track.playbackHeadPosition
        }

        override fun interrupt() {
            track.removeOnRoutingChangedListener(routing)
            if (track.state == AudioTrack.STATE_INITIALIZED) {
                track.pause()
                track.flush()
            }
        }

        override fun release() = track.release()
    }

    @Synchronized
    fun dispose() {
        disposed = true
        transport.dispose()
        channel.setMethodCallHandler(null)
        setForeground(false)
    }
}
