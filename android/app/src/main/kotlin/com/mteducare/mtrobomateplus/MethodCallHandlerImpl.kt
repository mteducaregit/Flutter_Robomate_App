package com.mteducare.mtrobomateplus

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MethodCallHandlerImpl(private val view: WebView) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isViewVisible" -> {
                val isVisible = view.isShown
                result.success(isVisible)
            }
            else -> result.notImplemented()
        }
    }
}