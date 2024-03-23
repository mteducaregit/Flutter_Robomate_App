package com.example.robomate


import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject


class MainActivity: FlutterActivity() {
    private val CHANNEL = "example.robomate/channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "nativeEncryption") {

                    val data = call.argument<String?>("response")?:""
                    val strIV = call.argument<String?>("strIV")?:""
                    val key = call.argument<String?>("key")?:""

                    if (data != null && strIV != null && key != null) {
                        val objDec = encryption(data, strIV, key)
                        result.success(objDec)
                    } else {
                        result.error("ARGUMENT_ERROR", "One or more arguments are null", null)
                    }
                } else {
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
}
