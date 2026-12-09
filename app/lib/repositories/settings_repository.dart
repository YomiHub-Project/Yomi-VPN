// Yomi-VPN host layer: replaces YomiHub's Isar `Settings` collection with a
// small JSON document in a Hive box. Only the fields the shared VPN & DNS
// code reads/writes exist here (same names as YomiHub, so the code under
// lib/yomihub/ and lib/services/ stays identical to YomiHub's overlay).
import 'dart:async';
import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:yomi_vpn/yomihub/prefs/yomi_hive.dart';

class MCookie {
  String? host;
  String? cookie;
  MCookie({this.host, this.cookie});
  Map<String, dynamic> toJson() => {'host': host, 'cookie': cookie};
  factory MCookie.fromJson(Map<String, dynamic> j) =>
      MCookie(host: j['host'] as String?, cookie: j['cookie'] as String?);
}

class AppSettings {
  bool? doHEnabled;
  int? doHProviderId;
  String? customDohUrl;
  String? customDns;
  String? cfProxyUrl;
  String? userAgent;
  bool? enableLogs;
  List<MCookie>? cookiesList;

  AppSettings();

  Map<String, dynamic> toJson() => {
    'doHEnabled': doHEnabled,
    'doHProviderId': doHProviderId,
    'customDohUrl': customDohUrl,
    'customDns': customDns,
    'cfProxyUrl': cfProxyUrl,
    'userAgent': userAgent,
    'enableLogs': enableLogs,
    'cookiesList': cookiesList?.map((c) => c.toJson()).toList(),
  };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings()
    ..doHEnabled = j['doHEnabled'] as bool?
    ..doHProviderId = j['doHProviderId'] as int?
    ..customDohUrl = j['customDohUrl'] as String?
    ..customDns = j['customDns'] as String?
    ..cfProxyUrl = j['cfProxyUrl'] as String?
    ..userAgent = j['userAgent'] as String?
    ..enableLogs = j['enableLogs'] as bool?
    ..cookiesList = (j['cookiesList'] as List?)
        ?.map((e) => MCookie.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
}

class SettingsRepository {
  static const _box = 'yomi_vpn_settings';
  static const _key = 'settings';
  AppSettings _current = AppSettings();
  Box<String>? _b;

  Future<void> init() async {
    _b = await YomiHive.open<String>(_box);
    final raw = _b!.get(_key);
    if (raw != null) {
      try {
        _current = AppSettings.fromJson(
          (jsonDecode(raw) as Map).cast<String, dynamic>(),
        );
      } catch (_) {
        _current = AppSettings();
      }
    }
  }

  AppSettings get current => _current;
  Future<AppSettings> get currentAsync async => _current;

  Future<void> update(void Function(AppSettings s) change) async {
    change(_current);
    await _b?.put(_key, jsonEncode(_current.toJson()));
  }
}

final settingsRepository = SettingsRepository();
