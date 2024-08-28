package com.mteducare.mtrobomateplus

import android.graphics.Bitmap
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import android.media.MediaMetadataRetriever
import android.os.Build

class MainActivity: FlutterActivity() {
    private val CHANNEL = "example.robomate/channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        flutterEngine.platformViewsController.registry.registerViewFactory(
            "webView",
            NativeViewFactory()
        )



        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "nativeEncryption") {

                    val data = call.argument<String?>("response")
                    val strIV = call.argument<String?>("strIV")
                    val key = call.argument<String?>("key")

                    if (data != null && strIV != null && key != null) {
                        val objDec = encryption(data, strIV, key)
                        result.success(objDec)
                    } else  {
                        if(data != null)
                        {
                            val byteResponse: ByteArray = Base64.decode(data)
                            result.success(byteResponse)
                        }
                        else {
                            result.error("ARGUMENT_ERROR", "One or more arguments are null", null)
                        }
                    }
                } else if(call.method =="nativeThumFromVideo") {
                    try {
                        var videoPath = call.argument<String?>("videoPath") ?: ""

                        if (videoPath != null) {
                            var thumData = retriveVideoFrameFromVideo(videoPath);
                            result.success(thumData)
                        } else {
                            result.error("ARGUMENT_ERROR", "One or more arguments are null", null)

                        }

                    } catch (e:Exception){

                    }
                } else if(call.method == "nativeQREncryption")
                {
                    val data = call.argument<String?>("response")?:""
                    val key = call.argument<String?>("key")?:""

                    if (data != null  && key != null) {
                        val objDec = encryption(data, key, key)
                        result.success(objDec)
                    } else {
                        result.error("ARGUMENT_ERROR", "One or more arguments are null", null)
                    }


                }
                else
                {
                    result.notImplemented()
                }
            }


    }

    fun encryption(data: String?, strIV:String?, key: String? ):String?
    {

        val byteResponse: ByteArray = Base64.decode(data)

        var byteDecRespons =EncryptionManager.decrypt(byteResponse, key, strIV)
        val strDecResponse: String = String(byteDecRespons)
        Log.d("SAN", "strDec-->$strDecResponse")
        val objDec = JSONObject(strDecResponse)
        return strDecResponse;
    }


    fun retriveVideoFrameFromVideo(videoPath: String?): Bitmap? {
        var bitmap: Bitmap? = null
        var mediaMetadataRetriever: MediaMetadataRetriever? = null
        try {
            mediaMetadataRetriever = MediaMetadataRetriever()
            if (Build.VERSION.SDK_INT >= 14)

            {mediaMetadataRetriever.setDataSource(
                videoPath,
                HashMap<String, String>())
            }
            else
            {
                mediaMetadataRetriever.setDataSource(videoPath)
            }
            //   mediaMetadataRetriever.setDataSource(videoPath);
            bitmap = mediaMetadataRetriever.getFrameAtTime()
        } catch (e: Exception) {
            e.printStackTrace()
        } finally {
            if (mediaMetadataRetriever != null) {
                mediaMetadataRetriever.release()
            }
        }
        return bitmap
    }
}