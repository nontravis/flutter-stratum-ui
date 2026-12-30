package dev.stratum.stratum_ui

import android.app.Activity
import android.graphics.Color
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Sets the window's navigation bar color to match the navigation icons that
 * `setLightIcons` on `stratum_ui/navigation_bar` names: opaque black for light
 * icons, opaque white for dark ones.
 *
 * Only on Android 15 or later, in an app that targets API 35 or later: there
 * the engine sends no bar color, and below either bound it sends its own.
 */
internal class StratumNavigationBar(
    messenger: BinaryMessenger,
    private val sdkInt: Int,
) {
    private val channel = MethodChannel(messenger, CHANNEL)
    private var color: Int? = null

    /** The activity whose window takes the color; each one set gets the last pick. */
    var activity: Activity? = null
        set(value) {
            field = value
            applyColor()
        }

    init {
        channel.setMethodCallHandler { call, result ->
            val lightIcons = call.arguments as? Boolean
            if (call.method == "setLightIcons" && lightIcons != null) {
                color = if (lightIcons) Color.BLACK else Color.WHITE
                applyColor()
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    /** Stops answering the channel. */
    fun dispose() = channel.setMethodCallHandler(null)

    private fun applyColor() {
        val color = color ?: return
        val activity = activity ?: return
        if (sdkInt < Build.VERSION_CODES.VANILLA_ICE_CREAM) return
        if (activity.applicationInfo.targetSdkVersion < Build.VERSION_CODES.VANILLA_ICE_CREAM) return
        // WORKAROUND: One UI picks the button colors from the window's navigation
        // bar color, which Flutter 3.50 stopped sending on Android 15 and later;
        // remove when Flutter sends it again or One UI follows the light
        // navigation bar appearance.
        @Suppress("DEPRECATION")
        activity.window.navigationBarColor = color
    }

    private companion object {
        const val CHANNEL = "stratum_ui/navigation_bar"
    }
}
