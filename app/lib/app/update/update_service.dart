import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:yomi_vpn/utils/log/logger.dart';
import 'package:yomi_vpn/yomihub/app_identity.dart';
import 'package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart';

enum UpdateStage { idle, checking, upToDate, available, downloading, ready, error }

/// Checks GitHub Releases of YomiHub-Project/Yomi-VPN, downloads the right
/// package for this device and starts the installer.
///  * Android: APK group by sdkInt (android6 for Android 6.0, normal APK for
///    7.0+), then by CPU ABI (shared `pickUpdateApk`).
///  * Windows: Setup.exe of the machine's architecture (x64 / arm64).
class UpdateService extends ChangeNotifier {
  UpdateService._();
  static final instance = UpdateService._();
  static const _ch = MethodChannel('com.yomihub.vpn/update');
  static const apiLatest =
      'https://api.github.com/repos/${AppIdentity.repo}/releases/latest';

  UpdateStage stage = UpdateStage.idle;
  YomiRelease? latest;
  YomiReleaseAsset? asset;
  String? error;
  double progress = 0;
  File? downloaded;

  bool get hasUpdate =>
      latest != null && compareVersions(latest!.version, AppIdentity.version) > 0;

  void _set(UpdateStage s) {
    stage = s;
    notifyListeners();
  }

  Future<HttpClient> _client() async {
    final hc = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..userAgent = AppIdentity.userAgent;
    return hc;
  }

  Future<void> check() async {
    if (stage == UpdateStage.checking || stage == UpdateStage.downloading) return;
    error = null;
    _set(UpdateStage.checking);
    final hc = await _client();
    try {
      final req = await hc.getUrl(Uri.parse(apiLatest));
      req.headers.set('Accept', 'application/vnd.github+json');
      final res = await req.close().timeout(const Duration(seconds: 30));
      final body = await res.transform(const SystemEncoding().decoder).join();
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
      latest = YomiRelease.parse(body);
      asset = await _pickAsset(latest!);
      AppLogger.log('Update check: latest ${latest!.tag}, local ${AppIdentity.version}, asset ${asset?.name}');
      _set(hasUpdate ? UpdateStage.available : UpdateStage.upToDate);
    } catch (e) {
      error = '$e';
      AppLogger.log('Update check failed: $e', logLevel: LogLevel.warning);
      _set(UpdateStage.error);
    } finally {
      hc.close(force: true);
    }
  }

  Future<YomiReleaseAsset?> _pickAsset(YomiRelease r) async {
    final urls = [for (final a in r.assets) a.url];
    String? url;
    if (Platform.isAndroid) {
      final info = await _ch.invokeMapMethod<String, dynamic>('deviceInfo') ?? {};
      url = pickUpdateApk(
        assetUrls: urls,
        supportedAbis: ((info['abis'] as List?) ?? const []).cast<String>(),
        sdkInt: (info['sdkInt'] as int?) ?? 99,
      );
    } else if (Platform.isWindows) {
      final arch = (Platform.environment['PROCESSOR_ARCHITEW6432'] ??
              Platform.environment['PROCESSOR_ARCHITECTURE'] ??
              '')
          .toUpperCase();
      url = pickWindowsInstaller(assetUrls: urls, arm64: arch == 'ARM64');
    }
    if (url == null) return null;
    return r.assets.firstWhere((a) => a.url == url);
  }

  Future<void> downloadAndInstall() async {
    final a = asset;
    if (a == null) return;
    error = null;
    progress = 0;
    _set(UpdateStage.downloading);
    final hc = await _client();
    try {
      final dir = Platform.isAndroid
          ? Directory(p.join((await getTemporaryDirectory()).path, 'updates'))
          : Directory(p.join(Directory.systemTemp.path, 'Yomi-VPN-update'));
      await dir.create(recursive: true);
      final file = File(p.join(dir.path, a.name));
      final req = await hc.getUrl(Uri.parse(a.url));
      final res = await req.close();
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
      final total = res.contentLength > 0 ? res.contentLength : a.size;
      final sink = file.openWrite();
      var got = 0;
      await for (final chunk in res) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) {
          progress = got / total;
          notifyListeners();
        }
      }
      await sink.close();
      if (a.size > 0 && await file.length() != a.size) {
        throw StateError('size ${await file.length()} != ${a.size}');
      }
      downloaded = file;
      _set(UpdateStage.ready);
      await install();
    } catch (e) {
      error = '$e';
      AppLogger.log('Update download failed: $e', logLevel: LogLevel.error);
      _set(UpdateStage.error);
    } finally {
      hc.close(force: true);
    }
  }

  Future<void> install() async {
    final f = downloaded;
    if (f == null) return;
    if (Platform.isAndroid) {
      final can = await _ch.invokeMethod<bool>('canInstall') ?? true;
      if (!can) {
        await _ch.invokeMethod('openInstallSettings');
        return;
      }
      await _ch.invokeMethod('installApk', {'path': f.path});
    } else if (Platform.isWindows) {
      await Process.start(f.path, const [], mode: ProcessStartMode.detached);
      exit(0);
    }
  }
}
