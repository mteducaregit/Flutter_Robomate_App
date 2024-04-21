package com.example.robomate

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import io.flutter.plugin.platform.PlatformView
import android.app.Activity
import android.view.Window


class NativeView(context: Context, id: Int, creationParams: Map<String?, Any?>?) :
    PlatformView {

private var view : VideoViewPlayer? = VideoViewPlayer(context,creationParams)

    override fun getView(): View {
        return view!!
    }

    override fun dispose() {
        view?.mExoPlayerView?.releasePlayer();
        view=null;
    }
}