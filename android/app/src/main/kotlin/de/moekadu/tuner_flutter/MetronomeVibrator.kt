package de.moekadu.tuner_flutter

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioTrack
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

/** Short-range scheduling only. The PCM writer supplies absolute target frames.
 * Re-read the head after a delayed write, underrun or initial buffer fill. */
class MetronomeVibrator(context: Context) {
    private val device = if (Build.VERSION.SDK_INT >= 31) {
        context.getSystemService(VibratorManager::class.java)?.defaultVibrator
    } else {
        @Suppress("DEPRECATION")
        context.getSystemService(Vibrator::class.java)
    }
    val supported = device?.hasVibrator() == true
    private val handler = Handler(Looper.getMainLooper())
    private val media = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build()
    private var earliest = 0L
    private var generation = 0

    @Synchronized
    fun cancel() {
        ++generation
        handler.removeCallbacksAndMessages(null)
        if (earliest > SystemClock.elapsedRealtime()) device?.cancel()
        earliest = 0
    }

    @Synchronized
    fun enqueue(track: AudioTrack, values: List<*>) {
        if (!supported) return
        val token = generation
        for (i in values.indices step 3) {
            val frame = (values[i] as Number).toLong()
            val duration = (values[i + 1] as Number).toLong()
            val amplitude = values[i + 2] as Int
            handler.post { checkHead(token, track, frame, duration, amplitude) }
        }
    }

    @Synchronized
    private fun checkHead(token: Int, track: AudioTrack, frame: Long, ms: Long, amplitude: Int) {
        if (token != generation) return
        // Signed difference remains unambiguous within the small dispatch
        // window even when AudioTrack's unsigned 32-bit head wraps.
        val head = track.playbackHeadPosition
        val left = frame.toInt() - head
        if (left > 0 || (frame == 0L && head == 0)) {
            handler.postDelayed({ checkHead(token, track, frame, ms, amplitude) },
                (left * 1000L / track.sampleRate).coerceIn(1, 20))
            return
        }
        val now = SystemClock.elapsedRealtime()
        if (now < earliest || left < -track.sampleRate / 10) return
        val vibrator = device ?: return
        earliest = now + ms * 6 / 5
        if (Build.VERSION.SDK_INT >= 26) {
            val effect = VibrationEffect.createOneShot(ms, amplitude)
            if (Build.VERSION.SDK_INT >= 33) {
                vibrator.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_MEDIA))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(effect, media)
            }
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(ms, media)
        }
    }
}
