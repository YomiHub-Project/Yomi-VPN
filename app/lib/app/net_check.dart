import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:yomi_vpn/yomihub/app_identity.dart';
import 'package:yomi_vpn/yomihub/vpn/vpn_state.dart';

/// One result row of the connection check.
class NetCheckResult {
  final String label;
  final String value;
  final bool? ok;
  const NetCheckResult(this.label, this.value, [this.ok]);
}

/// "Kiểm tra kết nối": public IP / location, Tor exit, Cloudflare WARP and
/// the DNS resolver that answers for this device (DNS leak check). Requests
/// go through the in-app proxy when Tor / Xray / a custom proxy is on, and
/// through the system (VPN tunnel) otherwise – the same path the user's
/// traffic takes.
class NetCheck {
  NetCheck._();

  /// HttpClient that follows the app route (in-app proxy when Tor / Xray / a
  /// custom proxy is on). Also used by the speed test (0.0.2).
  static HttpClient client() {
    final hc = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..userAgent = AppIdentity.userAgent;
    final proxy = YomiVpnState.activeProxy();
    if (proxy != null && proxy.startsWith('http')) {
      final u = Uri.parse(proxy);
      hc.findProxy = (_) => 'PROXY ${u.host}:${u.port}';
    }
    return hc;
  }

  static Future<String> _get(HttpClient hc, String url) async {
    final req = await hc.getUrl(Uri.parse(url));
    final res = await req.close().timeout(const Duration(seconds: 25));
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
    return body;
  }

  static Future<List<NetCheckResult>> run() async {
    final hc = client();
    final out = <NetCheckResult>[];
    final proxy = YomiVpnState.activeProxy();
    out.add(NetCheckResult('route', proxy == null ? 'system' : proxy.replaceAll(RegExp(r'//[^@/]*@'), '//***@')));
    Future<void> step(String label, Future<NetCheckResult> Function() f) async {
      try {
        out.add(await f());
      } catch (e) {
        out.add(NetCheckResult(label, '$e', false));
      }
    }

    await step('ip', () async {
      // ipinfo.io answers Tor exits with HTTP 403: fall back to ip-api.com,
      // then to a plain-IP service.
      try {
        final j = jsonDecode(await _get(hc, 'https://ipinfo.io/json')) as Map;
        return NetCheckResult(
          'ip',
          '${j['ip']} • ${j['city'] ?? ''}, ${j['country'] ?? ''} • ${j['org'] ?? ''}',
          true,
        );
      } catch (_) {}
      try {
        final j = jsonDecode(await _get(hc, 'http://ip-api.com/json/?fields=query,city,countryCode,as')) as Map;
        return NetCheckResult(
          'ip',
          '${j['query']} • ${j['city'] ?? ''}, ${j['countryCode'] ?? ''} • ${j['as'] ?? ''}',
          true,
        );
      } catch (_) {}
      final ip = (await _get(hc, 'https://api.ipify.org')).trim();
      return NetCheckResult('ip', ip, true);
    });
    await step('cloudflare', () async {
      final t = await _get(hc, 'https://www.cloudflare.com/cdn-cgi/trace');
      final m = {
        for (final l in const LineSplitter().convert(t))
          if (l.contains('=')) l.split('=').first: l.split('=').skip(1).join('='),
      };
      return NetCheckResult('cloudflare', 'ip=${m['ip']} • loc=${m['loc']} • warp=${m['warp']}', m['warp'] != 'off');
    });
    await step('tor', () async {
      final j = jsonDecode(await _get(hc, 'https://check.torproject.org/api/ip')) as Map;
      return NetCheckResult('tor', 'IsTor=${j['IsTor']} • ${j['IP']}', j['IsTor'] == true);
    });
    await step('dns', () async {
      // edns.ip-api.com answers with the resolver that looked its name up
      final j = jsonDecode(await _get(hc, 'https://edns.ip-api.com/json')) as Map;
      final dns = (j['dns'] as Map?) ?? const {};
      final edns = (j['edns'] as Map?) ?? const {};
      return NetCheckResult(
        'dns',
        '${dns['ip'] ?? '?'} • ${dns['geo'] ?? ''}${edns.isEmpty ? '' : ' • ECS ${edns['ip']}'}',
        true,
      );
    });
    hc.close(force: true);
    return out;
  }
}
