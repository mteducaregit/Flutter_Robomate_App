package com.mteducare.mtrobomateplus

import android.content.Context
import android.view.LayoutInflater
import android.view.View.OnClickListener
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import android.widget.TextView
import com.google.android.material.appbar.MaterialToolbar


class WebView(context: Context, creationParams: Map<String?, Any?>?) : FrameLayout(context, null) {
    init {
        val inflater = context.getSystemService(Context.LAYOUT_INFLATER_SERVICE) as LayoutInflater
        val view = inflater.inflate(R.layout.activity_web_view, this)

        val url = creationParams?.get("url").toString()

        val webView = view.findViewById<WebView>(R.id.webView);

        val mWebViewClient = WebViewClient()
        webView.webViewClient = mWebViewClient
        webView.loadUrl(url)
        webView.settings.javaScriptEnabled = true

        webView.settings.setSupportZoom(true)


    }


}