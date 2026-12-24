package de.moekadu.tuner_flutter

import android.media.AudioDeviceInfo
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class MetronomeRouteTest {
    @Test fun bluetoothAndWiredFallbackStopBeforeSpeakerPlayback() {
        for (type in listOf(
            AudioDeviceInfo.TYPE_BLUETOOTH_A2DP, AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
            AudioDeviceInfo.TYPE_BLE_HEADSET, AudioDeviceInfo.TYPE_BLE_SPEAKER,
            AudioDeviceInfo.TYPE_BLE_BROADCAST, AudioDeviceInfo.TYPE_HEARING_AID,
            AudioDeviceInfo.TYPE_WIRED_HEADPHONES, AudioDeviceInfo.TYPE_WIRED_HEADSET,
            AudioDeviceInfo.TYPE_USB_HEADSET, AudioDeviceInfo.TYPE_USB_DEVICE
        )) {
            val route = MetronomeRoute()
            assertFalse(route.routed(2, AudioDeviceInfo.TYPE_BUILTIN_SPEAKER))
            assertFalse(route.routed(7, type))
            assertFalse(route.routed(7, type))
            assertFalse(route.removed(12))
            assertTrue(route.removed(7))
            assertTrue(route.routed(2, AudioDeviceInfo.TYPE_BUILTIN_SPEAKER))
        }
    }

    @Test fun changingHeadsetsOnlyTracksTheCurrentSinkDuringAnInterruption() {
        val route = MetronomeRoute()
        assertFalse(route.removed(12))
        assertFalse(route.routed(9, AudioDeviceInfo.TYPE_BLUETOOTH_A2DP))
        assertFalse(route.routed(12, AudioDeviceInfo.TYPE_WIRED_HEADSET))
        assertFalse(route.removed(9))
        assertTrue(route.removed(12))
    }
}
