# 03 — Xây dựng & Phát hành (Yomi-VPN)

> **Bản nháp Phần S** đặt tại `r2/second_brain/` để Claude rà soát và hợp nhất vào `W\A.I Brain - Second Brain\03_build_release_xay_dung_ban_phat_hanh.md`. Mọi lệnh và `tệp:dòng` đều đã kiểm trực tiếp từ mã nguồn `R = W\Yomi-VPN`.

---

## 1. Nạp môi trường công cụ trước khi dựng

Từ gốc repo `R\` trong PowerShell 5.1:

```powershell
. .\scripts\lib\env.ps1
```

Script thiết lập `FLUTTER_ROOT` (`D:\yh\tools\flutter`), `JAVA_HOME` (`D:\yh\tools\jdk`), `ANDROID_HOME` / `ANDROID_SDK_ROOT` (`D:\yh\tools\android-sdk`), `PUB_CACHE` (`D:\yh\pub-cache`), `GRADLE_USER_HOME` (`D:\yh\gradle-home`), cập nhật `PATH` (kèm `ffmpeg` và `Git\cmd`), tắt analytics và gán `$YV_EMU`, `$YV_WINSDK` (`R\scripts\lib\env.ps1:2-15`).

---

## 2. Dựng gói Android (APK thường & biến thể Android 6.0)

### 2.1. Lệnh dựng Android 7.0+ (`minSdk = 24`)

Chạy tại `R\app\` (đọc cấu hình tại `R\app\android\app\build.gradle.kts:38-47, 81-89`):

```powershell
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64,android-x64
```

- `build.gradle.kts` tự đọc `app/android/key.properties` (bị git-ignore ở `:11-15`) để ký bằng `signingConfigs` `"release"` (`:70-84`), bật R8 minify (`isMinifyEnabled = true`, `:85`) và xóa tài nguyên thừa (`isShrinkResources = true`, `:86`).
- Quy tắc giữ lớp JNI (Tor, WireGuard, OpenVPN, `TProxyService`, `YhA6Future`, `YomiA6**`) khai báo tại `R\app\android\app\proguard-rules.pro:3-17`.
- `useLegacyPackaging = true` (`build.gradle.kts:62`) để `xray` và `lyrebird` chạy được từ `nativeLibraryDir` (`:61`).

### 2.2. Lệnh dựng biến thể Android 6.0 / API 23 (`A6`, `minSdk = 23`)

Chạy tại `R\app\` với cờ Gradle `-P yv.a6=true` (`R\app\android\app\build.gradle.kts:17-20`):

```powershell
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64,android-x64 -P yv.a6=true
```

Khi `a6 == true` (`build.gradle.kts:20`), Gradle thực hiện các thay đổi sau:
1. Hạ `minSdk` xuống `23` (`:40`) và đặt `manifestPlaceholders["vmSafeMode"] = "true"` (`:46`, gắn vào `R\app\android\app\src\main\AndroidManifest.xml:20`) để ART Android 6 chạy chế độ `interpret-only`, tránh lỗi `SIGSEGV` khi R8 gộp các handler lớn (`build.gradle.kts:44-45`).
2. Nạp thêm mã Kotlin `../a6/kotlin-src` (gồm `YhA6Future`) và thư viện `.so` đã vá tại `../a6/jniLibs` (`:52-55`), đồng thời đặt `pickFirsts` + `keepDebugSymbols` cho `libflutter.so`, `libtor.so`, `libyhcompat.so` (`:63-66`).
3. Loại trừ `io.flutter:flutter_embedding_release` mặc định (`:102-106`) và thay bằng các gói API 23 trong `../a6/libs/`: `tor-android-0.4.9.13-yh23.aar`, `tunnel-1.0.20260102-yh23.aar`, `flutter_embedding_release-yh23.jar` cùng 11 thư viện transitive (`:110-125`).
4. Ở tầng ứng dụng khi `SDK < 24`: `a6InstallCa()` nạp bộ chứng chỉ gốc Mozilla `assets/a6/cacert.pem` (`R\app\lib\yomihub\a6\a6_tls.dart:27-46`), `MainActivity` gọi `YomiA6.install(applicationContext)` và ghi đè `finish()` để nút Back đưa task về nền thay vì hủy Flutter engine (`R\app\android\app\src\main\kotlin\com\yomihub\vpn\MainActivity.kt:19, 26-33`).

> Tham chiếu chi tiết nguồn gốc các tệp vá API 23 từ YomiHub tại `W\audit\audit-0.0.1\antigravity\BUILD_RECIPE_001.md` (Phần 1).

---

## 3. Dựng & đóng gói Windows

> Lưu ý: `R\app\windows\runner\runner.exe.manifest:10-12` chỉ khai báo hỗ trợ **Windows 10 và Windows 11**. Windows 7 và Windows x86 (32-bit) chưa được hỗ trợ.

### 3.1. Dựng Release và gói Portable `.zip` (`build_windows.ps1`)

Chạy từ gốc `R\`:

```powershell
.\scripts\build\build_windows.ps1 -Arch x64
# Hoặc cho ARM64 (hoặc thêm -SkipBuild nếu đã build Release trước):
.\scripts\build\build_windows.ps1 -Arch arm64
```

Quy trình trong `R\scripts\build\build_windows.ps1`:
- Đọc `version` (`name+code`) từ `app\pubspec.yaml` (`:13-14`) và chạy `flutter build windows --release --build-name $name --build-number $code` (`:19`).
- Chép 6 DLL VC++ CRT (`msvcp140*.dll`, `vcruntime140*.dll`, `concrt140.dll`) từ Visual Studio Redist vào thư mục `Release` (`:27-34`).
- Chép tệp nhị phân VPN từ `D:\yh\win_deps` vào `$rel\yomihub_bin\` (`xray.exe`, `tor\tor.exe`, `tor\pluggable_transports\lyrebird.exe`, `pt_config.json`, `geoip` và các tệp `LICENSE-*` ở bản x64; bản ARM64 dùng helper x64 chạy giả lập) (`:36-57`). Thư mục giữ tên `yomihub_bin` vì mã Dart dùng chung `win_process.dart` tìm theo tên này (`:36-37`).
- Ghi `data\flutter_assets\version.json` bằng UTF-8 không BOM (`:59-60`).
- Nén thư mục `Release` thành `W\Output\Yomi-VPN-<ver>-windows-<arch>-portable.zip` với dấu phân cách `/` chuẩn POSIX và tiền tố `Yomi-VPN/` (`:62-73`).

### 3.2. Đóng gói trình cài đặt `Setup.exe` (`make_installer_exe.ps1`)

Chạy từ gốc `R\` (sau khi đã có thư mục `Release` từ `build_windows.ps1`):

```powershell
.\scripts\packaging\make_installer_exe.ps1 -Arch x64
```

Quy trình trong `R\scripts\packaging\make_installer_exe.ps1`:
- Kiểm tra tồn tại `Release\Yomi-VPN.exe` và đối chiếu `VersionInfo.ProductVersion` với `$name+$code` (`:15-18`).
- Thay thế mẫu `__VER__`, `__BUILD__`, `__ARCH__` trong `scripts\packaging\installer\YomiVpnSetup.cs` và `YomiVpnUninstaller.cs` sang `Installer.cs` / `Uninstaller.cs` (UTF-8 có BOM cho `csc.exe`) (`:23-28`).
- Nén phẳng toàn bộ `Release` thành `$work\payload.zip` (`:30-41`).
- Biên dịch bằng `C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe` (`/nologo /codepage:65001 /target:winexe /optimize+`, `/platform:x64` hoặc `anycpu` cho ARM64) (`:20-21, 44-47`): dựng `Uninstall Yomi-VPN.exe` trước (`:46`), rồi nhúng `/resource:$unExe,Uninstaller` và `/resource:$payload,AppZip` thành `W\Output\Yomi-VPN-<ver>-windows-<arch>-Setup.exe` (`:49-53`), cuối cùng kiểm 2 byte đầu PE `0x4D 0x5A` (`MZ`) (`:54-55`).

### 3.3. Đóng gói `.appxbundle` ký tự ký (`make_appxbundle.ps1`)

Chạy từ gốc `R\`:

```powershell
.\scripts\packaging\make_appxbundle.ps1
```

Quy trình trong `R\scripts\packaging\make_appxbundle.ps1`:
- Tìm chứng chỉ còn hạn trong `Cert:\CurrentUser\My` khớp subject `CN=Yomi-VPN, O=YomiHub Project, C=VN`; nếu chưa có thì tạo mới (`New-SelfSignedCertificate`) và xuất khóa công khai `W\Output\Yomi-VPN-RootCA.cer` (`:18-26`, không cần tệp `.pfx` hay mật khẩu cứng nhờ ký theo thumbprint `:3-4, 87, 94`).
- Duyệt từng kiến trúc `x64`, `arm64` (tự bỏ qua nếu chưa dựng `Release` tương ứng, `:41-43`), sao lưu layout bằng `robocopy /MIR`, tạo 5 ảnh Assets (`StoreLogo`, `Square150x150Logo`, `Square44x44Logo`, `Wide310x150Logo`, `SplashScreen`) từ `assets\icon\Yomi-VPN_512.png` (`:44-53`), sinh `AppxManifest.xml` phiên bản 4 phần `$verQuad = "$name.0"` (`:15, 55-83`, `MinVersion="10.0.17763.0"` ở `:70`, `runFullTrust` ở `:72`).
- Đóng gói từng `.appx`: `makeappx pack /d $layout /p $appx /nv /o` (`:85`) rồi ký `signtool sign /fd SHA256 /sha1 $cert.Thumbprint /s My` (`:87`).
- Đóng gói bundle: `makeappx bundle /d $staging /p $bundle /o /bv $verQuad` — **KHÔNG dùng `/nv` cho `makeappx bundle`** (`:92`), rồi ký `W\Output\Yomi-VPN-<ver>-windows.appxbundle` (`:90, 94`).
- Tạo thêm 2 tệp hỗ trợ cài chứng chỉ + bundle: `W\Output\Install-Yomi-VPN.bat` và `W\Output\Install-Yomi-VPN.ps1` (`:97-116`).

---

## 4. Tên tệp đầu ra & `SHA256SUMS.txt`

Theo quy ước trong `10_project_directory_structure_cau_truc_thu_muc_du_an.md:24-27` (bộ chọn cập nhật `R\lib\src\core\apk_variant_picker.dart:14-62` khớp theo chuỗi `android6`, ABI, `x64`/`arm64` + `setup.exe` nên **không đổi quy ước tên**):

| Nhóm | Tên tệp đầu ra tại `W\Output\` |
|---|---|
| **Android 7+** | `Yomi-VPN-<ver>-arm64-v8a.apk`, `Yomi-VPN-<ver>-armeabi-v7a.apk`, `Yomi-VPN-<ver>-x86_64.apk` |
| **Android 6.0 (A6)** | `Yomi-VPN-<ver>-android6-arm64-v8a.apk`, `Yomi-VPN-<ver>-android6-armeabi-v7a.apk`, `Yomi-VPN-<ver>-android6-x86_64.apk` |
| **Windows Installer / Portable** | `Yomi-VPN-<ver>-windows-x64-Setup.exe`, `Yomi-VPN-<ver>-windows-x64-portable.zip` (thêm bản `arm64` nếu có build ARM64) |
| **Windows AppX** | `Yomi-VPN-<ver>-windows.appxbundle`, `Yomi-VPN-RootCA.cer`, `Install-Yomi-VPN.bat`, `Install-Yomi-VPN.ps1` |
| **Bảng băm** | `SHA256SUMS.txt` |

Tạo `SHA256SUMS.txt` trong `W\Output\` (dùng `Get-FileHash -Algorithm SHA256`, ghi ASCII/UTF-8 không BOM, không đưa tệp bí mật hay `.old-*` vào danh sách):

```powershell
Get-ChildItem -File | Where-Object { $_.Name -ne 'SHA256SUMS.txt' -and $_.Name -notlike '*.old-*' } |
  Sort-Object Name | ForEach-Object {
    "$((Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash.ToLowerInvariant())  $($_.Name)"
  } | Set-Content -Path SHA256SUMS.txt -Encoding ASCII
