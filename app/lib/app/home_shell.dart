import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yomi_vpn/app/net_check_screen.dart';
import 'package:yomi_vpn/app/settings_screen.dart';
import 'package:yomi_vpn/app/update/update_service.dart';
import 'package:yomi_vpn/yomihub/i18n/yomi_tr.dart';
import 'package:yomi_vpn/yomihub/prefs/yomi_prefs.dart';
import 'package:yomi_vpn/yomihub/ui/liquid_glass.dart';
import 'package:yomi_vpn/yomihub/vpn/vpn_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});
  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  /// kept across the rebuild that follows a language change
  static int _lastTab = 0;
  int _tab = _lastTab;
  late final _built = <int>{0, _tab};

  @override
  void initState() {
    super.initState();
    // Update check after the first frame, never blocking start-up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (YomiPrefs.get<bool>('autoUpdateCheck', true)) {
        Future.delayed(const Duration(seconds: 4), () async {
          // 0.0.2: automatic mode downloads, verifies and installs by itself
          await UpdateService.instance.checkAndMaybeInstall();
          final u = UpdateService.instance;
          if (!mounted || !u.hasUpdate || u.stage != UpdateStage.available) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(tr('Đã có phiên bản mới {p0}', {'p0': u.latest!.version})),
            action: SnackBarAction(label: tr('Cập nhật'), onPressed: () => unawaited(u.downloadAndInstall())),
            duration: const Duration(seconds: 8),
          ));
        });
      }
    });
  }

  Widget _page(int i) => switch (i) {
    0 => const VpnScreen(),
    1 => const VpnScreen(page: 'dns'),
    2 => const NetCheckScreen(),
    _ => const SettingsScreen(),
  };

  @override
  Widget build(BuildContext context) {
    final glass = ref.watch(liquidGlassProvider);
    // Pages are built on first visit and then kept alive (no rebuild jank
    // when switching tabs, no work for tabs never opened).
    final body = IndexedStack(
      index: _tab,
      children: [
        for (var i = 0; i < 4; i++)
          _built.contains(i) ? RepaintBoundary(child: _page(i)) : const SizedBox.shrink(),
      ],
    );
    Widget nav = NavigationBar(
      selectedIndex: _tab,
      backgroundColor: glass.onNav ? Colors.transparent : null,
      onDestinationSelected: (i) => setState(() {
        _tab = _lastTab = i;
        _built.add(i);
      }),
      destinations: [
        NavigationDestination(icon: const Icon(Icons.vpn_lock_outlined), selectedIcon: const Icon(Icons.vpn_lock), label: 'VPN'),
        const NavigationDestination(icon: Icon(Icons.dns_outlined), selectedIcon: Icon(Icons.dns), label: 'DNS'),
        NavigationDestination(icon: const Icon(Icons.travel_explore_outlined), selectedIcon: const Icon(Icons.travel_explore), label: tr('Kiểm tra')),
        NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: tr('Cài đặt')),
      ],
    );
    if (glass.onNav) nav = LiquidGlassBar(child: nav);
    return Scaffold(
      extendBody: glass.onNav,
      body: glass.onMenus ? LiquidGlassBackdrop(child: body) : body,
      bottomNavigationBar: nav,
    );
  }
}
