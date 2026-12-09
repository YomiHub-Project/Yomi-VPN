# 00 — ĐỌC TRƯỚC (Yomi-VPN)

Thư mục này là "bộ nhớ thứ hai" của dự án **Yomi-VPN**. Mọi tác nhân (Claude, Antigravity, Codex…) và mọi người cập nhật dự án phải đọc đủ 13 tệp theo thứ tự 00 → 12, rồi `AGENTS.md` và `TECHNICAL_UPDATE_NOTES.md`, trước khi làm bất kỳ việc gì.

## Dự án là gì
- **Yomi-VPN**: ứng dụng Flutter độc lập (Android 6.0+ và Windows 10/11 x64, ARM64), applicationId `com.yomihub.vpn`, repo https://github.com/YomiHub-Project/Yomi-VPN.
- Mã VPN & DNS **dùng chung với YomiHub**: gói plugin `yomihub_plugin_vpn` (id `yomi-vpn`, API `YomiVpnPlugin`/`YomiPlugin`) ở gốc repo vẫn được YomiHub cập nhật như cũ. Ứng dụng trong `app/` dùng chung các tệp Dart đó (cùng đường dẫn, chỉ đổi `package:mangayomi/` → `package:yomi_vpn/`).
- Tính năng: Tor (+Snowflake/Obfs4), Cloudflare WARP, OpenVPN/VPN Gate, WireGuard, SoftEther, Xray (vless/vmess/trojan/ss), AdGuard/Urban VPN, DoH/DNS tuỳ chỉnh, Auto-Tor, giải Cloudflare/CloudScraper, kiểm tra IP/rò rỉ DNS, cập nhật qua GitHub Releases, 66 ngôn ngữ, Liquid Glass.

## Quy tắc bất di bất dịch
1. **Không xoá gì trên máy** (chỉ liệt kê đề xuất xoá: đường dẫn + dung lượng). Bản cũ thì đổi tên `.old-<thời gian>`.
2. **Không đưa bí mật lên git, ghi chú, log hay Release**: `key.properties`, `*.jks`, `keystore-password.txt`, `secrets/`, `*.pfx`, mật khẩu, token, dữ liệu tài khoản. Ảnh/video kiểm thử phải che thông tin đăng nhập.
3. Giữ tương thích YomiHub: không đổi API plugin, không đổi tên tệp dùng chung; thay đổi trong mã dùng chung phải ghi lại để chép ngược về overlay YomiHub (xem 04).
4. Báo cáo tiếng Việt, ghi `12_session log` sau mỗi phiên.

## Mục lục
| Tệp | Nội dung |
|---|---|
| 01 | Kiến trúc: plugin, app, kênh nền tảng, Android 6 |
| 02 | Quy trình làm việc, nhánh git, commit |
| 03 | Dựng & phát hành (APK, A6, Windows, Release) |
| 04 | Bài học kỹ thuật (lỗi đã gặp, cách tránh) |
| 05 | Kiểm thử (thiết bị, lệnh, bằng chứng) |
| 06 | Công cụ và đường dẫn |
| 07 | Quy tắc hiệu năng/kích thước |
| 08 | Mẹo làm việc với AI |
| 09 | Điều phối tác nhân (Claude ↔ Antigravity) |
| 10 | Cấu trúc thư mục |
| 11 | Bàn giao |
| 12 | Nhật ký phiên |
