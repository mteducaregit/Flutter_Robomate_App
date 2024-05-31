package com.example.robomate

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MethodCallHandlerImpl(private val view: VideoViewPlayer) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isViewVisible" -> {
                // Check if the view is visible or not
                val isVisible = view.isShown
                result.success(isVisible)
            }
            "disposePlayer" -> {
                // Call the dispose() function on the mExoPlayerView
                view.mExoPlayerView?.releasePlayer()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}