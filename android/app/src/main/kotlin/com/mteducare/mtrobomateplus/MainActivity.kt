package com.mteducare.mtrobomateplus

import android.graphics.Bitmap
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import android.media.MediaMetadataRetriever
import android.os.Build
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall

class MainActivity: FlutterActivity() , MethodChannel.MethodCallHandler{
    private val CHANNEL = "example.robomate/channel"
    private lateinit var methodChannel:MethodChannel
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        flutterEngine.platformViewsController.registry.registerViewFactory(
            "native-view",
            NativeViewFactory(this,flutterEngine)
        )
        methodChannel.setMethodCallHandler(this);
     //   EventChannel(flutterEngine.dartExecutor.binaryMessenger, "onBackClick").setStreamHandler(backClickReader)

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


    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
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
        }
       /* else if(call.method =="onBackClick"){
            backClickReader.initialize(context)
            result.success(true)
            return
        }*/
        else
        {
            result.notImplemented()
        }
    }
}