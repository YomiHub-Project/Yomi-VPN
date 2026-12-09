// Yomi-VPN A6: Android 6.0 (SDK 23) lacks newer root CAs (ISRG Root X1,
// GTS Root R1, ...), so Dart's HttpClient fails with CERTIFICATE_VERIFY_FAILED.
// When SDK < 24 the bundled Mozilla CA set (assets/a6/cacert.pem) is added to
// SecurityContext.defaultContext. The system store is kept and certificate
// checks are never disabled. Same idea as YomiHub's a6_tls template, but the
// PEM is read from the asset instead of being baked into the Dart source.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

bool _done = false;

int a6Sdk() {
  try {
    final f = File('/system/build.prop');
    if (!f.existsSync()) return 99;
    for (final l in f.readAsLinesSync()) {
      if (l.startsWith('ro.build.version.sdk=')) {
        return int.tryParse(l.substring(21).trim()) ?? 99;
      }
    }
  } catch (_) {}
  return 99;
}

Future<void> a6InstallCa() async {
  if (_done) return;
  _done = true;
  if (!Platform.isAndroid || a6Sdk() >= 24) return;
  var ok = 0;
  try {
    final pem = await rootBundle.loadString('assets/a6/cacert.pem');
    final ctx = SecurityContext.defaultContext;
    for (final m in RegExp(
      r'-----BEGIN CERTIFICATE-----[\s\S]+?-----END CERTIFICATE-----',
    ).allMatches(pem)) {
      try {
        ctx.setTrustedCertificatesBytes(utf8.encode(m.group(0)!));
        ok++;
      } catch (_) {}
    }
  } catch (_) {}
  // ignore: avoid_print
  print('[YomiA6Tls] Dart: added $ok bundled root CAs (SDK < 24)');
}
