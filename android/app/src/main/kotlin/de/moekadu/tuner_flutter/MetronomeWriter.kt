package de.moekadu.tuner_flutter

/** One AudioTrack, one serial PCM producer. Activity.onStop may interrupt
 * the producer from the main thread, even halfway through a blocking write. */
internal abstract class MetronomeWriter(private val sampleRate: Int) {
    private var writing = false
    private var closed = false
    private var framesWritten = 0L
    @Volatile var queuedMs = 0
        private set

    protected abstract fun writeFrames(pcm: FloatArray, offset: Int): Int
    protected abstract fun playbackHead(): Int
    protected abstract fun interrupt()
    protected abstract fun release()

    /** A null result means the lifecycle cancelled this block. */
    fun write(pcm: FloatArray): Long? {
        synchronized(this) {
            if (closed) return null
            check(!writing)
            writing = true
        }
        try {
            var offset = 0
            while (offset < pcm.size) {
                // pause() must be able to interrupt this call without waiting for us.
                val written = writeFrames(pcm, offset)
                synchronized(this) {
                    if (closed) return null
                    check(written > 0) { "PCM write failed ($written)" }
                    offset += written
                }
            }
            synchronized(this) {
                if (closed) return null
                framesWritten += offset
                // Android exposes the position as an unsigned 32-bit frame count.
                val queued = (framesWritten - playbackHead().toLong()) and 0xffffffffL
                queuedMs = (queued * 1000 / sampleRate).toInt()
                return framesWritten - queued
            }
        } finally {
            synchronized(this) {
                writing = false
                if (closed) release()
            }
        }
    }

    @Synchronized
    fun close() {
        if (closed) return
        closed = true
        queuedMs = 0
        try {
            interrupt()
        } finally {
            // The last user releases the native pointer, exactly once.
            if (!writing) release()
        }
    }
}
