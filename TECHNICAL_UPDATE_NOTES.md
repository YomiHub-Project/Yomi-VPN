# Yomi-VPN — Ghi chú kỹ thuật cập nhật

**BẮT BUỘC ĐỌC TRƯỚC MỖI LẦN CẬP NHẬT.**

Chủ dự án yêu cầu tạo và duy trì tài liệu này từ ngày 25/10/2026. Quy định này cũng được ghi trong `AGENTS.md` ở gốc dự án. Mỗi người hoặc tác nhân tự động cập nhật ứng dụng phải đọc toàn bộ tài liệu này cùng thư mục `A.I Brain - Second Brain`, kiểm tra trạng thái hiện tại và bổ sung kết quả sau khi làm việc.

---

## 0.0.2 (12/12/2026)

Nhánh `dev-0.0.2` (từ `dev-0.0.1` `3e86cc7`), mã cuối `d7a63ba`. Claude điều phối + sửa mã; Google Antigravity `/swarm` (Swarm2: `@env`, `@perf`, `@i18n`, `@glass`, `@vpn_research`, `@docs`, `@test_planner`) làm theo `audit\audit-0.0.2\coordination\REQ_001..007` → `RES_*`. Nhật ký: `audit\audit-0.0.2\notes\PROGRESS_claude_002.md`, `audit\audit-0.0.2\antigravity\NOTES_swarm2_001.md`.

### Đối chiếu trước / sau
| Hạng mục | 0.0.1 | 0.0.2 |
|---|---|---|
| Hiệu năng | MaterialApp + 2 ThemeData dựng lại mỗi lần lưu cài đặt (cả mỗi nấc thanh trượt Liquid Glass); CSV VPN Gate + giải mã `.ovpn` trên luồng UI; lưu lượng OpenVPN gọi `notifyListeners()` mỗi giây; proxy Windows qua 6 tiến trình `reg.exe` | ThemeMode riêng + cache ThemeData; thanh trượt lưu khi thả tay; `Isolate.run` + cache; `trafficNotifier` (ValueNotifier); Registry API `advapi32` (FFI); áp proxy chỉ khi đổi; bỏ `File.existsSync`/dịch tên nước khỏi `build()`; icon trong app 908 KB → 28 KB |
| Liquid Glass | Theme kính chưa từng được gắn | Gắn `applyLiquidGlass`, công tắc trong Cài đặt › Giao diện, giám sát khung hình 2 nấc (`perf_watchdog.dart`), không BackdropFilter khi sigma 0, xem trước không blur lồng, giới hạn sigma thanh tab Windows, tint thanh tab, tương phản nút/công tắc chế độ Sáng |
| Tính năng | — | Đo tốc độ (tab Kiểm tra, speed.cloudflare.com, qua đúng tuyến của app); 3 DoH lọc (AdGuard AdBlock, Cloudflare Security/Family → 15 nhà cung cấp + tuỳ chỉnh); % khởi động Tor (Windows); tự đổi cầu nối khi Tor kẹt cả trên Windows (ControlPort `SETCONF`); TCP ping VPN Gate, nhanh nhất lên đầu |
| Cập nhật | Chỉ báo có bản mới | Tự tải + cài (mặc định bật): kiểm SHA-256 (digest GitHub hoặc `SHA256SUMS.txt`), Android mở trình cài hệ thống, Windows tắt VPN + khôi phục proxy rồi `Setup.exe /quiet /launch`; portable → Setup thường; `.appxbundle` → trang Release |
| Icon | 1 PNG lớn | `scripts/dev/make_icons.py` theo bảng logo-size: mipmap 48–192 px (92 %), adaptive trong vùng an toàn 66 dp, ICO 10 cỡ (BMP ≤ 32 px), AppX 44/50/71/150/310/Wide/Splash |
| Windows ARM64 | Chạy bản x64 giả lập | Dựng gốc trên GitHub Actions `windows-11-arm` (`.github/workflows/windows-arm64.yml`, chạy khi commit có `[arm64]`), đóng gói trên máy dự án (`scripts/build/fetch_ci_arm64.ps1`) |
| Gỡ cài đặt | Không khôi phục proxy | `YomiVpnUninstaller.cs` khôi phục proxy hệ thống từ `system_proxy_backup.json`, `/purge` xoá đúng `%APPDATA%\YomiHub Project\Yomi-VPN` |
| i18n | 66 ngôn ngữ × 329 khoá | 66 ngôn ngữ × 344 khoá (15 khoá mới, `CHECK_i18n_final_002.txt`: 132 PASS, 0 FAIL) |

### Lỗi tìm thấy và cách sửa
| Mã | Lỗi | Sửa (tệp) |
|---|---|---|
| — | Nhãn "Chỉ YomiHub" còn sót trong app độc lập | `vpn_screen.dart` |
| B1 | Đổi ngôn ngữ: tab và khối Cập nhật chưa đổi ngay | dựng lại theo `YomiTr.version` (`yomi_vpn_app.dart`, `home_shell.dart`) — `15ee180` |
| B2 | Tốc độ tải lên đo theo bộ đệm gửi (quá cao) | đo theo phản hồi máy chủ (`speed_test.dart`) — `15ee180` |
| B3 | Công tắc tắt khó thấy khi bật kính + chủ đề Sáng | tương phản track/thumb (`liquid_glass.dart`) — `15ee180` |
| B5 | Dòng lưu lượng còn hiện khi đã tắt VPN | ẩn khi không kết nối (`vpn_screen.dart`) — `15ee180` |
| CI-1 | `scripts/build/*.ps1` bị `**/build/` trong `.gitignore` bỏ qua từ 0.0.1 | thêm `!scripts/build/` |
| CI-2 | `workflow_dispatch` trả 404 vì workflow chưa có trên `main` | chạy theo commit có `[arm64]`, `fetch_ci_arm64.ps1` tìm run theo nhánh |
| CI-3 | Run bị huỷ vì commit autosave + `concurrency: cancel-in-progress` | bỏ khối `concurrency` |
| CI-4 | VS 2026 (MSVC 14.52) trên runner lỗi coroutine của flutter_inappwebview_windows | `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS` |

