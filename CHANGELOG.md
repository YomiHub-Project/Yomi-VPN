# Changelog — Yomi-VPN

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
