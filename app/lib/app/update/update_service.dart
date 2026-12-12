import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yomi_vpn/utils/log/logger.dart';
import 'package:yomi_vpn/yomihub/app_identity.dart';
import 'package:yomi_vpn/yomihub/prefs/yomi_prefs.dart';
import 'package:yomi_vpn/yomihub/vpn/win/win_vpn.dart';
import 'package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart';

enum UpdateStage { idle, checking, upToDate, available, downloading, ready, error }

/// How this copy of Yomi-VPN was installed (Windows); decides how it updates.
enum WinInstallKind { setup, portable, msix }

/// Checks GitHub Releases of YomiHub-Project/Yomi-VPN, downloads the right
/// package for this device, verifies its SHA-256 and starts the installer.
///  * Android: APK group by sdkInt (android6 for Android 6.0, normal APK for
///    7.0+), then by CPU ABI (shared `pickUpdateApk`). Android always asks the
///    user to confirm the install (system dialog).
///  * Windows: Setup.exe of the machine's architecture (x64 / arm64), run with
///    `/quiet /launch` after the VPN is stopped and the system proxy restored;
///    a portable copy opens the normal Setup window, the .appxbundle copy opens
///    the release page (MSIX updates go through App Installer).
///
/// 0.0.2: automatic mode (Settings › "Tự tải và cài bản mới", on by default),
/// SHA-256 check (GitHub asset digest or SHA256SUMS.txt), progress throttled
/// to whole percents, retry of the install step.
class UpdateService extends ChangeNotifier {
  UpdateService._();
  static final instance = UpdateService._();
  static const _ch = MethodChannel('com.yomihub.vpn/update');
  static const apiLatest =
      'https://api.github.com/repos/${AppIdentity.repo}/releases/latest';
  static const autoInstallKey = 'autoUpdateInstall';

  UpdateStage stage = UpdateStage.idle;
  YomiRelease? latest;
  YomiReleaseAsset? asset;
  String? error;
  double progress = 0;
  File? downloaded;

  bool get hasUpdate =>
      latest != null && compareVersions(latest!.version, AppIdentity.version) > 0;

  static bool get autoInstall => YomiPrefs.get<bool>(autoInstallKey, true);

