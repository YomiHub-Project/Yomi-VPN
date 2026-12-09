# 07 — Quy tắc hiệu năng & dung lượng (Yomi-VPN)

> **Bản nháp Phần S** đặt tại `r2/second_brain/` để Claude rà soát và hợp nhất vào `W\A.I Brain - Second Brain\07_performance_rules_cac_quy_tac_thuc_hien.md`. Mọi quy tắc dưới đây đã đối chiếu trực tiếp `tệp:dòng` trong `R = W\Yomi-VPN`.

---

## 1. Quy tắc tối ưu dung lượng gói phát hành

| Quy tắc | Cách triển khai trong repo | Tham chiếu (`tệp:dòng`) |
|---|---|---|
| **Tách APK theo ABI (`split-per-abi`)** | Dựng riêng từng kiến trúc `android-arm`, `android-arm64`, `android-x64`; bộ cập nhật `pickUpdateApk` tự chọn đúng ABI của thiết bị (`supportedAbis`) và phân biệt `android6` (`sdkInt < 24`). | `R\lib\src\core\apk_variant_picker.dart:17-42` |
| **Bật R8 / Minify** | `isMinifyEnabled = true` trong `buildTypes.release`, giữ lại duy nhất các lớp JNI cần thiết (Tor, WireGuard, OpenVPN, `TProxyService`, `YhA6Future`, `YomiA6**`). | `R\app\android\app\build.gradle.kts:85, 87`; `R\app\android\app\proguard-rules.pro:3-17` |
| **Loại bỏ tài nguyên thừa (`shrinkResources`)** | `isShrinkResources = true` đi kèm `isMinifyEnabled = true` để cắt resource không dùng trong APK release. | `R\app\android\app\build.gradle.kts:85-86` |
| **Tree-shake biểu tượng** | Dùng chế độ release mặc định của Flutter (`flutter build apk --release`) để tree-shake Material Icons (`uses-material-design: true`); không truyền `--no-tree-shake-icons`. | `R\app\pubspec.yaml:63` |
| **Tỉa gọn tệp đa ngôn ngữ (`i18n`)** | `i18n_subset.mjs` chỉ đóng gói các khóa `tr(...)` thực sự xuất hiện trong `app/lib` vào `app/assets/yomihub_i18n/*.json` thay vì mang toàn bộ chuỗi của YomiHub. | `R\scripts\dev\i18n_subset.mjs:1-4, 57-75` |

---

## 2. Quy tắc tối ưu tốc độ khởi động & độ mượt giao diện

### 2.1. Dựng tab lười (`Lazy tabs`) trong `HomeShell`

- `R\app\lib\app\home_shell.dart:20-21, 53-68`: `_HomeShellState` giữ tập `_built = <int>{0}` và hiển thị nội dung bằng `IndexedStack`:
  - Lúc mở app chỉ build tab `0` (`VpnScreen`); các tab `1` (`DNS`), `2` (`NetCheckScreen`), `3` (`SettingsScreen`) giữ là `SizedBox.shrink()` cho tới lần bấm đầu tiên (`_built.add(i)`, `:59, 67`).
  - Mỗi tab đã mở được bọc `RepaintBoundary` (`:59`) và giữ sống trong `IndexedStack` để chuyển tab không bị khựng khi dựng lại.

### 2.2. Giảm hiệu ứng mờ trên máy yếu (`YomiPerf.reduceEffects` & `LiquidGlass`)

- **Phát hiện phần cứng yếu:** `YomiPerf.reduceEffects = Platform.isAndroid && Platform.numberOfProcessors <= 4;` (`R\app\lib\yomihub\perf\perf_watchdog.dart:7-8`).
- **Giới hạn độ mờ `sigma`:** Trong `R\app\lib\yomihub\ui\liquid_glass.dart:293-302`:
  - Máy Android `<= 4` nhân (`_lowEnd`) kẹp `sigma` tối đa `8` (`:293, 297`).
  - Khi `YomiPerf.reduceEffects == true`, kẹp `sigma` xuống tối đa `4` (`:299`).
  - Trên desktop không dùng `BackdropGroup`, giảm còn `s * 0.6` tối đa `12` (`:300`).
- **Gom nhóm đọc nền (`BackdropGroup`):**
  - Trên Android/iOS (`_grouped = Platform.isAndroid || Platform.isIOS`, `:282`), `LiquidGlassScope` bọc 1 `BackdropGroup` ở gốc (`:276-277`) để các `LiquidGlassSurface` dùng `BackdropFilter.grouped` (`:284-287`), chỉ đọc nền 1 lần cho cả màn hình; trên Windows tắt `BackdropGroup` vì Impeller GLES SDF làm cửa sổ không vẽ được (`:280-282`).
  - Mọi surface/bar/backdrop đều bọc `RepaintBoundary` (`:360, 416, 469`), nền màu dùng gradient tĩnh không animation (`:440-441`).
- **Chuyển trang nhẹ trên Android:** Dùng `FadeForwardsPageTransitionsBuilder` để không chụp snapshot toàn cây widget khi điều hướng (`R\app\lib\app\yomi_vpn_app.dart:29-32`).

### 2.3. Trì hoãn khởi tạo VPN & tác vụ nền khỏi luồng khởi động

- **Không chặn khung hình đầu tiên trong `main.dart`:**
  - `R\app\lib\main.dart:17-27`: `main()` chỉ chờ `a6InstallCa()` (`:19`) và `bootstrap()` (mở Hive, `YomiPrefs`, `settingsRepository`, ngôn ngữ; `R\app\lib\app\bootstrap.dart:14-18`).
  - `AppLogger.init()` chạy không chặn (`unawaited`, `bootstrap.dart:18`).
  - `YomiVpnService.instance.init()` được gọi qua `unawaited(YomiVpnService.instance.init())` (`R\app\lib\main.dart:24`) trước `runApp`, tránh màn hình trắng khi khởi động trên máy Android 6 (`bootstrap.dart:12-13`).
  - Trên Windows, `_initWebView2()` chỉ đợi `YomiVpnService.instance.loaded.future` tối đa `5 giây` rồi vẫn tiếp tục mở app (`R\app\lib\main.dart:35-38`).
- **Trì hoãn kiểm tra cập nhật:** `HomeShell.initState()` dùng `WidgetsBinding.instance.addPostFrameCallback` kết hợp `Future.delayed(const Duration(seconds: 4))` mới gọi `UpdateService.instance.check()` (`R\app\lib\app\home_shell.dart:26-30`).
- **ART Android 6:** `manifestPlaceholders["vmSafeMode"] = "true"` khi `-P yv.a6=true` (`R\app\android\app\build.gradle.kts:44-46`) giúp `dex2oat` chạy `interpret-only`, tránh crash lúc khởi động trên Android 6.
