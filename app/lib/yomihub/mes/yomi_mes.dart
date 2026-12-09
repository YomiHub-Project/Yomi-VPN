/// Yomi-VPN: YomiHub's M-Extension-Server (JVM) is not part of this app.
/// The VPN code tells it which proxy to use; here there is nothing to tell.
class YomiMes {
  YomiMes._();
  static Future<void> setJvmAutoTor(String proxy, List<String> hosts) async {}
  static void setJvmProxy(String? proxy) {}
}
