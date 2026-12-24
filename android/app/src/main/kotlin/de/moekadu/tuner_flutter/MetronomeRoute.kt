package de.moekadu.tuner_flutter

import android.media.AudioDeviceInfo

/** Keep the last selected sink even across an interruption. Android may
 * remove it while the AudioTrack is already closed for a phone call. */
internal class MetronomeRoute {
    private var selected: Int? = null

    fun routed(id: Int, type: Int): Boolean {
        val wasPrivate = selected != null
        selected = when (type) {
            AudioDeviceInfo.TYPE_WIRED_HEADPHONES, AudioDeviceInfo.TYPE_WIRED_HEADSET,
            AudioDeviceInfo.TYPE_BLUETOOTH_A2DP, AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
            AudioDeviceInfo.TYPE_USB_HEADSET, AudioDeviceInfo.TYPE_USB_DEVICE,
            AudioDeviceInfo.TYPE_BLE_HEADSET, AudioDeviceInfo.TYPE_BLE_SPEAKER,
            AudioDeviceInfo.TYPE_BLE_BROADCAST, AudioDeviceInfo.TYPE_HEARING_AID -> id
            else -> null
        }
        return wasPrivate && selected == null
    }

    fun removed(id: Int) = selected == id
}
