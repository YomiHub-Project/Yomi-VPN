package com.kodjodevf.mangayomi

import android.util.Log

// Yomi-VPN: this one class keeps the YomiHub package name on purpose –
// the prebuilt libhev-socks5-tunnel.so registers its JNI natives on
// "com/kodjodevf/mangayomi/TProxyService" in JNI_OnLoad (string inside the
// binary). Everything else of the app lives in com.yomihub.vpn.
/** JNI entry points of hev-socks5-tunnel (libhev-socks5-tunnel.so). The
 *  library registers its natives on this exact class name in JNI_OnLoad. */
object TProxyService {
    @Volatile private var loaded = false
    fun load(): Boolean {
        if (!loaded) {
            loaded = try {
                System.loadLibrary("hev-socks5-tunnel"); true
            } catch (t: Throwable) {
                Log.e("YomiTorVpn", "load hev", t); false
            }
        }
        return loaded
    }
    @JvmStatic external fun TProxyStartService(configPath: String, fd: Int): Boolean
    @JvmStatic external fun TProxyStopService(): Boolean
    @JvmStatic external fun TProxyIsRunning(): Boolean
    @JvmStatic external fun TProxyGetStats(): LongArray?
}

