// Picks the right APK from a GitHub release's assets for this device
// (same rules as YomiHub's apk_variant_picker.dart, YomiHub 0.5.9):
//  1. TV devices take `android-tv` APKs; phones never take them.
//  2. sdkInt >= 24 (Android 7.0+) takes the normal APK; the `android6` APK only
//     if nothing else exists. sdkInt < 24 takes the `android6` APK first.
//  3. Within the chosen group the first device ABI that matches wins
//     (supportedAbis is ordered by preference). Fallback: first in the group.

String _fileName(String url) {
  final path = Uri.tryParse(url)?.path ?? url;
  return Uri.decodeComponent(path.split('/').last);
}

bool _isTvApk(String name) => name.contains('android-tv');
bool _isA6Apk(String name) => name.contains('android6');

String? pickUpdateApk({
  required List<String> assetUrls,
  required List<String> supportedAbis,
  required int sdkInt,
  bool isTv = false,
}) {
  final apks = <String, String>{
    for (final u in assetUrls)
      if (_fileName(u).toLowerCase().endsWith('.apk')) u: _fileName(u).toLowerCase(),
  };
  if (apks.isEmpty) return null;
  List<String> where(bool Function(String n) test) =>
      [for (final e in apks.entries) if (test(e.value)) e.key];
  final byKind = isTv ? where(_isTvApk) : where((n) => !_isTvApk(n));
  final pool = byKind.isNotEmpty ? byKind : apks.keys.toList();
  final wantA6 = sdkInt < 24;
  final preferred = [for (final u in pool) if (_isA6Apk(apks[u]!) == wantA6) u];
  final group = preferred.isNotEmpty ? preferred : pool;
  for (final abi in supportedAbis) {
    final a = abi.toLowerCase();
    for (final u in group) {
      if (apks[u]!.contains(a)) return u;
    }
  }
  return group.first;
}

/// Windows installer for this machine: Setup.exe of the matching CPU
/// architecture ("x64" / "arm64"); falls back to x64 (runs emulated on ARM64).
String? pickWindowsInstaller({
  required List<String> assetUrls,
  required bool arm64,
}) {
  final exes = [
    for (final u in assetUrls)
      if (_fileName(u).toLowerCase().endsWith('setup.exe')) u,
  ];
  if (exes.isEmpty) return null;
  String? find(String arch) {
    for (final u in exes) {
      if (_fileName(u).toLowerCase().contains(arch)) return u;
    }
    return null;
  }
  return (arm64 ? find('arm64') : null) ?? find('x64') ?? exes.first;
}
