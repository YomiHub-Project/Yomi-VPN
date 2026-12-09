package com.yomihub.vpn

import android.content.ComponentName
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterFragmentActivity() {

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        if (Build.VERSION.SDK_INT < 24) YomiA6.install(applicationContext)
        super.onCreate(savedInstanceState)
    }

    // Android 6: Back on the root screen moves the task to the background
    // instead of finishing it – a new Flutter engine in the same process
    // stayed on the splash logo (same fix as YomiHub's android6 APK).
    override fun finish() {
        if (Build.VERSION.SDK_INT < 24 && isTaskRoot &&
            Thread.currentThread().stackTrace.any { it.methodName == "onBackPressed" }) {
            moveTaskToBack(true)
            return
        }
        super.finish()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // Tor, Cloudflare WARP, Tor VPN service (shared with YomiHub)
        YomiVpn(this, messenger)
        // OpenVPN / SoftEther (VPN Gate), WireGuard, Xray (shared with YomiHub)
        YomiTunnels(this, messenger)
        MethodChannel(messenger, "com.yomihub/tools").setMethodCallHandler { call, result ->
            when (call.method) {
                "appInstalled" -> {
                    val pkg = call.argument<String>("package")!!
                    result.success(packageManager.getLaunchIntentForPackage(pkg) != null)
                }
                "openComponent" -> {
                    val pkg = call.argument<String>("package")!!
                    val cls = call.argument<String>("class")
                    val ok = try {
                        val i = if (cls != null) Intent().setComponent(ComponentName(pkg, cls))
                        else packageManager.getLaunchIntentForPackage(pkg)
                        if (i == null) false else {
                            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK); startActivity(i); true
                        }
                    } catch (e: Exception) { false }
                    result.success(ok)
                }
                "systemVpnActive" -> {
                    val cm = getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager
                    val active = try {
                        @Suppress("DEPRECATION")
                        cm.allNetworks.any { n ->
                            cm.getNetworkCapabilities(n)?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == true
                        }
                    } catch (e: Exception) { false }
                    result.success(active)
                }
                else -> result.notImplemented()
            }
        }
        // Updater: device facts + APK install
        MethodChannel(messenger, "com.yomihub.vpn/update").setMethodCallHandler { call, result ->
            when (call.method) {
                "deviceInfo" -> result.success(
                    mapOf(
                        "sdkInt" to Build.VERSION.SDK_INT,
                        "abis" to Build.SUPPORTED_ABIS.toList(),
                        "release" to Build.VERSION.RELEASE,
                        "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
                    )
                )
                "canInstall" -> result.success(
                    Build.VERSION.SDK_INT < 26 || packageManager.canRequestPackageInstalls()
                )
                "openInstallSettings" -> {
                    if (Build.VERSION.SDK_INT >= 26) {
                        startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName")))
                    }
                    result.success(null)
                }
                "installApk" -> {
                    try {
                        installApk(call.argument<String>("path")!!)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("INSTALL", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (YomiVpn.onActivityResult(requestCode, resultCode)) return
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun installApk(path: String) {
        val file = File(path)
        val intent = Intent(Intent.ACTION_VIEW)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val uri: Uri = if (Build.VERSION.SDK_INT >= 24) {
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
        } else {
            Uri.fromFile(file)
        }
        intent.setDataAndType(uri, "application/vnd.android.package-archive")
        startActivity(intent)
    }
}
