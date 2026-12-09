# 11 — Quy trình bàn giao

## Khi kết thúc một phiên / một bản cập nhật
1. Dừng autosave: tạo tệp `W\jobs\STOP_AUTOSAVE_001` (đợi tới lượt kế để script tự thoát; xem `W\logs\autosave_001.txt`).
2. Dừng mọi tác vụ nền (AVD, ffmpeg, gradle daemon nếu cần: `gradlew --stop`).
3. Cập nhật `TECHNICAL_UPDATE_NOTES.md` (việc đã làm, lỗi, lệnh, công cụ, kết quả kiểm thử, ngày) và `12_session log`.
4. Chép tài liệu sang repo, commit + push nhánh làm việc; phát hành thì merge vào main + Release (kiểm từng asset: tên, dung lượng, SHA256).
5. **Dọn dẹp**: không xoá hẳn. Chuyển các mục được phép (xem danh sách trong 10) vào `W\audit\audit-<ver>\backup\cleanup_<yyyyMMdd>\`, ghi bảng đường dẫn + dung lượng + cách khôi phục vào báo cáo. Xoá hẳn chỉ khi chủ dự án xác nhận từng mục.
6. Báo cáo cho chủ dự án (tiếng Việt): kết quả, tính năng mới, lỗi đã sửa, liên kết Release, việc còn lại.

## Danh sách giữ lại
Xem mục "Danh sách GIỮ LẠI" trong `10_project_directory_structure…md` — đầu vào dựng (`D:\yh\build23`, `a6\`, AAR vá, bộ CA), khoá ký + cấu hình ký, `scripts\`, BUILD_RECIPE, `audit\`, TECHNICAL_UPDATE_NOTES, Second Brain, logs chẩn đoán, bản Release mới nhất trong Output.

## Việc còn mở (cập nhật mỗi lần bàn giao)
- Windows 7 / x86: chưa hỗ trợ (Flutter Windows cần Win10+ x64/ARM64).
- Chép ngược các thay đổi mã dùng chung về overlay YomiHub (xem 04).
- Ký số Authenticode cho `Setup.exe`/`Yomi-VPN.exe` (Smart App Control chặn exe chưa ký).
- Windows "toàn máy tính" là proxy hệ thống: WebRTC vẫn lộ IP — cân nhắc chế độ TUN (wintun) cho WARP/Tor.
- Banner WebView2 đẩy danh sách dịch vụ sau khi bật VPN (giữ vị trí cuộn).
- Windows ARM64 gốc: cần máy dựng ARM64.

## Dọn dẹp bản 0.0.1 (09/12/2026, chủ dự án duyệt "Dọn 3 mục, giữ app\build")
Thư mục đích: `W\_old_test_files_20261209\` (chuyển, không xoá; khôi phục = chuyển ngược lại).

| Mục | Từ | Tới | Dung lượng |
|---|---|---|---|
| 22 bản dựng cũ `*.old-*` | `W\Output\` | `_old_test_files_20261209\Output_old_builds\` | 850 MB |
| Ảnh/video gốc chưa che IP | `W\evidence_raw\` | `_old_test_files_20261209\evidence_raw\` | 93 MB |
| Bản portable để test | `W\jobs\portable_test\` | `_old_test_files_20261209\portable_test\` | 108 MB |
| Bản cài dở | `C:\Users\nguye\AppData\Local\Yomi-VPN\` | `_old_test_files_20261209\AppData_Local_Yomi-VPN_partial_install\` | 108 MB |

Còn lại: thư mục rỗng `W\jobs\portable_test` (khoá bởi tiến trình đã thoát, tự giải phóng sau khi khởi động lại máy); bản cài ảo hoá trong gói Claude (`%LOCALAPPDATA%\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Local\Yomi-VPN` + khoá Uninstall/Start menu ảo) — chỉ tồn tại trong gói Claude, gỡ bằng "Uninstall Yomi-VPN.exe" trong thư mục đó nếu cần. Giữ `Yomi-VPN\app\build` (2 GB, bộ nhớ đệm dựng).
