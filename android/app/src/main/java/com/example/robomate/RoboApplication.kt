package com.example.robomate

import android.content.Context
import androidx.multidex.MultiDex
import androidx.multidex.MultiDexApplication
import com.google.android.exoplayer2.upstream.DataSource
import com.google.android.exoplayer2.upstream.DefaultBandwidthMeter
import com.google.android.exoplayer2.upstream.DefaultDataSourceFactory
import com.google.android.exoplayer2.upstream.DefaultHttpDataSourceFactory
import com.google.android.exoplayer2.upstream.HttpDataSource
import com.google.android.exoplayer2.util.Util

class RoboApplication : MultiDexApplication() {
    protected var userAgent: String? = null
    override fun onCreate() {
        super.onCreate()
        userAgent = Util.getUserAgent(this, "RobomatePlus")
    }

    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(base)
        MultiDex.install(this)
    }

    fun buildDataSourceFactory(
        cache: Boolean,
        bandwidthMeter: DefaultBandwidthMeter?
    ): DataSource.Factory {
        return DefaultDataSourceFactory(
            this, bandwidthMeter,
            buildHttpDataSourceFactory(bandwidthMeter)
        )
    }

    fun buildHttpDataSourceFactory(bandwidthMeter: DefaultBandwidthMeter?): HttpDataSource.Factory {
        return DefaultHttpDataSourceFactory(userAgent, bandwidthMeter)
    }

    fun useExtensionRenderers(): Boolean {
        return true
    }
}
