# 04 — Bài học kỹ thuật

| # | Vấn đề | Nguyên nhân | Cách làm đúng |
|---|---|---|---|
| 1 | Mô tả tiếng Việt trong pubspec bị hỏng | PowerShell 5 `Get-Content -Raw \| Set-Content` ghi ANSI | Sửa tệp bằng node/bash hoặc `-Encoding UTF8`; với JSON dùng `JSON.parse` của node, không dùng ConvertFrom-Json |
| 2 | SHA `data/vpn_presets.json` trong manifest lệch sau checkout | `core.autocrlf=true` đổi LF→CRLF | `.gitattributes`: `data/** binary`, `manifest.json text eol=lf` |
| 3 | `TProxyService` không chạy khi đổi gói | `libhev-socks5-tunnel.so` tìm JNI `com/kodjodevf/mangayomi/TProxyService` | Giữ lớp này ở gói cũ, keep trong proguard |
| 4 | Máy không có Python | — | Dùng node (`C:\Program Files\nodejs`) cho script hỗ trợ (`scripts/dev/*.mjs`) |
| 5 | Regex có `\` hỏng khi viết qua heredoc bash | bash xử lý ký tự thoát | Viết tệp bằng công cụ Write |
| 6 | `node scripts/...` báo MODULE_NOT_FOUND | cwd đang ở `app/` | Chạy script từ gốc repo |
| 7 | Android 6 lỗi CERTIFICATE_VERIFY_FAILED | Thiếu CA gốc mới | `a6InstallCa()` (Dart, đọc `assets/a6/cacert.pem`) + `YomiA6` (Kotlin) khi SDK < 24 |
| 8 | Flutter 3.47.6 không dựng Windows ARM64 trên máy x64 | `flutter build windows` chỉ dựng cho kiến trúc máy dựng (đã thử 09/12: thiếu thư mục `build/windows/arm64`) | Phát hành x64; Windows 11 ARM64 chạy qua giả lập. Muốn có ARM64 thật phải dựng trên máy ARM64 |
| 9 | Màn VPN của YomiHub có mục chỉ YomiHub mới có (phạm vi tiện ích/Booru, quản lý plugin) | — | `scripts/dev/strip_vpn_screen.mjs` cắt khi đồng bộ từ overlay |
| 10 | `cf_webfetch.dart` cần `cfPort`, `isCloudflare` của YomiHub | host khác | Thêm vào `services/http/m_client.dart` của app (`cfPort = 0` → tắt nhánh WebView fetch) |
| 11 | Windows 11: cửa sổ Flutter trắng mãi (Dart vẫn chạy, `didSendFirstFrameEvent` = true) | Impeller/ANGLE + swap chain blt trên laptop Intel Iris Xe + GTX 1650 (YomiHub 0.4.4–0.5.7.1 đã gặp) | Dùng `main.cpp` runner của YomiHub (`yh_present` flip-model + `yh_render`, Skia mặc định): `node scripts/dev/port_runner.mjs <YomiHub>/overlay/windows/runner/main.cpp`. Trạng thái: `%APPDATA%YomiHub ProjectYomi-VPNwin_render_state.txt` |
| 12 | Chụp cửa sổ Flutter trên Windows ra ảnh trắng | GDI (`gdigrab`, `PrintWindow`) không đọc được swap chain GPU; `ddagrab` bị từ chối | `ffmpeg -f lavfi -i "gfxcapture=window_exe=Yomi-VPN.exe,hwdownload,format=bgra" -frames:v 1 x.png` (Windows Graphics Capture) |
| 13 | `flutter build windows` lỗi `NUGET-NOTFOUND` | `flutter_inappwebview_windows` cần nuget.exe | `$env:PATH = "D:yh	ools
uget;" + $env:PATH` và xoá `buildwindows<arch>CMakeCache.txt` cũ |
| 14 | Lệnh `flutter` trong script PowerShell 5 “lỗi” dù chạy tốt khi chuyển hướng `*>` | `$ErrorActionPreference=Stop` biến dòng stderr thành lỗi | Gọi `cmd /c "flutter ... 2>&1"` |
| 15 | `git credential fill` từ PowerShell 5: “missing protocol field” | PowerShell thêm BOM/CRLF khi pipe vào lệnh ngoài | Dùng bash: `printf "protocol=https
host=github.com

" | git credential fill`, hoặc tệp yêu cầu LF + `cmd /c "git credential fill < tệp"`; không in token |
| 16 | `ConvertTo-Json` gửi body Release thành object | `Get-Content -Raw` (PS5) gắn thêm PSPath… | Dùng `[IO.File]::ReadAllText()` |
| 17 | Ảnh/ video kiểm thử lộ IP nhà | Kiểm tra kết nối khi VPN tắt hiện IP thật | Lưu bản gốc ở `Wevidence_raw` (ngoài git), đưa lên bằng `scripts/dev/redact_evidence.ps1` (ô xám, không làm mờ) |
| 18 | `adb exec-out screencap > tệp` hỏng ảnh, video `screenrecord` mất | PowerShell 5 đổi byte; job chết khi lệnh PowerShell kết thúc | `screencap` ra `/sdcard` rồi `pull`; mở và dừng quay trong cùng một lệnh (`scripts/dev/adb_test.ps1`) |
| 19 | Chuỗi truyền gián tiếp vào `tr()` không được dịch | bộ trích khóa chỉ thấy `tr('…')` | `i18n_subset.mjs` giữ thêm chuỗi không-ASCII có trong `en.json` của YomiHub |
| 20 | Tor: ipinfo.io trả 403 | nút thoát Tor bị chặn | Dự phòng ip-api.com → ipify trong `net_check.dart` |
| 21 | Kiểm thử Windows từ phiên Claude cho kết quả sai (thiếu DLL, trình duyệt không qua proxy) | Phiên Claude chạy trong gói MSIX: tệp `%LOCALAPPDATA%` **và registry HKCU** của tiến trình con bị ảo hoá vào `PackagesClaude_…ocalcache` | Chạy app cần kiểm từ Explorer (người dùng bấm đúp) hoặc trong Windows Sandbox; đừng kết luận lỗi proxy/cài đặt khi app được mở từ shell của Claude |
| 22 | `Setup.exe` bị chặn trong Windows Sandbox | Sandbox 24H2 bật Smart App Control; exe chưa ký | Trong Sandbox: `VerifiedAndReputablePolicyState=0` + `CiTool --refresh`; bản phát hành cần ký số Authenticode. Kịch bản: `scripts/test/windows_sandbox/` |
| 23 | Ảnh chụp cửa sổ Windows Sandbox chỉ là màu đen (cả WGC lẫn công cụ điều khiển máy tính) | Nội dung phiên Sandbox được bảo vệ khỏi chụp | Quay cả màn hình (`gfxcapture=monitor_idx=0`) và đọc kết quả bằng tệp ghi vào thư mục ánh xạ |
| 24 | Windows WARP báo Connected nhưng không có mạng | Phiên WireGuard trong Xray kẹt ở lần bắt tay đầu | Luôn kiểm `cdn-cgi/trace` qua `127.0.0.1:10809` sau khi bật, thử cổng kế tiếp (đã sửa trong `vpn_service.dart`) |
| 25 | ipleak.net WebRTC lộ IP thật ở chế độ "toàn máy tính" Windows | Proxy hệ thống không bọc UDP/WebRTC | Ghi rõ là giới hạn; muốn che hẳn cần TUN (WireGuard/OpenVPN) |
| 26 | Video quay bằng ffmpeg bị hỏng khi dừng bằng kill | MP4 thường ghi `moov` khi kết thúc | Dùng `-movflags +frag_keyframe+empty_moov` |

