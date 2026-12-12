import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yomi_vpn/app/net_check.dart';
import 'package:yomi_vpn/app/speed_test.dart';
import 'package:yomi_vpn/yomihub/i18n/yomi_tr.dart';
import 'package:yomi_vpn/yomihub/ui/liquid_glass.dart';
import 'package:yomi_vpn/yomihub/vpn/vpn_service.dart';

/// IP / DNS leak check of the current connection.
class NetCheckScreen extends StatefulWidget {
  const NetCheckScreen({super.key});
  @override
  State<NetCheckScreen> createState() => _NetCheckScreenState();
}

class _NetCheckScreenState extends State<NetCheckScreen> {
  List<NetCheckResult>? _rows;
  bool _busy = false;
  DateTime? _at;

  // The tabs stay alive (IndexedStack): without listening, the status card
  // kept "VPN is off" after a VPN was switched on in the VPN tab (0.0.1,
  // Win 11 GUI test).
  void _vpnChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    YomiVpnService.instance.addListener(_vpnChanged);
  }

  @override
  void dispose() {
    YomiVpnService.instance.removeListener(_vpnChanged);
    super.dispose();
  }

  Future<void> _run() async {
    setState(() => _busy = true);
    final r = await NetCheck.run();
    if (!mounted) return;
    setState(() {
      _rows = r;
      _busy = false;
      _at = DateTime.now();
    });
  }

  String _title(String k) => switch (k) {
    'route' => tr('Đường đi của ứng dụng'),
    'ip' => tr('Địa chỉ IP hiện tại'),
    'cloudflare' => 'Cloudflare (WARP)',
    'tor' => 'Tor',
    'dns' => tr('Kiểm tra rò rỉ DNS'),
    _ => k,
  };

  IconData _icon(String k) => switch (k) {
    'route' => Icons.alt_route,
    'ip' => Icons.public,
    'cloudflare' => Icons.cloud_outlined,
    'tor' => Icons.security,
    'dns' => Icons.dns_outlined,
    _ => Icons.info_outline,
  };

  @override
  Widget build(BuildContext context) {
    final vpn = YomiVpnService.instance;
    final active = vpn.activeKinds();
    return Scaffold(
      backgroundColor: glassPageBackground(context),
      appBar: AppBar(title: Text(tr('Kiểm tra kết nối'))),
      // With Liquid Glass the tab bar floats over the page (extendBody): the
      // Scaffold places the FAB by keyboard insets only, so lift it by the
      // bottom padding the bar leaves (0 when the bar is not floating).
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: FloatingActionButton.extended(
          onPressed: _busy ? null : _run,
          icon: _busy
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.play_arrow),
          label: Text(tr('Kiểm tra')),
        ),
      ),
      body: ListView(
        // 0.0.2: room for the FAB + the floating Liquid Glass tab bar
        padding: EdgeInsets.fromLTRB(0, 8, 0, 96 + MediaQuery.paddingOf(context).bottom),
        children: [
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Icon(active.isEmpty ? Icons.vpn_key_off_outlined : Icons.vpn_lock,
                  color: active.isEmpty ? null : Colors.green),
              title: Text(active.isEmpty ? tr('VPN đang tắt') : tr('VPN đang bật')),
              subtitle: Text(active.isEmpty ? '—' : active.map((k) => k.name).join(', ')),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              tr('Kiểm tra địa chỉ IP, Tor, Cloudflare WARP và máy chủ DNS đang trả lời (rò rỉ DNS) qua đúng đường đi của ứng dụng. Để kiểm cho toàn thiết bị, mở trình duyệt tới ipleak.net hoặc dnsleaktest.com khi VPN đang bật.'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const _SpeedCard(),
          if (_rows == null && !_busy)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(child: Text(tr('Bấm "Kiểm tra" để bắt đầu.'))),
            ),
          for (final r in _rows ?? const <NetCheckResult>[])
            ListTile(
              leading: Icon(_icon(r.label)),
              title: Text(_title(r.label)),
              subtitle: SelectableText(r.value),
              trailing: r.ok == null
                  ? null
                  : Icon(r.ok! ? Icons.check_circle : Icons.cancel, color: r.ok! ? Colors.green : Colors.grey),
              onLongPress: () => Clipboard.setData(ClipboardData(text: r.value)),
            ),
          if (_at != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('${_at!.toLocal()}'.split('.').first, style: Theme.of(context).textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}


/// 0.0.2: speed test card (ping / download / upload through the app route).
class _SpeedCard extends StatefulWidget {
  const _SpeedCard();
  @override
  State<_SpeedCard> createState() => _SpeedCardState();
}

class _SpeedCardState extends State<_SpeedCard> {
  bool _running = false;
  SpeedPhase? _phase;
  double? _ping, _down, _up;
  String? _error;

  Future<void> _start() async {
    setState(() {
      _running = true;
      _phase = SpeedPhase.ping;
      _ping = _down = _up = null;
      _error = null;
    });
    final r = await SpeedTest.run(onProgress: (ph, v) {
      if (!mounted) return;
      setState(() {
        _phase = ph;
        switch (ph) {
          case SpeedPhase.ping:
            _ping = v;
          case SpeedPhase.download:
            _down = v;
          case SpeedPhase.upload:
            _up = v;
          case SpeedPhase.done:
            break;
        }
      });
    });
    if (!mounted) return;
    setState(() {
      _running = false;
      _phase = null;
      _ping = r.pingMs ?? _ping;
      _down = r.downMbps ?? _down;
      _up = r.upMbps ?? _up;
      _error = r.error;
    });
  }

  String _num(double? v, String unit) => v == null ? '—' : '${v >= 100 ? v.round() : v.toStringAsFixed(1)} $unit';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget cell(IconData icon, String label, String value, bool active) => Expanded(
          child: Column(
            children: [
              Icon(icon, size: 20, color: active ? Theme.of(context).colorScheme.primary : null),
              const SizedBox(height: 2),
              Text(label, style: t.labelSmall),
              Text(value, style: t.titleMedium),
            ],
          ),
        );
    final status = switch (_phase) {
      SpeedPhase.ping => tr('Đang đo độ trễ…'),
      SpeedPhase.download => tr('Đang đo tải xuống…'),
      SpeedPhase.upload => tr('Đang đo tải lên…'),
      _ => _error == null ? tr('Đo qua đường đi của ứng dụng (speed.cloudflare.com)') : tr('Không đo được tốc độ: {p0}', {'p0': _error}),
    };
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.speed),
              title: Text(tr('Đo tốc độ')),
              subtitle: Text(status, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: FilledButton.tonal(
                onPressed: _running ? null : _start,
                child: _running
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(tr('Bắt đầu')),
              ),
            ),
            if (_running) const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 8),
            Row(
              children: [
                cell(Icons.timer_outlined, tr('Độ trễ'), _num(_ping, 'ms'), _phase == SpeedPhase.ping),
                cell(Icons.download, tr('Tải xuống'), _num(_down, 'Mbps'), _phase == SpeedPhase.download),
                cell(Icons.upload, tr('Tải lên'), _num(_up, 'Mbps'), _phase == SpeedPhase.upload),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
