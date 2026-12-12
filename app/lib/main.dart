import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:yomi_vpn/app/yomi_vpn_app.dart';
import 'package:yomi_vpn/app/bootstrap.dart';
import 'package:yomi_vpn/yomihub/a6/a6_tls.dart';
import 'package:yomi_vpn/yomihub/perf/perf_watchdog.dart';
import 'package:yomi_vpn/yomihub/vpn/vpn_service.dart';

/// WebView2 environment (Windows) used by the Cloudflare solver.
WebViewEnvironment? webViewEnvironment;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await a6InstallCa();
  // Standalone VPN app: WARP protects the whole device by default
  // (YomiHub keeps app-only routing as its default).
  YomiVpnService.defaultWarpMode = WarpMode.device;
  await bootstrap();
  unawaited(YomiVpnService.instance.init());
  runApp(const ProviderScope(child: YomiVpnApp()));
  // frame-time watchdog after start-up (first frames are always slow)
  Future.delayed(const Duration(seconds: 5), YomiPerf.start);
  // WebView2 is only needed by the Cloudflare solver: never hold the first
  // frame for it (a hung WebView2 probe left a white window on Windows 11).
  if (Platform.isWindows) {
    unawaited(_initWebView2().timeout(const Duration(seconds: 20), onTimeout: () {}));
  }
}

Future<void> _initWebView2() async {
  try {
    final v = await WebViewEnvironment.getAvailableVersion();
    if (v == null) return;
    final docs = await getApplicationDocumentsDirectory();
    try {
      await YomiVpnService.instance.loaded.future.timeout(
        const Duration(seconds: 5),
      );
    } catch (_) {}
    final proxy = await YomiVpnService.instance
        .windowsWebViewProxyArgIfReady();
    YomiVpnService.instance.webViewProxyAtStart = proxy;
    webViewEnvironment = await WebViewEnvironment.create(
      settings: WebViewEnvironmentSettings(
        userDataFolder: p.join(docs.path, 'Yomi-VPN', 'webview2'),
        additionalBrowserArguments: proxy == null
            ? null
            : '--proxy-server=http://$proxy --proxy-bypass-list=<-loopback>',
      ),
    );
  } catch (_) {}
}
