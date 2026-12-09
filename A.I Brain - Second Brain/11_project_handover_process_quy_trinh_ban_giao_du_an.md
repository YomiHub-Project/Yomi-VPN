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
