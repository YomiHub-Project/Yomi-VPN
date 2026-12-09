# 02 — Quy trình làm việc chuẩn (Yomi-VPN)

> **Bản nháp Phần S** đặt tại `r2/second_brain/` để Claude rà soát và hợp nhất vào `W\A.I Brain - Second Brain\02_procedure_quy_trinh.md`. Mọi tham chiếu `tệp:dòng` đều đã mở kiểm thực tế trong kho `R = W\Yomi-VPN`.

---

## 1. Quy trình phát triển & phát hành chuẩn (9 bước)

1. **Đọc bộ nhớ dự án trước khi làm việc:**
   - Đọc đủ `A.I Brain - Second Brain\00` → `12` (`00_README_READ_FIRST_DOC_TRUOC.md:3`) và `TECHNICAL_UPDATE_NOTES.md` (`R\TECHNICAL_UPDATE_NOTES.md:3-5`).
   - Nếu làm việc tiếp nối giữa Claude và Antigravity, đọc thêm `W\audit\audit-0.0.1\antigravity\REVIEW_swarm1_claude.md` để không làm lại phần đã nghiệm thu (`09_A.I._agent orchestration_dieu_phoi_tac_nhan.md:11-12`).
2. **Lập kế hoạch & phân tách lớp mã:**
   - Phân biệt rõ 3 vùng trong `R` (`01_architecture_kien_truc.md:4-20`):
     - Gốc repo (`R\lib\src\`, `R\data\`, `R\manifest.json`): gói plugin `yomihub_plugin_vpn` (`R\pubspec.yaml:1-5`) và core dùng chung (`version_compare.dart`, `apk_variant_picker.dart`, `github_release.dart`).
     - Mã dùng chung với YomiHub (`R\app\lib\yomihub\...`, `R\app\lib\services\http\doh\...`, `R\app\lib\utils\log\logger.dart`).
     - Phần riêng của ứng dụng độc lập (`R\app\lib\app\...`, lớp thay thế host `repositories\`, `providers\`, `router\`).
3. **Viết mã tại `R\app\` hoặc plugin ở gốc `R\`:**
   - Không đổi API plugin hoặc tên tệp dùng chung với YomiHub (`00_README_READ_FIRST_DOC_TRUOC.md:13`).
   - Nếu đồng bộ `vpn_screen.dart` từ overlay YomiHub, chạy lại từ gốc `R\` để cắt phần chỉ YomiHub mới có (`R\scripts\dev\strip_vpn_screen.mjs:1-20`):
     `node scripts/dev/strip_vpn_screen.mjs app/lib/yomihub/vpn/vpn_screen.dart`
   - Nếu thêm/sửa khóa `tr(...)` trong `R\app\lib\`, cập nhật `R\scripts\dev\i18n_new_keys.mjs:1-5` rồi chạy từ gốc `R\`:
     `node scripts/dev/i18n_subset.mjs "<YomiHub>\overlay\assets\yomihub_i18n"` (`R\scripts\dev\i18n_subset.mjs:1-5, 57-76`).
   - Mọi chỉnh sửa trong mã dùng chung phải ghi vào mục `04_technical_lesson_bai_hoc_ky_thuat.md:16-18` để chép ngược về overlay YomiHub.
4. **Phân tích tĩnh & kiểm thử đơn vị ở CẢ HAI gốc (`R\` và `R\app\`):**
   - Nạp môi trường PowerShell từ gốc `R\`: `. .\scripts\lib\env.ps1` (`R\scripts\lib\env.ps1:2-12`).
   - Tại gốc plugin `R\`: chạy `flutter analyze` và `flutter test` (kiểm `R\test\core_test.dart:1-74`).
   - Tại gốc ứng dụng `R\app\`: chạy `flutter analyze` và `flutter test` (kiểm `R\app\test\widget_test.dart:1-39`).
5. **Dựng bản phát hành & bảng băm:**
   - Dựng Android 7+ APK (split ABI), Android 6.0 APK (`-P yv.a6=true`), Windows portable `.zip`, `Setup.exe` và `.appxbundle`, kèm `SHA256SUMS.txt` theo đúng quy trình ở tệp `03_build_release_xay_dung_ban_phat_hanh.md`.
6. **Kiểm thử trên thiết bị thật & máy ảo:**
   - Kiểm tra trên AVD Android 6 (`OOS_Android6_API23`), Samsung Note 9 Android 10 và Windows 11 theo `05_testing_kiem_tra.md` và `DEVICE_TEST_PLAN_001.md`.
   - Lưu bằng chứng vào `R\tests\test app\<nền tảng>\` sau khi đã che toàn bộ thông tin nhạy cảm (`00_README_READ_FIRST_DOC_TRUOC.md:12`).
7. **Cập nhật tài liệu:**
   - Cập nhật `README.md`, `CHANGELOG.md`, `TECHNICAL_UPDATE_NOTES.md`, `docs/` (GitHub Pages), Second Brain và ghi phiên mới vào `12_session log_nhat_ky_phien_lam_viec.md`.
8. **Commit lên nhánh `dev-0.0.1`:**
   - Kiểm tra `git status` và `git diff`, chỉ commit mã nguồn, cấu hình, tài liệu và bằng chứng đã làm sạch.
9. **Phát hành từ nhánh `main`:**
   - Chỉ cập nhật `main` khi phát hành chính thức (`R\scripts\autosave\autosave_progress_001.ps1:4`), gắn tag phiên bản (`v<ver>`) và tạo GitHub Release tải đủ các gói nhị phân từ `W\Output\`.

---

## 2. Quy tắc nhánh Git & Commit

| Thành phần | Quy tắc bắt buộc | Tham chiếu |
|---|---|---|
| **Nhánh làm việc (`dev-0.0.1`)** | Mọi phát triển hàng ngày và tự lưu tiến độ chỉ thực hiện trên nhánh `dev-0.0.1`. | `R\scripts\autosave\autosave_progress_001.ps1:10, 42-43` |
| **Nhánh phát hành (`main`)** | Tuyệt đối không tự động commit/push vào `main`; chỉ hợp nhất khi phát hành. | `R\scripts\autosave\autosave_progress_001.ps1:4` |
| **Loại trừ nhị phân & build** | Không commit `.dart_tool/`, `build/`, `Output/*.apk`, `*.exe`, `*.zip`, `*.appxbundle`, `*.msix`, `logs/`, `*.log`. | `R\.gitignore:2-14, 23-29` |
| **Chặn bí mật tuyệt đối** | Không đưa `app/android/key.properties`, `*.jks`, `*.keystore`, `keystore-password.txt`, `secrets/`, `*.pfx`, `*.p12`, token/mật khẩu lên git. | `R\.gitignore:12, 16-21` |
| **Giữ nguyên EOL & nhị phân** | `data/**` là `binary`, `manifest.json` và `*.pem` giữ `text eol=lf` để không lệch SHA-256 trong `manifest.json`. | `R\.gitattributes:1-10` |

---

## 3. Cơ chế tự lưu tiến độ (`autosave_progress_001.ps1`)

- **Script:** `R\scripts\autosave\autosave_progress_001.ps1` (chu kỳ **5 phút/lần** = `Start-Sleep 300`, tự kết thúc sau **24 giờ** — `autosave_progress_001.ps1:1-2, 7, 21, 80`).
- **Ba việc thực hiện mỗi vòng lặp:**
  1. **Đồng bộ tài liệu chung `W\` → `R\`:** Chép `TECHNICAL_UPDATE_NOTES.md`, `AGENTS.md`, `CLAUDE.md` và toàn bộ tệp trong `W\A.I Brain - Second Brain\` sang `R\` (`autosave_progress_001.ps1:3, 27-36`).
  2. **Commit & push có chọn lọc trên `dev-0.0.1`:** Kiểm tra không có `.git\index.lock` và nhánh hiện tại phải là `dev-0.0.1` (`:40-43`), `git add -A` theo danh sách thư mục/tệp cho phép trong `$paths` (`:15-16, 45-46`), commit với thông điệp `wip(0.0.1): tu luu tien do <dd/MM HH:mm> (<n> tep)` và `git push -q -u origin dev-0.0.1` (`:50-51`).
  3. **Sao lưu ghi chú tác nhân nội bộ (không đẩy lên GitHub):** Quét các tệp nhỏ (`< 5MB`, định dạng `*.md, *.txt, *.json, *.mjs, *.csv`) trong `audit\audit-0.0.1\{antigravity,coordination,notes}` (`:17, 64`); khi chữ ký kích thước/thời gian thay đổi thì chép bản chụp sang `W\audit\audit-0.0.1\backup\autosave\<yyyyMMdd_HHmm>\` (`:5-6, 18, 67-78`).
- **Nhật ký chạy:** Ghi vào `W\logs\autosave_001.txt` (`autosave_progress_001.ps1:12-14`).
- **Tệp dừng khẩn cấp / khi bàn giao:** Tạo tệp `W\jobs\STOP_AUTOSAVE_001`; script kiểm tra đầu mỗi lượt và thoát sạch (`autosave_progress_001.ps1:7, 24`).
