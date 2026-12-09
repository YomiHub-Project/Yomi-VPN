import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:yomi_vpn/repositories/settings_repository.dart';
import 'package:yomi_vpn/utils/log/logger.dart';
import 'package:yomi_vpn/yomihub/i18n/yomi_tr.dart';
import 'package:yomi_vpn/yomihub/prefs/yomi_hive.dart';
import 'package:yomi_vpn/yomihub/prefs/yomi_prefs.dart';

/// Opens storage and loads the chosen language before the first frame.
/// Everything slow (VPN state restore, update check) runs after runApp so the
/// first frame is not blocked (Android 6 phones used to show a white screen).
Future<void> bootstrap() async {
  await YomiHive.ensure();
  await Future.wait([YomiPrefs.open(), settingsRepository.init()]);
  await applyLanguage(YomiPrefs.get<String>('appLanguage', ''));
  unawaited(AppLogger.init());
  FlutterError.onError = (d) {
    FlutterError.presentError(d);
    AppLogger.log('FlutterError: ${d.exceptionAsString()}', logLevel: LogLevel.error);
  };
  ui.PlatformDispatcher.instance.onError = (e, st) {
    AppLogger.log('Uncaught: $e', logLevel: LogLevel.error);
    return true;
  };
}

/// '' = follow the system language.
Future<void> applyLanguage(String code) async {
  if (code.isEmpty) {
    final l = ui.PlatformDispatcher.instance.locale;
    final sys = l.languageCode;
    final known = sys == 'vi' || YomiTr.languages.any((c) => c.split('_').first == sys);
    await YomiTr.use(known ? sys : 'en', l.scriptCode ?? l.countryCode);
  } else {
    final parts = code.split('_');
    await YomiTr.use(parts.first, parts.length > 1 ? parts[1] : null);
  }
}
