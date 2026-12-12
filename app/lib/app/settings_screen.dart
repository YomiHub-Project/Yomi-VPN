import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yomi_vpn/app/bootstrap.dart';
import 'package:yomi_vpn/app/languages.dart';
import 'package:yomi_vpn/app/update/update_service.dart';
import 'package:yomi_vpn/yomihub/app_identity.dart';
import 'package:yomi_vpn/yomihub/i18n/yomi_tr.dart';
import 'package:yomi_vpn/yomihub/prefs/yomi_prefs.dart';
import 'package:yomi_vpn/yomihub/ui/app_log_screen.dart';
import 'package:yomi_vpn/yomihub/ui/liquid_glass.dart';

const kRepoUrl = 'https://github.com/${AppIdentity.repo}';
const kHomeUrl = 'https://yomihub-project.github.io/Yomi-Website/yomi-vpn/';
const kPrivacyUrl = 'https://yomihub-project.github.io/Yomi-Website/yomi-vpn/privacy.html';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Widget _group(BuildContext context, WidgetRef ref, String title, List<Widget> children) {
    final glass = ref.watch(liquidGlassProvider);
    final col = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
        ),
        glass.onMenus ? LiquidGlassPanel(child: col) : col,
      ],
    );
  }

  String _langLabel() {
    final code = YomiPrefs.get<String>('appLanguage', '');
    return code.isEmpty ? tr('Theo hệ thống') : (kLanguageNames[code] ?? code);
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final cur = YomiPrefs.get<String>('appLanguage', '');
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(tr('Ngôn ngữ')),
        children: [
          RadioGroup<String>(
            groupValue: cur,
            onChanged: (v) => Navigator.pop(ctx, v),
            child: Column(
              children: [
                RadioListTile<String>(value: '', title: Text(tr('Theo hệ thống'))),
                for (final e in kLanguageNames.entries)
                  RadioListTile<String>(value: e.key, title: Text(e.value), subtitle: Text(e.key)),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked == null) return;
    await YomiPrefs.set('appLanguage', picked);
    await applyLanguage(picked);
  }

  Future<void> _pickTheme(BuildContext context) async {
    final cur = YomiPrefs.get<String>('themeMode', 'system');
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(tr('Chủ đề')),
        children: [
          RadioGroup<String>(
            groupValue: cur,
            onChanged: (v) => Navigator.pop(ctx, v),
            child: Column(
              children: [
                RadioListTile<String>(value: 'system', title: Text(tr('Theo hệ thống'))),
                RadioListTile<String>(value: 'light', title: Text(tr('Sáng'))),
                RadioListTile<String>(value: 'dark', title: Text(tr('Tối'))),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked != null) await YomiPrefs.set('themeMode', picked);
  }

  String _themeLabel() => switch (YomiPrefs.get<String>('themeMode', 'system')) {
    'light' => tr('Sáng'),
    'dark' => tr('Tối'),
    _ => tr('Theo hệ thống'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: glassPageBackground(context),
      appBar: AppBar(title: Text(tr('Cài đặt'))),
      body: ListView(
        // 0.0.2: keep the last rows above the floating Liquid Glass tab bar
        padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          _group(context, ref, tr('Giao diện'), [
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(tr('Ngôn ngữ')),
              subtitle: Text(_langLabel()),
              onTap: () => _pickLanguage(context),
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: Text(tr('Chủ đề')),
              subtitle: Text(_themeLabel()),
              onTap: () => _pickTheme(context),
            ),
            const LiquidGlassSettings(),
          ]),
          _group(context, ref, tr('Cập nhật'), [const _UpdateTile()]),
          _group(context, ref, tr('Giới thiệu'), [
            ListTile(
              leading: Image.asset('assets/icon/Yomi-VPN.png', width: 36, height: 36, cacheWidth: 96),
              title: const Text('Yomi-VPN'),
              subtitle: Text('${tr('Phiên bản')} ${AppIdentity.version} • ${Platform.operatingSystem}'),
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: Text(tr('Mã nguồn')),
              subtitle: const Text(kRepoUrl),
              onTap: () => launchUrl(Uri.parse(kRepoUrl), mode: LaunchMode.externalApplication),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: Text(tr('Trang chủ')),
              subtitle: const Text(kHomeUrl),
              onTap: () => launchUrl(Uri.parse(kHomeUrl), mode: LaunchMode.externalApplication),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(tr('Chính sách quyền riêng tư')),
              onTap: () => launchUrl(Uri.parse(kPrivacyUrl), mode: LaunchMode.externalApplication),
            ),
            ListTile(
              leading: const Icon(Icons.article_outlined),
              title: Text(tr('Nhật ký ứng dụng')),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppLogScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.gavel_outlined),
              title: Text(tr('Giấy phép mã nguồn mở')),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Yomi-VPN',
                applicationVersion: AppIdentity.version,
                applicationLegalese: 'GPL-3.0 • YomiHub-Project',
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _UpdateTile extends StatefulWidget {
  const _UpdateTile();
  @override
  State<_UpdateTile> createState() => _UpdateTileState();
}

class _UpdateTileState extends State<_UpdateTile> {
  final u = UpdateService.instance;

  @override
  void initState() {
    super.initState();
    u.addListener(_r);
  }

  @override
  void dispose() {
    u.removeListener(_r);
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  String _status() => switch (u.stage) {
    UpdateStage.idle => tr('Bấm để kiểm tra bản mới trên GitHub Releases'),
    UpdateStage.checking => tr('Đang kiểm tra cập nhật…'),
    UpdateStage.upToDate => tr('Bạn đang dùng bản mới nhất'),
    UpdateStage.available => '${tr('Đã có phiên bản mới {p0}', {'p0': u.latest!.version})}${u.asset == null ? '' : ' • ${u.asset!.name}'}',
    UpdateStage.downloading => tr('Đang tải {p0}%', {'p0': (u.progress * 100).round()}),
    UpdateStage.ready => tr('Đã tải xong, đang mở trình cài đặt…'),
    UpdateStage.error => tr('Không kiểm tra được cập nhật: {p0}', {'p0': u.error}),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.system_update_alt),
          title: Text(tr('Kiểm tra cập nhật')),
          subtitle: Text(_status()),
          trailing: switch (u.stage) {
            UpdateStage.available when u.asset != null =>
              FilledButton(onPressed: () => unawaited(u.downloadAndInstall()), child: Text(tr('Tải và cài đặt'))),
            // Android: after allowing "install unknown apps" the user comes back here
            UpdateStage.ready => FilledButton(onPressed: () => unawaited(u.install()), child: Text(tr('Cài đặt ngay'))),
            _ => null,
          },
          onTap: () => unawaited(u.check()),
        ),
        if (u.stage == UpdateStage.downloading)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: LinearProgressIndicator(value: u.progress),
          ),
        SwitchListTile(
          secondary: const Icon(Icons.update),
          title: Text(tr('Tự kiểm tra khi mở ứng dụng')),
          value: YomiPrefs.get<bool>('autoUpdateCheck', true),
          onChanged: (v) async {
            await YomiPrefs.set('autoUpdateCheck', v);
            setState(() {});
          },
        ),
        SwitchListTile(
          secondary: const Icon(Icons.download_for_offline_outlined),
          title: Text(tr('Tự tải và cài bản mới')),
          subtitle: Text(tr('Tải về, kiểm tra SHA-256 rồi mở trình cài đặt ngay khi có bản mới')),
          value: UpdateService.autoInstall,
          onChanged: YomiPrefs.get<bool>('autoUpdateCheck', true)
              ? (v) async {
                  await YomiPrefs.set(UpdateService.autoInstallKey, v);
                  setState(() {});
                }
              : null,
        ),
      ],
    );
  }
}
