package com.orgis.esa

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val depo = getSharedPreferences("esa_depo", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.orgis.esa/depo")
            .setMethodCallHandler { call, result ->
                val k = call.argument<String>("k")
                when {
                    k == null -> result.notImplemented()
                    call.method == "oku" -> result.success(depo.getString(k, null))
                    call.method == "yaz" -> {
                        depo.edit().putString(k, call.argument<String>("v")).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.orgis.esa/paylas")
            .setMethodCallHandler { call, result ->
                val metin = call.argument<String>("metin")
                if (call.method == "paylas" && metin != null) {
                    val gonder = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, metin)
                    }
                    startActivity(Intent.createChooser(gonder, "Hesabı paylaş"))
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