```

---

## 5. Quy trình phát hành lên GitHub Release (API & kiểm tra asset)

Trên máy dự án không có `gh` CLI nên dùng GitHub REST API kèm token lấy động từ Git Credential Manager qua `git credential fill` (tuyệt đối không in token ra màn hình hoặc ghi ra đĩa) (`06_tools_used_cong_cu_su_dung.md:16`; mẫu tham khảo từ YomiHub tại `Y\scripts\release\release_069.ps1:3-4, 12-22`).

1. **Hợp nhất & gắn tag trên nhánh `main`:** Chỉ đưa các commit đã kiểm thử từ `dev-0.0.1` vào `main`, gắn tag `v<ver>` (ví dụ `v0.0.1`) và đẩy lên `origin`.
2. **Tạo hoặc cập nhật Release qua GitHub API (`Y\scripts\release\release_069.ps1:49-58`):**
   - Kiểm tra `GET https://api.github.com/repos/YomiHub-Project/Yomi-VPN/releases/tags/v<ver>`; nếu chưa có thì gửi `POST .../releases` với `tag_name: "v<ver>"`, `target_commitish: "main"`, `name`, `body` (lấy từ `RELEASE_NOTES_v<ver>.md`), `draft: false`, `prerelease: false`, `make_latest: "true"`.
