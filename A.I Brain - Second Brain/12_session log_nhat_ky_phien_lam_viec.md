# 12 — Nhật ký phiên làm việc (Yomi-VPN)

> **Bản nháp Phần S** đặt tại `r2/second_brain/` để Claude rà soát và hợp nhất vào `W\A.I Brain - Second Brain\12_session log_nhat_ky_phien_lam_viec.md`. Giữ nguyên tên tệp có dấu cách ở `session log`.

---

## Mẫu bảng nhật ký cho mỗi phiên làm việc

Mỗi phiên cập nhật dự án (Claude, Antigravity, hoặc chủ dự án) bổ sung một hàng hoặc một mục theo mẫu sau (`00_README_READ_FIRST_DOC_TRUOC.md:14`):

| Ngày | Phiên / Tác nhân | Hạng mục thực hiện | Kết quả & bằng chứng kiểm chứng | Tồn đọng / Lưu ý phiên sau |
|---|---|---|---|---|
| `dd/MM/yyyy` | `<Claude / Antigravity / ...>` | `<Tóm tắt thay đổi mã, build, test, tài liệu>` | `<PASS/FAIL + lệnh/tệp xác nhận>` | `<Việc cần làm tiếp / lưu ý>` |

---

## Nhật ký các phiên

### 09/12/2026 — Phiên 0.0.1: Khởi dựng ứng dụng độc lập, điều phối Swarm1 (r1) & chuẩn bị Swarm1 (r2)

> Tổng hợp từ `W\audit\audit-0.0.1\antigravity\NOTES_swarm1_001.md` và `W\audit\audit-0.0.1\antigravity\REVIEW_swarm1_claude.md`.

