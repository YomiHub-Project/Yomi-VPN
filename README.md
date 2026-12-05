# Yomi-VPN (`yomihub_plugin_vpn`)

## Tiếng Việt (VI)

Plugin mạng & bảo mật VPN & DNS (Tor + Snowflake/Obfs4, Cloudflare WARP, OpenVPN/VPN Gate, WireGuard, SoftEther, Mihon Proxy/Xray, AdGuard/Urban VPN, DoH/DNS, Auto-Tor và giải Cloudflare).

- **Kiến trúc:** Phương án A (Flutter/Dart package `yomihub_plugin_*` + dữ liệu tải được qua `manifest.json` kiểm tra SHA-256; ứng dụng chính giữ 100% Native AOT).
- **Điểm vào Dart:** `package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart` (`YomiVpnPlugin` thực thi `YomiPlugin`).
- **Tương thích nền tảng:** Supported on Mobile, Windows, and Android TV.
- **Giấy phép:** GPL-3.0 (theo tệp LICENSE của repo).

### Tệp nguồn tương ứng trong `overlay/`
- `overlay/lib/yomihub/vpn/vpn_state.dart`
- `overlay/lib/yomihub/vpn/vpn_service.dart`
- `overlay/lib/yomihub/vpn/vpn_tunnels.dart`
- `overlay/lib/yomihub/vpn/vpn_screen.dart`
- `overlay/lib/yomihub/vpn/dns_section.dart`
- `overlay/lib/yomihub/vpn/auto_tor.dart`
- `overlay/lib/yomihub/vpn/tor_fallback.dart`
- `overlay/lib/yomihub/vpn/ext_vpn.dart`
- `overlay/lib/yomihub/vpn/win/win_vpn.dart`
- `overlay/lib/yomihub/cloudflare/`
- `overlay/lib/yomihub/cloudscraper/`
- `overlay/assets/yomihub_vpn/`

---

## English (EN)

Packages the built-in VPN & DNS subsystem (Tor + pluggable transports, Cloudflare WARP, OpenVPN/VPN Gate, WireGuard, SoftEther, Xray, DoH/DNS, Auto-Tor, and Cloudflare challenge helpers).

- **Architecture:** Method A (compiled Dart/Flutter package `yomihub_plugin_*` + downloadable data bundle via SHA-256 verified `manifest.json`; host app remains 100% Native AOT).
- **Dart Entrypoint:** `package:yomihub_plugin_vpn/yomihub_plugin_vpn.dart` (`YomiVpnPlugin` implementing `YomiPlugin`).
- **Platform Support:** Supported on Mobile, Windows, and Android TV.
- **License:** GPL-3.0 (see the repository LICENSE file).
