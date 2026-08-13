package com.example.myapp

import android.content.Intent
import android.net.Uri
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.dapurmamma/browser"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            if (call.method == "openUrl") {
                val url = call.argument<String>("url")
                if (url != null) {
                    // Show Url in Native WebView Dialog (In-App Experience)
                    val dialog = android.app.Dialog(this, android.R.style.Theme_Black_NoTitleBar_Fullscreen)
                    val webView = android.webkit.WebView(this)
                    
                    webView.settings.javaScriptEnabled = true
                    webView.settings.domStorageEnabled = true
                    
                    webView.webViewClient = object : android.webkit.WebViewClient() {
                        override fun shouldOverrideUrlLoading(view: android.webkit.WebView?, url: String?): Boolean {
                            if (url != null) {
                                // Handle Deep Links for Apps (Gojek, Shopee, etc.)
                                if (!url.startsWith("http://") && !url.startsWith("https://")) {
                                    try {
                                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                        startActivity(intent)
                                        return true
                                    } catch (e: Exception) {
                                        // App not installed
                                        return true
                                    }
                                }
                            }
                            return false
                        }
                    }
                    
                    webView.loadUrl(url)
                    dialog.setContentView(webView)
                    dialog.show()
                    result.success(null)
                } else {
                    result.error("UNAVAILABLE", "URL not valid", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