## Thay đổi trong mã dùng chung cần chép ngược về YomiHub overlay
- `yomihub/vpn/vpn_service.dart`: `static WarpMode defaultWarpMode = WarpMode.app;` và `init` đọc `defaultValue: defaultWarpMode.index` (YomiHub giữ `app`, Yomi-VPN đặt `device` trong `main.dart`).
- `yomihub/vpn/win/win_vpn.dart`: `packageName` trả `p.basename(Platform.resolvedExecutable)` thay vì cố định `'YomiHub.exe'`.
- `net_check` (nếu YomiHub có): dự phòng IP qua ip-api.com/ipify khi đi qua Tor.
- `scripts/dev/i18n_subset.mjs`: cách giữ chuỗi truyền gián tiếp vào `tr()`.
- Runner Windows: Yomi-VPN đã dùng bản của YomiHub; khi YomiHub sửa `main.cpp`, chạy lại `port_runner.mjs`.

## Bài học 0.0.2 (12/12/2026)
- **`.gitignore` `**/build/` nuốt `scripts/build/`**: script dựng không được theo dõi từ 0.0.1. Luôn thêm ngoại lệ `!scripts/build/` và kiểm `git ls-files scripts/build` sau khi đổi `.gitignore`.
- **Không dựng lại MaterialApp theo mọi thay đổi cài đặt**: tách ThemeMode thành provider riêng, cache ThemeData; thanh trượt chỉ lưu khi thả tay (`onChangeEnd`). Đây là nguyên nhân chính gây giật/lag ở 0.0.1.
- **Việc nặng ra khỏi luồng UI**: CSV VPN Gate và giải mã `.ovpn` dùng `Isolate.run` + cache; bộ đếm lưu lượng dùng `ValueNotifier` thay cho `notifyListeners()` mỗi giây.
- **Windows proxy**: ghi Registry qua `advapi32` (FFI) thay vì gọi `reg.exe`; chỉ áp lại khi giá trị đổi.
- **Theme kính phải được gắn thật** (`applyLiquidGlass`) — 0.0.1 có mã nhưng không áp dụng; BackdropFilter với sigma 0 vẫn tốn khung hình → bỏ qua.
- **CI**: `workflow_dispatch` chỉ chạy được khi workflow đã có trên nhánh mặc định → dùng trigger theo commit `[arm64]`; `concurrency: cancel-in-progress` + commit autosave 5 phút = run bị huỷ.
- **Đo tốc độ tải lên** phải tính theo thời gian máy chủ nhận xong, không theo lúc ghi xong vào bộ đệm socket.
- **Đổi ngôn ngữ** phải dựng lại cả những widget không phụ thuộc Locale của Material (tab, khối Cập nhật) — lắng nghe `YomiTr.version`.
- **Antigravity hết credit giữa chừng**: các model Claude/GPT trong Antigravity có hạn mức tuần riêng; khi 429, ghi `HANDOFF_*.md` và chuyển việc, Claude nhận phần tài liệu/điều phối.
- Chép ngược về YomiHub (0.0.2): `vpn_tunnels.dart`, `vpn_service.dart`, `win_vpn.dart`, `liquid_glass.dart`, `perf_watchdog.dart`, `vpn_screen.dart`.