| Hạng mục | Thực hiện | Kết quả & bằng chứng | Ghi chú kỹ thuật |
|---|---|---|---|
| **Khởi tạo Swarm1 (đợt 1, 10:33–10:55)** | Claude điều phối → Antigravity `/swarm` | Dựng đợt 1 (`a6_recipe`, `i18n`, `reviewer`, `monitor`), bật lịch cập nhật `NOTES_swarm1_001.md` 5 phút/lần (`NOTES_swarm1_001.md:3-9`). | Gặp `429 RESOURCE_EXHAUSTED` khi chạy song song; chuyển đổi linh hoạt giữa `claude-sonnet-5-5-high` và `gemini-4-neon-high` để hoàn tất (`NOTES_swarm1_001.md:10, 14`). |
| **Phần A — Công thức dựng Android 6 & đóng gói Windows** | Antigravity `@a6_recipe`, kiểm chéo `@reviewer` & Claude | **ĐẠT & ĐƯỢC CHẤP NHẬN (ACCEPTED):** `BUILD_RECIPE_001.md` (34.7 KB). `@reviewer` kiểm 2 vòng (`DONE_r1_A.txt`); Claude kiểm khớp `make_appxbundle_069.ps1:118,149`, `YomiHubSetup.cs:35-37`, `make_installer_exe_069.ps1:10`, không lộ mật khẩu/token (`REVIEW_swarm1_claude.md:7`; `NOTES_swarm1_001.md:12`). | Claude sử dụng trực tiếp cho pha (c) đóng gói/dựng (`REVIEW_swarm1_claude.md:7`). |
| **Phần I & I-bis — Đa ngôn ngữ (`i18n`)** | Claude (phần gốc) + Antigravity `@i18n` (66 ngôn ngữ & 51 tệp `new_keys`) | **ĐẠT & ĐƯỢC CHẤP NHẬN:** Claude tạo `scripts/dev/i18n_subset.mjs` (307 khóa), `i18n_new_keys.mjs` (22 khóa × 14+1 ngôn ngữ), kiểm `app/test/widget_test.dart` **PASS** (`REVIEW_swarm1_claude.md:14-16`). Antigravity nộp `i18n/new_keys/*.json` (51 ngôn ngữ × 22 khóa) & `CHECK.txt` (`DONE_r1_I.txt`, `node check_i18n.mjs` `STATUS: PASS`); Claude kiểm lại bằng `node` khớp 100%, gộp vào `Yomi-VPN/app/i18n/` và lấy thêm 2 khóa Auto-Tor còn thiếu ở 48 ngôn ngữ → `app/i18n/COVERAGE.txt` đạt **66/66 ngôn ngữ, 307/307 khóa** (`REVIEW_swarm1_claude.md:24-26`; `NOTES_swarm1_001.md:18`). | `i18n/vpn_keys.json` (345 khóa) chỉ giữ tham khảo do lấy từ YomiHub trước khi tách scope, có 62 khóa không dùng trong app (`REVIEW_swarm1_claude.md:8`). |
| **Phần Q — Kế hoạch kiểm thử thiết bị & Windows** | Antigravity `@test_planner` | **ĐẠT r1 (`DONE_r1_Q.txt`):** `DEVICE_TEST_PLAN_001.md` gồm **43 ca** (`14` AVD Android 6 + `14` Note 9 + `15` Windows 11), kèm lệnh PowerShell/ADB/PrintWindow/ffmpeg và kiểm ngoài app (`NOTES_swarm1_001.md:16, 18`; `REVIEW_r1.md:87-101`). | Chờ Claude chạy thực tế và đối chiếu trong pha (d)/(e) (`REVIEW_swarm1_claude.md:27`). |
| **Phần D — Tài liệu & GitHub Pages nháp** | Antigravity `@doc_writer` | **ĐẠT r1 (`DONE_r1_D.txt`):** 6 tệp trong `docs_draft/` (`README.md`, `FEATURE_PROOF.md`, `index.html`, `privacy.html`, `en/index.html`, `en/privacy.html`), 0 URL ngoài ngoại lệ, 15 `tệp:dòng` kiểm khớp (`NOTES_swarm1_001.md:17-18`; `REVIEW_r1.md:34-68`). | Chờ Claude kiểm lệnh/grep/HTML trước khi hợp nhất ở pha (d)/(e) (`REVIEW_swarm1_claude.md:27`). |
| **Nghiệm thu r1 & chuyển tiếp r2** | `@reviewer` + Claude điều phối | Hoàn tất `REVIEW_r1.md` và `DONE_r1.txt` (4/4 phần ĐẠT lúc 10:55; `NOTES_swarm1_001.md:18`, `DONE_r1.txt:1-3`). Claude điền trước 6 tệp Second Brain (`00`, `01`, `04`, `06`, `09`, `10`) và mở đợt 2 (`BRIEF_swarm1_002.md`) giao Antigravity hoàn thiện bản nháp `r2/` (Phần R Release Notes/Changelog, Phần N Technical Update Notes, Phần S 7 tệp Second Brain còn trống, Phần T mục lục `tests_README.md`). | Sau khi `@reviewer-2` nghiệm thu `r2/`, Claude rà soát hợp nhất, chạy build + kiểm thử thiết bị thật và phát hành `v0.0.1`. |

### 09/12/2026 (11:00–14:00) — Claude: kiểm thử thiết bị, sửa lỗi, dựng bản cuối, phát hành v0.0.1

| Hạng mục | Kết quả |
|---|---|
| Note 9 (Android 10) | WARP, Tor, VPN Gate ĐẠT cả trong và ngoài app (cdn-cgi/trace, check.torproject.org, ipleak.net); ngôn ngữ, Liquid Glass, chủ đề, cập nhật, DoH ĐẠT |
| AVD Android 6 | APK android6 chạy, HTTPS ĐẠT, WARP toàn máy ĐẠT (trình duyệt hệ thống warp=on) |
| Windows 11 x64 | Setup.exe /quiet ĐẠT; lỗi cửa sổ trắng → đã sửa bằng runner YomiHub; tor.exe đi kèm IsTor=true. Kiểm thử giao diện (bật VPN từ app) chờ chủ dự án bấm Cho phép quyền điều khiển cửa sổ |
| Lỗi sửa | 5 lỗi app (IP qua Tor, tên quốc gia, ngôn ngữ Material, nút bị che, cửa sổ trắng) + 3 lỗi môi trường dựng (nuget, stderr PS5, chọn SDK) |
| Phát hành | main 8224b06; Release v0.0.1 (6 APK, Setup.exe, portable.zip, appxbundle, RootCA.cer, Install-*.bat/.ps1, SHA256SUMS.txt); Pages bật (main /docs), homepage repo trỏ Pages |
| Tồn đọng | Test giao diện Windows (WARP/Tor toàn máy + kiểm ngoài app); chuyển ngược mã dùng chung về YomiHub (mục 04); ARM64 cần máy ARM64 để dựng |

