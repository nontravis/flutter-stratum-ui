package dev.stratum.stratum_ui

import android.content.ComponentCallbacks
import android.content.Context
import android.content.res.Configuration
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Reports on `stratum_ui/hardware_keyboard` whether a hardware keyboard is
 * in use: `isKeyboardConnected` answers it, and `keyboardConnected` sends
 * each change.
 *
 * Follows the configuration of the application context, which gets the
 * same changes an activity gets, so the plugin needs no activity. An
 * emulator can report a keyboard that is not there.
 */
internal class StratumKeyboardProbe(
    messenger: BinaryMessenger,
    private val context: Context,
) {
    private val channel = MethodChannel(messenger, CHANNEL)
    private var isConnected = hasHardwareKeyboard(context.resources.configuration)

    private val callbacks =
        object : ComponentCallbacks {
            override fun onConfigurationChanged(newConfig: Configuration) = takeConfiguration(newConfig)

            @Deprecated("Deprecated in Java")
            override fun onLowMemory() = Unit
        }

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "isKeyboardConnected") {
                result.success(hasHardwareKeyboard(context.resources.configuration))
            } else {
                result.notImplemented()
            }
        }
        context.registerComponentCallbacks(callbacks)
    }

    /** Sends `keyboardConnected` when [configuration] changes whether a keyboard is in use. */
    fun takeConfiguration(configuration: Configuration) {
        val isNowConnected = hasHardwareKeyboard(configuration)
        if (isNowConnected == isConnected) return
        isConnected = isNowConnected
        channel.invokeMethod("keyboardConnected", isNowConnected)
    }

    /** Stops following the configuration and answering the channel. */
    fun dispose() {
        context.unregisterComponentCallbacks(callbacks)
        channel.setMethodCallHandler(null)
    }

    companion object {
        const val CHANNEL = "stratum_ui/hardware_keyboard"

        /** Whether [configuration] holds a QWERTY hardware keyboard that is not hidden. */
        fun hasHardwareKeyboard(configuration: Configuration): Boolean =
            hasHardwareKeyboard(configuration.keyboard, configuration.hardKeyboardHidden)

        /** Whether [keyboard] and [hardKeyboardHidden], as [Configuration] holds them, show a keyboard in use. */
        fun hasHardwareKeyboard(
            keyboard: Int,
            hardKeyboardHidden: Int,
        ): Boolean =
            keyboard == Configuration.KEYBOARD_QWERTY &&
                hardKeyboardHidden == Configuration.HARDKEYBOARDHIDDEN_NO
    }
}
