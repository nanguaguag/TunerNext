package de.moekadu.tuner_flutter

import java.util.concurrent.CountDownLatch
import java.util.concurrent.FutureTask
import java.util.concurrent.TimeUnit
import org.junit.Assert.*
import org.junit.Test

class MetronomeWriterTest {
    private open class Sink : MetronomeWriter(48000) {
        val offsets = mutableListOf<Int>()
        var reads = 0
        var pauses = 0
        var releases = 0
        override fun writeFrames(pcm: FloatArray, offset: Int): Int {
            offsets.add(offset)
            return minOf(pcm.size - offset, 512)
        }
        override fun playbackHead(): Int {
            check(releases == 0)
            reads++
            return 240
        }
        override fun interrupt() { pauses++ }
        override fun release() { releases++ }
    }

    @Test fun stoppingDuringBlockingWriteDefersReleaseAndSkipsHeadAndRemainder() {
        for (accepted in listOf(0, 480, 960)) {
            val started = CountDownLatch(1)
            val resume = CountDownLatch(1)
            val sink = object : Sink() {
                override fun writeFrames(pcm: FloatArray, offset: Int): Int {
                    offsets.add(offset)
                    started.countDown()
                    check(resume.await(5, TimeUnit.SECONDS))
                    check(releases == 0)
                    return accepted
                }
            }
            val job = FutureTask { sink.write(FloatArray(960)) }
            Thread(job).start()
            try {
                assertTrue(started.await(5, TimeUnit.SECONDS))
                sink.close()
                sink.close()
                assertEquals(1, sink.pauses)
                assertEquals(0, sink.releases)
            } finally {
                resume.countDown()
            }
            assertNull(job.get(5, TimeUnit.SECONDS))
            assertEquals(listOf(0), sink.offsets)
            assertEquals(0, sink.reads)
            assertEquals(0, sink.queuedMs)
            assertEquals(1, sink.releases)
        }
    }

    @Test fun shortWritesCountOnlyOnceAndClosedTrackCannotBeReused() {
        val sink = Sink()
        assertEquals(240L, sink.write(FloatArray(960)))
        assertEquals(15, sink.queuedMs)
        sink.close()
        assertNull(sink.write(FloatArray(960)))
        sink.close()
        assertEquals(0, sink.queuedMs)
        assertEquals(listOf(0, 512), sink.offsets)
        assertEquals(1, sink.reads)
        assertEquals(1, sink.pauses)
        assertEquals(1, sink.releases)
    }

    @Test fun playbackPositionAndQueueStayContinuousAcrossUnsignedHeadWrap() {
        // Simulate just over 2^32 frames without waiting 25 hours or allocating
        // a day of PCM. AudioTrack exposes only the low 32 bits as a signed Int.
        val block = FloatArray(1 shl 16)
        val queuedFrames = 960
        val sink = object : Sink() {
            var accepted = 0L
            override fun writeFrames(pcm: FloatArray, offset: Int): Int {
                accepted += pcm.size - offset
                return pcm.size - offset
            }
            override fun playbackHead() = (accepted - queuedFrames).toInt()
        }
        val blocksUntilWrap = (1L shl 32) / block.size
        for (i in 1L..(blocksUntilWrap + 1)) {
            assertEquals(i * block.size - queuedFrames, sink.write(block))
            assertEquals(20, sink.queuedMs)
        }
        sink.close()
        assertEquals(0, sink.queuedMs)
        assertEquals(1, sink.releases)
    }

    @Test fun activeOutputErrorsStillFailTheWriteAndAllowCleanup() {
        for (error in listOf(0, -6)) {
            val sink = object : Sink() {
                override fun writeFrames(pcm: FloatArray, offset: Int) = error
            }
            val failure = assertThrows(IllegalStateException::class.java) {
                sink.write(FloatArray(960))
            }
            assertEquals("PCM write failed ($error)", failure.message)
            sink.close()
            assertEquals(0, sink.reads)
            assertEquals(1, sink.releases)
        }
    }
}
