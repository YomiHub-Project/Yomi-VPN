# SOURCE_MAP - Yomi-VPN (0.6.9)

- **Plugin ID:** `yomi-vpn`
- **Package Dart:** `yomihub_plugin_vpn`
- **Tên hiển thị (VI):** VPN & DNS
- **Hiển thị trên Android TV (`tvPluginIds`):** Có
- **Phiên bản đồng bộ:** `0.6.9` (`minAppVersion`: `0.6.9`)
- **Thời gian sinh (local):** `2026-12-08 22:04:37 +07:00`
- **Thời gian sinh (UTC):** `2026-12-08T15:04:37Z`
- **Tổng số tệp nguồn:** `31`
- **Tổng dung lượng:** `385760` bytes
- **Ghi chú dữ liệu `manifest_patch_069.json`:** Tính từ bản dữ liệu hiện có tại D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project\audit\audit-0.6.8\antigravity\plugins\Yomi-VPN\data/vpn_presets.json (cần tính lại nếu sửa data/ cho 0.6.9).
- **Bảo toàn repo đích:** Giữ nguyên `LICENSE` (GPL-3.0) và thư mục `A.I Brain - Second Brain/` khi chép `source/` và `SOURCE_MAP.md` vào repo đích.

| # | Nguồn (`overlay/...`) | Đích (`source/...`) | Kích thước (bytes) | SHA-256 |
|---:|---|---|---:|---|
| 1 | `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiTorVpnService.kt` | `source/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiTorVpnService.kt` | 6291 | `e5a0a3001706600084e55588a6aa9956c408055115c21c55a91afab6ba4ef653` |
| 2 | `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiTunnels.kt` | `source/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiTunnels.kt` | 10094 | `433083046563ace180075bff91b39b2f6f94641ab8f8fd3431716d21d7aefbfb` |
| 3 | `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiVpn.kt` | `source/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiVpn.kt` | 29727 | `e125575cba71b5b54c9c8f151b81b3a974b4ff3936c53891f37a14a02db10bc9` |
| 4 | `overlay/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiWg.kt` | `source/android/app/src/main/kotlin/com/kodjodevf/mangayomi/YomiWg.kt` | 2697 | `e6112c5103f0990dc21c5f35795bb9a115bc7d453ed9dbf50a26a4a2390259fc` |
| 5 | `overlay/assets/yomihub_vpn/CloudFlareWARP+.conf` | `source/assets/yomihub_vpn/CloudFlareWARP+.conf` | 285 | `f4390ce5a6098b00e4c99b83ed339a7158288a877914fb98b2ed9a436bb057f1` |
| 6 | `overlay/assets/yomihub_vpn/CloudFlareWARP.conf` | `source/assets/yomihub_vpn/CloudFlareWARP.conf` | 285 | `f4390ce5a6098b00e4c99b83ed339a7158288a877914fb98b2ed9a436bb057f1` |
| 7 | `overlay/assets/yomihub_vpn/tor_pt_config.json` | `source/assets/yomihub_vpn/tor_pt_config.json` | 2656 | `2f7cf039710e96b70ea7d45473b905f9a6ce9a8b65e9f03e2507135ae8c75407` |
| 8 | `overlay/assets/yomihub_vpn/urban_locations.json` | `source/assets/yomihub_vpn/urban_locations.json` | 7301 | `481b139de39b1944e007546fa255439c4a92b65b4523f658e97332d73f41ed91` |
| 9 | `overlay/lib/services/http/cf_proxy_store.dart` | `source/lib/services/http/cf_proxy_store.dart` | 587 | `8d38946607e0fbfe30ca2dd5effd61b26a9cceb17d8cc9a30c1a94341f803187` |
| 10 | `overlay/lib/services/http/doh/doh_custom_store.dart` | `source/lib/services/http/doh/doh_custom_store.dart` | 585 | `b21bdf9fb7b8ac40b0ac1973700e4799da1b12ace24c33744f08878871547e5f` |
| 11 | `overlay/lib/services/http/doh/doh_providers.dart` | `source/lib/services/http/doh/doh_providers.dart` | 5805 | `45a3570e1852ed14ed08e4103ecf7b03cdd6967791f99e7081a002d1c51472d4` |
| 12 | `overlay/lib/services/http/doh/doh_resolver.dart` | `source/lib/services/http/doh/doh_resolver.dart` | 9302 | `9ed0c2c9717e460268f77f4f37765649021257f78892c05aed35f85f0d89719f` |
| 13 | `overlay/lib/yomihub/cloudflare/cf_challenge.dart` | `source/lib/yomihub/cloudflare/cf_challenge.dart` | 14643 | `ac25fac6987208028539921f10272023e8f3c797f71f6cd01cdaeee7db2f53a9` |
| 14 | `overlay/lib/yomihub/cloudflare/cf_humanize.dart` | `source/lib/yomihub/cloudflare/cf_humanize.dart` | 5236 | `98a894bbbb851d1b7bacb49025b96dbacd67576965f6b268665fad6c78f4f3e3` |
| 15 | `overlay/lib/yomihub/cloudflare/cf_identity.dart` | `source/lib/yomihub/cloudflare/cf_identity.dart` | 8018 | `35cc619227d2d326b8e1ff46b740ed27721e9291d81cc75c8c67ffe0adf0f645` |
| 16 | `overlay/lib/yomihub/cloudflare/cf_webfetch.dart` | `source/lib/yomihub/cloudflare/cf_webfetch.dart` | 8145 | `c5a3a7ca20176c3a236ad801d78d2463c673a64b703d01697f0d96005b25f945` |
| 17 | `overlay/lib/yomihub/cloudflare/clearance_cookie.dart` | `source/lib/yomihub/cloudflare/clearance_cookie.dart` | 618 | `0c3e43edea0f1359d93fb3a38889dff50fb9429de8ddc2c2f53bd7e16d449022` |
| 18 | `overlay/lib/yomihub/cloudflare/cloak_solver.dart` | `source/lib/yomihub/cloudflare/cloak_solver.dart` | 6125 | `2963f10396f520a94c70c3242bd35c009b723086f87c6439283c63f0ec7b91f4` |
| 19 | `overlay/lib/yomihub/cloudscraper/cloudscraper.dart` | `source/lib/yomihub/cloudscraper/cloudscraper.dart` | 8150 | `0133050a8d6ba8ccbe68288dcc68c2afc4198c792bd02c1427912e7eaf219280` |
| 20 | `overlay/lib/yomihub/cloudscraper/cloudscraper_screen.dart` | `source/lib/yomihub/cloudscraper/cloudscraper_screen.dart` | 12696 | `670b2ff677bc2b14d548991524a8177015a880505fd2c2478ca4fa4fd89f8ed8` |
| 21 | `overlay/lib/yomihub/net/extra_roots.dart` | `source/lib/yomihub/net/extra_roots.dart` | 7200 | `5b781b1724510cdefbfc88e3e07a12dc15d6dda24291c2ef1297c5a6f84a6b15` |
| 22 | `overlay/lib/yomihub/net/gh_mirror.dart` | `source/lib/yomihub/net/gh_mirror.dart` | 5215 | `ea9acf000267c9c749f8be79758209cdd51e50c9ed6548d5a325505e63fed7bc` |
| 23 | `overlay/lib/yomihub/vpn/auto_tor.dart` | `source/lib/yomihub/vpn/auto_tor.dart` | 5102 | `48b8b5fa8a33f201c86261a9542871ceb6640a1f5fd3daf825bc1955c9b38edb` |
| 24 | `overlay/lib/yomihub/vpn/dns_section.dart` | `source/lib/yomihub/vpn/dns_section.dart` | 7698 | `347224447a63af835fc968fe5b3ee47a22174a47e35c2395f6eb07cd4ff70962` |
| 25 | `overlay/lib/yomihub/vpn/ext_vpn.dart` | `source/lib/yomihub/vpn/ext_vpn.dart` | 15108 | `e9518995f0ff48c00ab1fd6da9860a1908f6730860a9719c8781507794a52849` |
| 26 | `overlay/lib/yomihub/vpn/tor_fallback.dart` | `source/lib/yomihub/vpn/tor_fallback.dart` | 6429 | `a397233c89c6bd8484c653023daf1497e87dcf9ef886ea1704332fcb6dc3efef` |
| 27 | `overlay/lib/yomihub/vpn/vpn_screen.dart` | `source/lib/yomihub/vpn/vpn_screen.dart` | 64521 | `fc3c978c725523a61af5d0464c5fa5d480222ce3b01e646e359f5b7bb234ccbb` |
| 28 | `overlay/lib/yomihub/vpn/vpn_service.dart` | `source/lib/yomihub/vpn/vpn_service.dart` | 60461 | `6e7a7ae751789558cd6fb4e7232bff439395cab2d53cea9265c01b3926bc5c46` |
| 29 | `overlay/lib/yomihub/vpn/vpn_state.dart` | `source/lib/yomihub/vpn/vpn_state.dart` | 10003 | `d43bef4fada403c54c7de70dc4dc8b2be157b7a115bd48833081018db64fff72` |
| 30 | `overlay/lib/yomihub/vpn/vpn_tunnels.dart` | `source/lib/yomihub/vpn/vpn_tunnels.dart` | 37446 | `f825cb2dc619d8271fa8f186c0ea13bc10f2425607266ad64f35955d5cc0013f` |
| 31 | `overlay/lib/yomihub/vpn/win/win_vpn.dart` | `source/lib/yomihub/vpn/win/win_vpn.dart` | 27331 | `3511d978d82c4b5d019b2e5a55269431945628fc855f48a69665422654fb2ca3` |
