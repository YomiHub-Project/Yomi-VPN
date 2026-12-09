# Bằng chứng kiểm thử Yomi-VPN 0.0.1 / Test evidence

Ảnh chụp và video quay màn hình từ các lần kiểm thử bản 0.0.1 (09/12/2026). Trên ảnh, IP nhà, vị trí và IPv6 của người kiểm thử đã được che bằng ô xám bằng [`scripts/dev/redact_evidence.ps1`](../../scripts/dev/redact_evidence.ps1). Không có tài khoản, khoá hay mật khẩu nào xuất hiện trong ảnh. Kết quả chi tiết của từng ca nằm trong [`TECHNICAL_UPDATE_NOTES.md`](../../TECHNICAL_UPDATE_NOTES.md), mục *Kết quả 0.0.1*.

*Screenshots and screen recordings of the 0.0.1 tests. The tester's home IP, location and IPv6 are covered with grey boxes. Per-case results are in `TECHNICAL_UPDATE_NOTES.md` › "Kết quả 0.0.1".*

| Thư mục | Thiết bị | Nội dung |
|---|---|---|
| [`note9/`](note9/) | Samsung Galaxy Note 9 (SM-N960N), Android 10, arm64 | 01–04 kiểm tra kết nối khi VPN tắt · 05–13 WARP toàn thiết bị (trong app + `cdn-cgi/trace` + ipleak.net) · 14–19 Tor (check.torproject.org, ipleak) · 20–26 VPN Gate / SoftEther (Nhật Bản, ipleak) · 27–37 DNS/DoH, đổi ngôn ngữ, Liquid Glass, chủ đề, kiểm tra cập nhật · `v01`–`v11` video tương ứng |
| [`avd_android6/`](avd_android6/) | AVD Android 6.0 (API 23, x86_64) | APK `android6`: mở app, kiểm tra kết nối (HTTPS với bộ CA đi kèm), WARP toàn thiết bị + `cdn-cgi/trace` trong trình duyệt hệ thống |
| [`windows/`](windows/) | Windows 11 x64 | Cài bằng Setup.exe, lỗi cửa sổ trắng trước khi sửa và giao diện sau khi sửa, kiểm tra VPN |

Kiểm tra ngoài ứng dụng được dùng / *External checks used*: `https://www.cloudflare.com/cdn-cgi/trace` (warp=on), `https://check.torproject.org`, `https://ipleak.net` (IP + DNS + WebRTC), `curl.exe --socks5-hostname … https://check.torproject.org/api/ip`.
