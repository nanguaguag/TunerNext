package de.moekadu.tuner_flutter

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioAttributes
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Main thread only. One engine owns both the score and the transport.
 * A cold notification intent must never start a new engine or a second writer. */
class MetronomeTransport(
    private val context: Context,
    messenger: BinaryMessenger,
    val output: MetronomeOutput,
) {
    private val channel = MethodChannel(messenger, "de.moekadu.tuner/transport")
    var title = ""
        private set
    var bpm = ""
        private set
    var labels = emptyMap<String, String>()
        private set
    var generation = 0
        private set
    private var pending: MethodChannel.Result? = null
    var service: MetronomeService? = null

    init {
        channel.setMethodCallHandler { call, reply ->
            when (call.method) {
                "begin", "metadata" -> {
                    title = call.argument<String>("title")!!
                    bpm = call.argument<String>("bpm")!!
                    labels = listOf("play", "pause", "stop").associateWith { call.argument<String>(it)!! }
                    if (call.method == "begin") {
                        generation = call.argument<Int>("id")!!
                        begin(reply)
                    } else {
                        service?.refresh()
                        reply.success(null)
                    }
                }
                "source", "translations" -> {
                    val url = if (call.method == "source") "https://codeberg.org/thetwom/metronome"
                        else "https://translate.codeberg.org/projects/metronome"
                    try {
                        context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                        reply.success(true)
                    } catch (_: android.content.ActivityNotFoundException) {
                        reply.success(false)
                    }
                }
                "end" -> {
                    release()
                    reply.success(null)
                }
                else -> reply.notImplemented()
            }
        }
    }

    private fun begin(reply: MethodChannel.Result) {
        pending?.success(false)
        pending = reply
        val live = service
        if (live != null) {
            connected(live)
            return
        }
        if (!output.foreground) {
            complete(false)
            return
        }
        // Only a visible activity initiates a fresh service. On a remote
        // resume the session is still alive and promotes itself directly.
        waiting?.release()
        waiting = this
        try {
            checkNotNull(context.startService(Intent(context, MetronomeService::class.java)))
        } catch (_: RuntimeException) {
            release()
        }
    }

    fun connected(player: MetronomeService) {
        service = player
        val started = player.startPlaying()
        complete(started)
        if (!started) release()
    }

    private fun complete(ok: Boolean) {
        pending?.success(ok)
        pending = null
    }

    fun command(name: String) = channel.invokeMethod(name, generation)

    fun release() {
        if (waiting === this) waiting = null
        complete(false)
        service?.finishSession()
    }

    fun dispose() {
        release()
        channel.setMethodCallHandler(null)
    }

    companion object {
        private var waiting: MetronomeTransport? = null
        fun takePending() = waiting.also { waiting = null }
    }
}

class MetronomeService : Service() {
    private companion object {
        const val CHANNEL = "metronome.playback"
        const val ID = 5851
        const val PAUSE = "pause"
        const val PLAY = "play"
        const val STOP = "stop"
    }

