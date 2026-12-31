@file:Suppress("DEPRECATION")

package dev.stratum.stratum_ui

import android.app.Activity
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.res.Configuration
import android.content.res.Resources
import android.content.res.TypedArray
import android.graphics.Color
import android.view.Window
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.StandardMethodCodec
import kotlin.test.Test
import org.mockito.ArgumentCaptor
import org.mockito.Mockito

internal class StratumNavigationBarTest {
    private val messenger = Mockito.mock(BinaryMessenger::class.java)

    @Test
    fun pickedIcons_setTheWindowColorTheyReadOn() {
        val plugin = plugin(sdkInt = 35)
        val window = Mockito.mock(Window::class.java)
        plugin.onAttachedToActivity(activity(window, targetSdk = 35))
        Mockito.verifyNoInteractions(window)

        pick(lightIcons = true)
        Mockito.verify(window).navigationBarColor = Color.BLACK

        pick(lightIcons = false)
        Mockito.verify(window).navigationBarColor = Color.WHITE
    }

    @Test
    fun belowAndroid15OrTargetingBelowApi35_theWindowColorIsLeftAlone() {
        for ((sdkInt, targetSdk) in listOf(34 to 35, 35 to 34)) {
            val plugin = plugin(sdkInt)
            val window = Mockito.mock(Window::class.java)
            plugin.onAttachedToActivity(activity(window, targetSdk))
            pick(lightIcons = true)
            Mockito.verifyNoInteractions(window)
            Mockito.clearInvocations(messenger)
        }
    }

    @Test
    fun aWindowThatOptsOutOfEdgeToEdge_keepsItsOwnColor() {
        for ((sdkInt, targetSdk) in listOf(35 to 35, 35 to 36, 36 to 35)) {
            val plugin = plugin(sdkInt)
            val window = Mockito.mock(Window::class.java)
            plugin.onAttachedToActivity(activity(window, targetSdk, optsOut = true))
            pick(lightIcons = true)
            Mockito.verifyNoInteractions(window)
            Mockito.clearInvocations(messenger)
        }
    }

    @Test
    fun onAndroid16TargetingApi36_theOptOutIsIgnored() {
        val plugin = plugin(sdkInt = 36)
        val window = Mockito.mock(Window::class.java)
        plugin.onAttachedToActivity(activity(window, targetSdk = 36, optsOut = true))

        pick(lightIcons = true)

        Mockito.verify(window).navigationBarColor = Color.BLACK
    }

    @Test
    fun theLastPick_isSetAgainOnEachActivityThatAttaches() {
        val plugin = plugin(sdkInt = 36)
        val first = Mockito.mock(Window::class.java)
        val second = Mockito.mock(Window::class.java)

        pick(lightIcons = true)
        plugin.onAttachedToActivity(activity(first, targetSdk = 36))
        Mockito.verify(first).navigationBarColor = Color.BLACK

        plugin.onDetachedFromActivityForConfigChanges()
        pick(lightIcons = false)
        Mockito.verifyNoMoreInteractions(first)

        plugin.onReattachedToActivityForConfigChanges(activity(second, targetSdk = 36))
        Mockito.verify(second).navigationBarColor = Color.WHITE

        plugin.onDetachedFromActivity()
        pick(lightIcons = true)
        Mockito.verifyNoMoreInteractions(second)
    }

    /** A plugin on [sdkInt], attached to an engine that talks through [messenger]. */
    private fun plugin(sdkInt: Int): StratumUiPlugin {
        val resources = Mockito.mock(Resources::class.java)
        val configuration = Mockito.mock(Configuration::class.java)
        Mockito.`when`(resources.configuration).thenReturn(configuration)
        val context = Mockito.mock(Context::class.java)
        Mockito.`when`(context.resources).thenReturn(resources)
        val binding = Mockito.mock(FlutterPlugin.FlutterPluginBinding::class.java)
        Mockito.`when`(binding.binaryMessenger).thenReturn(messenger)
        Mockito.`when`(binding.applicationContext).thenReturn(context)
        return StratumUiPlugin(sdkInt).also { it.onAttachedToEngine(binding) }
    }

    private fun activity(
        window: Window,
        targetSdk: Int,
        optsOut: Boolean = false,
    ): ActivityPluginBinding {
        val info = Mockito.mock(ApplicationInfo::class.java)
        info.targetSdkVersion = targetSdk
        val activity = Mockito.mock(Activity::class.java)
        Mockito.`when`(activity.applicationInfo).thenReturn(info)
        Mockito.`when`(activity.window).thenReturn(window)
        val style = Mockito.mock(TypedArray::class.java)
        Mockito.`when`(style.getBoolean(0, false)).thenReturn(optsOut)
        val optOut = intArrayOf(android.R.attr.windowOptOutEdgeToEdgeEnforcement)
        Mockito.`when`(activity.obtainStyledAttributes(Mockito.eq(optOut))).thenReturn(style)
        return Mockito.mock(ActivityPluginBinding::class.java).also {
            Mockito.`when`(it.activity).thenReturn(activity)
        }
    }

    /** Sends the plugin the pick of light or dark navigation icons, as Dart does. */
    private fun pick(lightIcons: Boolean) {
        val handler = ArgumentCaptor.forClass(BinaryMessenger.BinaryMessageHandler::class.java)
        Mockito
            .verify(messenger)
            .setMessageHandler(Mockito.eq("stratum_ui/navigation_bar"), handler.capture())
        val call = MethodCall("setLightIcons", lightIcons)
        val message = StandardMethodCodec.INSTANCE.encodeMethodCall(call)
        message.rewind()
        handler.value.onMessage(message, Mockito.mock(BinaryMessenger.BinaryReply::class.java))
    }
}
