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

/// 0.0.2: the theme mode as its own provider. Before, the whole MaterialApp
/// (and both ThemeData) was rebuilt on EVERY settings write (YomiPrefs.changes),
/// including each tick of the Liquid Glass sliders – the main source of lag.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    void listener() {
      final m = themeModeFromPrefs();
      if (m != state) state = m;
    }

    YomiPrefs.changes.addListener(listener);
    ref.onDispose(() => YomiPrefs.changes.removeListener(listener));
    return themeModeFromPrefs();
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// ThemeData is expensive (ColorScheme.fromSeed runs a tonal-palette search):
/// built once per brightness + Liquid Glass look and reused.
final _themeCache = <String, ThemeData>{};

ThemeData _baseTheme(Brightness b) {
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

ThemeData themeFor(Brightness b, LiquidGlassConfig glass) {
  final key = glass.enabled
      ? '${b.name}|${glass.frost}|${glass.radius}|${glass.controls}|${glass.menus}|${glass.nav}'
      : b.name;
  if (_themeCache.length > 8) _themeCache.clear();
  return _themeCache[key] ??= applyLiquidGlass(
    _themeCache[b.name] ??= _baseTheme(b),
    glass,
  );
}

class YomiVpnApp extends ConsumerWidget {
  const YomiVpnApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = ref.watch(liquidGlassProvider);
    final mode = ref.watch(themeModeProvider);
    return ValueListenableBuilder<int>(
      valueListenable: YomiTr.version,
      builder: (context, _, _) {
        final rtl = kRtlLanguages.contains(YomiTr.lang);
        return MaterialApp(
          title: 'Yomi-VPN',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          themeMode: mode,
          theme: themeFor(Brightness.light, glass),
          darkTheme: themeFor(Brightness.dark, glass),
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
              // the status bar and the navigation keys.
              child: YomiSystemInsets(child: child ?? const SizedBox()),
            );
            w = Directionality(textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, child: w);
            return glass.enabled ? LiquidGlassScope(child: w) : w;
          },
          // 0.0.2 (bug B1, Note 9 test): tab labels and const sections kept the
          // old language until something rebuilt them – the shell is rebuilt
          // when the language changes (the open tab is kept, see HomeShell).
          home: HomeShell(key: ValueKey('home-${YomiTr.lang}')),
        );
      },
    );
  }
}