    private val handler = Handler(Looper.getMainLooper())
    private val manager by lazy { getSystemService(NotificationManager::class.java) }
    private val audio by lazy { getSystemService(AudioManager::class.java) }
    private val wake by lazy {
        getSystemService(PowerManager::class.java).newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK, "$packageName:Metronome"
        ).apply { setReferenceCounted(false) }
    }
    private lateinit var session: MediaSession
    private lateinit var activity: PendingIntent
    private var owner: MetronomeTransport? = null
    private var playing = false
    private var interrupted = false
    private var focused = false
    private var registered = false
    private val expire = Runnable { stopPlayback() }
    private var route = MetronomeRoute()
    private val devices = object : AudioDeviceCallback() {
        override fun onAudioDevicesRemoved(removed: Array<out AudioDeviceInfo>) {
            if (removed.any { it.isSink && route.removed(it.id) }) stopPlayback()
        }
    }
    private val noisy = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == AudioManager.ACTION_AUDIO_BECOMING_NOISY) stopPlayback()
        }
    }

    private val focus = AudioManager.OnAudioFocusChangeListener { change ->
        if (focused) when (change) {
            AudioManager.AUDIOFOCUS_LOSS -> stopPlayback()
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT,
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> pausePlayback(transient = true)
            AudioManager.AUDIOFOCUS_GAIN -> if (interrupted) resumePlayback()
        }
    }

    private val request by lazy {
        if (Build.VERSION.SDK_INT >= 26) {
            AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                .setWillPauseWhenDucked(true)
                .setOnAudioFocusChangeListener(focus, handler)
                .build()
        } else null
    }

    private fun obtainFocus(): Boolean {
        if (focused) return true
        val status = if (Build.VERSION.SDK_INT >= 26) {
            audio.requestAudioFocus(request!!)
        } else {
            @Suppress("DEPRECATION")
            audio.requestAudioFocus(focus, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN)
        }
        focused = status == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        return focused
    }

    private fun abandonFocus() {
        if (!focused) return
        focused = false
        if (Build.VERSION.SDK_INT >= 26) {
            audio.abandonAudioFocusRequest(request!!)
        } else {
            @Suppress("DEPRECATION")
            audio.abandonAudioFocus(focus)
        }
    }

    override fun onBind(intent: Intent?) = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val pending = if (intent?.action == null) MetronomeTransport.takePending() else null
        if (pending != null) {
            if (owner != null && owner !== pending) stopPlayback()
            if (owner == null) {
                owner = pending
                createSession()
            }
            pending.connected(this)
        } else if (owner == null) {
            stopSelf(startId)
        } else if (intent?.getIntExtra("id", -1) == owner?.generation) {
            when (intent?.action) {
                PAUSE -> pausePlayback()
                PLAY -> resumePlayback()
                STOP -> stopPlayback()
            }
        }
        return START_NOT_STICKY
    }

    private fun createSession() {
        activity = PendingIntent.getActivity(this, 1,
            Intent(this, MainActivity::class.java).addFlags(
                Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            ), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        session = MediaSession(this, "Metronome").apply {
            setSessionActivity(activity)
            setCallback(object : MediaSession.Callback() {
                override fun onPlay() = resumePlayback()
                override fun onPause() = pausePlayback()
                override fun onStop() = stopPlayback()
            }, handler)
            isActive = true
        }
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, owner!!.title, NotificationManager.IMPORTANCE_LOW)
                    .apply { setShowBadge(false) }
            )
        }
        ContextCompat.registerReceiver(this, noisy,
            IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY),
            ContextCompat.RECEIVER_NOT_EXPORTED)
        route = MetronomeRoute()
        audio.registerAudioDeviceCallback(devices, handler)
        registered = true
    }

    private fun action(command: String, icon: Int): Notification.Action {
        val intent = Intent(this, MetronomeService::class.java)
            .setAction(command).putExtra("id", owner!!.generation)
        val button = PendingIntent.getService(this, owner!!.generation, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        return Notification.Action.Builder(
            android.graphics.drawable.Icon.createWithResource(this, icon), owner!!.labels.getValue(command), button
        ).build()
    }

    private fun notification(): Notification {
        val transport = checkNotNull(owner)
        session.setMetadata(MediaMetadata.Builder()
            .putString(MediaMetadata.METADATA_KEY_TITLE, transport.title)
            .putString(MediaMetadata.METADATA_KEY_ARTIST, transport.bpm)
            .build())
        session.setPlaybackState(PlaybackState.Builder()
            .setActions(PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or
                PlaybackState.ACTION_PLAY_PAUSE or PlaybackState.ACTION_STOP)
            .setState(if (playing) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED,
                PlaybackState.PLAYBACK_POSITION_UNKNOWN, if (playing) 1f else 0f)
            .build())
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(this, CHANNEL)
            else {
                @Suppress("DEPRECATION")
                Notification.Builder(this)
            }
        if (Build.VERSION.SDK_INT >= 31) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.setSmallIcon(R.drawable.metro_ic_bpm)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_TRANSPORT)
            .setContentIntent(activity)
            .setContentTitle(transport.title).setContentText(transport.bpm)
            .setShowWhen(false).setOnlyAlertOnce(true).setOngoing(playing)
            .addAction(if (playing) action(PAUSE, R.drawable.metro_ic_pause)
                else action(PLAY, R.drawable.metro_play_arrow_24px))
            .addAction(action(STOP, R.drawable.metro_ic_stop))
            .setDeleteIntent(PendingIntent.getService(this, transport.generation,
                Intent(this, MetronomeService::class.java).setAction(STOP)
                    .putExtra("id", transport.generation), PendingIntent.FLAG_IMMUTABLE))
            .setStyle(Notification.MediaStyle().setMediaSession(session.sessionToken)
                .setShowActionsInCompactView(0, 1)).build()
    }

    fun refresh() {
        if (owner != null) manager.notify(ID, notification())
    }

    fun startPlaying(): Boolean {
        val transport = owner ?: return false
        handler.removeCallbacks(expire)
        interrupted = false
        playing = true
        try {
            // Promote before requesting focus, including on Android 15+.
            startForeground(ID, notification())
            if (!obtainFocus()) return false
            if (!wake.isHeld) wake.acquire()
            transport.output.allowBackground(true)
            return true
        } catch (_: RuntimeException) {
            return false
        }
    }

    private fun pausePlayback(transient: Boolean = false) {
        val transport = owner ?: return
        if (!playing && (!interrupted || transient)) return
        interrupted = transient
        playing = false
        transport.output.allowBackground(false)
        if (wake.isHeld) wake.release()
        if (!transient) {
            abandonFocus()
            stopForeground(STOP_FOREGROUND_DETACH)
        }
        refresh()
        transport.command(PAUSE)
        handler.removeCallbacks(expire)
        handler.postDelayed(expire, 10 * 60_000L)
    }

    private fun resumePlayback() {
        if (playing || owner == null) return
        if (startPlaying()) owner?.command(PLAY) else stopPlayback()
    }

    private fun stopPlayback() {
        owner?.command(STOP)
        finishSession()
    }

    fun finishSession() {
        val transport = owner ?: return
        owner = null
        transport.service = null
        transport.output.allowBackground(false)
        handler.removeCallbacks(expire)
        playing = false
        interrupted = false
        abandonFocus()
        if (wake.isHeld) wake.release()
        if (registered) {
            audio.unregisterAudioDeviceCallback(devices)
            unregisterReceiver(noisy)
        }
        registered = false
        session.isActive = false
        session.release()
        stopForeground(STOP_FOREGROUND_REMOVE)
        manager.cancel(ID)
        stopSelf()
    }

    fun onRouted(device: AudioDeviceInfo) {
        if (route.routed(device.id, device.type)) stopPlayback()
    }

    override fun onTaskRemoved(rootIntent: Intent?) = stopPlayback()

    override fun onDestroy() {
        stopPlayback()
        super.onDestroy()
    }
}
