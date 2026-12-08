package setu.platform.android

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin

/** Answers SetuAndroidHostApi calls from Dart (lib/setu_android.dart). */
class SetuAndroidPlugin :
    FlutterPlugin,
    SetuAndroidHostApi {
    private var context: Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        SetuAndroidHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        SetuAndroidHostApi.setUp(binding.binaryMessenger, null)
        context = null
    }

    override fun getCapabilities(): AndroidCapabilities {
        val context = checkNotNull(context) { "SetuAndroidPlugin is not attached to an engine" }
        return CapabilityProbe(context).probe()
    }
}
