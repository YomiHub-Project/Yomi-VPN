import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yomi_vpn/app/languages.dart';

/// i18n checks: every language file only holds keys the app uses, English
/// covers every key, and every listed language has a file.
void main() {
  final dir = Directory('assets/yomihub_i18n');
  final keys = (jsonDecode(File('i18n/KEYS.json').readAsStringSync()) as List).cast<String>().toSet();

  test('English covers every key used by the app', () {
    final en = jsonDecode(File('${dir.path}/en.json').readAsStringSync()) as Map;
    expect(keys.difference(en.keys.toSet()), isEmpty);
  });

  test('language files hold only used keys and valid placeholders', () {
    final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'));
    expect(files.length, greaterThanOrEqualTo(60));
    final ph = RegExp(r'\{p\d\}');
    for (final f in files) {
      final m = (jsonDecode(f.readAsStringSync()) as Map).cast<String, String>();
      expect(m.keys.toSet().difference(keys), isEmpty, reason: f.path);
      for (final e in m.entries) {
        final a = ph.allMatches(e.key).map((x) => x.group(0)).toSet();
        final b = ph.allMatches(e.value).map((x) => x.group(0)).toSet();
        expect(b.difference(a), isEmpty, reason: '${f.path}: ${e.key}');
      }
    }
  });

  test('every language in the picker has a file', () {
    for (final code in kLanguageNames.keys) {
      if (code == 'vi') continue; // source language, keys are Vietnamese
      expect(File('${dir.path}/$code.json').existsSync(), isTrue, reason: code);
    }
  });
}
