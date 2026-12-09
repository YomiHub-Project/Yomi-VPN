/// Yomi-VPN: the app's own identity (replaces YomiHub's AppIdentity).
class AppIdentity {
  AppIdentity._();
  static const String name = 'Yomi-VPN';
  static const dirName = 'Yomi-VPN';
  static const version = '0.0.1';
  static const userAgent = 'Yomi-VPN/$version';
  static const scheme = 'yomivpn';
  static const repo = 'YomiHub-Project/Yomi-VPN';
  static Future<void> migrateDesktopData() async {}
}
