// One-off port of YomiHub's Windows installer sources to Yomi-VPN
// (renames listed in audit/.../antigravity/BUILD_RECIPE_001.md §2.3).
// Usage: node scripts/dev/port_installer.mjs <YomiHub scripts/packaging/installer dir>
import fs from 'node:fs';
import path from 'node:path';
const src = process.argv[2];
const dst = 'scripts/packaging/installer';
const common = [
  ['YomiHub-Project/YomiHub-Project', 'YomiHub-Project/Yomi-VPN'],
  ['YomiHub Project', '\u0000PUB\u0000'],
  ['namespace YomiHubInstaller', 'namespace YomiVpnInstaller'],
  ['namespace YomiHubUninstaller', 'namespace YomiVpnUninstaller'],
  ['YomiHub - Free Open-Source Reader & Streamer', 'Yomi-VPN - Free Open-Source VPN & DNS'],
  ['Trình cài đặt ứng dụng đọc truyện, xem phim và light novel đa năng', 'Trình cài đặt Yomi-VPN – VPN & DNS miễn phí, mã nguồn mở'],
  ['"-windows-x64.zip"', '"-windows-__ARCH__-portable.zip"'],
  ['(thư viện, lịch sử, cài đặt, bản sao lưu trong Documents\\YomiHub)', '(cài đặt, cấu hình VPN, nhật ký trong Documents\\Yomi-VPN)'],
  ['(thư viện, cài đặt, bản sao lưu)', '(cài đặt, cấu hình VPN, nhật ký)'],
  // purge: %APPDATA%\YomiHub -> %APPDATA%\YomiHub Project\Yomi-VPN (path_provider = CompanyName\ProductName)
  ['Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "YomiHub")',
   'Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "YomiHub Project", "Yomi-VPN")'],
  ['YomiHub', 'Yomi-VPN'],
  ['\u0000PUB\u0000', 'YomiHub Project'],
];
for (const [from, to] of [['YomiHubSetup.cs', 'YomiVpnSetup.cs'], ['YomiHubUninstaller.cs', 'YomiVpnUninstaller.cs']]) {
  let s = fs.readFileSync(path.join(src, from), 'utf8');
  for (const [a, b] of common) s = s.split(a).join(b);
  fs.writeFileSync(path.join(dst, to), s);
  const left = (s.match(/YomiHub(?! Project)/g) || []).length;
  console.log(to, 'remaining "YomiHub" (not publisher):', left);
}
