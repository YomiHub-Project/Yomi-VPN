# 05 — Kiểm thử (Yomi-VPN)

> **Bản nháp Phần S** đặt tại `r2/second_brain/` để Claude rà soát và hợp nhất vào `W\A.I Brain - Second Brain\05_testing_kiem_tra.md`. Tổng hợp từ `DEVICE_TEST_PLAN_001.md`, `R\test\core_test.dart` và `R\app\test\widget_test.dart`.

---

## 1. Kiểm thử đơn vị & phân tích tĩnh (chạy trước mỗi lần build)

Luôn nạp môi trường `. .\scripts\lib\env.ps1` (`R\scripts\lib\env.ps1:2`) rồi chạy kiểm tra tại **cả hai gốc**:

1. **Gốc plugin (`R\`):** `flutter analyze` và `flutter test`
   - Chạy `R\test\core_test.dart` kiểm tra:
     - `compareVersions`: thứ tự phiên bản có tiền tố `v` và hậu tố `+build` (`R\test\core_test.dart:18-27`).
     - `pickUpdateApk`: Android 7+ chọn đúng APK theo ABI ưu tiên, Android 6 (`sdkInt: 23`) ưu tiên `android6`, thiết bị 32-bit không chọn nhầm `arm64`, fallback khi thiếu bản `android6`, trả `null` khi không có `.apk` (`R\test\core_test.dart:29-62`).
     - `pickWindowsInstaller`: khớp `x64-Setup.exe` / `arm64-Setup.exe`, fallback ARM64 về `x64` (giả lập) (`R\test\core_test.dart:64-73`).
2. **Gốc ứng dụng (`R\app\`):** `flutter analyze` và `flutter test`
   - Chạy `R\app\test\widget_test.dart` kiểm tra bộ đa ngôn ngữ:
     - `en.json` phủ đủ 100% các khóa trong `i18n/KEYS.json` (`R\app\test\widget_test.dart:13-16`).
     - Tất cả tệp ngôn ngữ (`>= 60` tệp trong `assets/yomihub_i18n`) chỉ chứa khóa đang dùng và giữ nguyên placeholder `{p\d}` hợp lệ (`R\app\test\widget_test.dart:18-31`).
     - Mọi mã ngôn ngữ trong `kLanguageNames` (trừ `vi`) đều có tệp `.json` tương ứng (`R\app\test\widget_test.dart:33-38`).

---

## 2. Kiểm thử thiết bị & Windows (43 ca trong `DEVICE_TEST_PLAN_001.md`)

Kế hoạch đầy đủ, hàm PowerShell và lệnh mẫu lưu tại `W\audit\audit-0.0.1\antigravity\DEVICE_TEST_PLAN_001.md`. Tóm tắt 3 môi trường:

| Môi trường | Thiết bị / Gói kiểm | Số ca | Rào chắn bắt buộc |
|---|---|---|---|
| **AVD Android 6** | `OOS_Android6_API23` (`emulator-5554`, `x86_64`), `Yomi-VPN-<ver>-android6-x86_64.apk` | 14 ca (`TC-AVD6-00`..`13`) | Dọn emulator cũ + xóa `*.lock`; khởi chạy với `-no-boot-anim -no-audio -no-snapshot-load -gpu swiftshader_indirect -memory 1536`; dùng thống nhất `D:\yh\tools\android-sdk\platform-tools\adb.exe`; kiểm tra tiến trình bằng `ps \| grep com.yomihub.vpn` (`DEVICE_TEST_PLAN_001.md:14, 20-21, 32-36`). |
| **Note 9 Android 10** | `SM-N960N` (`281038ac31217ece`, `arm64-v8a`), `Yomi-VPN-<ver>-arm64-v8a.apk` | 14 ca (`TC-N9-00`..`13`) | Kiểm không chạy `SamsungDeX`; xác minh tiền cảnh `mResumedActivity` là `com.yomihub.vpn` trước mỗi lệnh chạm/nhập; chuyển tạm từ Laban Key Telex sang Samsung Keyboard khi `input text` rồi trả lại ngay (`DEVICE_TEST_PLAN_001.md:15, 38-42`). |
| **Windows 11 x64** | `Setup.exe`, portable `.zip`, `.appxbundle` | 15 ca (`TC-WIN-00A/B/C`, `01`..`12`; SafeArea *N/A*) | Chụp cửa sổ bằng `PrintWindow(hwnd, hdc, 2)` để WebView2 không bị đen; quay màn hình bằng `ffmpeg -f gdigrab`; sao lưu `Documents\Yomi-VPN\` trước khi test `/purge`; kiểm `Setup.exe` Registry ngoài sandbox MSIX (`DEVICE_TEST_PLAN_001.md:16, 45-48, 199-268`). |

### Phạm vi 14 nhóm tính năng & yêu cầu kiểm ngoài app
- **Nhóm tính năng:** Cài đặt/Gỡ cài đặt, Tor (+Snowflake/obfs4/meek, Kill switch, Đổi danh tính), Cloudflare WARP, OpenVPN, WireGuard, SoftEther/VPN Gate, Xray (`vless`/`vmess`/`trojan`/`ss`), AdGuard/Urban VPN, DoH/DNS tùy chỉnh, Auto-Tor, Giải Cloudflare/CloudScraper (+CloakBrowser trên Windows), Cài đặt (66+1 ngôn ngữ/RTL, Liquid Glass, Chủ đề Sáng/Tối/Hệ thống), Kiểm tra cập nhật (`github.com/YomiHub-Project/Yomi-VPN/releases`), SafeArea Android dọc/ngang (`DEVICE_TEST_PLAN_001.md:54-71`).
- **Kiểm bên ngoài app (bắt buộc cho mọi ca VPN/DNS):** Dùng `curl`/`curl.exe` tới `api.ipify.org`, `check.torproject.org/api/ip`, `cloudflare.com/cdn-cgi/trace`, `edns.ip-api.com/json`, `Resolve-DnsName` và trình duyệt ngoài mở `ipleak.net` + `dnsleaktest.com` (`DEVICE_TEST_PLAN_001.md:1499`).
- **Tính trung thực bằng chứng:** Mỗi ca có tên tệp riêng (không khoảng trắng), kèm `.meta.txt` ghi `fg=` và `md5=` để bảo đảm không 2 ca dùng chung 1 ảnh (`DEVICE_TEST_PLAN_001.md:25-27, 1497-1498`). Các ca thiếu tài khoản/khóa ngoài đánh dấu `[CẦN TÀI KHOẢN / KHÓA RIÊNG]` hoặc thiếu lối vào UI phải ghi rõ thực tế, tuyệt đối không đánh dấu đạt khi chưa kiểm (`DEVICE_TEST_PLAN_001.md:4, 1500`).

---

## 3. Nơi lưu bằng chứng kiểm thử

- Toàn bộ bằng chứng đưa lên repo nằm tại **`R\tests\test app\<nền tảng>\`** (`10_project_directory_structure_cau_truc_thu_muc_du_an.md:17`), đối chiếu mục lục ở `R\tests\test app\README.md` gồm 4 nhóm thư mục:
  - `android6-avd/` (AVD Android 6 — lưu ý đồng bộ tên nếu test script xuất ở `avd6/`)
  - `note9/` (Samsung Galaxy Note 9 Android 10)
  - `windows/` (Windows 11 — lưu ý đồng bộ tên nếu test script xuất ở `win11/`)
  - `unit/` (log `flutter analyze` & `flutter test` ở cả `R\` và `R\app\`)
- Nếu có ảnh/video chứa thông tin ngoài app hoặc dữ liệu cá nhân chưa che, đặt tiền tố `PRIVATE_` và giữ ở vùng riêng tư, không đưa vào `R\tests\test app\` (`DEVICE_TEST_PLAN_001.md:28`).

---

## 4. Quy trình che thông tin đăng nhập & khóa riêng trước khi đưa lên GitHub

Thực hiện bắt buộc trước khi `git add` bất kỳ tệp nào trong `R\tests\test app\`:

1. **Ảnh chụp & video:** Làm mờ/che hoặc cắt bỏ tên tài khoản, email, mật khẩu, mã QR WireGuard, chuỗi `PrivateKey`, URL/UUID/token Xray, IP VPS cá nhân, thông báo hệ thống hoặc tên tài khoản người dùng trên máy/điện thoại.
2. **Tệp văn bản, log & XML (`*.txt`, `*.xml`, `*.json`):** Thay thế mọi giá trị thật bằng nhãn giữ chỗ như `<WG_PRIVATE_KEY>`, `<XRAY_LINK>`, `<USER_ACCOUNT>`, `<PRIVATE_IP>`.
3. **Không chép tệp cấu hình thật:** Tuyệt đối không đưa `.ovpn`, `.conf` có khóa thật, `key.properties`, `*.jks`, `*.pfx` vào `tests/` (`00_README_READ_FIRST_DOC_TRUOC.md:12`).
4. **Quét kiểm trước khi commit:** Kiểm tra bằng tìm kiếm chuỗi (`PrivateKey`, `BEGIN PRIVATE KEY`, `vless://`, `vmess://`, `trojan://`, `ss://`, `password`, `token`) trên toàn thư mục `R\tests\test app\` — kết quả phải bằng `0` trước khi commit và push.
