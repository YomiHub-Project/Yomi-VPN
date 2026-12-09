import 'package:flutter_test/flutter_test.dart';
import 'package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart';

const _base = 'https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2';
const _assets = [
  '$_base/Yomi-VPN-0.0.2-arm64-v8a.apk',
  '$_base/Yomi-VPN-0.0.2-armeabi-v7a.apk',
  '$_base/Yomi-VPN-0.0.2-x86_64.apk',
  '$_base/Yomi-VPN-0.0.2-android6-arm64-v8a.apk',
  '$_base/Yomi-VPN-0.0.2-android6-armeabi-v7a.apk',
  '$_base/Yomi-VPN-0.0.2-android6-x86_64.apk',
  '$_base/Yomi-VPN-0.0.2-x64-Setup.exe',
  '$_base/Yomi-VPN-0.0.2-arm64-Setup.exe',
  '$_base/Yomi-VPN-0.0.2-x64-portable.zip',
];

void main() {
  group('compareVersions', () {
    test('orders dotted versions', () {
      expect(compareVersions('0.0.2', '0.0.1'), greaterThan(0));
      expect(compareVersions('v0.0.1', '0.0.1'), 0);
      expect(compareVersions('0.6.9+63', '0.6.9'), 0);
      expect(compareVersions('0.6.10', '0.6.9'), greaterThan(0));
      expect(compareVersions('0.6', '0.6.0'), 0);
      expect(compareVersions('0.5.9', '0.6.8'), lessThan(0));
    });
  });

  group('pickUpdateApk', () {
    test('Android 7+ arm64 takes the normal arm64 APK', () {
      expect(
        pickUpdateApk(assetUrls: _assets, supportedAbis: ['arm64-v8a', 'armeabi-v7a'], sdkInt: 29),
        endsWith('0.0.2-arm64-v8a.apk'),
      );
    });
    test('Android 6 takes the android6 APK of its ABI', () {
      expect(
        pickUpdateApk(assetUrls: _assets, supportedAbis: ['x86_64', 'x86'], sdkInt: 23),
        endsWith('android6-x86_64.apk'),
      );
      expect(
        pickUpdateApk(assetUrls: _assets, supportedAbis: ['armeabi-v7a'], sdkInt: 23),
        endsWith('android6-armeabi-v7a.apk'),
      );
    });
    test('32-bit device never gets the arm64 APK', () {
      expect(
        pickUpdateApk(assetUrls: _assets, supportedAbis: ['armeabi-v7a', 'armeabi'], sdkInt: 30),
        endsWith('0.0.2-armeabi-v7a.apk'),
      );
    });
    test('falls back to the normal APK when no android6 build exists', () {
      final only = _assets.where((u) => !u.contains('android6')).toList();
      expect(
        pickUpdateApk(assetUrls: only, supportedAbis: ['arm64-v8a'], sdkInt: 23),
        endsWith('0.0.2-arm64-v8a.apk'),
      );
    });
    test('no APK -> null', () {
      expect(pickUpdateApk(assetUrls: const ['$_base/a.zip'], supportedAbis: ['arm64-v8a'], sdkInt: 30), isNull);
    });
  });

  group('pickWindowsInstaller', () {
    test('matches CPU architecture', () {
      expect(pickWindowsInstaller(assetUrls: _assets, arm64: false), endsWith('x64-Setup.exe'));
      expect(pickWindowsInstaller(assetUrls: _assets, arm64: true), endsWith('arm64-Setup.exe'));
    });
    test('ARM64 falls back to x64 (emulation)', () {
      final noArm = _assets.where((u) => !u.contains('arm64-Setup')).toList();
      expect(pickWindowsInstaller(assetUrls: noArm, arm64: true), endsWith('x64-Setup.exe'));
    });
  });
}