### 09/12/2026 (14:05–15:10) — Claude + điều phối: kiểm thử giao diện Windows, máy ảo, sửa lỗi lần 2

| Hạng mục | Kết quả |
|---|---|
| Windows GUI lần 1 | WARP "Connected" nhưng không có mạng (Xray/WireGuard kẹt) → sửa `vpn_service.dart`; tab Kiểm tra không cập nhật trạng thái → sửa `net_check_screen.dart` |
| Dựng lại toàn bộ | `build_all.ps1` (6 APK + Setup/portable/appxbundle + SHA256SUMS) |
| AVD Android 6 (lần 2) | WARP + Tor toàn thiết bị ĐẠT, ngoài app qua trình duyệt hệ thống |
| Windows bản sửa (ngoài gói Claude) | WARP: Cốc Cốc warp=on, ipleak DNS Cloudflare; Tor: check.torproject.org ĐẠT; tắt VPN khôi phục proxy |
| Windows Sandbox | Setup bị Smart App Control chặn (chưa ký) → tắt SAC trong Sandbox → cài + chạy ĐẠT |
| Đã biết | WebRTC lộ IP ở chế độ proxy hệ thống; SAC chặn exe chưa ký; banner WebView2 đẩy danh sách |

### 12–13/12/2026 (21:37–00:20) — Phiên 0.0.2: Claude + Antigravity Swarm2

| Hạng mục | Kết quả |
|---|---|
| Hiệu năng & Liquid Glass | Sửa 8 nguyên nhân lag (theme, isolate, ValueNotifier, Registry API…); kính được gắn thật + giám sát khung hình |
| Tính năng mới | Đo tốc độ, 3 DoH lọc, % Tor, cầu nối tự đổi trên Windows, TCP ping VPN Gate, tự tải + cài cập nhật (SHA-256), bộ icon mới, trình gỡ khôi phục proxy |
| i18n | 66 ngôn ngữ × 344 khoá ĐẠT (`CHECK_i18n_final_002.txt`) |
| Kiểm thử | analyze 0 mới, test 3/3 + 8/8; Note 9 + AVD6 ĐẠT (WARP, Tor, VPN Gate trong/ngoài app); lỗi B1/B2/B3/B5 sửa ở `15ee180` |
| Dựng | `build_all.ps1` 6 APK + Windows x64 Setup/portable/appxbundle; CI ARM64 `48995833880` ĐẠT |
| Điều phối | REQ_001–007 ↔ RES_*; Antigravity hết credit 23:40 (Gemini 5h 1 %, Claude/GPT tuần 0 %) → Claude nhận phần @docs |
| Windows GUI | 14 ca ĐẠT (cài đè, WARP/Tor toàn máy qua Cốc Cốc, VPN Gate, đo tốc độ, DoH, kính, RTL, gỡ cài đặt trả proxy); lỗi nhỏ B6–B9 → 0.0.3 |
| Phát hành | main `8cdf811`, Release v0.0.2 ĐÃ CÔNG BỐ 13/12 00:37, Latest (13 tệp, digest khớp SHA256SUMS); Output dọn, bản cũ ở `_old_20261213` |
| ARM64 | Claude tự làm: CI đóng gói trên windows-11-arm (`a04220f`, run 49005159707), portable + Setup ARM64 lên Release, SHA256SUMS 12 dòng |
| Kết thúc | Dừng autosave (STOP_AUTOSAVE_002), huỷ lịch 02:32, đóng phiên Antigravity/scrcpy/máy ảo |
| Tồn đọng (0.0.3) | B6–B9; chép ngược mã dùng chung về YomiHub; chạy thử ARM64 trên máy thật; merge `main` (a04220f) vào nhánh dev mới |
