// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv

import android.app.Activity
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.MediaCodecInfo
import android.media.MediaCodecList
import android.os.Build
import android.view.Display
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Vesper GM: vad boxen kan avkoda och visa (MethodChannel "vespergm/codecs", Dart `GmVod.caps`).
 * Används för att välja den bästa versionen av en film som boxen kan spela.
 */
class GmCodecs(private val activity: Activity) {
    fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "route") {
            return result.success(runCatching { route() }.getOrDefault(""))
        }
        if (call.method != "caps") return result.notImplemented()
        try {
            result.success(caps())
        } catch (e: Exception) {
            result.success(emptyMap<String, Any>())
        }
    }

    /** Vart filmljud går just nu ("Bluetooth", "HDMI"); "" = okänt. Kan ändras mitt i en film. */
    private fun route(): String {
        val am = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val types = if (Build.VERSION.SDK_INT >= 33) {
            am.getAudioDevicesForAttributes(
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MOVIE).build()
            ).map { it.type }
        } else {
            am.getDevices(AudioManager.GET_DEVICES_OUTPUTS).map { it.type }
        }
        return when {
            types.any {
                it == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP || it == AudioDeviceInfo.TYPE_BLE_HEADSET ||
                    it == AudioDeviceInfo.TYPE_BLE_SPEAKER || it == AudioDeviceInfo.TYPE_HEARING_AID
            } -> "Bluetooth"
            types.any {
                it == AudioDeviceInfo.TYPE_HDMI || it == AudioDeviceInfo.TYPE_HDMI_ARC ||
                    it == AudioDeviceInfo.TYPE_HDMI_EARC
            } -> "HDMI"
            else -> ""
        }
    }

    private fun decoders(mime: String): List<MediaCodecInfo.CodecCapabilities> =
        MediaCodecList(MediaCodecList.ALL_CODECS).codecInfos
            .filter { !it.isEncoder && it.supportedTypes.any { t -> t.equals(mime, true) } }
            // Mjukvaruavkodare räknas inte: de orkar inte 4K på en TV-box
            .filter { Build.VERSION.SDK_INT < 29 || it.isHardwareAccelerated }
            .mapNotNull { runCatching { it.getCapabilitiesForType(mime) }.getOrNull() }

    private fun size(caps: List<MediaCodecInfo.CodecCapabilities>, w: Int, h: Int) =
        caps.any { it.videoCapabilities?.isSizeSupported(w, h) == true }

    /** Vad HDMI-utgången tar emot: Dolby orört, och hur många kanaler okomprimerat ljud får ha. */
    private fun sound(): Map<String, Any> {
        val am = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val hdmi = am.getDevices(AudioManager.GET_DEVICES_OUTPUTS).filter {
            it.type == AudioDeviceInfo.TYPE_HDMI || it.type == AudioDeviceInfo.TYPE_HDMI_ARC ||
                it.type == AudioDeviceInfo.TYPE_HDMI_EARC
        }
        if (hdmi.isEmpty()) return emptyMap()
        val enc = hdmi.flatMap { it.encodings.toList() }.toSet()
        var pcm = 2
        if (Build.VERSION.SDK_INT >= 31) {
            for (p in hdmi.flatMap { it.audioProfiles }) {
                if (p.format != AudioFormat.ENCODING_PCM_16BIT) continue
                pcm = maxOf(pcm, p.channelMasks.maxOfOrNull { Integer.bitCount(it) } ?: 0)
            }
        }
        return mapOf(
            "hdmiAc3" to (AudioFormat.ENCODING_AC3 in enc),
            "hdmiEac3" to (AudioFormat.ENCODING_E_AC3 in enc),
            "hdmiAtmos" to (AudioFormat.ENCODING_E_AC3_JOC in enc),
            "hdmiPcm" to pcm,
        )
    }

    private fun caps(): Map<String, Any> {
        val hevc = decoders("video/hevc")
        val av1 = decoders("video/av01")
        val dv = decoders("video/dolby-vision")
        val main10 = hevc.any { c ->
            c.profileLevels.any {
                it.profile == MediaCodecInfo.CodecProfileLevel.HEVCProfileMain10 ||
                    it.profile == MediaCodecInfo.CodecProfileLevel.HEVCProfileMain10HDR10
            }
        }
        @Suppress("DEPRECATION")
        val display: Display? =
            if (Build.VERSION.SDK_INT >= 30) activity.display else activity.windowManager.defaultDisplay
        @Suppress("DEPRECATION")
        val hdr = display?.hdrCapabilities?.supportedHdrTypes?.toList() ?: emptyList()
        val mode = display?.supportedModes?.maxByOrNull { it.physicalWidth * it.physicalHeight }
        return mapOf(
            "hevc" to hevc.isNotEmpty(),
            "hevc4k" to size(hevc, 3840, 2160),
            "hevc8k" to size(hevc, 7680, 4320),
            "hevc10" to main10,
            "av1" to av1.isNotEmpty(),
            "av14k" to size(av1, 3840, 2160),
            "dolbyVision" to dv.isNotEmpty(),
            "displayDv" to hdr.contains(Display.HdrCapabilities.HDR_TYPE_DOLBY_VISION),
            "hdr10" to hdr.contains(Display.HdrCapabilities.HDR_TYPE_HDR10),
            "hlg" to hdr.contains(Display.HdrCapabilities.HDR_TYPE_HLG),
            "displayWidth" to (mode?.physicalWidth ?: 0),
            "displayHeight" to (mode?.physicalHeight ?: 0),
        ) + (runCatching { sound() }.getOrNull() ?: emptyMap())
    }
}
