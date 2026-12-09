# 01 — Kiến trúc

## Hai lớp trong một repo
```
Yomi-VPN/                       (repo YomiHub-Project/Yomi-VPN)
├─ manifest.json, pubspec.yaml  plugin yomihub_plugin_vpn 0.6.9 (minAppVersion YomiHub 0.6.8)
├─ lib/src/…                    API plugin + core dùng chung:
│    core/version_compare.dart     so sánh phiên bản (app + YomiHub)
│    core/apk_variant_picker.dart  chọn APK theo sdkInt (android6) rồi ABI; chọn Setup.exe theo CPU
│    core/github_release.dart      đọc GitHub Releases (asset, sha256 từ digest)
├─ data/vpn_presets.json        dữ liệu plugin (SHA trong manifest — .gitattributes giữ nhị phân)
└─ app/                         ứng dụng Flutter Yomi-VPN 0.0.1 (com.yomihub.vpn)
```

## App (`app/lib`)
- `main.dart` → `a6InstallCa()` (Android < 7: thêm CA Mozilla) → `WarpMode.device` mặc định → `bootstrap()` (Hive, prefs, ngôn ngữ, log) → `YomiVpnService.instance.init()` → WebView2 (Windows) → `YomiVpnApp`.
- `app/` (riêng của Yomi-VPN): `yomi_vpn_app.dart` (theme, RTL, Liquid Glass, insets), `home_shell.dart` (tab VPN / DNS / Kiểm tra / Cài đặt), `settings_screen.dart`, `net_check*.dart` (IP, Tor, WARP, rò rỉ DNS qua đúng proxy của app), `update/update_service.dart`, `languages.dart`.
- Mã **dùng chung với YomiHub** (sao từ overlay, chỉ đổi import): `yomihub/vpn/*`, `yomihub/net/*`, `services/http/doh/*`, `yomihub/cloudflare/*`, `yomihub/cloudscraper/*`, `yomihub/prefs/*`, `yomihub/i18n/yomi_tr.dart`, `yomihub/ui/*`, `utils/log/logger.dart`.
- **Lớp thay thế host** (cùng đường dẫn import như YomiHub để mã dùng chung không phải sửa): `repositories/settings_repository.dart` (Hive JSON thay Isar), `providers/storage_provider.dart`, `utils/platform_utils.dart`, `router/router.dart`, `yomihub/mes/yomi_mes.dart` (no-op), `services/http/m_client.dart` (cookie, `cfPort=0`, `isCloudflare`), `modules/more/settings/general/providers/*`.
- Thương hiệu: `YomiBrand.apply` trong `YomiTr.get` đổi "YomiHub" → "Yomi-VPN" trong chuỗi hiển thị.

## Android (`app/android`)
- Kotlin `com.yomihub.vpn`: `MainActivity` (kênh `yomihub/vpn`, `yomihub/tunnels`, `com.yomihub/tools`, `com.yomihub.vpn/update`), `YomiVpn`, `YomiTunnels`, `YomiWg`, `YomiTorVpnService`, `YomiA6`.
- `com.kodjodevf.mangayomi.TProxyService` **phải giữ tên gói cũ**: `libhev-socks5-tunnel.so` gọi JNI theo tên lớp cố định.
- `jniLibs/<abi>`: libxray, liblyrebird, libhev-socks5-tunnel. AAR: openvpn_library; Maven: tor-android 0.4.9.13, wireguard tunnel.
- **Android 6 (A6)**: thuộc tính Gradle `-P yv.a6=true` → minSdk 23, thêm `a6/libs` (embedding yh23, tor/tunnel yh23), `a6/jniLibs` (libflutter vá, libyhcompat, libtor), `a6/kotlin-src` (YhA6Future), `vmSafeMode=true`.

## Windows
- `Yomi-VPN.exe` + `yomihub_bin\` (xray.exe, tor\tor.exe, lyrebird) — tên thư mục giữ như YomiHub vì `win_process.dart` dùng chung.
- Dữ liệu: `Documents\Yomi-VPN`, `%APPDATA%\YomiHub Project\Yomi-VPN`.
- Phát hành: Setup.exe (C# csc, nhúng zip), .appxbundle (makeappx/signtool), zip portable.
