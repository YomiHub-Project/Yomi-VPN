import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:yomi_vpn/app/net_check.dart';

/// 0.0.2 (sheet Project GitHub › SpeedTest / librespeed): network speed test
/// in the Check tab, through the same route as the app (VPN tunnel or the
/// in-app proxy of Tor / Xray / custom proxy). Uses Cloudflare's public
/// speed-test endpoints (speed.cloudflare.com/__down and /__up), like
/// speed.cloudflare.com itself; each phase stops after a few seconds so a slow
/// route (Tor) never hangs the screen.
enum SpeedPhase { ping, download, upload, done }

class SpeedResult {
  final double? pingMs;
  final double? downMbps;
  final double? upMbps;
  final String? error;
  const SpeedResult({this.pingMs, this.downMbps, this.upMbps, this.error});
}

class SpeedTest {
  SpeedTest._();
  static const _base = 'https://speed.cloudflare.com';
  static const _phaseTime = Duration(seconds: 8);

  /// [onProgress] gets the running phase and its current value (ms or Mbps),
  /// at most ~4 times per second.
  static Future<SpeedResult> run({void Function(SpeedPhase phase, double value)? onProgress}) async {
    final hc = NetCheck.client()..idleTimeout = const Duration(seconds: 15);
    double? ping, down, up;
    try {
      // latency: best of 5 tiny requests (first one also opens the connection)
      for (var i = 0; i < 5; i++) {
        final sw = Stopwatch()..start();
        final res = await (await hc.getUrl(Uri.parse('$_base/__down?bytes=0'))).close().timeout(const Duration(seconds: 15));
        await res.drain<void>();
        final ms = sw.elapsedMicroseconds / 1000;
        if (i > 0 && (ping == null || ms < ping)) ping = ms;
        if (ping != null) onProgress?.call(SpeedPhase.ping, ping);
      }
      down = await _download(hc, onProgress);
      up = await _upload(hc, onProgress);
      onProgress?.call(SpeedPhase.done, 0);
      return SpeedResult(pingMs: ping, downMbps: down, upMbps: up);
    } catch (e) {
      return SpeedResult(pingMs: ping, downMbps: down, upMbps: up, error: '$e');
    } finally {
      hc.close(force: true);
    }
  }

  static Future<double> _download(HttpClient hc, void Function(SpeedPhase, double)? onProgress) async {
    final res = await (await hc.getUrl(Uri.parse('$_base/__down?bytes=50000000'))).close().timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
    final sw = Stopwatch()..start();
    var bytes = 0, lastTick = 0;
    final done = Completer<void>();
    late final StreamSubscription<List<int>> sub;
    sub = res.listen((chunk) {
      bytes += chunk.length;
      final ms = sw.elapsedMilliseconds;
      if (ms - lastTick > 250) {
        lastTick = ms;
        onProgress?.call(SpeedPhase.download, _mbps(bytes, sw));
      }
      if (sw.elapsed > _phaseTime && !done.isCompleted) {
        done.complete();
      }
    }, onDone: () {
      if (!done.isCompleted) done.complete();
    }, onError: (Object e) {
      if (!done.isCompleted) done.completeError(e);
    }, cancelOnError: true);
    await done.future;
    await sub.cancel();
    return _mbps(bytes, sw);
  }

  /// 0.0.2 (bug B2, Note 9 test: upload 60 Mbps > download 29 Mbps): the
  /// time now runs until the server has answered, so data still sitting in
  /// the socket buffer is not counted as sent. Chunked body: a slow route
  /// stops early and the request still ends cleanly.
  static Future<double> _upload(HttpClient hc, void Function(SpeedPhase, double)? onProgress) async {
    const chunk = 64 * 1024;
    const total = 16 * 1024 * 1024;
    final block = Uint8List(chunk);
    final req = await hc.postUrl(Uri.parse('$_base/__up'));
    req.headers.contentType = ContentType.binary;
    req.headers.chunkedTransferEncoding = true;
    final sw = Stopwatch()..start();
    var sent = 0, lastTick = 0;
    while (sent < total && sw.elapsed < _phaseTime) {
      req.add(block);
      await req.flush();
      sent += chunk;
      final ms = sw.elapsedMilliseconds;
      if (ms - lastTick > 250) {
        lastTick = ms;
        onProgress?.call(SpeedPhase.upload, _mbps(sent, sw));
      }
    }
    final res = await req.close().timeout(const Duration(seconds: 20));
    await res.drain<void>();
    return _mbps(sent, sw);
  }

  static double _mbps(int bytes, Stopwatch sw) {
    final s = sw.elapsedMicroseconds / 1e6;
    return s <= 0 ? 0 : bytes * 8 / s / 1e6;
  }
}
