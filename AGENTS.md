# AGENTS.md — Yomi-VPN

Quy định cho mọi người và mọi tác nhân AI (Claude, Antigravity, Codex…) làm việc với repo này.
*Rules for every person and AI agent working on this repository (English summary at the end).*

## 1. Đọc trước khi làm (bắt buộc)
1. `TECHNICAL_UPDATE_NOTES.md` — toàn bộ lịch sử thay đổi, lỗi, lệnh, công cụ, kết quả kiểm thử.
2. `A.I Brain - Second Brain/` — bắt đầu từ `00_README_READ_FIRST_DOC_TRUOC.md`, rồi `04` (bài học kỹ thuật), `10` (cấu trúc thư mục + danh sách tệp phải giữ), `11` (bàn giao).
3. `CHANGELOG.md`, `README.md`.

## 2. Cấu trúc
- Gốc repo: gói plugin `yomihub_plugin_vpn` (dùng chung với YomiHub, `minAppVersion` 0.6.8) — **không được phá API** `YomiVpnPlugin`, `manifest.json`, `data/`.
- `app/`: ứng dụng độc lập Yomi-VPN (`com.yomihub.vpn`). Mã trong `app/lib/yomihub/` là bản chép từ overlay YomiHub (đổi `package:mangayomi/` → `package:yomi_vpn/`). Sửa ở đây thì ghi vào danh sách "back-port về YomiHub" trong Second Brain `04`.
- `scripts/build/` (dựng), `scripts/packaging/` (Setup.exe, appxbundle), `scripts/dev/` (i18n, adb test, che IP bằng chứng).
- `tests/test app/`: ảnh/video kiểm thử **đã che IP nhà**. Bản gốc để ngoài repo: `<workspace>/evidence_raw/`.
- `docs/`: GitHub Pages (trang chủ + chính sách quyền riêng tư VI/EN).

## 3. Lệnh chính (Windows, PowerShell)
```powershell
. .\scripts\lib\env.ps1                       # Flutter/SDK/JDK từ D:\yh
.\scripts\build\build_all.ps1 -Arm64          # APK x6 + Windows + Setup + appxbundle + SHA256SUMS
cd app; flutter analyze; flutter test         # kiểm tra mã
node scripts\dev\i18n_subset.mjs "<YomiHub>\overlay\assets\yomihub_i18n"   # dựng lại i18n
```

## 4. Không được thay đổi
- Tên tệp phát hành (bộ cập nhật trong app dựa vào): `Yomi-VPN-<ver>-<abi>.apk`, `Yomi-VPN-<ver>-android6-<abi>.apk`, `Yomi-VPN-<ver>-windows-<arch>-Setup.exe`, `…-portable.zip`, `Yomi-VPN-<ver>-windows.appxbundle`.
- Gói Kotlin `com.kodjodevf.mangayomi.TProxyService` (JNI của `libhev-socks5-tunnel.so` gắn cứng theo tên lớp).
- Thư mục `yomihub_bin` trên Windows (mã dùng chung với YomiHub).

## 5. Bảo mật
- Không đưa vào git / ghi chú / log / bản phát hành: mật khẩu, token, `key.properties`, `*.jks`, `*.pfx`, `secrets/`, dữ liệu tài khoản. Không in mật khẩu keystore.
- Ảnh/video kiểm thử phải chạy qua `scripts/dev/redact_evidence.ps1` trước khi đưa lên.
- Không xoá hẳn tệp trên máy: chuyển vào thư mục có ngày, ghi đường dẫn + dung lượng + cách khôi phục.

## 6. Sau mỗi lần làm việc
Cập nhật `TECHNICAL_UPDATE_NOTES.md` (hạng mục, lỗi, lệnh, công cụ, kết quả, ngày), `CHANGELOG.md`, Second Brain `12` (nhật ký phiên) và `04` (bài học mới).

---
**English summary:** read `TECHNICAL_UPDATE_NOTES.md` and `A.I Brain - Second Brain/` first; keep the `yomihub_plugin_vpn` API compatible with YomiHub; never rename release assets, the `TProxyService` package or `yomihub_bin`; never commit secrets or unredacted test captures; move files instead of deleting them; record every change in the notes afterwards.
