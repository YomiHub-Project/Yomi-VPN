// Ports YomiHub's Windows runner main.cpp (white-window fix: yh_present flip-model swap
// chain + yh_render GPU/Impeller choice, Skia by default) to Yomi-VPN.
// Usage: node scripts/dev/port_runner.mjs "<YomiHub>/overlay/windows/runner/main.cpp"
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
let s = fs.readFileSync(process.argv[2], 'utf8');
const rep = (a, b) => { if (!s.includes(a)) throw new Error('not found: ' + a.slice(0, 70)); s = s.split(a).join(b); };

// No app_links in Yomi-VPN: single instance = bring the existing window to the front.
s = s.replace(/#include "app_links\/app_links_plugin_c_api.h"\n\nbool SendAppLinkToInstance[\s\S]*?\n}\n/, `// Yomi-VPN: single instance - an existing window is brought to the front.
bool ActivateExistingInstance(const std::wstring& title) {
  HWND hwnd = ::FindWindow(L"FLUTTER_RUNNER_WIN32_WINDOW", title.c_str());
  if (!hwnd) return false;
  WINDOWPLACEMENT place = { sizeof(WINDOWPLACEMENT) };
  GetWindowPlacement(hwnd, &place);
  ShowWindow(hwnd, place.showCmd == SW_SHOWMINIMIZED ? SW_RESTORE : SW_SHOW);
  SetForegroundWindow(hwnd);
  return true;
}
`);
if (s.includes('app_links')) throw new Error('app_links left');
rep('if (SendAppLinkToInstance(L"YomiHub")) {', 'if (ActivateExistingInstance(L"Yomi-VPN")) {');
rep('window.Create(L"YomiHub", origin, size)', 'window.Create(L"Yomi-VPN", origin, size)');
// Settings folder: %APPDATA%\YomiHub Project\Yomi-VPN (same place as the Dart side).
rep('  dir += L"\\\\YomiHub";\n  ::CreateDirectoryW(dir.c_str(), nullptr);',
    '  dir += L"\\\\YomiHub Project";\n  ::CreateDirectoryW(dir.c_str(), nullptr);\n  dir += L"\\\\Yomi-VPN";\n  ::CreateDirectoryW(dir.c_str(), nullptr);');
s = s.replace(/%APPDATA%\\\\YomiHub\\\\win_render/g, '%APPDATA%\\\\YomiHub Project\\\\Yomi-VPN\\\\win_render');
s = s.replace(/%APPDATA%\\YomiHub\\win_render/g, '%APPDATA%\\YomiHub Project\\Yomi-VPN\\win_render');
s = s.replace(/\bYOMIHUB_(GPU|IMPELLER|RENDER_AUTO|PRESENT)\b/g, 'YOMIVPN_$1');
// User-visible text (message box) – keep the "YomiHub x.y" history comments as they are.
s = s.replace(/L"YomiHub kh/g, 'L"Yomi-VPN kh').replace(/m\\u1EDF l\\u1EA1i YomiHub/g, 'm\\u1EDF l\\u1EA1i Yomi-VPN')
     .replace(/L"YomiHub \\u2013/g, 'L"Yomi-VPN \\u2013');
s = '// Ported from YomiHub overlay/windows/runner/main.cpp by scripts/dev/port_runner.mjs.\n' +
    '// Keep in sync with YomiHub: the render fixes below are shared knowledge (see Second Brain 04).\n' + s;
fs.writeFileSync(path.join(repo, 'app/windows/runner/main.cpp'), s);
const left = s.split('\n').filter(l => /YomiHub/.test(l) && !/^\s*\/\//.test(l));
console.log('written; non-comment lines still saying YomiHub:', left.length);
left.forEach(l => console.log('  ' + l.trim().slice(0, 140)));
