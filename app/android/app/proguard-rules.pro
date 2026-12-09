# Yomi-VPN: libraries whose native (JNI) code looks up Java classes, fields and
# methods by name. R8 must not rename or strip them (same rules as YomiHub).
-keep class org.torproject.jni.** { *; }
-keep class net.freehaven.tor.control.** { *; }
-keep class com.wireguard.** { *; }
-dontwarn org.torproject.**
-dontwarn net.freehaven.**
-dontwarn com.wireguard.**
-keep class de.blinkt.openvpn.** { *; }
-dontwarn de.blinkt.openvpn.**
# hev-socks5-tunnel registers its natives on this class by name
-keep class com.kodjodevf.mangayomi.TProxyService { *; }
# Android 6 APK: patched wireguard AAR references this class by name
-keep class com.kodjodevf.mangayomi.YhA6Future { *; }
# Android 6: TrustManagerFactory provider loaded by class name
-keep class com.yomihub.vpn.YomiA6** { *; }
-dontwarn com.google.android.play.core.**
