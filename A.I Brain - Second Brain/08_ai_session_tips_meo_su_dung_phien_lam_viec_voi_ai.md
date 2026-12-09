# 08 — Mẹo làm việc với phiên AI (Yomi-VPN)

> **Bản nháp Phần S** đặt tại `r2/second_brain/` để Claude rà soát và hợp nhất vào `W\A.I Brain - Second Brain\08_ai_session_tips_meo_su_dung_phien_lam_viec_voi_ai.md`.

---

## 1. Mã hóa PowerShell 5.1 (tránh hỏng chữ tiếng Việt & lỗi JSON)

- PowerShell 5.1 mặc định ghi **ANSI** khi dùng `Get-Content -Raw | Set-Content`, làm hỏng dấu tiếng Việt trong `pubspec.yaml`, `.md` và `.json` (`04_technical_lesson_bai_hoc_ky_thuat.md:5`).
- **Cách làm đúng khi ghi tệp văn bản/tài liệu:**
  - Dùng công cụ ghi tệp UTF-8 không BOM của tác nhân hoặc `node`, hoặc trong PowerShell dùng `[IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))` (mẫu chuẩn tại `R\scripts\build\build_windows.ps1:60`).
  - Ngoại lệ duy nhất: khi sinh tệp C# tạm cho trình biên dịch `csc.exe /codepage:65001` (`Installer.cs` / `Uninstaller.cs`), phải ghi **UTF-8 có BOM** (`New-Object System.Text.UTF8Encoding $true`) (`R\scripts\packaging\make_installer_exe.ps1:23-27`).
- **Xử lý JSON:** Dùng `JSON.parse` / `JSON.stringify` của Node.js, **không dùng `ConvertFrom-Json`** của PowerShell 5.1 để tránh lỗi ký tự/cấu trúc tiếng Việt (`04_technical_lesson_bai_hoc_ky_thuat.md:5`; `REVIEW_r1.md:3`).

---

## 2. Chạy `node` từ gốc repo (`R\`)

- Các script phát triển trong `R\scripts\dev\` dùng đường dẫn tương đối tính từ gốc repo `R\` (ví dụ `app/i18n/en.json` trong `R\scripts\dev\i18n_new_keys.mjs:5, 25` hoặc `scripts/packaging/installer` trong `R\scripts\dev\port_installer.mjs:7`).
- Chạy `node scripts/...` khi đang đứng trong `R\app\` sẽ báo `MODULE_NOT_FOUND` hoặc không tìm thấy tệp (`04_technical_lesson_bai_hoc_ky_thuat.md:10`). Luôn `cd` về `W\Yomi-VPN` (`R\`) trước khi chạy `node`.

---

## 3. Không dùng Python nếu không cần

- Máy dự án **không cài Python** (`04_technical_lesson_bai_hoc_ky_thuat.md:8`; `06_tools_used_cong_cu_su_dung.md:12`).
- Mọi tác vụ xử lý tệp, i18n, kiểm tra URL/HTML, đối chiếu JSON hay sinh mã phụ trợ đều dùng **Node.js v24** (`C:\Program Files\nodejs`) hoặc PowerShell 5.1 chuẩn.

---

## 4. Chạy build & tác vụ dài ở nền, nạp đúng `env.ps1`

- Các lệnh `flutter build apk`, `flutter build windows`, Gradle, `make_installer_exe.ps1` hay khởi động AVD mất nhiều phút: luôn chạy ở **nền (background)** và đợi thông báo hoàn tất, đọc log trong `W\logs\` thay vì dùng vòng lặp poll hoặc lệnh `sleep` chặn phiên.
- Trước khi chạy bất kỳ lệnh `flutter`, `dart`, `adb` nào, nạp `. .\scripts\lib\env.ps1` (`R\scripts\lib\env.ps1:2-12`) để dùng đúng SDK ở `D:\yh\tools\`.
- Trên Android, dùng thống nhất `D:\yh\tools\android-sdk\platform-tools\adb.exe` — không trộn với bản `adb.exe` ở `%LOCALAPPDATA%\Android\Sdk` để tránh khởi động lại daemon và mất kết nối thiết bị (`DEVICE_TEST_PLAN_001.md:20`).

---

## 5. Luôn đọc `REVIEW_swarm1_claude.md` trước khi làm lại việc

- Khi bắt đầu đợt làm việc mới, tiếp nhận bàn giao giữa Claude và Antigravity, hoặc phục hồi sau lỗi hết hạn mức (`429`), **bắt buộc đọc `W\audit\audit-0.0.1\antigravity\REVIEW_swarm1_claude.md`** (cùng `REVIEW_r*.md` gần nhất) trước khi thực thi (`09_A.I._agent orchestration_dieu_phoi_tac_nhan.md:11-12`).
- Phần nào đã ghi **ACCEPTED** hoặc **Claude đã làm** (ví dụ Phần A `BUILD_RECIPE_001.md` và Phần I gốc `i18n_subset.mjs` + `i18n_new_keys.mjs` ở `REVIEW_swarm1_claude.md:7, 12-16, 24-28`) thì **không làm lại** để tránh lãng phí quota và ghi đè thành quả đã duyệt.

---

## 6. Mẹo an toàn khác cho phiên AI

- **Regex chứa `\`:** Không viết regex có ký tự thoát qua heredoc bash (dễ bị shell nuốt `\`); hãy ghi trực tiếp bằng công cụ ghi tệp (`04_technical_lesson_bai_hoc_ky_thuat.md:9`).
- **Xác minh `tệp:dòng`:** Mọi phát biểu về mã nguồn hoặc script phải mở tệp kiểm tra thực tế và gắn đúng `tệp:dòng`.
- **Giữ kỷ luật ghi & xóa:** Tác nhân phụ chỉ ghi đúng vào thư mục được phân công; tuyệt đối không tự ý xóa tệp trên máy hay ghi mật khẩu/token/khóa riêng vào tài liệu (`00_README_READ_FIRST_DOC_TRUOC.md:11-12`).
