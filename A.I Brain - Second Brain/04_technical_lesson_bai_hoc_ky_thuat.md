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
| 8 | Flutter 3.47.6 không cross-build Windows ARM64 trên máy x64 | engine artifact | Thử `flutter build windows` với `--target-platform`; nếu không được: ghi "bản x64 chạy giả lập trên Windows 11 ARM64" |
| 9 | Màn VPN của YomiHub có mục chỉ YomiHub mới có (phạm vi tiện ích/Booru, quản lý plugin) | — | `scripts/dev/strip_vpn_screen.mjs` cắt khi đồng bộ từ overlay |
| 10 | `cf_webfetch.dart` cần `cfPort`, `isCloudflare` của YomiHub | host khác | Thêm vào `services/http/m_client.dart` của app (`cfPort = 0` → tắt nhánh WebView fetch) |

## Thay đổi trong mã dùng chung cần chép ngược về YomiHub overlay
- `yomihub/vpn/vpn_service.dart`: `static WarpMode defaultWarpMode = WarpMode.app;` và `init` đọc `defaultValue: defaultWarpMode.index` (YomiHub giữ `app`, Yomi-VPN đặt `device` trong `main.dart`).
- `yomihub/vpn/win/win_vpn.dart`: `packageName` trả `p.basename(Platform.resolvedExecutable)` thay vì cố định `'YomiHub.exe'`.
