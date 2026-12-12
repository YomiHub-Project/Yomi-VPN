# Changelog — Yomi-VPN

## 0.0.2 (2026-12-12)
- **Performance (lag, stutter, freezes):** the whole MaterialApp and both ThemeData were rebuilt on every settings write, including each tick of the Liquid Glass sliders — theme mode is now its own provider, themes are cached, sliders save once on release; VPN Gate CSV parsing and `.ovpn` decoding moved off the UI thread (`Isolate.run`) and cached; OpenVPN/SoftEther traffic no longer rebuilds the screen every second (`ValueNotifier`, shown as a counter on the VPN card); Windows system proxy written through the Registry API (advapi32) instead of six `reg.exe` processes; browser/system proxy re-applied only when it changes; `File.existsSync` and country-name translation removed from `build()`; white-window watcher on Windows stops after 48 s; in-app icon 908 KB → 28 KB.
- **Liquid Glass:** the glass theme is applied (was never attached), switch in Settings › Appearance; frame-time watchdog lowers the blur in two steps only while glass is on; no BackdropFilter for 0 sigma, nested preview without a second blur pass, capped blur for the Windows tab bar, tinted tab bar, readable buttons in light mode, colour field visible behind the tabs, last rows no longer hidden under the floating tab bar.
- **New:** speed test in the Check tab (latency / download / upload through the app route, speed.cloudflare.com); three filtering DoH servers (AdGuard AdBlock, Cloudflare Security, Cloudflare Family — 15 providers + custom); Tor bootstrap percentage (Windows); automatic Tor bridge switching when Tor stalls now also on Windows; VPN Gate TCP latency from this device, fastest first.
- **Updates:** automatic mode (Settings › "Download and install new versions automatically", on by default) — checks GitHub Releases, downloads the right package, verifies SHA-256 (GitHub asset digest or SHA256SUMS.txt), then installs: Android opens the system installer, Windows stops the VPN, restores the proxy and runs `Setup.exe /quiet /launch`; portable copies open the normal Setup, .appxbundle copies open the release page.
- **Icons:** every size from the Yomi-Logo source following the logo-size sheet (`scripts/dev/make_icons.py`): Android mipmaps 48–192 px (92 %), adaptive foreground inside the 66 dp safe zone, ICO with 10 sizes (16–256, BMP ≤ 32 px), AppX 44/50/71/150/310/Wide/Splash.
- **Windows ARM64:** native build on GitHub Actions (`windows-11-arm`, `.github/workflows/windows-arm64.yml`), packaged on the project PC (`scripts/build/fetch_ci_arm64.ps1`); the runner's VS 2026 (MSVC 14.52) needs `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS` for flutter_inappwebview_windows.
- **Repository:** `scripts/build/*.ps1` were ignored by `**/build/` in `.gitignore` and are now tracked.
- Windows 7 and 32-bit Windows (x86) stay unsupported (Flutter needs Windows 10/11 x64 or ARM64).

## 0.0.1 (2026-12-09)
- Added standalone Flutter application `yomi_vpn` (`app/`, `0.0.1+1`, `com.yomihub.vpn`) for Android 6.0+ and Windows 10/11 x64 while preserving the shared `yomihub_plugin_vpn` (`0.6.9`) Method A plugin package (`manifest.json`, `data/vpn_presets.json`, `SOURCE_MAP.md`).
- Exposed shared host-independent helpers in `lib/src/core/` (`version_compare.dart`, `apk_variant_picker.dart`, `github_release.dart`) with unit tests (`test/core_test.dart`).
- Added 4-tab `HomeShell` (`VPN`, `DNS`, `NetCheck` IP/Tor/WARP/DNS leak checker, `Settings`), `WarpMode.device` default on startup, 67-language localization (`329/329` keys across 66 translation files + RTL support), Light/Dark/System themes, Liquid Glass UI, `AppLogScreen`, and GitHub Releases auto-updater (`UpdateService`).
- Added Android 6.0 (`minSdk 23`, `-P yv.a6=true`) compatibility (`yh23` embedding/AARs, patched `libflutter.so` + `libyhcompat.so`, `vmSafeMode`, bundled Mozilla CAs with Chromium TrustManager bypass, `TMPDIR` & Back-button fixes), preserved `com.kodjodevf.mangayomi.TProxyService` JNI binding, and added Windows packaging (`Setup.exe` + `Uninstall Yomi-VPN.exe`, portable `.zip`, signed `.appxbundle` + `Yomi-VPN-RootCA.cer` + install scripts). Windows 7 and x86 are not supported.
- Fixed while testing: IP lookup through Tor (ipinfo.io 403 → ip-api.com / ipify fallback), untranslated country names, Material texts not following the in-app language, Check button hidden under the Liquid Glass tab bar, white window on Windows 11 (YomiHub runner fix: flip-model swap chain + Skia), Android 6 manifest merge (`tools:overrideLibrary`), Windows WARP showing Connected while the local Xray WireGuard session passed no traffic (now verified through `127.0.0.1:10809`, Xray restarted on the next port), Check tab status not refreshing after a VPN change.
- Known limitation: on Windows 11 with Smart App Control on, the unsigned `Setup.exe` / `Yomi-VPN.exe` are blocked (code signing planned).
- Windows ARM64 runs the x64 build under emulation (Flutter cannot cross-build Windows ARM64 on an x64 host).
- Build scripts `scripts/build/build_all.ps1`, `build_android.ps1`; test evidence (home IP covered) in `tests/test app/`.

## 0.6.9 (2026-12-08)
- Re-synced `source/` with YomiHub 0.6.9 (`overlay/` of the main repository) and regenerated `SOURCE_MAP.md` (path, size, SHA-256 of every file).
- Plugin data (`data/`, `manifest.json`) unchanged – sizes and SHA-256 re-verified.

## 0.6.8 (2026-12-05)
- Initial Method A split for Yomi VPN & DNS subsystem and non-secret presets.
- Added `YomiPlugin` contract (`YomiVpnPlugin`), `manifest.json` with SHA-256 data verification, under the repository GPL-3.0 license.
