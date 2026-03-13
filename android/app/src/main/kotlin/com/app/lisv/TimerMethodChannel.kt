package com.app.lisv

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class TimerMethodChannel : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel

    companion object {
        private var sharedChannel: MethodChannel? = null

        fun notifyTimerComplete() {
            sharedChannel?.invokeMethod("onTimerComplete", mapOf<String, Any>())
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "com.app.lisv/timer")
        sharedChannel = channel
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startTimer", "stopTimer", "updateEvolution" -> result.success(null)
            "getTimerState" -> result.success(mapOf<String, Any>())
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        sharedChannel = null
        channel.setMethodCallHandler(null)
    }
}
