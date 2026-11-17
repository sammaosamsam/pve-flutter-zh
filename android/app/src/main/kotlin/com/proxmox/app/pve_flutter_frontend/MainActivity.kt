package com.proxmox.app.pve_flutter_frontend

import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import androidx.core.content.FileProvider
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity: FlutterFragmentActivity() {

    private val CHANNEL = "com.proxmox.app.pve_flutter_frontend/filesharing"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
                // Note: this method is invoked on the main thread.
                Log.d("METHODCHANNEL", call.method)
                if (call.method == "shareFile") {
                    val args = call.arguments as? Map<*, *>
                    val path = args?.get("path") as? String
                    val type = args?.get("type") as? String
                    if (path == null || type == null) {
                        result.error("InvalidArguments", "Missing path or type", null)
                        return@setMethodCallHandler
                    }
                    try {
                        shareFile(path, type)
                        result.success(null)
                    } catch (e: ActivityNotFoundException) {
                        result.error("ActivityNotFoundException", e.message ?: "", null)
                    } catch (e: Exception) {
                        result.error("PlatformException", e.message ?: e.toString(), null)
                    }
                } else {
                    result.notImplemented()
                }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        val splashScreen = installSplashScreen()
        super.onCreate(savedInstanceState)

        // Aligns the Flutter view vertically with the window.
        WindowCompat.setDecorFitsSystemWindows(window, false)

        splashScreen.setOnExitAnimationListener { splashScreenView -> splashScreenView.remove() }
    }

    fun shareFile(path: String, type: String) {
        val file = File(path)
        val uri = FileProvider.getUriForFile(this, "com.proxmox.app.pve_flutter_frontend.provider", file)
        val viewFileIntent = Intent(Intent.ACTION_VIEW)
        viewFileIntent.setFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_GRANT_READ_URI_PERMISSION)
        viewFileIntent.setDataAndType(uri, type)
        startActivity(viewFileIntent)
    }
}
