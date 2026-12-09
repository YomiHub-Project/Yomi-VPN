# 10 — Cấu trúc thư mục

```
D:\A.I Project\A.I Project - Yomi-VPN\          (W, không phải repo git)
├─ A.I Brain - Second Brain\   13 tệp 00→12 (bản gốc; chép vào repo docs/second-brain)
├─ TECHNICAL_UPDATE_NOTES.md   ghi chú kỹ thuật (bản gốc)
├─ Yomi-VPN\                   repo git (nhánh làm việc dev-0.0.1, phát hành main)
│  ├─ manifest.json, pubspec.yaml, lib\, data\, test\   plugin yomihub_plugin_vpn
│  ├─ app\                     ứng dụng Flutter (android\, windows\, lib\, assets\, i18n\, test\)
│  ├─ assets\icon\             Yomi-VPN.png/.ico (từ Yomi-Logo)
│  ├─ scripts\lib\env.ps1      nạp công cụ
│  ├─ scripts\build\           build_windows.ps1, (build_android.ps1)
│  ├─ scripts\packaging\       make_installer_exe.ps1, make_appxbundle.ps1, installer\*.cs
│  ├─ scripts\dev\             i18n_subset.mjs, i18n_new_keys.mjs, strip_vpn_screen.mjs, port_installer.mjs
│  ├─ scripts\autosave\        autosave_progress_001.ps1 (dừng bằng W\jobs\STOP_AUTOSAVE_001)
│  ├─ docs\                    GitHub Pages (index, privacy; VI/EN)
│  └─ tests\test app\          bằng chứng kiểm thử (ảnh, video, log)
├─ Output\                     APK, Setup.exe, .appxbundle, zip, SHA256SUMS.txt (không commit nhị phân)
├─ audit\audit-0.0.1\          antigravity\, notes\, evidence\, coordination\, backup\, release\
├─ jobs\                       tệp điều khiển (STOP_AUTOSAVE_001)
└─ logs\                       log build/test (build_apk_*.txt, autosave_001.txt)
```

Quy ước tên đầu ra:
- `Yomi-VPN-<ver>-<abi>.apk` (Android 7+), `Yomi-VPN-<ver>-android6-<abi>.apk`
- `Yomi-VPN-<ver>-windows-<arch>-Setup.exe`, `Yomi-VPN-<ver>-windows-<arch>-portable.zip`, `Yomi-VPN-<ver>-windows.appxbundle`
Bộ chọn cập nhật (`apk_variant_picker.dart`) dựa vào chữ `android6`, tên ABI và `x64`/`arm64` + `setup.exe` trong tên tệp: **không đổi quy ước này**.
