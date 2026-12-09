import 'yomi_plugin.dart';

/// Entry point for `Yomi-VPN` (Method A).
class YomiVpnPlugin implements YomiPlugin {
  bool _enabled = true;

  @override
  String get id => 'yomi-vpn';

  @override
  String get name => 'Yomi VPN & DNS';

  @override
  String get version => '0.6.9';

  @override
  String get minAppVersion => '0.6.8';

  @override
  String get dataManifestUrl =>
      'https://raw.githubusercontent.com/YomiHub-Project/Yomi-VPN/main/manifest.json';

  @override
  bool get isEnabled => _enabled;

  @override
  Future<void> enable() async {
    _enabled = true;
  }

  @override
  Future<void> disable() async {
    _enabled = false;
  }

  /// Settings/Hub route registered in `RouterNotifier`.
  static const String navigationRoute = '/vpn';

  /// Supported VPN transport identifiers matching `VpnKind`.
  static const List<String> supportedKinds = [
    'tor',
    'warp',
    'openvpn',
    'wireguard',
    'softether',
    'xray',
    'proxy',
    'adguard',
    'urban',
  ];

  /// Default JVM bridge loopback ports excluded from outgoing proxy loops.
  static const Set<int> jvmBridgePorts = {47350, 47360};
}
