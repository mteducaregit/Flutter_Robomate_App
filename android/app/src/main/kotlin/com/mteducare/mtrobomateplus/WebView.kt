package com.mteducare.mtrobomateplus

import android.app.Activity
import android.content.Context
import android.view.LayoutInflater
import android.view.View.OnClickListener
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import android.widget.TextView
import android.view.Window
import android.view.WindowManager
import android.webkit.JavascriptInterface
import android.webkit.WebSettings
import com.google.android.material.appbar.MaterialToolbar
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel


class WebView(mContext: Context, context: Context, creationParams: Map<String?, Any?>?, private val flutterEngine: FlutterEngine) : FrameLayout(context, null) {
   lateinit  var webView : WebView

    init {
        val inflater = context.getSystemService(Context.LAYOUT_INFLATER_SERVICE) as LayoutInflater
        val view = inflater.inflate(R.layout.activity_web_view, this)

        val url = creationParams?.get("url").toString()

        webView = view.findViewById<WebView>(R.id.webView);

        val mWebViewClient = WebViewClient()
        webView.webViewClient = mWebViewClient
        webView.loadUrl(url)
        setProperties(mContext)
        webView.settings.setSupportZoom(false)

    }
    private fun setProperties(mContext: Context) {
        val webSettings = webView.settings
        webSettings.javaScriptEnabled = true
        webView.addJavascriptInterface(IUserInterface(mContext,flutterEngine), "Android")
        webSettings.loadWithOverviewMode = true
        webView.isFocusable = true
        webView.isFocusableInTouchMode = true
        webSettings.allowFileAccessFromFileURLs = true
        webSettings.allowUniversalAccessFromFileURLs = true
        webSettings.allowContentAccess = true
        webSettings.allowFileAccess = true
        webSettings.pluginState = WebSettings.PluginState.ON
        webSettings.javaScriptCanOpenWindowsAutomatically
        webSettings.setRenderPriority(WebSettings.RenderPriority.HIGH)
        webSettings.cacheMode = WebSettings.LOAD_DEFAULT
        webSettings.loadsImagesAutomatically = true
        webSettings.domStorageEnabled = true
        webSettings.databaseEnabled = true
        webView.clearHistory()
        webView.clearFormData()
        webView.clearCache(true)
//    webSettings.appCacheEnabled = true
        webView.isScrollbarFadingEnabled = false
        webSettings.defaultTextEncodingName = "utf-8"
    }

    class IUserInterface(private val mcontext: Context, private val flutterEngine: FlutterEngine) {
        // Reference the MethodChannel
        private val methodChannel = flutterEngine?.dartExecutor?.let { MethodChannel(it, "example.robomate/channel") }
        /**
         * Show a toast from the web page
         */
        @JavascriptInterface
        fun onBackClick() {
            (mcontext as Activity).runOnUiThread {
                methodChannel?.invokeMethod("onBackClick", true)
            }
        }

        @JavascriptInterface
        fun onPageLoadComplete() {
            (mcontext as Activity).runOnUiThread {
                methodChannel?.invokeMethod("onPageLoadComplete", true)
            }
        }

        @JavascriptInterface
        fun openExternalLink(url: String) {

        }

        @JavascriptInterface
        fun addToCart(
            price: Int,
            categoryName: String,
            productId: String,
            courseName: String,
            contentId: String,
            items: Array<String>,
            currency: String
        ) {
            try {
                if (methodChannel != null) {
                    (mcontext as Activity).runOnUiThread {
                        val data = mapOf(
                            "price" to price,
                            "categoryName" to categoryName,
                            "productId" to productId,
                            "courseName" to courseName,
                            "contentId" to contentId,
                            "items" to items.toList(),  // Convert the array to a List for proper serialization
                            "currency" to currency
                        )

                        // Log data for debugging purposes
                        println("Sending addToCart data to Flutter: $data")

                        // Invoke method on MethodChannel
                        methodChannel.invokeMethod("addToCart", data)
                    }
                } else {
                    // Log if methodChannel is null
                    println("MethodChannel is null")
                }
            } catch (e: Exception) {
                // Handle and log the exception
                println(" error in addToCart ${e}")

                e.printStackTrace()
            }
        }

        @JavascriptInterface
        fun checkOut(
            price: Int,
            categoryName: Array<String>?,
            productId: Array<String>?,
            courseName: Array<String>?,
            contentId: Array<String>?,
            items: Array<String>?,
            currency: String?
        ) {
            try {
                // Ensure that the methodChannel is not null
                if (methodChannel != null) {
                    (mcontext as Activity).runOnUiThread {
                        val data = mapOf(
                            "price" to price,
                            "categoryName" to categoryName?.toList(), // Convert arrays to lists
                            "productId" to productId?.toList(),
                            "courseName" to courseName?.toList(),
                            "contentId" to contentId?.toList(),
                            "items" to items?.toList(),
                            "currency" to currency
                        )

                        // Log the data being sent for debugging purposes
                        println("Sending  checkOut data to Flutter: $data")

                        // Invoke the method on the MethodChannel and pass the data
                        methodChannel.invokeMethod("checkOut", data)
                    }
                } else {
                    // Log if methodChannel is null
                    println("MethodChannel is null")
                }
            } catch (e: Exception) {
                // Print the exception for debugging purposes

                println(" error in checkOut ${e}")

                e.printStackTrace()
            }
        }


        @JavascriptInterface
        fun purchase(
            contentIds: Array<String>?,
            transactionId: String?,
            categoryName: String?,
            courseName: Array<String>?,
            shipping: Int,
            numItems: Int,
            currency: String?,
            price: Int,
            tax: Int,
            coupon: String?,
            orderId: String?,
            receiptId: String,
            items: Array<String>?,
            priceList: IntArray?
        ) {
             try {
                 // Ensure that the methodChannel is not null
                 if (methodChannel != null) {
                     (mcontext as Activity).runOnUiThread {
                         methodChannel?.invokeMethod(
                             "purchase",
                             mapOf(
                                 "contentIds" to contentIds?.toList(),
                                 "transactionId" to transactionId,
                                 "categoryName" to categoryName,
                                 "courseName" to courseName?.toList(),
                                 "shipping" to shipping,
                                 "numItems" to numItems,
                                 "currency" to currency,
                                 "price" to price,
                                 "tax" to tax,
                                 "coupon" to coupon,
                                 "orderId" to orderId,
                                 "receiptId" to receiptId,
                                 "items" to items?.toList(),
                                 "priceList" to priceList?.toList()
                             )
                         );
                     }
                 }
             }catch(e:Exception)
             {
                 // Print the exception for debugging purposes
                 e.printStackTrace()
             }
        }


        @JavascriptInterface
        fun PaymentFailure(
            CONTENT_ID: Array<String?>?,
            CONTENT_TYPE: Array<String?>?,
            user_email: String?,
            error_type: String?,
            error_message: String?,
            category_name: String?,
            course_selected: Array<String?>?
        ) {
            try {


                // Ensure that the methodChannel is not null
                if (methodChannel != null) {
                    (mcontext as Activity).runOnUiThread {
                        methodChannel?.invokeMethod(
                            "gatewayFailure",
                            mapOf(
                                "contentIds" to CONTENT_ID?.toList(),
                                "contentTypes" to CONTENT_TYPE?.toList(),
                                "categoryName" to category_name,
                                "courseSelected" to course_selected?.toList(),
                                "userEmail" to user_email,
                                "errorType" to error_type,
                                "errorMessage" to error_message
                            )
                        );
                    }
                }

            } catch (e: java.lang.Exception) {
            }
        }

    }

}