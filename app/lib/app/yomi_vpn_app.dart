import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yomi_vpn/app/home_shell.dart';
import 'package:yomi_vpn/app/languages.dart';
import 'package:yomi_vpn/router/router.dart';
import 'package:yomi_vpn/yomihub/i18n/yomi_tr.dart';
import 'package:yomi_vpn/yomihub/prefs/yomi_prefs.dart';
import 'package:yomi_vpn/yomihub/ui/liquid_glass.dart';
import 'package:yomi_vpn/yomihub/ui/system_insets.dart';

const kSeed = Color(0xFF2F6FE4);

final List<Locale> _supported = [
  for (final c in kLanguageNames.keys) _toLocale(c),
].where(GlobalMaterialLocalizations.delegate.isSupported).toList();

Locale _toLocale(String code) {
  final p = code.split('_');
  if (p.length == 1) return Locale(p[0]);
  if (p[1] == 'Hant') return Locale.fromSubtags(languageCode: p[0], scriptCode: 'Hant');
  return Locale(p[0], p[1] == '419' ? '419' : p[1]);
}

Locale _materialLocale(String code) {
  final l = _toLocale(code);
  if (GlobalMaterialLocalizations.delegate.isSupported(l)) return l;
  final base = Locale(l.languageCode);
  return GlobalMaterialLocalizations.delegate.isSupported(base) ? base : const Locale('en');
}

ThemeMode themeModeFromPrefs() => switch (YomiPrefs.get<String>('themeMode', 'system')) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

class YomiVpnApp extends ConsumerWidget {
  const YomiVpnApp({super.key});

  ThemeData _theme(Brightness b) {
    final cs = ColorScheme.fromSeed(seedColor: kSeed, brightness: b);
    return ThemeData(
      colorScheme: cs,
      useMaterial3: true,
      // no page-transition snapshots of the whole tree: smoother on old phones
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
      ),
      listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = ref.watch(liquidGlassProvider);
    return ValueListenableBuilder<int>(
      valueListenable: YomiTr.version,
      builder: (context, _, _) => ListenableBuilder(
        listenable: YomiPrefs.changes,
        builder: (context, _) {
          final rtl = kRtlLanguages.contains(YomiTr.lang);
          final mode = themeModeFromPrefs();
          return MaterialApp(
            title: 'Yomi-VPN',
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            themeMode: mode,
            theme: _theme(Brightness.light),
            darkTheme: _theme(Brightness.dark),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            // Material texts (tab labels for TalkBack, dialogs, date pickers) follow
            // the language chosen in Settings; unknown codes fall back to English.
            locale: _materialLocale(YomiTr.lang),
            supportedLocales: _supported,
            builder: (context, child) {
              final dark = Theme.of(context).brightness == Brightness.dark;
              Widget w = AnnotatedRegion<SystemUiOverlayStyle>(
                value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                  systemNavigationBarContrastEnforced: false,
                ),
                // Android 15+ draws edge-to-edge: keep every screen clear of
                // the navigation keys (bottom / landscape sides).
                child: YomiSystemInsets(child: child ?? const SizedBox()),
              );
              w = Directionality(textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, child: w);
              return glass.enabled ? LiquidGlassScope(child: w) : w;
            },
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
