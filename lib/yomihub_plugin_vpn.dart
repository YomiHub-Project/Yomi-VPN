/// Yomi-VPN shared package.
///
/// * YomiHub consumes it as Method A plugin `yomi-vpn` ([YomiVpnPlugin],
///   [YomiPlugin], `manifest.json` data files verified by SHA-256).
/// * The standalone Yomi-VPN app (`app/`) depends on it by path for the
///   host-independent helpers in `src/core/` (versions, release assets).
library yomihub_plugin_vpn;

export 'src/yomi_plugin.dart';
export 'src/yomi_vpn_plugin.dart';
export 'src/core/version_compare.dart';
export 'src/core/apk_variant_picker.dart';
export 'src/core/github_release.dart';
