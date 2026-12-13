// SPDX-License-Identifier: GPL-3.0-only
package com.nox.nox_iptv

import android.app.Activity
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
        if (call.method != "caps") return result.notImplemented()
        try {
            result.success(caps())
        } catch (e: Exception) {
            result.success(emptyMap<String, Any>())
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
        )
    }
}
