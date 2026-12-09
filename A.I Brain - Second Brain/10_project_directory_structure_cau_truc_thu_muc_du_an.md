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

## Danh sách GIỮ LẠI (không bao giờ đề xuất xoá) — yêu cầu chủ dự án 09/12/2026
- Đầu vào dựng: `D:\yh\tools`, `D:\yh\build23`, `D:\yh\win_deps`, `R\app\android\a6\` (jniLibs vá, AAR yh23, embedding jar, CA), `R\app\android\app\src\main\jniLibs\`, `R\app\android\app\libs\`.
- Khoá ký và cấu hình ký: `D:\yh\yomihub-release.jks`, `R\app\android\key.properties`, chứng chỉ `CN=Yomi-VPN` trong `Cert:\CurrentUser\My` (chỉ trên máy, không lên git).
- `R\scripts\` (build, packaging, dev, autosave, lib), `audit\audit-0.0.1\antigravity\BUILD_RECIPE_001.md`.
- `audit\` (brief, notes, review, coordination), `TECHNICAL_UPDATE_NOTES.md`, `A.I Brain - Second Brain\`, `AGENTS.md`, `CLAUDE.md`.
- `logs\` cần cho chẩn đoán (build_*, autosave_001.txt).
- Bản Release mới nhất trong `W\Output\`.
- Overlay YomiHub `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project` (nguồn mã dùng chung).

Chỉ được đề xuất dọn (chuyển vào thư mục có ngày, không xoá hẳn): ảnh/video kiểm thử tạm **đã upload** lên GitHub, bản dựng cũ `*.old-*` đã có trên Release, thư mục trung gian `R\app\build\` (dựng lại được).
