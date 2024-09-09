package com.mteducare.mtrobomateplus

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import io.flutter.plugin.platform.PlatformView
import android.app.Activity
import android.view.Window
import io.flutter.embedding.engine.FlutterEngine



class NativeView(mContext: Context, context: Context, id: Int, creationParams: Map<String?, Any?>? , private val flutterEngine: FlutterEngine) :
    PlatformView {

    private var view : WebView? = WebView(mContext,context,creationParams,flutterEngine)

    override fun getView(): View {
        return view!!
    }

    override fun dispose() {
        view=null;
    }
}