### Lệnh và công cụ mới
- `python scripts/dev/make_icons.py` (bộ icon); `.\scripts\build\fetch_ci_arm64.ps1 [-Branch dev-0.0.2]` → `build_windows.ps1 -Arch arm64 -SkipBuild` → `make_installer_exe.ps1 -Arch arm64`.
- `git commit -m "... [arm64]"` để chạy CI ARM64; token lấy từ Git Credential Manager, không in ra.
- Kiểm thử thiết bị: `adb -s 281038ac31217ece install -r ...`, `scrcpy --record evidence_raw\0.0.2\*.mp4`, AVD `OOS_Android6_API23` (đặt `ANDROID_SDK_ROOT=%LOCALAPPDATA%\Android\Sdk` cho tiến trình emulator).
- Tự lưu: `scripts/autosave/autosave_progress_002.ps1` (5 phút: commit + push `dev-0.0.2`, chụp ghi chú tác nhân vào `audit\audit-0.0.2\backup\autosave\`).

### Kết quả kiểm thử
- `flutter analyze`: 0 lỗi/cảnh báo mới (1 info cũ `cf_challenge.dart:338`); `flutter test`: app 3/3, gốc plugin 8/8 (`logs\analyze_002_r3.txt`).
- Dựng: `logs\build_all_002_r1.txt` — 6 APK (−0,77 MB mỗi bản so với 0.0.1), `windows-x64-Setup.exe` 42,0 MB, `portable.zip` 41,7 MB, `windows.appxbundle` 42,9 MB, `SHA256SUMS.txt`. CI ARM64 run `48995833880` (commit `d7a63ba`) thành công.
- Note 9 (Android 10, `versionCode 2002`) + AVD Android 6 (`4002`): Cài đặt, ngôn ngữ, chủ đề, Liquid Glass, kiểm cập nhật, nhật ký, đo tốc độ, WARP (trong + ngoài app `warp=on`), Tor (kẹt 50 % → tự đổi snowflake→obfs4 → check.torproject.org ĐẠT), VPN Gate (94 máy chủ, TCP ping, IP Nhật, WebRTC không lộ IP nhà), 3 DoH mới — ĐẠT. Video: `evidence_raw\0.0.2\note9_session1.mp4`, `avd6_session1.mp4`.
- Windows 11 x64 GUI (Claude, 12–13/12 23:50–00:02, `Setup.exe` 0.0.2 cài đè 0.0.1, theo `WIN_GUI_CHECKLIST_002.md`):
  - ĐẠT: WG-01 cài + tự mở, 4 tab, không cửa sổ trắng; WG-04 đo tốc độ khi tắt VPN (63,6 ms / 177 / 117 Mbps); WG-05 đo qua Tor (1491 ms / 0,8 / 1,4 Mbps, không treo); WG-06 thẻ trạng thái tab Kiểm tra đổi ngay; WG-07 DoH 15 nhà cung cấp + Tuỳ chỉnh, chọn AdGuard (AdBlock); WG-09 % khởi động Tor ("Connecting… 30%") → Connected; WG-11 WARP toàn máy: Cốc Cốc `cdn-cgi/trace` `warp=on`; WG-12 VPN Gate 96 máy chủ + TCP ping; WG-15 banner WebView2 đóng bằng ×, proxy hệ thống `127.0.0.1:10809`, tắt VPN → `warp=off`; WG-16 thanh trượt kính mượt; WG-17 chủ đề Tối + kính; WG-18 Tiếng Việt (tab + khối Cập nhật đổi ngay — B1 hết) và Ả Rập RTL; WG-19 Cài đặt hiện 0.0.2 + 2 công tắc cập nhật bật; WG-22 Tor ngoài app: check.torproject.org "Congratulations", tab Kiểm tra `IsTor=true` + DNS qua Tor; WG-23 gỡ cài đặt khi WARP toàn máy đang bật → proxy hệ thống được khôi phục (trang vẫn tải, `warp=off`), cài lại giữ cài đặt.
  - Chưa kiểm ở phiên này: WG-02 portable, WG-03 appxbundle, WG-08, WG-10, WG-13, WG-14, WG-20, WG-21 (co cửa sổ).
  - Lỗi giao diện nhỏ (để 0.0.3): **B6** Setup.exe hiện "VPN  DNS" (WinForms coi `&` là phím tắt — cần `&&` hoặc `UseMnemonic=false`); **B7** bật WARP lần đầu khi banner WebView2 xuất hiện → mục WARP thu lại, mục Tor mở ra (vị trí ExpansionTile bị lệch); **B8** thẻ trạng thái tab Kiểm tra ghi "tor" (mã dịch vụ) thay vì "Tor • Connected"; **B9** trình gỡ ghi "thư viện, lịch sử… trong Documents\Yomi-VPN" (chữ chép từ YomiHub).

### Phát hành
- Merge `dev-0.0.2` → `main` (`8cdf811`, giữ bản đồng bộ `source/` YomiHub 0.7.0 của `main`; README lấy bản 0.0.2). Mã `app/`, `lib/` trùng hoàn toàn `d7a63ba` (bản đã dựng).
- Release `v0.0.2` **đã công bố 13/12/2026 00:37** (Latest, tag `v0.0.2` = `8cdf811`, 13 tệp, digest khớp 13/13; `releases/latest/download/SHA256SUMS.txt` trả bản 0.0.2). Tạo trên giao diện GitHub (phiên Claude cloud không được gọi API tạo Release — 403; đẩy tag qua git bị proxy ngắt → tag do Release tạo từ `main`). 13 tệp từ `Output\release_v0.0.2\`; digest GitHub khớp `SHA256SUMS.txt` (chỉ tệp 0.0.2). Ghi chú: `audit\audit-0.0.2\RELEASE_NOTES_v0.0.2.md`.
- `Output\`: chỉ còn tệp 0.0.2; 0.0.1 + `.old-*` chuyển sang `Output\_old_20261213\` (560 MB, khôi phục bằng cách chuyển ngược lại).
- **Windows ARM64 (13/12 00:40–00:56, Claude):** không dùng Antigravity (hết quota). Workflow `windows-arm64.yml` (commit `a04220f` trên `main`) nay đóng gói ngay trên runner `windows-11-arm`: chép VC++ ARM64 runtime (`VS 18\VC\Redist\MSVC\14.52.37025\arm64\Microsoft.VC145.CRT`), lấy `yomihub_bin` (Xray, Tor 0.4.9.13, lyrebird — bản x64, chạy giả lập) nguyên từ `Yomi-VPN-0.0.2-windows-x64-portable.zip` của Release, ghi `version.json`, nén portable, chạy `make_installer_exe.ps1 -Arch arm64` (script nay tự tìm `csc.exe` trong `Framework64`/`FrameworkArm64`/`Framework`). Run `49005159707` ĐẠT, artifact `yomi-vpn-windows-arm64-packages`. Artifact tải qua trình duyệt trên máy dự án (máy cloud bị chặn host lưu trữ artifact); kiểm: `Yomi-VPN.exe` và `vcruntime140.dll` là PE `0xAA64`, đủ 107 tệp.
  - `Yomi-VPN-0.0.2-windows-arm64-portable.zip` 42.080.292 B `675ac204…0a4b`; `Yomi-VPN-0.0.2-windows-arm64-Setup.exe` 42.388.480 B `bdde600d…71ac`. `SHA256SUMS.txt` (12 dòng) thay trên Release; ghi chú Release cập nhật mục ARM64. Setup.exe ARM64 do chủ dự án kéo thả (hộp thoại tệp chặn .exe).
  - Chưa chạy thử trên máy ARM64 thật.

### Để 0.0.3+
TUN Windows (wintun), Xray toàn thiết bị Android, MASQUE, AmneziaWG/wstunnel, DoT/DoQ; ký mã Windows (Smart App Control); chuyển Kotlin Gradle Plugin sang Built-in Kotlin (cảnh báo Flutter).

### Mã dùng chung cần chuyển ngược về YomiHub
`vpn_tunnels.dart` (Isolate, cache, trafficNotifier, tcpPing), `vpn_service.dart` (torBootstrap, fallback Windows), `win_vpn.dart` (Registry API, torDiag/torBridges), `liquid_glass.dart`, `perf_watchdog.dart`, `vpn_screen.dart` — đổi lại `package:yomi_vpn/` → `package:mangayomi/`.

---

## 0.0.1 (09/12/2026)

### Đối chiếu trạng thái trước khi cập nhật (`0.6.8` / `0.6.9` — chỉ plugin) và hiện trạng (`0.0.1` — ứng dụng độc lập + giữ plugin `0.6.9`)

| Thành phần | Trước cập nhật (`0.6.8` / `0.6.9`, chỉ plugin) | Hiện trạng trong `R\` (`0.0.1` app + `0.6.9` plugin) |
|---|---|---|
| **Vai trò repo** | Chỉ là repo plugin Method A `yomihub_plugin_vpn` cho YomiHub (`R\CHANGELOG.md:3-9`, `R\SOURCE_MAP.md:1-13`) | Song song hai lớp trong một repo: gói plugin/core `yomihub_plugin_vpn` (`0.6.9`) ở gốc + ứng dụng Flutter độc lập `yomi_vpn` (`0.0.1+1`) trong `R\app\` (`R\app\pubspec.yaml:1-17`) |
| **Gói Dart gốc (`R\lib\`)** | Chỉ có hợp đồng `YomiPlugin` / `YomiVpnPlugin` (`R\lib\src\yomi_plugin.dart:7-31`, `R\lib\src\yomi_vpn_plugin.dart:4-54`) và `data/vpn_presets.json` (`R\manifest.json:1-14`) | Giữ nguyên API plugin `0.6.9` & SHA-256 `data/vpn_presets.json` (`1014` B), bổ sung `src/core/` (`version_compare.dart`, `apk_variant_picker.dart`, `github_release.dart`) dùng chung cho app và plugin (`R\lib\yomihub_plugin_vpn.dart:7-13`) |
| **Mã nguồn VPN/DNS (`R\source\` vs `R\app\`)** | `R\source\` giữ 31 tệp (`385.760` B) chép nguyên từ `overlay/` YomiHub 0.6.9 với `package:mangayomi/` và `package com.kodjodevf.mangayomi` (`R\SOURCE_MAP.md:10-47`, `R\source\android\app\src\main\kotlin\com\kodjodevf\mangayomi\YomiVpn.kt:1`) | `R\source\` giữ nguyên để đối chiếu YomiHub; `R\app\lib\` chạy độc lập trên Hive JSON (không dùng Isar), cắt phần chỉ của YomiHub (`strip_vpn_screen.mjs`), thêm 4 tab chính, `NetCheck`, `UpdateService`, `SettingsScreen` |
| **Android** | Chưa có project Android chạy độc lập (chỉ 4 tệp `.kt` thô trong `R\source\android\`) | Đầy đủ `R\app\android\` (`com.yomihub.vpn`), giữ `TProxyService` ở `com.kodjodevf.mangayomi` cho `libhev-socks5-tunnel.so`, hỗ trợ cả bản Android 7+ (`minSdk 24`) và Android 6.0 (`-P yv.a6=true`, `minSdk 23`) (`R\app\android\app\build.gradle.kts:20-46`) |
| **Windows** | Chưa có runner và script đóng gói riêng cho Yomi-VPN | Đầy đủ `R\app\windows\` (`Yomi-VPN.exe`), `R\scripts\build\build_windows.ps1`, `R\scripts\packaging\make_installer_exe.ps1` (`YomiVpnSetup.cs` / `YomiVpnUninstaller.cs`) và `make_appxbundle.ps1` |
| **Đa ngôn ngữ (i18n)** | Chưa có bộ ngôn ngữ đóng gói riêng cho app | Bộ rút gọn 307 khóa dùng thật cho đủ 66 ngôn ngữ đích (+ tiếng Việt gốc = 67 mục chọn), kèm `YomiBrand.apply` đổi tên hiển thị sang `Yomi-VPN` (`R\app\i18n\COVERAGE.txt:1-66`, `R\app\lib\yomihub\i18n\yomi_tr.dart:252-257`) |
| **Kiểm thử & Tự động hóa** | Chưa có bộ test và script tự động trong `R\` | Có `R\test\core_test.dart`, `R\app\test\widget_test.dart`, bộ script `R\scripts\{lib,build,packaging,dev,autosave}` và bộ tài liệu/kế hoạch kiểm thử ở `W\A.I Brain - Second Brain\` + `W\audit\audit-0.0.1\antigravity\` |

---

### Chi tiết các hạng mục thực hiện (đủ 6 mục theo quy chuẩn dự án)

#### Mục 1 — Giữ tương thích plugin `yomihub_plugin_vpn` (`0.6.9`) và bổ sung gói core dùng chung (`R\lib\src\core\`)
1. **Hạng mục đã sửa / bổ sung:**
   - Bảo toàn toàn bộ hợp đồng plugin Method A (`YomiPlugin`, `YomiVpnPlugin`, `manifest.json`, `data/vpn_presets.json`, `source/`, `SOURCE_MAP.md`) ở phiên bản `0.6.9`, đồng thời bổ sung nhóm tiện ích `src/core/` (`version_compare.dart`, `apk_variant_picker.dart`, `github_release.dart`) vào gói `yomihub_plugin_vpn` để ứng dụng độc lập `R\app\` dùng qua `path: ..`.
   - Cấu hình `.gitattributes` và `.gitignore` để bảo vệ SHA-256 dữ liệu plugin và ngăn đưa tệp dựng, khóa ký, mật khẩu lên Git.
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - Trước khi tách app `0.0.1`, repo `Yomi-VPN` chỉ chứa khung plugin `0.6.8`/`0.6.9` (`R\CHANGELOG.md:3-9`), chưa có logic phân tích GitHub Releases và chọn đúng biến thể APK/bộ cài Windows theo thiết bị.
   - Rủi ro `core.autocrlf=true` trên Windows làm đổi LF → CRLF khiến sai lệch SHA-256 `data/vpn_presets.json` (`1014` B) so với `manifest.json` (`W\A.I Brain - Second Brain\04_technical_lesson_bai_hoc_ky_thuat.md:6`).
3. **Dòng lệnh / tệp đã sửa:**
   - `R\pubspec.yaml:1-17` (gói `yomihub_plugin_vpn` phiên bản `0.6.9`, GPL-3.0).
   - `R\manifest.json:1-14` (`id: "yomi-vpn"`, `version: "0.6.9"`, `minAppVersion: "0.6.8"`, `data/vpn_presets.json` `size: 1014`, `sha256: ad554a79...6917c`).
   - `R\data\vpn_presets.json:1-54` (`killSwitchPort: 9`, `jvmBridgePorts: [47350, 47360]`, 4 `dohPresets`, 5 `plainDnsPresets`).
   - `R\lib\src\yomi_plugin.dart:7-99` (`YomiPlugin`, `YomiPluginDataFile`, `YomiPluginManifest`) và `R\lib\src\yomi_vpn_plugin.dart:4-54` (`YomiVpnPlugin`, 9 `supportedKinds`, `jvmBridgePorts = {47350, 47360}`).
   - `R\lib\yomihub_plugin_vpn.dart:1-13` (export thêm `src/core/version_compare.dart`, `apk_variant_picker.dart`, `github_release.dart`).
   - `R\lib\src\core\version_compare.dart:3-18` (`compareVersions`), `R\lib\src\core\apk_variant_picker.dart:17-62` (`pickUpdateApk`, `pickWindowsInstaller`), `R\lib\src\core\github_release.dart:4-60` (`YomiRelease`, `YomiReleaseAsset` đọc `digest` `sha256:`).
   - `R\.gitattributes:1-10` (`data/** binary`, `manifest.json text eol=lf`, `*.so`/`*.aar`/`*.jar` binary, `*.pem text eol=lf`) và `R\.gitignore:1-29` (loại trừ `*.jks`, `keystore-password.txt`, `secrets/`, `*.pfx`, `app/android/key.properties`, `Output/*.apk`, `Output/*.exe`, `Output/*.zip`, `Output/*.appxbundle`).
4. **Công cụ sử dụng:**
   - Claude Code (soạn thảo & đồng bộ mã Dart), chuẩn `YomiPlugin` từ `0.6.8`/`0.6.9`, Git/`.gitattributes`.
5. **Kết quả kiểm thử sau khi sửa:**
   - Đã mở kiểm trực tiếp toàn bộ chữ ký API, `manifest.json`, `vpn_presets.json` và 3 tệp `src/core/` trong `R\`.
   - `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới đối với lần chạy chính thức `flutter analyze` và `flutter test test/core_test.dart` tại gốc plugin (chưa thấy log kết quả chạy `core_test.dart` trong `W\logs\` hoặc `REVIEW_swarm1_claude.md`).
6. **Ngày thực hiện:** `09/12/2026`

---

#### Mục 2 — Xây dựng ứng dụng Flutter độc lập (`R\app\`), lớp thay thế host không dùng Isar và cắt bỏ phần chỉ của YomiHub
1. **Hạng mục đã sửa / bổ sung:**
   - Tạo project ứng dụng Flutter độc lập `yomi_vpn` (`0.0.1+1`) tại `R\app\` phụ thuộc `yomihub_plugin_vpn` qua `path: ..`, dùng chung các mô-đun VPN/DNS/DoH/Cloudflare/CloudScraper từ `overlay/` YomiHub (`package:mangayomi/` → `package:yomi_vpn/`).
   - Viết lớp thay thế host (dùng Hive JSON thay Isar, no-op cho `M-Extension-Server`, `cfPort = 0`, `kIsTvBuild = false`) để mã dùng chung không cần viết lại.
   - Viết `R\scripts\dev\strip_vpn_screen.mjs` tự động cắt các màn hình/nút chỉ có ở YomiHub (chọn phạm vi từng tiện ích/Booru, `YomiPluginManagerScreen`) khi đồng bộ `vpn_screen.dart`.
   - Điều chỉnh mặc định `WarpMode.device` cho app VPN độc lập (trong khi giữ mặc định `WarpMode.app` ở `vpn_service.dart` cho YomiHub), và lấy `packageName` Windows động theo tên tệp thực thi.
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - Mã VPN/Cloudflare/DoH trong `R\source\` phụ thuộc trực tiếp vào lớp host của YomiHub (CSDL Isar `Settings`, `MClient` có `cfPort`/`isCloudflare`, `YomiMes` JVM bridge, `StorageProvider`, `BooruStore`, `SourceRepository`, `YomiPluginManagerScreen`), không thể biên dịch độc lập nếu giữ nguyên.
   - Khởi tạo VPN/kiểm tra cập nhật trước `runApp` làm kẹt khung hình đầu trên điện thoại cũ Android 6 (gây màn trắng); đồng thời hiệu ứng mờ `LiquidGlass` nặng gây giật trên thiết bị ≤ 4 nhân (`YomiPerf.reduceEffects`) và `BackdropGroup` trên Windows Impeller GLES làm không vẽ cửa sổ (`liquid_glass.dart:280-282`).
3. **Dòng lệnh / tệp đã sửa:**
   - `R\app\pubspec.yaml:1-68` (`name: yomi_vpn`, `version: 0.0.1+1`, `hive` + `hive_flutter` thay Isar, `flutter_inappwebview`, `flutter_launcher_icons`).
   - `R\app\lib\main.dart:17-51` (`a6InstallCa()` tại dòng 19, `YomiVpnService.defaultWarpMode = WarpMode.device` tại dòng 22, `bootstrap()` tại dòng 23, `unawaited(YomiVpnService.instance.init())` tại dòng 24, `_initWebView2()` tại dòng 25, 29-51).
   - `R\app\lib\app\bootstrap.dart:14-40` (`YomiHive.ensure()`, `YomiPrefs.open()`, `settingsRepository.init()`, `applyLanguage()`, `AppLogger.init()`, bắt `FlutterError.onError` & `PlatformDispatcher.instance.onError`).
   - `R\app\lib\app\yomi_vpn_app.dart:15-77` (`themeModeFromPrefs()`, `YomiVpnApp`, `FadeForwardsPageTransitionsBuilder`, RTL theo `kRtlLanguages`, `YomiSystemInsets` tại dòng 66, `LiquidGlassScope` tại dòng 69).
   - `R\app\lib\app\home_shell.dart:19-83` (4 tab `VPN`, `DNS`, `Kiểm tra`, `Cài đặt` ở dòng 43-48, lazy-build bằng `_built` + `IndexedStack` ở dòng 21, 55-61, tự kiểm cập nhật sau khung đầu ở dòng 27-39).
   - Lớp thay thế host:
     - `R\app\lib\repositories\settings_repository.dart:11-85` (`AppSettings` lưu JSON vào Hive box `yomi_vpn_settings`).
     - `R\app\lib\services\http\m_client.dart:11-85` (`MClient.setCookie`/`cookieFor`, `cfPort = 0` ở dòng 68, `isCloudflare` ở dòng 71-85).
     - `R\app\lib\providers\storage_provider.dart:8-17`, `R\app\lib\router\router.dart:1-3`, `R\app\lib\yomihub\mes\yomi_mes.dart:3-7`, `R\app\lib\utils\platform_utils.dart:1-3`, `R\app\lib\yomihub\app_identity.dart:2-11`.
     - `R\app\lib\modules\more\settings\general\providers\doh_provider_notifier.dart:6-61` và `general_state_provider.dart:4-16`.
   - Mã dùng chung & script cắt phần YomiHub:
     - Chạy `node scripts/dev/strip_vpn_screen.mjs app/lib/yomihub/vpn/vpn_screen.dart` (`R\scripts\dev\strip_vpn_screen.mjs:1-20`) gỡ `_ScopeSourcesScreen`, `YomiPluginManagerScreen` và các import Booru/Manga/Source có trong `R\source\lib\yomihub\vpn\vpn_screen.dart:14, 219, 521, 1364`.
     - `R\app\lib\yomihub\vpn\vpn_service.dart:169, 525` (`static WarpMode defaultWarpMode = WarpMode.app;` dùng chung với YomiHub).
     - `R\app\lib\yomihub\vpn\win\win_vpn.dart:82-83` (`packageName` trả `p.basename(Platform.resolvedExecutable)`).
     - `R\app\lib\yomihub\perf\perf_watchdog.dart:5-9` (`YomiPerf.reduceEffects`), `R\app\lib\yomihub\ui\liquid_glass.dart:282, 299` (`_grouped`, giới hạn sigma blur), `R\app\lib\yomihub\ui\system_insets.dart:15-51` (`YomiSystemInsets`), `R\app\lib\utils\log\logger.dart:52, 120` (`Yomi-VPN-log.txt`, header `Yomi-VPN`).
4. **Công cụ sử dụng:**
   - Claude Code, Node.js (`C:\Program Files\nodejs\node.exe`) chạy `strip_vpn_screen.mjs`.
5. **Kết quả kiểm thử sau khi sửa:**
   - Đã mở kiểm trực tiếp các tệp Dart trong `R\app\lib\` và xác nhận `app/lib/yomihub/vpn/vpn_screen.dart` không còn `_ScopeSourcesScreen`, `PluginManagerScreen` hay `booru_store`.
   - `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới cho `flutter analyze` toàn `app/`, dựng APK/Windows và kiểm thử thực tế trên thiết bị theo `DEVICE_TEST_PLAN_001.md`.
6. **Ngày thực hiện:** `09/12/2026`

---

#### Mục 3 — Tính năng riêng của ứng dụng độc lập: Kiểm tra kết nối (`NetCheck`), Cập nhật GitHub Releases (`UpdateService`) và Màn hình Cài đặt (`SettingsScreen`)
1. **Hạng mục đã sửa / bổ sung:**
   - Xây dựng màn hình **Kiểm tra** (`NetCheckScreen` + `NetCheck`) kiểm tra IP công cộng/ISP, trạng thái Cloudflare WARP, nút thoát Tor và rò rỉ DNS qua đúng tuyến proxy trong app (`YomiVpnState.activeProxy()`) hoặc tunnel toàn hệ thống.
   - Xây dựng dịch vụ tự kiểm tra và tải/cài đặt cập nhật từ GitHub Releases (`YomiHub-Project/Yomi-VPN`) hỗ trợ chọn đúng biến thể Android (`android6` vs Android 7+, theo ABI) và Windows (`x64`/`arm64` `Setup.exe`).
   - Xây dựng màn hình **Cài đặt** gồm: Ngôn ngữ (66+1), Chủ đề (Sáng/Tối/Theo hệ thống), `LiquidGlassSettings`, kiểm tra cập nhật tự động/thủ công, và nhóm Giới thiệu (Phiên bản, Mã nguồn, Trang chủ, Chính sách quyền riêng tư, Nhật ký ứng dụng `AppLogScreen`, Giấy phép GPL-3.0).
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - Trong kiến trúc plugin cũ, chức năng kiểm tra kết nối, trang cài đặt app riêng và trình tự cập nhật APK/Setup.exe thuộc host YomiHub (`R\source\` không có các màn hình này).
   - Người dùng bật proxy trong app (Tor/Xray/SOCKS) cần công cụ tự kiểm tra đúng tuyến của app mà không làm rò rỉ đường dẫn/mật khẩu proxy trên giao diện (`_maskProxy` / che `//***@` trong `net_check.dart:48`).
3. **Dòng lệnh / tệp đã sửa:**
   - `R\app\lib\app\net_check.dart:21-91` (`_client()` bám `YomiVpnState.activeProxy()`, `run()` gọi `ipinfo.io/json`, `www.cloudflare.com/cdn-cgi/trace`, `check.torproject.org/api/ip`, `edns.ip-api.com/json`; che thông tin xác thực proxy ở dòng 48).
   - `R\app\lib\app\net_check_screen.dart:8-104` (hiển thị trạng thái `activeKinds()`, hướng dẫn kiểm toàn thiết bị tại `ipleak.net` / `dnsleaktest.com`, cho phép chọn và nhấn giữ để sao chép từng kết quả).
   - `R\app\lib\app\update\update_service.dart:19-151` (`check()` gọi `apiLatest`, `_pickAsset()` gọi `pickUpdateApk`/`pickWindowsInstaller`, `downloadAndInstall()` đối chiếu `file.length() != a.size`, `install()` mở APK qua `com.yomihub.vpn/update` hoặc chạy `Setup.exe` detached + `exit(0)`).
   - `R\app\lib\app\settings_screen.dart:16-232` (`kRepoUrl`, `kHomeUrl`, `kPrivacyUrl`, `_pickLanguage`, `_pickTheme`, `LiquidGlassSettings`, `_UpdateTile`, `AppLogScreen`, `showLicensePage`).
   - `R\app\lib\yomihub\ui\app_log_screen.dart:14-179` (`parseAppLogInBackground` qua `Isolate.run`, lọc `Chỉ lỗi`, tìm kiếm, sao chép, xóa nhật ký).
4. **Công cụ sử dụng:**
   - Claude Code, `http` / `dart:io` `HttpClient`, gói dùng chung `yomihub_plugin_vpn`.
5. **Kết quả kiểm thử sau khi sửa:**
   - Đã đối chiếu mã nguồn đầy đủ các tệp nêu trên.
   - `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới (cần kiểm thử thực tế chức năng `NetCheck`, luồng cập nhật `UpdateService`, đổi chủ đề/ngôn ngữ/Liquid Glass trên AVD Android 6, Note 9 và Windows 11).
6. **Ngày thực hiện:** `09/12/2026`

---

#### Mục 4 — Tích hợp Android native (`com.yomihub.vpn`) và biến thể Android 6.0 (`minSdk 23`, `-P yv.a6=true`)
1. **Hạng mục đã sửa / bổ sung:**
   - Tổ chức lại mã native Kotlin của ứng dụng sang gói `com.yomihub.vpn` (`MainActivity`, `YomiVpn`, `YomiTunnels`, `YomiWg`, `YomiTorVpnService`, `YomiA6`), trừ `TProxyService` giữ nguyên ở `com.kodjodevf.mangayomi`.
   - Cấu hình `build.gradle.kts` hỗ trợ cả bản Android 7.0+ (`minSdk 24`) và bản Android 6.0 (`-P yv.a6=true`, `minSdk 23`, `vmSafeMode = true`) sử dụng tài nguyên vá tại `R\app\android\a6\`.
   - Bổ sung bộ CA Mozilla (`assets/a6/cacert.pem`) ở cả tầng Dart (`a6_tls.dart`) và tầng Java/Kotlin (`YomiA6.kt`) khi `SDK < 24`, đặt `TMPDIR` về `cacheDir` và trả TrustManager gốc cho Chromium WebView.
   - Antigravity hoàn thiện công thức đối chiếu `BUILD_RECIPE_001.md` (`REVIEW_swarm1_claude.md:7`).
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - Thư viện `libhev-socks5-tunnel.so` đăng ký JNI cứng theo tên lớp `com/kodjodevf/mangayomi/TProxyService` trong `JNI_OnLoad`; đổi tên gói lớp này sẽ làm `YomiTorVpnService` không khởi động được (`TProxyService.kt:5-11`, `04_technical_lesson_bai_hoc_ky_thuat.md:7`).
   - Android 6 (API 23) gặp 5 lỗi gốc: thiếu `CompletableFuture`/API 24+ ở Flutter embedding & WireGuard (`flutter_embedding_release-yh23.jar`, `tunnel-1.0.20260102-yh23.aar`, `YhA6Future.kt`), `FileObserver(File)` ở `tor-android` (`tor-android-0.4.9.13-yh23.aar`), ART `dex2oat` gây SIGSEGV (`vmSafeMode = true`), thiếu CA gốc mới (`CERTIFICATE_VERIFY_FAILED`), và Chromium 44 trên Android 6 từ chối `YomiA6CompositeTrustManager` (`YomiA6.kt:101-109`).
   - Nút Back trên màn hình gốc Android 6 hủy Flutter engine khiến mở lại bị kẹt ở logo (`MainActivity.kt:23-33`).
3. **Dòng lệnh / tệp đã sửa:**
   - `R\app\android\app\build.gradle.kts:20-136` (`val a6 = (project.findProperty("yv.a6") as String?) == "true"`, `namespace/applicationId = "com.yomihub.vpn"`, `minSdk = if (a6) 23 else 24`, `vmSafeMode`, `sourceSets`, `pickFirsts`/`keepDebugSymbols`, `isMinifyEnabled = true`, `isShrinkResources = true`, loại `io.flutter:flutter_embedding_release`, nạp `../a6/libs/*` và `libs/openvpn_library.aar`).
   - `R\app\android\app\src\main\AndroidManifest.xml:4-74` (quyền `FOREGROUND_SERVICE_SYSTEM_EXEMPTED`, `REQUEST_INSTALL_PACKAGES`, `QUERY_ALL_PACKAGES`, `android:label="Yomi-VPN"`, `vmSafeMode="${vmSafeMode}"`, `OpenVPNService`, `.YomiTorVpnService`, `.MainActivity`, `FileProvider`).
   - `R\app\android\app\proguard-rules.pro:1-17` (giữ `org.torproject.jni.**`, `com.wireguard.**`, `de.blinkt.openvpn.**`, `com.kodjodevf.mangayomi.TProxyService`, `com.kodjodevf.mangayomi.YhA6Future`, `com.yomihub.vpn.YomiA6**`).
   - `R\app\android\app\src\main\kotlin\com\kodjodevf\mangayomi\TProxyService.kt:1-27` (giữ gói cũ cho JNI `hev-socks5-tunnel`).
   - `R\app\android\app\src\main\kotlin\com\yomihub\vpn\MainActivity.kt:16-125` (`YomiA6.install`, `finish()` `moveTaskToBack(true)`, kênh `yomihub/vpn`, `yomihub/tunnels`, `com.yomihub/tools`, `com.yomihub.vpn/update`, `installApk`).
   - `R\app\android\app\src\main\kotlin\com\yomihub\vpn\YomiA6.kt:25-132` (`TMPDIR`, `YomiA6CompositeTrustManager`, `calledFromChromium()`), và `R\app\lib\yomihub\a6\a6_tls.dart:14-46` (`a6InstallCa()`).
   - Chuyển gói từ `com.kodjodevf.mangayomi` sang `com.yomihub.vpn` trên `YomiVpn.kt:1`, `YomiTunnels.kt:1`, `YomiWg.kt:1`, `YomiTorVpnService.kt:1, 29-30` (so với `R\source\android\app\src\main\kotlin\com\kodjodevf\mangayomi\YomiVpn.kt:1`).
   - Tài nguyên A6 trong `R\app\android\a6\`: `jniLibs\MANIFEST.txt:1-9` (`libflutter.so`, `libtor.so`, `libyhcompat.so` cho 3 ABI `arm64-v8a`, `armeabi-v7a`, `x86_64`), `kotlin-src\com\kodjodevf\mangayomi\YhA6Future.kt`, `libs\*.jar/*.aar`, `tls\cacert.pem`, `tls\a6_tls.dart.tmpl:1-30`.
   - Lệnh dựng chuẩn bị trong `build.gradle.kts:17` & `W\logs\build_apk_normal_001.txt:4`: `flutter build apk --release --split-per-abi --target-platform ...` (và thêm `-P yv.a6=true` cho Android 6).
4. **Công cụ sử dụng:**
   - Claude Code + Antigravity (`@a6_recipe` biên soạn `BUILD_RECIPE_001.md`), Flutter 3.47.6 / Gradle 9.3.1 / AGP 9.1.0 / Kotlin 2.4.0 (`R\app\android\settings.gradle.kts:20-24`).
5. **Kết quả kiểm thử sau khi sửa:**
   - Trong `W\logs\build_apk_normal_001.txt:1-24` chỉ mới có 24 dòng đầu (khởi chạy `assembleRelease` và cảnh báo JDK/Kotlin); `W\Output\` hiện chưa có tệp `.apk`.
   - `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới (hoàn tất dựng 3 APK Android 7+ và 3 APK Android 6, kiểm `aapt2`/`apksigner`/SHA-256 `jniLibs`, cài và chạy thực tế trên Samsung Note 9 + AVD `OOS_Android6_API23`).
6. **Ngày thực hiện:** `09/12/2026`

---

#### Mục 5 — Hạ tầng dựng và đóng gói Windows (`Yomi-VPN.exe`, `Setup.exe`, `.appxbundle`, portable `.zip`)
1. **Hạng mục đã sửa / bổ sung:**
   - Cấu hình runner Windows (`Yomi-VPN.exe`, manifest chỉ khai báo Windows 10/11, thông tin bản quyền/phiên bản `Runner.rc`).
   - Tạo script nạp môi trường `R\scripts\lib\env.ps1` và script dựng/đóng gói Windows: `build_windows.ps1`, `make_installer_exe.ps1` (kèm `YomiVpnSetup.cs`, `YomiVpnUninstaller.cs`), `make_appxbundle.ps1`, cùng script chuyển đổi `port_installer.mjs`.
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - Bộ script đóng gói của YomiHub 0.6.9 ghi cứng tên `YomiHub`, `YomiHub.exe`, khóa Registry `Uninstall\YomiHub` và thư mục dữ liệu `Documents\YomiHub` / `%APPDATA%\YomiHub`; cần đổi toàn bộ sang `Yomi-VPN` theo bảng đối chiếu ở `BUILD_RECIPE_001.md` §2.3, đồng thời giữ tên thư mục helper `yomihub_bin` vì mã Dart dùng chung `WinProc.binDir` (`win_process.dart:133`) tìm theo tên này.
   - `make_appxbundle_069.ps1` cũ đặt mật khẩu PFX trong script và cần lưu ý không truyền `/nv` cho `makeappx bundle`; `make_appxbundle.ps1` mới ký trực tiếp bằng chứng chỉ trong `Cert:\CurrentUser\My` theo `$cert.Thumbprint` nên không cần `.pfx` hay mật khẩu trong script (`make_appxbundle.ps1:4, 20-26, 87, 94`).
   - Cũng cần hỗ trợ biên dịch `Setup.exe` cho nhánh `-Arch arm64` (`/platform:anycpu`, vì .NET Framework 4.8 chạy AnyCPU gốc trên Windows ARM64 — `make_installer_exe.ps1:21`) dù Flutter 3.47.6 trên máy x64 chưa hỗ trợ cross-build Flutter Windows ARM64 (`04_technical_lesson_bai_hoc_ky_thuat.md:12`).
3. **Dòng lệnh / tệp đã sửa:**
   - `R\app\windows\CMakeLists.txt:7` (`set(BINARY_NAME "Yomi-VPN")`), `R\app\windows\runner\Runner.rc:92-99` (`CompanyName` `"YomiHub Project"`, `OriginalFilename` `"Yomi-VPN.exe"`), `R\app\windows\runner\runner.exe.manifest:10-12` (hỗ trợ Windows 10 & 11).
   - `R\scripts\lib\env.ps1:1-15` (nạp `FLUTTER_ROOT`, `JAVA_HOME`, `ANDROID_HOME`, `PUB_CACHE`, `GRADLE_USER_HOME`, `YV_EMU`, `YV_WINSDK` từ `D:\yh`).
   - `R\scripts\build\build_windows.ps1:5-74` (`flutter build windows --release`, chép 6 DLL VC++ CRT ở dòng 27-33, chép `xray.exe`/`tor.exe`/`lyrebird.exe`/`pt_config.json` từ `D:\yh\win_deps` vào `yomihub_bin` ở dòng 38-57, ghi `version.json` ở dòng 59-60, nén portable zip dùng `/` ở dòng 63-73).
   - `R\scripts\dev\port_installer.mjs:1-30` (chuyển mẫu C# từ YomiHub sang `R\scripts\packaging\installer\YomiVpnSetup.cs` và `YomiVpnUninstaller.cs`).
   - `R\scripts\packaging\make_installer_exe.ps1:1-56` (nén `payload.zip`, biên dịch `Uninstall Yomi-VPN.exe` rồi `Yomi-VPN-<ver>-windows-<arch>-Setup.exe` bằng `C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe`, kiểm chữ ký PE `0x4D 0x5A`).
   - `R\scripts\packaging\installer\YomiVpnSetup.cs:35-37, 83-91, 201, 211, 249-274, 284-309, 370-378` (`RegKey` `Uninstall\Yomi-VPN`, `UninstName`, `WaitUnlocked`, nhúng `AppZip` & `Uninstaller`, shortcut Desktop/Start Menu qua tệp tạm ASCII, ghi registry `HKCU\...`).
   - `R\scripts\packaging\installer\YomiVpnUninstaller.cs:33, 74, 221-228, 241, 253-268, 287-298` (gỡ 2 giai đoạn qua `%TEMP%`, giữ `Documents\Yomi-VPN` khi `/quiet`, xóa `yomihub_bin`, `EBWebView` khi `/purge`, `ScheduleSelfCleanup`).
   - `R\scripts\packaging\make_appxbundle.ps1:1-117` (sinh 5 ảnh AppX từ `assets/icon/Yomi-VPN_512.png`, `AppxManifest.xml` `Version="$verQuad"`, `makeappx pack ... /nv /o`, `makeappx bundle ... /o /bv $verQuad`, ký bằng `signtool` theo thumbprint, xuất `Yomi-VPN-RootCA.cer`, `Install-Yomi-VPN.bat`, `Install-Yomi-VPN.ps1`).
4. **Công cụ sử dụng:**
   - PowerShell 5.1, Node.js (`port_installer.mjs`), C# compiler `.NET 4` (`csc.exe`), Windows SDK `makeappx.exe` & `signtool.exe`.
5. **Kết quả kiểm thử sau khi sửa:**
   - Đã mở kiểm toàn bộ các script và tệp C#; trong `W\Output\` hiện chưa có tệp `.exe` / `.zip` / `.appxbundle`.
   - `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới (chạy `build_windows.ps1`, `make_installer_exe.ps1`, `make_appxbundle.ps1` và kiểm thử cài đặt/gỡ bỏ/chạy app trên Windows 11).
6. **Ngày thực hiện:** `09/12/2026`

---

#### Mục 6 — Bản địa hóa 66 ngôn ngữ (+ tiếng Việt gốc), rút gọn khóa dùng thật và đổi thương hiệu hiển thị
1. **Hạng mục đã sửa / bổ sung:**
   - Rút gọn bộ chuỗi i18n từ kho YomiHub (66 tệp) xuống đúng tập khóa mà `R\app\lib\` thực sự gọi (`307` khóa) kèm bản dịch đầy đủ cho `22` khóa giao diện mới của Yomi-VPN trên toàn bộ 66 ngôn ngữ đích.
   - Bổ sung `YomiBrand.apply` trong `YomiTr.get` để chuyển chuỗi `"YomiHub"` sang `"Yomi-VPN"` khi hiển thị mà không làm lệch khóa tra cứu dùng chung.
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - Bản trích i18n ban đầu từ `Y\overlay\lib\yomihub\vpn\` (`audit/audit-0.0.1/antigravity/i18n/vpn_keys.json` — 345 khóa, theo `REVIEW_swarm1_claude.md:8`) chứa 62 khóa thuộc phần YomiHub đã bị cắt bỏ (`source`/Booru/Manga), trong khi thiếu một số chuỗi mới của `NetCheckScreen`/`UpdateService`/`SettingsScreen`.
   - Một số tệp ngôn ngữ thiếu bản dịch cho 22 khóa mới (`app/i18n/en.json`) và 2 khóa Auto-Tor của 48 ngôn ngữ (`REVIEW_swarm1_claude.md:15, 24-26`).
   - PowerShell 5 `ConvertFrom-Json` không phân biệt hoa/thường gây hỏng khóa JSON (`04_technical_lesson_bai_hoc_ky_thuat.md:5`), do đó toàn bộ xử lý JSON phải chạy bằng Node.js `JSON.parse`.
3. **Dòng lệnh / tệp đã sửa:**
   - `R\scripts\dev\i18n_subset.mjs:1-78` (chạy `node scripts/dev/i18n_subset.mjs "<YomiHub>/overlay/assets/yomihub_i18n"`, xuất `R\app\i18n\KEYS.json:1-309`, `R\app\i18n\MISSING_en.json:1` (`[]`), `R\app\i18n\COVERAGE.txt:1-66`, và 66 tệp trong `R\app\assets\yomihub_i18n\`).
   - `R\scripts\dev\i18n_new_keys.mjs:1-27` (22 khóa cho 14 ngôn ngữ chính `zh`, `zh_Hant`, `ja`, `ko`, `es`, `es_419`, `fr`, `de`, `ru`, `pt`, `pt_BR`, `id`, `th`, `ar` + `R\app\i18n\en.json:1-24`).
   - Đợt 1 Antigravity (`@i18n` Phần I-bis): dịch 51 ngôn ngữ còn lại trong `W\audit\audit-0.0.1\antigravity\i18n\new_keys\*.json` + bổ sung 2 khóa Auto-Tor cho 48 ngôn ngữ từ `W\audit\audit-0.0.1\antigravity\i18n\*.json`, được Claude hợp nhất vào `R\app\i18n\` (`REVIEW_swarm1_claude.md:24-26`).
   - `R\app\lib\app\languages.dart:3-73` (`kLanguageNames` 67 mục gồm `vi` + 66 ngôn ngữ, `kRtlLanguages = {'ar', 'fa', 'he', 'ur'}`) và `R\app\lib\yomihub\i18n\yomi_tr.dart:20-29, 60-63, 252-257` (`YomiBrand.apply`).
4. **Công cụ sử dụng:**
   - Node.js v24 (`C:\Program Files\nodejs\node.exe`), `flutter test` (`app/test/widget_test.dart`), `check_i18n.mjs` của Antigravity.
5. **Kết quả kiểm thử sau khi sửa:**
   - **ĐẠT** phần kiểm tra tự động: `R\app\i18n\COVERAGE.txt:1-66` ghi nhận **66/66 ngôn ngữ đạt 307/307 khóa**; `REVIEW_swarm1_claude.md:16, 24-26` xác nhận `app/test/widget_test.dart` (`flutter test`) **PASS** và 51/51 tệp `new_keys/*.json` hợp lệ qua Node.
   - `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới đối với kiểm thử chuyển đổi ngôn ngữ và bố cục RTL (`ar`, `fa`, `he`, `ur`) trực tiếp trên giao diện thiết bị/Windows (`TC-AVD6-11`, `TC-N9-11`, `TC-WIN-11`).
6. **Ngày thực hiện:** `09/12/2026`

---

#### Mục 7 — Kiểm thử tự động (`core_test.dart`, `widget_test.dart`) và lập kế hoạch kiểm thử trên thiết bị
1. **Hạng mục đã sửa / bổ sung:**
   - Viết bộ unit test `R\test\core_test.dart` kiểm tra logic so sánh phiên bản và chọn đúng asset cập nhật cho Android 7+, Android 6 (`android6`), thiết bị 32-bit và Windows (`x64`/`arm64`).
   - Viết bộ widget/i18n test `R\app\test\widget_test.dart` bảo vệ tính toàn vẹn của 66 tệp ngôn ngữ và placeholder `{p\d}`.
   - Antigravity lập kế hoạch kiểm thử 43 ca trên 3 môi trường (`DEVICE_TEST_PLAN_001.md`) và bảng mẫu bằng chứng (`r2/tests_README.md`).
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - Trước bản `0.0.1`, repo chưa có bất kỳ tệp test tự động hay quy trình kiểm chứng bằng chứng thiết bị (`tests/test app/`).
   - Cần chặn nguy cơ hồi quy khi chọn nhầm APK Android 7+ cho Android 6 hoặc cài nhầm APK `arm64` cho thiết bị 32-bit, cũng như tránh lặp lại việc thiếu khóa/lệch placeholder khi đồng bộ i18n.
3. **Dòng lệnh / tệp đã sửa:**
   - `R\test\core_test.dart:1-74` (3 nhóm test: `compareVersions` ở dòng 18-27, `pickUpdateApk` ở dòng 29-62, `pickWindowsInstaller` ở dòng 64-73).
   - `R\app\test\widget_test.dart:9-39` (3 ca: `English covers every key used by the app` ở dòng 13-16, `language files hold only used keys and valid placeholders` ở dòng 18-31, `every language in the picker has a file` ở dòng 33-38).
   - `W\audit\audit-0.0.1\antigravity\DEVICE_TEST_PLAN_001.md` (43 ca: 14 ca AVD Android 6 `OOS_Android6_API23`, 14 ca Samsung Note 9 Android 10, 15 ca Windows 11, đều có kiểm ngoài app qua `api.ipify.org` / `ipleak.net` / `dnsleaktest.com`) và `W\audit\audit-0.0.1\antigravity\r2\tests_README.md`.
4. **Công cụ sử dụng:**
   - `flutter_test` (Dart 3.13.5 / Flutter 3.47.6), Antigravity (`/swarm` Phần Q & T).
5. **Kết quả kiểm thử sau khi sửa:**
   - `R\app\test\widget_test.dart` (`flutter test`): **PASS** (`REVIEW_swarm1_claude.md:16`).
   - `R\test\core_test.dart` và toàn bộ 43 ca kiểm thử thiết bị/Windows: `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới.
6. **Ngày thực hiện:** `09/12/2026`

---

#### Mục 8 — Thiết lập Bộ nhớ thứ hai (`A.I Brain - Second Brain`), tài liệu web/README và tự lưu tiến độ (`dev-0.0.1`)
1. **Hạng mục đã sửa / bổ sung:**
   - Khởi tạo bộ 13 tệp `W\A.I Brain - Second Brain\00`..`12`: Claude hoàn thiện 6 tệp cốt lõi (`00`, `01`, `04`, `06`, `09`, `10`); Antigravity soạn nháp 7 tệp còn lại (`02`, `03`, `05`, `07`, `08`, `11`, `12`) tại `r2/second_brain/`.
   - Tạo script tự lưu 5 phút/lần `R\scripts\autosave\autosave_progress_001.ps1` đồng bộ tài liệu chung vào `R\`, commit + push có chọn lọc lên nhánh `dev-0.0.1` và chụp ảnh ghi chú tác nhân vào `audit\audit-0.0.1\backup\autosave\`.
   - Antigravity hoàn thiện bản nháp tài liệu phát hành & GitHub Pages (`docs_draft/` gồm `README.md`, `FEATURE_PROOF.md`, `index.html`, `privacy.html`, `en/index.html`, `en/privacy.html`), bảng mẫu bằng chứng (`r2/tests_README.md`), nháp Second Brain (`r2/second_brain/`) và bản nháp ghi chú kỹ thuật này (`r2/TECHNICAL_UPDATE_NOTES_0.0.1_draft.md`); Phần R (`r2/RELEASE_NOTES_v0.0.1.md`, `r2/CHANGELOG_entry.md`) do tác tử `@release` phụ trách song song.
2. **Lỗi đã phát hiện (hoặc vấn đề gốc cần xử lý):**
   - `R\README.md:1-35` hiện vẫn đang mô tả trạng thái chỉ là plugin `yomihub_plugin_vpn`, `R\docs\` hiện chưa có tệp GitHub Pages, `R\CHANGELOG.md` chưa có mục `0.0.1`, và `W\TECHNICAL_UPDATE_NOTES.md:1-6` mới chỉ có phần đầu trang chưa có nhật ký kỹ thuật `0.0.1`.
   - Cần cơ chế tự lưu định kỳ tránh mất tiến độ của nhiều tác nhân song song nhưng không được commit lên `main` hay làm lộ bí mật/tệp nhị phân lớn.
3. **Dòng lệnh / tệp đã sửa:**
   - `R\scripts\autosave\autosave_progress_001.ps1:1-82` (nhánh `dev-0.0.1` ở dòng 10, danh sách whitelist đường dẫn `$paths` ở dòng 15-16, dừng bằng `W\jobs\STOP_AUTOSAVE_001` ở dòng 24, chu kỳ `Start-Sleep 300` ở dòng 80).
   - `W\A.I Brain - Second Brain\00_README_READ_FIRST_DOC_TRUOC.md:1-30`, `01_architecture_kien_truc.md:1-31`, `04_technical_lesson_bai_hoc_ky_thuat.md:1-18`, `06_tools_used_cong_cu_su_dung.md:1-24`, `09_A.I._agent orchestration_dieu_phoi_tac_nhan.md:1-17`, `10_project_directory_structure_cau_truc_thu_muc_du_an.md:1-27`.
   - Bản nháp của Antigravity trong `W\audit\audit-0.0.1\antigravity\`: `BUILD_RECIPE_001.md`, `DEVICE_TEST_PLAN_001.md`, `docs_draft/*`, `r2/second_brain/*`, `r2/tests_README.md`, `r2/TECHNICAL_UPDATE_NOTES_0.0.1_draft.md`.
4. **Công cụ sử dụng:**
   - PowerShell 5.1 (`autosave_progress_001.ps1`), Git (`dev-0.0.1`), Node.js (kiểm tra URL/JSON), Claude Code + Antigravity `/swarm` (đợt 1 & đợt 2).
5. **Kết quả kiểm thử sau khi sửa:**
   - `W\logs\autosave_001.txt:1-3` ghi nhận lượt chạy đầu lúc `10:54:08` đã commit 19 tệp, `push exit 0`, và chụp 130 tệp ghi chú sang `backup\autosave\20261209_1054`.
   - Đợt 1 Antigravity (`BUILD_RECIPE_001.md`, `i18n/new_keys`, `DEVICE_TEST_PLAN_001.md`, `docs_draft/`) đã kiểm chéo **ĐẠT** (`REVIEW_r1.md:105-115`); phần hợp nhất bản nháp vào `R\`, `W\TECHNICAL_UPDATE_NOTES.md`, `W\A.I Brain - Second Brain\` và phát hành từ `main`: `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới.
6. **Ngày thực hiện:** `09/12/2026`

---

### Các phần đã hoàn tất trước khi phát hành `v0.0.1`
- `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới: Chạy chính thức `flutter analyze` (plugin gốc & `app/`) và `flutter test test/core_test.dart`.
- `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới: Hoàn tất dựng 3 APK Android 7+, 3 APK Android 6 (`-P yv.a6=true`), bản Windows x64 (`Setup.exe`, `.appxbundle`, portable `.zip`), kiểm `aapt2`/`apksigner`/SHA-256/`SHA256SUMS.txt`.
- `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới: Thực hiện 43 ca kiểm thử thực tế trên AVD Android 6 (`OOS_Android6_API23`), Samsung Note 9 (Android 10) và Windows 11, lưu ảnh/video/log (đã che thông tin nhạy cảm) vào `R\tests\test app\`.
- `KẾT QUẢ:` xem *Kết quả 0.0.1* bên dưới: Hợp nhất các bản nháp từ `audit\audit-0.0.1\antigravity\` (`docs_draft/`, `r2/`) vào `R\` và `W\`, hợp nhất `dev-0.0.1` → `main` và phát hành GitHub Release `v0.0.1`.

### Kết quả 0.0.1 (Claude, 09/12/2026) — kiểm thử, lỗi tìm thấy khi kiểm thử, lệnh, công cụ

#### A. Kiểm thử tự động
| Lệnh | Kết quả |
|---|---|
| `flutter analyze` (gốc plugin) | Sạch |
| `flutter test test/core_test.dart` (gốc plugin) | 8/8 ĐẠT (compareVersions, pickUpdateApk android6/ABI, pickWindowsInstaller) |
| `cd app; flutter analyze` | 1 info cũ trong mã dùng chung `cf_challenge.dart:338` (curly braces) — không sửa để giữ giống YomiHub |
| `cd app; flutter test` | 3/3 ĐẠT (i18n: en đủ khóa, chỉ khóa dùng thật, placeholder, mọi ngôn ngữ trong danh sách có tệp) |
| `node scripts/dev/i18n_subset.mjs <YomiHub>/overlay/assets/yomihub_i18n` | 329 khóa × 66 ngôn ngữ = 329/329 mỗi ngôn ngữ (`app/i18n/COVERAGE.txt`) |

#### B. Dựng bản phát hành (`scripts/build/build_all.ps1`)
| Tệp | Dung lượng | Ghi chú |
|---|---|---|
| `Yomi-VPN-0.0.1-arm64-v8a.apk` / `armeabi-v7a` / `x86_64` | 35,7 / 35,8 / 38,2 MB | minSdk 24 |
| `Yomi-VPN-0.0.1-android6-arm64-v8a.apk` / `armeabi-v7a` / `x86_64` | 36,0 / 36,0 / 38,4 MB | minSdk 23, `vmSafeMode=true`, libflutter vá + libyhcompat (kiểm bằng `aapt2 dump badging` và so kích thước `.so`) |
| `Yomi-VPN-0.0.1-windows-x64-Setup.exe` | 41,3 MB | cài vào `%LOCALAPPDATA%\Yomi-VPN`, Start menu, mục gỡ trong Installed apps, `/quiet` |
| `Yomi-VPN-0.0.1-windows-x64-portable.zip` | 40,5 MB | thư mục `Yomi-VPN/` + VC++ CRT + `yomihub_bin` (xray, tor, lyrebird, geoip) |
| `Yomi-VPN-0.0.1-windows.appxbundle` + `Yomi-VPN-RootCA.cer` + `Install-Yomi-VPN.bat/.ps1` | 41,6 MB | ký bằng chứng chỉ tự tạo trong `Cert:\CurrentUser\My` (không có pfx/mật khẩu) |
| `SHA256SUMS.txt` | — | SHA-256 của mọi tệp trên |
| Windows ARM64 | — | **Không dựng được**: Flutter 3.47 chỉ dựng Windows cho kiến trúc của máy đang dựng (máy dựng là x64). Máy Windows 11 ARM64 chạy bản x64 qua giả lập. Bộ chọn bản cập nhật đã có nhánh rơi về x64. |
| Windows 7 / x86 | — | Không hỗ trợ (ghi rõ trong README và Release). |

#### C. Kiểm thử trên thiết bị (ảnh + video trong `tests/test app/`, IP nhà đã che bằng `scripts/dev/redact_evidence.ps1`)
**Samsung Galaxy Note 9 (SM-N960N, Android 10, arm64) — `note9/`**
| Ca | Kết quả |
|---|---|
| Cài, mở lạnh | ĐẠT — TotalTime 2030 ms (bản cuối 2626 ms), không bị thanh hệ thống che |
| Kiểm tra kết nối khi tắt VPN | ĐẠT — IP nhà mạng, warp=off, IsTor=false, DNS nhà mạng (ảnh đã che) |
| WARP toàn thiết bị | ĐẠT — trong app: IP Cloudflare AS13335, warp=on; ngoài app: `cloudflare.com/cdn-cgi/trace` warp=on, ipleak.net chỉ thấy 2 DNS Cloudflare (không rò DNS) |
| Tor toàn thiết bị | ĐẠT — "Tor • Đã kết nối • HTTP 8118 • SOCKS 9050"; ngoài app: check.torproject.org "Congratulations"; trong app IsTor=true |
| VPN Gate / SoftEther | ĐẠT — tải 97 máy chủ; hộp thoại "Chỉ bật được 1 dịch vụ VPN" đúng; kết nối Nhật Bản; ngoài app ipleak.net: IP Nhật (SoftEther), không lộ IP nhà |
| Đổi ngôn ngữ (Việt → English), Liquid Glass, chủ đề Sáng, kiểm tra cập nhật | ĐẠT — "You are on the latest version" |
| DoH bật/tắt, chọn nhà cung cấp | ĐẠT |
| APK bản cuối (sau khi sửa lỗi) | ĐẠT — "Auto (fastest)" đã dịch |

**AVD Android 6.0 (API 23, x86_64, `OOS_Android6_API23`) — `avd_android6/`**
| Ca | Kết quả |
|---|---|
| Cài APK `android6-x86_64`, mở | ĐẠT — TotalTime 1638 ms |
| HTTPS trên Android 6 (bộ CA đi kèm) | ĐẠT — kiểm tra kết nối lấy được IP, WARP, Tor, DNS |
| WARP toàn thiết bị | ĐẠT — trình duyệt hệ thống (Chrome 44) mở `cdn-cgi/trace`: warp=on |
| **Lần 2 (bản dựng lại 14:2x, `avd_android6/r2/`)**: cài đè, WARP tự bật lại | ĐẠT — tab Kiểm tra hiện "VPN đang bật • warp" ngay (lỗi 9 đã sửa); IP Cloudflare, warp=on, DNS Cloudflare HK; trình duyệt hệ thống `cdn-cgi/trace` warp=on |
| Lần 2: chuyển WARP → Tor | ĐẠT — hộp thoại "Chỉ bật được 1 dịch vụ VPN"; "Tor • Connected • HTTP 8118 • SOCKS 9050 • Whole device" sau ~5 s; trình duyệt hệ thống `ip-api.com` (HTTP) → IP thoát Tor ở Luxembourg (proxy=true). Trang HTTPS dùng Let's Encrypt (check.torproject.org) bị trình duyệt Android 6 báo lỗi chứng chỉ vì kho CA của hệ thống cũ — app chỉ cài CA cho chính nó, không phải lỗi app |

**Windows 11 x64 (26H2, build 26300) — `windows/`**
| Ca | Kết quả |
|---|---|
| `Setup.exe /quiet` | ĐẠT — exit 0, `HKCU\…\Uninstall\Yomi-VPN` (DisplayVersion 0.0.1, Publisher YomiHub Project), lối tắt Start menu |
| Mở ứng dụng | Bản đầu: **cửa sổ trắng** (lỗi 5 bên dưới) → sau khi sửa: ĐẠT, hiện đủ 4 tab, chữ tiếng Anh theo ngôn ngữ hệ thống |
| `tor.exe` đi kèm (`yomihub_bin\tor`) | ĐẠT — tự khởi động, `curl --socks5-hostname` tới check.torproject.org/api/ip: `IsTor:true` |
| Bật WARP từ giao diện (bản đầu, 14:05) | **TRƯỢT** — "Connected" nhưng tab Kiểm tra: 4 dòng `HandshakeException` qua `127.0.0.1:10809` → lỗi 8, đã sửa (`windows/w02b`, `wv01`) |
| Bản sửa (portable, chạy **ngoài** gói Claude bằng Explorer, 14:55–14:58): WARP | ĐẠT — Connected ~20–25 s; tab Kiểm tra cập nhật ngay; IP Cloudflare AS13335, warp=on, DNS Cloudflare; Cốc Cốc `cdn-cgi/trace` warp=on; ipleak.net: IP + 2 DNS Cloudflare (`w04`–`w06`) |
| Bản sửa: Tor (proxy hệ thống) | ĐẠT — "Connected • HTTP 10809 • SOCKS 9150" ~40 s; Cốc Cốc check.torproject.org "Congratulations. This browser is configured to use Tor" (`w07`, `w08`) |
| Tắt VPN | ĐẠT — proxy hệ thống được khôi phục, `cdn-cgi/trace` về IP nhà, warp=off (`w09`) |
| **Đã biết:** WebRTC | ipleak.net phần WebRTC vẫn thấy IP thật (IPv4 + IPv6) ở chế độ "toàn máy tính" = proxy hệ thống: WebRTC/UDP không đi qua HTTP proxy. Không phải lỗi mới — giới hạn của chế độ proxy; muốn che WebRTC cần tắt WebRTC trong trình duyệt/tiện ích chặn WebRTC, hoặc dùng WireGuard/OpenVPN (TUN) thay vì proxy |
| **Đã biết (giao diện):** banner WebView2 | Sau khi bật một dịch vụ, banner "WebView2 … only changes route after restarting" chèn lên đầu danh sách làm các mục bị đẩy xuống — bấm tiếp dễ trúng mục khác. Để bản sau |
| Kiểm thử trong gói Claude | Khi chạy từ phiên Claude (gói MSIX), tệp **và registry HKCU** bị ảo hoá: proxy hệ thống ghi vào bản ảo nên trình duyệt thật không thấy (lỗi giả, không phải lỗi app); Setup cài vào `…PackagesClaude_…LocalCache`. Kiểm thử Windows phải chạy app từ Explorer hoặc trong Windows Sandbox |

**Windows Sandbox (Windows 11 24H2 sạch) — `windows_sandbox/`**
| Ca | Kết quả |
|---|---|
| `Setup.exe /quiet` khi Smart App Control bật (mặc định của Sandbox) | **BỊ CHẶN** — "An Application Control policy has blocked this file" (exe chưa ký số) → lỗi 11, giới hạn đã biết |
| Tắt SAC trong Sandbox (`VerifiedAndReputablePolicyState=0`, `CiTool --refresh`) rồi `Setup.exe /quiet` | ĐẠT — exit 0, đủ tệp + `Uninstall Yomi-VPN.exe`, khoá Uninstall, Start menu; app chạy, `win_render_state`: `result=ok present=flip` (không cửa sổ trắng trên máy sạch) |
| Bật VPN trong Sandbox | Không làm được: nội dung cửa sổ Sandbox bị chặn chụp (Windows Graphics Capture ra màu đen) nên không điều khiển giao diện được — VPN đã kiểm ở dòng "Bản sửa" phía trên |

#### D. Lỗi tìm thấy khi kiểm thử và cách sửa
1. **Tor: dòng "Địa chỉ IP hiện tại" báo `HttpException: HTTP 403`** — ipinfo.io chặn nút thoát Tor. Sửa `app/lib/app/net_check.dart`: thử ipinfo.io → `ip-api.com` → `api.ipify.org`.
2. **Tên quốc gia trong "Quốc gia đích đến" không dịch** ("Tự động (nhanh nhất)") — chuỗi được truyền vào `tr()` gián tiếp qua map hằng nên bộ trích khóa bỏ sót. Sửa `scripts/dev/i18n_subset.mjs`: giữ thêm mọi chuỗi có ký tự ngoài ASCII mà tệp `en.json` của YomiHub có dịch (307 → 329 khóa).
3. **Chữ của Material (nhãn TalkBack "Tab 1 trong tổng số 4", hộp thoại hệ thống) không đổi theo ngôn ngữ chọn trong app** — `MaterialApp` chỉ khai báo `en`, `vi` và không đặt `locale`. Sửa `app/lib/app/yomi_vpn_app.dart`: `locale` theo `YomiTr.lang`, `supportedLocales` = mọi ngôn ngữ của app mà Material hỗ trợ (rơi về ngôn ngữ gốc rồi `en`).
4. **Bật Liquid Glass thì nút "Kiểm tra" bị thanh tab che** — thanh tab nổi (`extendBody`), Scaffold đặt FAB theo bàn phím chứ không theo phần đệm dưới. Sửa `app/lib/app/net_check_screen.dart`: nâng FAB bằng `MediaQuery.paddingOf(context).bottom`.
5. **Windows 11: cửa sổ trắng mãi** (Dart vẫn chạy, đã vẽ khung đầu) — cùng lỗi YomiHub 0.4.4–0.5.7.1 đã gặp: Flutter 3.47 vẽ bằng Impeller/ANGLE, swap chain kiểu blt. Sửa: chép `main.cpp` của runner YomiHub (`yh_present` swap chain flip-model + `yh_render` chọn GPU/Impeller, mặc định Skia) bằng `scripts/dev/port_runner.mjs` (đổi thư mục cấu hình sang `%APPDATA%\YomiHub Project\Yomi-VPN`, biến môi trường `YOMIVPN_GPU|IMPELLER|RENDER_AUTO|PRESENT`, bỏ app_links). Trạng thái ghi ở `win_render_state.txt`: `result=ok present=flip`. Đồng thời `main.dart` không chờ WebView2 trước `runApp` nữa (chỉ bộ giải Cloudflare cần, có timeout 20 s).
6. **Môi trường dựng Windows** — (a) PowerShell 5 biến dòng stderr của `flutter` thành lỗi khi chuyển hướng: chạy qua `cmd /c`; (b) `flutter_inappwebview_windows` cần `nuget.exe`: thêm `D:\yh\tools\nuget` vào PATH và xoá `CMakeCache.txt` cũ (giữ `NUGET-NOTFOUND`); (c) `make_appxbundle.ps1` chọn nhầm Windows SDK 10.0.15063 (thư mục nào cũng tên `x64`): sắp theo phiên bản thư mục cha và chỉ lấy SDK có `makeappx.exe`.
7. **Android 6: hợp nhất manifest lỗi** "minSdkVersion 23 cannot be smaller than 24 declared in tor-android-…-yh23.aar" — thêm `<uses-sdk tools:overrideLibrary="…"/>` vào `AndroidManifest.xml` (các thư viện này đã được vá cho API 23).
8. **Windows: bật WARP báo "Đã kết nối" nhưng không trang nào vào được** (kiểm thử giao diện Windows 11, 14:05–14:07: tab Kiểm tra cả 4 dòng `HandshakeException: Connection terminated during handshake`, đường đi `http://127.0.0.1:10809`). Xray mở cổng 10808/10809 nhưng phiên WireGuard không chuyển dữ liệu; một Xray mới với **đúng cấu hình đó** cho `warp=on` ở cổng 2408/500/1701/854 → UDP không bị chặn, phiên đầu bị kẹt (khả năng do vừa đăng ký tài khoản WARP). Trên Windows mã cũ không kiểm tra gì (`reached = !Platform.isAndroid`). Sửa `app/lib/yomihub/vpn/vpn_service.dart`: Windows cũng kiểm `cdn-cgi/trace` **qua proxy cục bộ** (`_warpReachable(viaLocalProxy: true)`), không đạt thì khởi động lại Xray ở cổng kế tiếp (2408 → 500 → 4500 → 1701 → 854), hết cổng thì tắt WARP và báo lỗi. Video trước khi sửa: `tests/test app/windows/wv01_warp_fail_before_fix.mp4`.
9. **Tab Kiểm tra vẫn ghi "VPN đang tắt" sau khi bật VPN ở tab VPN** (tới khi bấm Kiểm tra) — các tab sống song song, màn hình không nghe `YomiVpnService`. Sửa `app/lib/app/net_check_screen.dart`: `addListener` → `setState`. Đã xác nhận trên AVD Android 6 (`avd_android6/b02_check_tab_status.png`).
10. **Windows: hộp thoại "flutter_secure_storage_windows_plugin.dll / url_launcher_windows_plugin.dll was not found"** — không phải lỗi gói: phiên Claude chạy trong gói MSIX của ứng dụng Claude nên `Setup.exe` chạy từ đó bị **ảo hoá** vào `…\Packages\Claude_…\LocalCache\Local\Yomi-VPN`; thư mục thật `%LOCALAPPDATA%\Yomi-VPN` chỉ còn bản cài dở từ trước. Bài học: kiểm cài đặt trong Windows Sandbox (mục C) hoặc chạy Setup từ Explorer.
11. **Windows 11 có Smart App Control bật: `Setup.exe` bị chặn** ("An Application Control policy has blocked this file") — thấy trong Windows Sandbox (24H2 bật SAC mặc định); exe chưa ký số. Máy chủ dự án đã tắt SAC nên không gặp. Hướng xử lý về sau: ký số bằng chứng thư code-signing tin cậy (Authenticode); hiện ghi trong ghi chú phát hành là giới hạn đã biết.

#### E. Công cụ và lệnh mới
- `scripts/build/build_android.ps1 [-Only normal|a6]`, `scripts/build/build_all.ps1 [-Arm64]` (dựng tất cả + `SHA256SUMS.txt`), `scripts/build/build_windows.ps1 -Arch x64`.
- `scripts/packaging/make_installer_exe.ps1`, `scripts/packaging/make_appxbundle.ps1`.
- `scripts/dev/adb_test.ps1 -Serial <id> -Evidence <dir>` (Shot/Tap/TapText/RecStart/RecStop; screencap ra `/sdcard` rồi pull, quay video trong cùng một lệnh PowerShell).
- `scripts/dev/redact_evidence.ps1` (che IP nhà bằng ô xám — ffmpeg `drawbox`, không dùng làm mờ), `scripts/dev/port_runner.mjs`, `scripts/release/publish_github_release.ps1` (token lấy từ Git Credential Manager, không in ra).
- Chụp cửa sổ Flutter trên Windows: GDI (`gdigrab`, `PrintWindow`) chỉ ra màu trắng với swap chain GPU; dùng Windows Graphics Capture: `ffmpeg -f lavfi -i "gfxcapture=window_exe=Yomi-VPN.exe,hwdownload,format=bgra"`.
- ffmpeg 9.0.2: `D:\yh\tools\ffmpeg-9.0.2-essentials_build\bin`.

#### F. Mã dùng chung cần chuyển ngược về YomiHub
- `win_vpn.dart`: `packageName` = `p.basename(Platform.resolvedExecutable)`.
- `YomiVpnService.defaultWarpMode` (YomiHub giữ mặc định chỉ app).
- `net_check` dự phòng IP (nếu YomiHub dùng ipinfo.io qua Tor).
- Bộ trích khóa i18n: chuỗi truyền gián tiếp vào `tr()`.