3. **Tải từng asset lên Release (`Y\scripts\release\release_069.ps1:60-110`):**
   - Lấy danh sách asset hiện có (`/releases/<id>/assets?per_page=100`), bỏ qua nếu trùng tên + kích thước + `state == 'uploaded'`, xóa bản cũ hoặc bản lỗi (`DELETE /releases/assets/<asset_id>`).
   - Tải lên `upload_url` (`https://uploads.github.com/repos/YomiHub-Project/Yomi-VPN/releases/<id>/assets?name=<tên_tệp>`) bằng `curl.exe -X POST --data-binary "@<file>"` với header `Content-Type` phù hợp (`.apk`, `.appxbundle`, `.zip`, `.exe`, `.cer`, `.ps1/.bat/.txt/.md`, mặc định `application/octet-stream`) và kiểm tra mã phản hồi `HTTP 201`.
4. **Kiểm tra lại asset sau phát hành (`Y\scripts\release\release_069.ps1:112-123`, `Y\scripts\release\post_release_069.ps1:15-24`):**
   - Gọi `GET https://api.github.com/repos/YomiHub-Project/Yomi-VPN/releases/<id>/assets?per_page=100` và `GET https://api.github.com/repos/YomiHub-Project/Yomi-VPN/releases/latest` (đúng endpoint mà `UpdateService` sử dụng tại `R\app\lib\app\update\update_service.dart:23-24`, được `YomiRelease.fromJson` phân tích `tag_name`, `assets[].name`, `assets[].browser_download_url`, `assets[].size`, `assets[].digest` tại `R\lib\src\core\github_release.dart:21-59`).
   - Thử `HEAD` tới ít nhất 1 liên kết tải thực (ví dụ `SHA256SUMS.txt`).
   - Đối chiếu 4 tiêu chí trước khi công bố:
     1. `tag_name` đúng `v<ver>`, `draft = false`, `prerelease = false`.
     2. Đủ 100% asset dự kiến và khớp chính xác từng ký tự tên tệp, `state == 'uploaded'`.
     3. `size` của mọi asset > 0 và khớp từng byte với tệp trong `W\Output\`.
     4. Trường `digest` (`sha256:...`) trên GitHub khớp 100% với `SHA256SUMS.txt`.

## 6. Windows ARM64 qua GitHub Actions (từ 0.0.2)
Máy dự án x64 không dựng được Flutter Windows ARM64, nên dựng gốc trên runner `windows-11-arm`:
1. Commit có `[arm64]` trong thông điệp (ví dụ `git commit --allow-empty -m "ci: build Windows ARM64 [arm64]"`) rồi push nhánh → workflow `.github/workflows/windows-arm64.yml` chạy (~8 phút). Không dùng `concurrency: cancel-in-progress` (commit autosave sẽ huỷ run).
2. Khi run thành công: `.\scripts\build\fetch_ci_arm64.ps1 -Branch dev-<ver>` (tải artifact `yomi-vpn-windows-arm64-release` về `app\build\windows\arm64\runner\Release`, token lấy từ Git Credential Manager).
3. `.\scripts\build\build_windows.ps1 -Arch arm64 -SkipBuild` → portable `.zip`; `.\scripts\packaging\make_installer_exe.ps1 -Arch arm64` → `Yomi-VPN-<ver>-windows-arm64-Setup.exe`; rồi chạy lại phần tạo `SHA256SUMS.txt`.
4. Runner dùng VS 2026 (MSVC 14.52): cần định nghĩa `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS` cho flutter_inappwebview_windows.
5. Từ commit `a04220f`: runner tự đóng gói luôn (artifact `yomi-vpn-windows-arm64-packages`: portable.zip + Setup.exe + `SHA256-arm64.txt`), không cần VC++ ARM64 trên máy dự án. Bước này tải `…-windows-x64-portable.zip` từ Release cùng phiên bản để lấy `yomihub_bin` → phải phát hành bản x64 trước. Tải artifact bằng trình duyệt (đã đăng nhập) nếu máy không tải được qua API.