  static WinInstallKind get winInstallKind {
    final exe = Platform.resolvedExecutable.toLowerCase();
    if (exe.contains(r'\windowsapps\')) return WinInstallKind.msix;
    final local = (Platform.environment['LOCALAPPDATA'] ?? '').toLowerCase();
    if (local.isNotEmpty && exe.startsWith(p.join(local, 'yomi-vpn').toLowerCase())) {
      return WinInstallKind.setup;
    }
    // Setup.exe /D=<dir> installs leave the uninstaller next to the exe
    final unins = File(p.join(p.dirname(Platform.resolvedExecutable), 'Uninstall Yomi-VPN.exe'));
    return unins.existsSync() ? WinInstallKind.setup : WinInstallKind.portable;
  }

  void _set(UpdateStage s) {
    stage = s;
    notifyListeners();
  }

  HttpClient _client() => HttpClient()
    ..connectionTimeout = const Duration(seconds: 20)
    ..userAgent = AppIdentity.userAgent;

  Future<void> check() async {
    if (stage == UpdateStage.checking || stage == UpdateStage.downloading) return;
    error = null;
    _set(UpdateStage.checking);
    final hc = _client();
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

  /// Start-up path: check, then (automatic mode) download and install.
  Future<void> checkAndMaybeInstall() async {
    await check();
    if (stage == UpdateStage.available && asset != null && autoInstall) {
      await downloadAndInstall();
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

  /// SHA-256 the release publishes for [name]: GitHub's asset digest, or the
  /// line of SHA256SUMS.txt.
  Future<String?> _expectedSha(HttpClient hc, YomiReleaseAsset a) async {
    if (a.sha256 != null) return a.sha256!.toLowerCase();
    final sums = latest?.assets.where((x) => x.name == 'SHA256SUMS.txt').firstOrNull;
    if (sums == null) return null;
    try {
      final res = await (await hc.getUrl(Uri.parse(sums.url))).close().timeout(const Duration(seconds: 30));
      final text = await res.transform(const SystemEncoding().decoder).join();
      for (final line in text.split('\n')) {
        final parts = line.trim().split(RegExp(r'\s+'));
        if (parts.length == 2 && parts[1].replaceFirst('*', '') == a.name) return parts[0].toLowerCase();
      }
    } catch (e) {
      AppLogger.log('SHA256SUMS.txt: $e', logLevel: LogLevel.warning);
    }
    return null;
  }

  Future<void> downloadAndInstall() async {
    final a = asset;
    if (a == null || stage == UpdateStage.downloading) return;
    if (Platform.isWindows && winInstallKind == WinInstallKind.msix) {
      await launchUrl(Uri.parse(latest?.htmlUrl ?? 'https://github.com/${AppIdentity.repo}/releases/latest'),
          mode: LaunchMode.externalApplication);
      return;
    }
    error = null;
    progress = 0;
    _set(UpdateStage.downloading);
    final hc = _client();
    try {
      final dir = Platform.isAndroid
          ? Directory(p.join((await getTemporaryDirectory()).path, 'updates'))
          : Directory(p.join(Directory.systemTemp.path, 'Yomi-VPN-update'));
      await dir.create(recursive: true);
      final file = File(p.join(dir.path, a.name));
      final want = await _expectedSha(hc, a);
      // a previous run may already have the verified file
      final reuse = want != null && file.existsSync() && await _sha256(file.path) == want;
      if (!reuse) {
        final res = await (await hc.getUrl(Uri.parse(a.url))).close();
        if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
        final total = res.contentLength > 0 ? res.contentLength : a.size;
        final sink = file.openWrite();
        var got = 0, shown = -1;
        try {
          await for (final chunk in res) {
            sink.add(chunk);
            got += chunk.length;
            if (total > 0) {
              progress = got / total;
              final pct = (progress * 100).floor();
              if (pct != shown) {
                shown = pct;
                notifyListeners();
              }
            }
          }
        } finally {
          await sink.close();
        }
        if (a.size > 0 && await file.length() != a.size) {
          throw StateError('size ${await file.length()} != ${a.size}');
        }
        if (want != null) {
          final got = await _sha256(file.path);
          if (got != want) {
            await file.delete();
            throw StateError('SHA-256 mismatch ($got)');
          }
        }
      }
      AppLogger.log('Update downloaded: ${a.name}${want == null ? '' : ' (SHA-256 OK)'}');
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

  static Future<String> _sha256(String path) => Isolate.run(() async {
        final d = await sha256.bind(File(path).openRead()).first;
        return d.toString();
      });

  Future<void> install() async {
    final f = downloaded;
    if (f == null) return;
    if (Platform.isAndroid) {
      final can = await _ch.invokeMethod<bool>('canInstall') ?? true;
      if (!can) {
        // the user allows "install unknown apps", comes back and taps Install
        await _ch.invokeMethod('openInstallSettings');
        return;
      }
      await _ch.invokeMethod('installApk', {'path': f.path});
    } else if (Platform.isWindows) {
      final kind = winInstallKind;
      // the installer closes this window: give the user's proxy settings
      // back first (Tor / WARP / Xray stop with it)
      try {
        await WinVpnBackend.instance.shutdown().timeout(const Duration(seconds: 10));
      } catch (_) {}
      final args = kind == WinInstallKind.setup ? const ['/quiet', '/launch'] : const <String>[];
      AppLogger.log('Update: starting ${p.basename(f.path)} ${args.join(' ')} (${kind.name})');
      await Process.start(f.path, args, mode: ProcessStartMode.detached);
      exit(0);
    }
  }
}
