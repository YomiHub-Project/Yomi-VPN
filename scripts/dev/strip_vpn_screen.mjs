// Removes YomiHub-only parts (extensions/Booru scope pickers, plugin manager
// tile) from the shared vpn_screen.dart copy used by the standalone app.
// Run again after re-syncing lib/yomihub/vpn/ from YomiHub's overlay.
import fs from 'node:fs';
const p = process.argv[2];
let s = fs.readFileSync(p, 'utf8');
const cut = (a, b) => { const i = s.indexOf(a), j = s.indexOf(b, i); if (i < 0 || j < 0) throw new Error('marker missing: ' + a.slice(0, 60)); s = s.slice(0, i) + s.slice(j); };
for (const imp of ["plugins/plugin_manager_screen.dart", "models/manga.dart", "models/source.dart", "repositories/source_repository.dart", "yomihub/booru/booru_models.dart", "yomihub/booru/booru_store.dart"]) {
  const line = `import 'package:yomi_vpn/${imp.startsWith('plugins') ? 'yomihub/' + imp : imp}';\n`;
  if (!s.includes(line)) throw new Error('import missing ' + line);
  s = s.replace(line, '');
}
cut('class _ScopeSourcesScreen extends', 'class _WarpAppsScreen extends');
cut('                // 0.6.8 (YomiHub Update: Yomi-VPN repo)', '                if (vpn.webViewNeedsRestart');
const hub = "          _hubTile(Icons.extension_outlined, tr('VPN cho tiện ích, WebView & trình duyệt'), _scopeSummary, 'scope'),\n";
if (!s.includes(hub)) throw new Error('hub tile missing');
s = s.replace(hub, '');
cut("      SwitchListTile(\n        secondary: const Icon(Icons.extension_outlined),\n        title: Text(tr('Mọi tiện ích')),", "      SwitchListTile(\n        secondary: const Icon(Icons.web_asset),");
fs.writeFileSync(p, s);
console.log('ok');
