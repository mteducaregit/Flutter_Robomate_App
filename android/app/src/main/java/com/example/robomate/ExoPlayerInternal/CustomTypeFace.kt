package com.example.robomate.ExoPlayerInternal

import android.content.Context
import android.graphics.Typeface
import java.util.Hashtable

object CustomTypeFace {
    private val cache = Hashtable<String, Typeface>()
    @JvmStatic
    fun getTypeFace(c: Context, assetPath: String): Typeface? {
        synchronized(cache) {
            if (!cache.containsKey(assetPath)) {
                try {
                    val t = Typeface.createFromAsset(c.assets, assetPath)
                    cache[assetPath] = t
                } catch (e: Exception) {
                    return null
                }
            }
            return cache[assetPath]
        }
    }
}
