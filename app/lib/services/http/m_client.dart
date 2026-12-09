// Yomi-VPN host layer: the two MClient helpers the shared Cloudflare code
// calls (cookie hand-off from the WebView solver to plain HTTP requests).
import 'dart:io';

import 'package:flutter_inappwebview/flutter_inappwebview.dart'
    as flutter_inappwebview;
import 'package:yomi_vpn/main.dart' show webViewEnvironment;
import 'package:yomi_vpn/repositories/settings_repository.dart';
import 'package:http/http.dart' show BaseResponse, Response;

class MClient {
  MClient._();

  static Future<void> setCookie(
    String url,
    String ua,
    flutter_inappwebview.InAppWebViewController? webViewController, {
    String? cookie,
  }) async {
    List<String> cookies = [];
    if (cookie != null && cookie.isNotEmpty) {
      cookies = cookie
          .split(RegExp('(?<=)(,)(?=[^;]+?=)'))
          .where((c) => c.isNotEmpty)
          .toList();
    } else if (!Platform.isLinux) {
      cookies =
          (await flutter_inappwebview.CookieManager.instance(
                webViewEnvironment: webViewEnvironment,
              ).getCookies(
                url: flutter_inappwebview.WebUri(url),
                webViewController: webViewController,
              ))
              .map((e) => '${e.name}=${e.value}')
              .toList();
    }
    if (cookies.isEmpty) return;
    final host = Uri.parse(url).host;
    await settingsRepository.update((s) {
      s.cookiesList = [
        ...?s.cookiesList?.where((e) => e.host != host),
        MCookie(host: host, cookie: cookies.join('; ')),
      ];
      if (ua.isNotEmpty) s.userAgent = ua;
    });
  }

  static Future<void> deleteAllCookies(String url) async {
    final host = Uri.parse(url).host;
    await settingsRepository.update(
      (s) => s.cookiesList = [
        ...?s.cookiesList?.where((e) => e.host != host),
      ],
    );
  }

  /// Cookie header saved for [host] (Cloudflare clearance), if any.
  static String? cookieFor(String host) {
    for (final c in settingsRepository.current.cookiesList ?? const <MCookie>[]) {
      if (c.host == host) return c.cookie;
    }
    return null;
  }
}

/// Port of YomiHub's local Cloudflare helper server. Yomi-VPN runs no such
/// server, so it stays 0 and the WebView page-fetch fallback is skipped.
int cfPort = 0;

/// Same test as YomiHub's `isCloudflare` (services/http/m_client.dart).
bool isCloudflare(BaseResponse response) {
  if (![403, 503].contains(response.statusCode) ||
      !["cloudflare-nginx", "cloudflare"].contains(response.headers["server"])) {
    return false;
  }
  if ((response.headers["cf-mitigated"] ?? '').contains('challenge')) return true;
  if (response is Response) {
    final b = response.body;
    return b.contains('<title>Just a moment') ||
        b.contains('challenge-platform') ||
        b.contains('cf-browser-verification') ||
        b.contains('Attention Required! | Cloudflare');
  }
  return true;
}
