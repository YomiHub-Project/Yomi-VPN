<p align="center">
  <img src="assets/icon/Yomi-VPN.png" alt="Yomi-VPN logo" width="128" />
</p>

<h1 align="center">Yomi-VPN</h1>

<p align="center">
  Ứng dụng VPN, Tor, DNS-over-HTTPS (DoH) &amp; giải Cloudflare mã nguồn mở cho Android và Windows — đồng thời chia sẻ lõi <code>yomihub_plugin_vpn</code> với YomiHub.<br/>
  <em>Open-source VPN, Tor, DNS-over-HTTPS (DoH) &amp; Cloudflare solver app for Android and Windows — also powering YomiHub's shared <code>yomihub_plugin_vpn</code> package.</em>
</p>

<p align="center">
  <a href="https://github.com/YomiHub-Project/Yomi-VPN/releases/latest"><strong>⬇️ Tải xuống / Download (Latest Release)</strong></a>
</p>

<p align="center">
  <a href="https://github.com/YomiHub-Project/Yomi-VPN/releases"><img src="https://img.shields.io/badge/version-0.0.1%20%7C%20plugin%200.6.9-2f6fe4" alt="Version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue" alt="GPL-3.0 License"></a>
  <a href="#n%E1%BB%81n-t%E1%BA%A3ng-h%E1%BB%97-tr%E1%BB%A3"><img src="https://img.shields.io/badge/Android-6.0%2B%20(API%2023%2B)-3ddc84" alt="Android 6.0+"></a>
  <a href="#n%E1%BB%81n-t%E1%BA%A3ng-h%E1%BB%97-tr%E1%BB%A3"><img src="https://img.shields.io/badge/Windows-10%20%2F%2011%20x64%20(ARM64%20via%20emulation)-0078d4" alt="Windows 10/11"></a>
  <a href="#t%C3%ADnh-n%C4%83ng"><img src="https://img.shields.io/badge/i18n-67%20languages-orange" alt="67 languages"></a>
</p>

<p align="center">
  <a href="#ti%E1%BA%BFng-vi%E1%BB%87t-vi">Tiếng Việt</a> •
  <a href="#english-en">English</a> •
  <a href="https://github.com/YomiHub-Project/Yomi-VPN/releases/latest">Tải bản phát hành mới nhất</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/">Trang chủ</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/download.html">Tải xuống</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/guide.html">Hướng dẫn</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/privacy.html">Quyền riêng tư</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/en/">Website (English)</a>
</p>

---

## Tiếng Việt (VI)

### Mục lục

- [Giới thiệu](#gi%E1%BB%9Bi-thi%E1%BB%87u)
- [Tính năng](#t%C3%ADnh-n%C4%83ng)
- [Nền tảng hỗ trợ](#n%E1%BB%81n-t%E1%BA%A3ng-h%E1%BB%97-tr%E1%BB%A3)
- [Bắt đầu](#b%E1%BA%AFt-%C4%91%E1%BA%A7u)
- [Sử dụng](#s%E1%BB%AD-d%E1%BB%A5ng)
- [Kiểm thử](#ki%E1%BB%83m-th%E1%BB%AD)
- [Dựng từ mã nguồn](#d%E1%BB%B1ng-t%E1%BB%AB-m%C3%A3-ngu%E1%BB%93n)
- [Gói plugin `yomihub_plugin_vpn` dùng chung với YomiHub](#g%C3%B3i-plugin-yomihub_plugin_vpn-d%C3%B9ng-chung-v%E1%BB%9Bi-yomihub)
- [Công nghệ](#c%C3%B4ng-ngh%E1%BB%87)
- [Tác giả](#t%C3%A1c-gi%E1%BA%A3)
- [Giấy phép](#gi%E1%BA%A5y-ph%C3%A9p)
- [Ghi nhận](#ghi-nh%E1%BA%ADn)

---

### Giới thiệu

**Yomi-VPN** là ứng dụng mạng & bảo mật độc lập phát triển bằng Flutter/Dart, hợp nhất các giao thức đường hầm VPN (Tor + Pluggable Transports, Cloudflare WARP, OpenVPN/VPN Gate, WireGuard, SoftEther VPN, Xray), mã hoá DNS-over-HTTPS (DoH), bộ kiểm tra IP / rò rỉ DNS và giải thử thách Cloudflare trong cùng một giao diện gọn nhẹ, không quảng cáo và không thu thập dữ liệu cá nhân.

Kho mã nguồn này cũng đồng thời là gói Flutter/Dart dùng chung **`yomihub_plugin_vpn`** (Phương án A — plugin `yomi-vpn`) cho ứng dụng [YomiHub](https://github.com/YomiHub-Project).

---

### Tính năng

> Mọi tính năng dưới đây đều đã được đối chiếu trực tiếp với mã nguồn trong [`FEATURE_PROOF.md`](FEATURE_PROOF.md).

- **Tor & Cầu nối chống chặn (Pluggable Transports)**
  - Tích hợp sẵn `tor-android` (Android) và `tor.exe` + `lyrebird.exe` (Windows) với các chế độ cầu nối `auto`, `snowflake`, `obfs4`, `meek`.
  - **Tự đổi cầu nối khi Tor bị kẹt** (`TorBridgeFallback`): theo dõi tiến độ bootstrap và tự chuyển sang cầu nối khả dụng tiếp theo (có ghi nhớ cầu nối hiệu quả gần nhất trong 3 ngày).
  - **Kill switch** (`127.0.0.1:9`) chặn kết nối định tuyến khi Tor chưa sẵn sàng; hỗ trợ đổi mạch Tor mới (`NEWNYM`), tự động đổi danh tính theo chu kỳ (1–1440 phút) và **Auto-Tor** tự động thử lại qua Tor khi phát hiện lỗi chặn TLS/DNS.
  - Chế độ Tor cho **ứng dụng ngoài / toàn thiết bị** trên Android qua `YomiTorVpnService` (`hev-socks5-tunnel` + `mapdns` tránh rò rỉ DNS) hoặc proxy hệ thống trên Windows.
- **Cloudflare WARP**
  - Tự đăng ký thiết bị WARP miễn phí trực tiếp với Cloudflare API và tạo cặp khoá X25519 cục bộ (khoá riêng chỉ lưu trên thiết bị).
  - Chạy qua `wireguard-android` (`GoBackend`) trên Android (tự thử nhiều cổng UDP `2408`, `500`, `4500`, `1701`, `854` và xác minh qua `cloudflare.com/cdn-cgi/trace`) và qua lõi `xray.exe` (WireGuard user-space, không cần driver hay quyền admin) trên Windows. Hỗ trợ tạo lại tài khoản WARP.
- **OpenVPN & SoftEther VPN / VPN Gate**
  - Nhập tệp `.ovpn` hoặc dán cấu hình; quản lý tên, tài khoản, mật khẩu và quốc gia từng hồ sơ; tương thích `data-ciphers` cho OpenVPN 2.6.
  - Tải trực tiếp danh sách máy chủ công khai **VPN Gate** (Đại học Tsukuba), lọc theo quốc gia và tự động xoay vòng máy chủ SoftEther định kỳ.
  - Dùng `ics-openvpn` trên Android và OpenVPN GUI trên Windows.
- **WireGuard**
  - Nhập tệp `.conf` hoặc dán cấu hình; chạy qua `wireguard-android` (`GoBackend`) trên Android (kiểm tra handshake trong 15 giây, tự đồng bộ đường hầm khi mở lại ứng dụng) và `xray.exe` trên Windows (không cần cài driver).
- **Xray (Mihon Proxy)**
  - Nhập và phân tích các liên kết chia sẻ `vless://` (TLS, REALITY), `vmess://`, `trojan://`, `ss://` với các transport `tcp`, `ws`, `grpc`, `h2`/`http`, `xhttp`/`splithttp`, `httpupgrade`.
  - Mở proxy cục bộ tại `127.0.0.1:10809` (HTTP) và `127.0.0.1:10808` (SOCKS5) qua `libxray.so` (Android) / `xray.exe` (Windows) và tự kiểm tra thông tuyến.
- **AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield & Proxy riêng**
  - **AdGuard VPN**: mở ứng dụng chính thức (chế độ toàn thiết bị), phát hiện trạng thái VPN hệ thống và kết nối qua proxy SOCKS5 cục bộ của AdGuard VPN.
  - **Urban VPN**: nhập tệp `.ovpn` và tài khoản Urban VPN của người dùng (lưu trong `FlutterSecureStorage`) để kết nối tới **83 vị trí** qua lõi OpenVPN tích hợp.
  - **Windscribe / Hotspot Shield**: hỗ trợ nhập nhanh cấu hình `.conf` / `.ovpn` và liên kết trang tạo cấu hình / mở ứng dụng.
  - **Proxy riêng**: hỗ trợ `http://`, `https://`, `socks5://`, `socks5h://` (có hoặc không có `user:pass`) và kiểm tra IP thoát qua `api.ipify.org`.
- **Phạm vi kết nối & Quốc gia đích**
  - Chỉ bật 1 dịch vụ VPN tại một thời điểm (tự cảnh báo và tắt dịch vụ cũ khi chuyển).
  - Android: chọn **Chỉ ứng dụng**, **Ứng dụng đã chọn** (hỗ trợ lọc ứng dụng hệ thống), hoặc **Toàn bộ thiết bị**. Windows: chọn **Chỉ ứng dụng** hoặc **Toàn bộ máy tính** (tự sao lưu và khôi phục proxy hệ thống WinINet).
  - Chọn **Quốc gia đích** (Tự động + 26 quốc gia) và **Kết nối nhanh** ưu tiên hồ sơ hiện có hoặc máy chủ VPN Gate phù hợp.
- **DNS-over-HTTPS (DoH) & DNS tuỳ chỉnh**
  - Hỗ trợ **12 nhà cung cấp DoH cài sẵn** (Cloudflare, Google, AdGuard, Quad9, AliDNS, DNSPod, 360 DNS, Quad101, Mullvad, ControlD, Njalla, Shecan) cùng **URL DoH tuỳ chỉnh**, kèm bộ nhớ đệm TTL, giới hạn tốc độ và IP bootstrap tránh lặp phân giải DNS.
  - Hỗ trợ **DNS thường** (khi tắt DoH): Cloudflare `1.1.1.1`, Google `8.8.8.8`, Quad9 `9.9.9.9`, AdGuard `94.140.14.14`, OpenDNS `208.67.222.222` hoặc nhập địa chỉ tuỳ chỉnh.
- **Giải Cloudflare / CloudScraper**
  - Giả lập danh tính trình duyệt (`Chrome`, `Firefox` trên Android, Windows, Linux, macOS, iOS) và lưu giữ `cf_clearance` + `CfIdentity` (`User-Agent`, `sec-ch-ua`, ngôn ngữ) theo từng tên miền.
  - Hỗ trợ WebView tích hợp (ẩn hoặc tương tác), **CloakBrowser** (Windows), hoặc máy chủ **FlareSolverr / Byparr**; hỗ trợ nhấn hộp kiểm Turnstile kiểu tự nhiên (`CfHumanize`).
- **Kiểm tra kết nối & Rò rỉ (`NetCheck`)**
  - Kiểm tra ngay trong ứng dụng: đường đi định tuyến, IP công khai (`ipinfo.io/json`), trạng thái WARP (`cloudflare.com/cdn-cgi/trace`), xác minh Tor (`check.torproject.org/api/ip`) và máy chủ DNS đang phân giải (`edns.ip-api.com/json`).
- **Giao diện, Đa ngôn ngữ, Cập nhật & Tương thích Android 6.0**
  - **67 ngôn ngữ** (tiếng Việt gốc + 66 bản dịch, hỗ trợ RTL cho `ar`, `fa`, `he`, `ur`).
  - Chủ đề **Sáng / Tối / Theo hệ thống**, hiệu ứng **Liquid Glass** (tuỳ chỉnh độ mờ, độ đục, bo góc), bảo vệ **SafeArea** khỏi thanh điều hướng/trạng thái (`YomiSystemInsets`), **Nhật ký ứng dụng**, tự kiểm tra và tải bản cập nhật từ GitHub Releases.
  - Bổ sung chứng chỉ gốc Mozilla (`cacert.pem` qua `YomiA6` + `a6_tls.dart`) và Let's Encrypt mới (`YomiExtraRoots`) để kết nối HTTPS ổn định trên Android 6.0 và thiết bị cũ.

---

### Nền tảng hỗ trợ

| Nền tảng | Phiên bản / Kiến trúc | Gói phát hành | Ghi chú |
|---|---|---|---|
| **Android 7.0+** | API 24+ (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | APK thường (`Yomi-VPN-<ver>-<abi>.apk`) | Hỗ trợ đầy đủ tất cả dịch vụ VPN, DoH và bộ kiểm tra. |
| **Android 6.0** | API 23 (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | APK `android6` (`Yomi-VPN-<ver>-android6-<abi>.apk`) | Dùng embedding API 23 (`yh23`), `libflutter.so` vá + `libyhcompat.so`, và bộ CA Mozilla `cacert.pem`. |
| **Windows 10 / 11** | 64-bit **x64**; máy **ARM64** chạy bản x64 qua giả lập của Windows 11 (bản 0.0.1 chưa có gói ARM64 riêng) | `Setup.exe`, bản portable `.zip`, `.appxbundle` | Tor, WARP, WireGuard và Xray chạy không cần driver; OpenVPN/SoftEther dùng qua OpenVPN GUI. |
| **Chưa hỗ trợ** | **Windows 7 và kiến trúc x86 (32-bit)** | — | **Windows 7 và x86 chưa hỗ trợ** (manifest Windows chỉ khai báo Windows 10/11; không phát hành gói x86 32-bit). |

---

### Tải xuống v0.0.1

Trang phát hành: [github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.1](https://github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.1) · bản mới nhất luôn ở [releases/latest](https://github.com/YomiHub-Project/Yomi-VPN/releases/latest).

| Thiết bị | Tệp |
|---|---|
| Android 7.0+ (phần lớn điện thoại) | [`Yomi-VPN-0.0.1-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-arm64-v8a.apk) |
| Android 7.0+ (ARM 32-bit) | [`Yomi-VPN-0.0.1-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-armeabi-v7a.apk) |
| Android 7.0+ (x86_64 / giả lập) | [`Yomi-VPN-0.0.1-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-x86_64.apk) |
| Android 6.0 (arm64-v8a) | [`Yomi-VPN-0.0.1-android6-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-android6-arm64-v8a.apk) |
| Android 6.0 (armeabi-v7a) | [`Yomi-VPN-0.0.1-android6-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-android6-armeabi-v7a.apk) |
| Android 6.0 (x86_64) | [`Yomi-VPN-0.0.1-android6-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-android6-x86_64.apk) |
| Windows 10/11 x64 – trình cài đặt | [`Yomi-VPN-0.0.1-windows-x64-Setup.exe`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-windows-x64-Setup.exe) |
| Windows 10/11 x64 – portable | [`Yomi-VPN-0.0.1-windows-x64-portable.zip`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-windows-x64-portable.zip) |
| Windows 10/11 – gói AppX (+ chứng chỉ, script cài) | [`Yomi-VPN-0.0.1-windows.appxbundle`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-windows.appxbundle) |
| Chứng chỉ cho gói AppX | [`Yomi-VPN-RootCA.cer`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-RootCA.cer) |
| Script cài gói AppX | [`Install-Yomi-VPN.bat`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Install-Yomi-VPN.bat) |
| Mã băm SHA-256 mọi tệp | [`SHA256SUMS.txt`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/SHA256SUMS.txt) |

> **Windows 7 và x86 (32-bit) chưa hỗ trợ.** Máy Windows 11 ARM64 dùng bản x64.

---

### Bắt đầu

#### Cài đặt nhanh từ bản phát hành

1. Truy cập [GitHub Releases mới nhất](https://github.com/YomiHub-Project/Yomi-VPN/releases/latest) (hoặc bấm nút **Download** ở đầu trang).
2. Chọn đúng gói theo thiết bị của bạn:
   - **Android 7.0 trở lên**: tải APK thường khớp CPU (`arm64-v8a` cho phần lớn điện thoại mới, `armeabi-v7a` cho máy ARM 32-bit, `x86_64` cho trình giả lập x64).
   - **Android 6.0**: bắt buộc chọn APK có nhãn **`android6`** đúng ABI của máy.
   - **Windows 10 / 11 (x64 hoặc ARM64)**: tải `Setup.exe` để cài đặt có shortcut và trình gỡ cài đặt, hoặc tải `.zip` portable để giải nén và chạy ngay `Yomi-VPN.exe` (hoặc cài `.appxbundle` kèm chứng chỉ).
3. Trong ứng dụng, có thể vào **Cài đặt › Kiểm tra cập nhật** để tự kiểm tra và tải phiên bản mới phù hợp với kiến trúc thiết bị.

---

### Sử dụng

1. **Bật một dịch vụ VPN** trong tab **VPN › Dịch vụ VPN**:
   - **Tor**: bật công tắc Tor; nếu mạng chặn kết nối trực tiếp, giữ cầu nối ở chế độ **Tự động** (Android) hoặc chọn **Snowflake / obfs4 / meek**.
   - **Cloudflare WARP**: bật công tắc WARP (ứng dụng tự đăng ký cấu hình miễn phí lần đầu và lưu cục bộ).
   - **OpenVPN / WireGuard / SoftEther / Xray**: chọn **Chọn file** (`.ovpn` / `.conf`) hoặc **Dán cấu hình / Dán link** (`vless://`, `vmess://`, `trojan://`, `ss://`), hoặc tải danh sách **VPN Gate** trong mục SoftEther VPN.
2. **Chọn phạm vi áp dụng**:
   - Android: **Chỉ Yomi-VPN**, **Yomi-VPN và các ứng dụng đã chọn**, hoặc **Toàn bộ thiết bị**.
   - Windows: **Chỉ Yomi-VPN** hoặc **Toàn bộ máy tính** (thiết lập proxy hệ thống Windows).
3. **Cấu hình DNS / DoH** trong tab **DNS**: bật **DNS-over-HTTPS (DoH)** và chọn một trong 12 nhà cung cấp hoặc nhập URL DoH riêng.
4. **Kiểm tra IP và rò rỉ DNS** trong tab **Kiểm tra**: nhấn **Kiểm tra** để xác minh IP công khai, trạng thái WARP/Tor và máy chủ DNS phản hồi. Để kiểm tra thêm từ bên ngoài app, có thể mở `https://ipleak.net` hoặc `https://www.dnsleaktest.com` trên trình duyệt.

---

### Kiểm thử

- **Kiểm thử đơn vị & tài nguyên i18n (Dart/Flutter)**:
  - Kiểm tra logic so sánh phiên bản và chọn biến thể APK / trình cài đặt Windows: [`test/core_test.dart`](test/core_test.dart)
  - Kiểm tra tính toàn vẹn 66 tệp dịch và placeholder `{p0}`, `{p1}`: [`app/test/widget_test.dart`](app/test/widget_test.dart)
- **Kiểm thử trên thiết bị thật, trình giả lập & Windows**:
  - Hồ sơ, kịch bản và bằng chứng kiểm thử đa môi trường (AVD Android 6 `OOS_Android6_API23`, điện thoại Android thực tế và Windows 11) được lưu tại [`tests/test app/`](tests/test%20app/) (ảnh + video; IP nhà của người kiểm thử đã được che). Xem [`tests/test app/README.md`](tests/test%20app/README.md).

---

### Dựng từ mã nguồn

#### Yêu cầu môi trường

- **Flutter** `>= 3.47.0` và **Dart SDK** `^3.13.4` (xem `pubspec.yaml` và `app/pubspec.yaml`).
- **Android**: Android SDK (compileSdk 37, NDK, Java 17), `key.properties` nếu ký phát hành.
  - Dựng bản **Android 6.0 (`minSdk 23`)**: truyền cờ `-P yv.a6=true` để sử dụng bộ tệp trong `app/android/a6/` (embedding `flutter_embedding_release-yh23.jar`, `tor-android-0.4.9.13-yh23.aar`, `tunnel-1.0.20260102-yh23.aar`, `libflutter.so` vá + `libyhcompat.so` và `vmSafeMode="true"`).
- **Windows 10/11 (x64)**: Visual Studio Build Tools / MSVC C++17, CMake, Windows 10 SDK (`makeappx.exe`, `signtool.exe`), .NET Framework 4 `csc.exe` (cho `Setup.exe`), và các binary phụ trợ trong `yomihub_bin\` (`tor.exe`, `lyrebird.exe`, `xray.exe`).

```powershell
# Nạp môi trường công cụ (Flutter, Android SDK, JDK, nuget)
. .\scripts\lib\env.ps1

# Dựng tất cả: 3 APK Android 7+, 3 APK Android 6, Windows x64 (exe, Setup.exe, portable .zip),
# .appxbundle và SHA256SUMS.txt vào thư mục Output bên cạnh repo
.\scripts\build\build_all.ps1

# Hoặc từng phần
.\scripts\build\build_android.ps1 -Only normal   # hoặc -Only a6 (Android 6, minSdk 23)
.\scripts\build\build_windows.ps1 -Arch x64
.\scripts\packaging\make_installer_exe.ps1 -Arch x64
.\scripts\packaging\make_appxbundle.ps1
```

---

### Gói plugin `yomihub_plugin_vpn` dùng chung với YomiHub

Ngoài ứng dụng độc lập trong `app/`, gốc repo là gói Dart **`yomihub_plugin_vpn`** được YomiHub sử dụng theo **Phương án A (Method A)**: mã Dart/Flutter biên dịch thẳng vào ứng dụng chính (giữ 100% Native AOT), kết hợp tệp cấu hình dữ liệu công khai kiểm tra bằng SHA-256 qua `manifest.json`.

- **Điểm vào gói**: [`lib/yomihub_plugin_vpn.dart`](lib/yomihub_plugin_vpn.dart) xuất `YomiPlugin`, `YomiVpnPlugin` và các helper `version_compare.dart`, `apk_variant_picker.dart`, `github_release.dart`.
- **Hợp đồng `YomiVpnPlugin`** ([`lib/src/yomi_vpn_plugin.dart`](lib/src/yomi_vpn_plugin.dart)):
  - `id`: `'yomi-vpn'` | `name`: `'Yomi VPN & DNS'` | `version`: `'0.6.9'` | `minAppVersion`: `'0.6.8'`
  - `dataManifestUrl`: `https://raw.githubusercontent.com/YomiHub-Project/Yomi-VPN/main/manifest.json`
  - `navigationRoute`: `'/vpn'`
  - `supportedKinds`: `['tor', 'warp', 'openvpn', 'wireguard', 'softether', 'xray', 'proxy', 'adguard', 'urban']`
  - `jvmBridgePorts`: `{47350, 47360}` (loại trừ loopback cho cầu nối Kotatsu / IReader)
- **Tệp `manifest.json`**: khai báo gói dữ liệu `data/vpn_presets.json` (1014 bytes, kiểm tra SHA-256; không chứa khoá riêng hay thông tin đăng nhập).
- **Ánh xạ mã nguồn (`SOURCE_MAP.md`)**: liệt kê đủ **31 tệp** (`385760` bytes) đồng bộ từ `overlay/` của YomiHub sang `source/` kèm kích thước và mã băm SHA-256 của từng tệp.

---

### Công nghệ

- **Framework & Ngôn ngữ**: Flutter (`>=3.47.0`), Dart (`^3.13.4`), Kotlin (Android), C++ / Win32 (Windows runner)
- **Quản lý trạng thái & Lưu trữ**: `flutter_riverpod`, `hive`, `hive_flutter`, `flutter_secure_storage`
- **Mạng & WebView**: `http`, `http_interceptor`, `flutter_inappwebview`, `url_launcher`, `file_picker`, `crypto`, `ffi`
- **Lõi VPN & Đường hầm**: `tor-android` / Tor Expert Bundle (`tor.exe`) + `lyrebird`, `wireguard-android` (`GoBackend`), `ics-openvpn` / OpenVPN GUI, `Xray-core`, `hev-socks5-tunnel`

---

### Tác giả

- **YomiHub-Project** — [https://github.com/YomiHub-Project/Yomi-VPN](https://github.com/YomiHub-Project/Yomi-VPN)

---

### Giấy phép

Phân phối theo giấy phép **GNU General Public License v3.0 (GPL-3.0)** — xem chi tiết tại tệp [`LICENSE`](LICENSE).

---

### Ghi nhận

Dự án sử dụng và xin gửi lời cảm ơn tới các dự án mã nguồn mở sau:

- **Tor Project** — Mạng ẩn danh Tor và Tor Expert Bundle
- **Guardian Project (`tor-android`)** — Tích hợp Tor daemon & `jtorctl` cho Android
- **WireGuard** — Giao thức VPN hiện đại & thư viện `wireguard-android` (`GoBackend`)
- **ics-openvpn** — Thư viện OpenVPN cho Android
- **Xray-core** — Lõi proxy đa giao thức (VLESS, VMess, Trojan, Shadowsocks, WireGuard user-space)
- **hev-socks5-tunnel** — Dịch vụ `tun2socks` hiệu năng cao cho chế độ VPN Tor trên Android
- **lyrebird** — Pluggable Transports (`snowflake`, `obfs4`, `meek`) cho Tor
- **Flutter** — Bộ công cụ giao diện đa nền tảng

---

## English (EN)

### Table of Contents

- [About](#about)
- [Features](#features)
- [Supported Platforms](#supported-platforms)
- [Getting Started](#getting-started)
- [Usage](#usage)
- [Testing](#testing)
- [Building from Source](#building-from-source)
- [Shared `yomihub_plugin_vpn` Plugin Package](#shared-yomihub_plugin_vpn-plugin-package)
- [Built With](#built-with)
- [Authors](#authors)
- [License](#license)
- [Acknowledgments](#acknowledgments)

---

### About

**Yomi-VPN** is a free, open-source standalone VPN, Tor, DNS-over-HTTPS (DoH), and Cloudflare solver application built with Flutter/Dart for Android and Windows. It combines multiple tunnel engines, encrypted DNS, an in-app IP & DNS leak checker, and privacy-respecting defaults (no personal data collection, no ads, local-only key storage).

This repository also ships **`yomihub_plugin_vpn`**, the shared Method A Dart package (`yomi-vpn`) consumed by [YomiHub](https://github.com/YomiHub-Project).

---

### Features

> Every feature listed here is backed by verified source references in [`FEATURE_PROOF.md`](FEATURE_PROOF.md).

- **Tor & Pluggable Transports**
  - Embedded `tor-android` (Android) and `tor.exe` + `lyrebird.exe` (Windows) supporting `auto`, `snowflake`, `obfs4`, and `meek` bridges.
  - **Automatic bridge fallback (`TorBridgeFallback`)**: watches bootstrap progress and automatically switches stalled transports (remembering the last working transport for 3 days).
  - **Kill switch** (`127.0.0.1:9`) blocks routed traffic when Tor is not ready; supports new circuit identity (`NEWNYM`), scheduled identity rotation (1–1440 min), and **Auto-Tor** automatic retry over Tor on ISP TLS/DNS blocks.
  - Per-app / whole-device Tor VPN mode on Android via `YomiTorVpnService` (`hev-socks5-tunnel` + `mapdns` DNS-leak prevention) and Windows system proxy integration.
- **Cloudflare WARP**
  - Registers a free WARP device via Cloudflare's client API with a locally generated X25519 key pair (keys never leave the device).
  - Runs via `wireguard-android` (`GoBackend`) on Android (trying UDP ports `2408`, `500`, `4500`, `1701`, `854` and verifying via `cloudflare.com/cdn-cgi/trace`) and via `xray.exe` user-space WireGuard outbound on Windows (no driver or admin privileges required). Includes WARP account reset.
- **OpenVPN & SoftEther VPN / VPN Gate**
  - Import `.ovpn` files or paste configs; edit profile names, credentials, and country tags; OpenVPN 2.6 `data-ciphers` compatibility patching.
  - Fetch public **VPN Gate** servers (University of Tsukuba), filter by country, and enable periodic SoftEther server rotation.
  - Powered by `ics-openvpn` on Android and OpenVPN GUI on Windows.
- **WireGuard**
  - Import `.conf` files or paste configurations; runs via `wireguard-android` (`GoBackend`) on Android (15-second handshake verification and automatic session resume) and `xray.exe` on Windows (driverless).
- **Xray (Mihon Proxy)**
  - Parse `vless://` (TLS, REALITY), `vmess://`, `trojan://`, and `ss://` share links with `tcp`, `ws`, `grpc`, `h2`/`http`, `xhttp`/`splithttp`, and `httpupgrade` transports.
  - Exposes local HTTP (`127.0.0.1:10809`) and SOCKS5 (`127.0.0.1:10808`) proxies via `libxray.so` (Android) / `xray.exe` (Windows) with connectivity probing.
- **AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield & Custom Proxy**
  - **AdGuard VPN**: launch the official app (device-wide), detect active system VPN, or route through AdGuard VPN's local SOCKS5 proxy.
  - **Urban VPN**: import the user's own `.ovpn` + credentials (stored in `FlutterSecureStorage`) to connect across **83 locations** via the built-in OpenVPN engine.
  - **Windscribe / Hotspot Shield**: import `.conf` / `.ovpn` configs and open config generator / official apps.
  - **Custom Proxy**: supports `http://`, `https://`, `socks5://`, and `socks5h://` (with optional `user:pass`) plus exit IP check via `api.ipify.org`.
- **Routing Scope & Destination Country**
  - Single-active-service guard prevents tunnel conflicts.
  - Android: **App only**, **Selected apps** (with system app filter), or **Whole device**. Windows: **App only** or **Whole computer** (WinINet system proxy with automatic backup & restore).
  - Destination country selector (Auto + 26 countries) and Quick Connect.
- **DNS-over-HTTPS (DoH) & Custom DNS**
  - **12 built-in DoH providers** (Cloudflare, Google, AdGuard, Quad9, AliDNS, DNSPod, 360 DNS, Quad101, Mullvad, ControlD, Njalla, Shecan) plus **Custom DoH URL**, with TTL caching, rate limiting, circuit breaker, and bootstrap IPs.
  - **Plain DNS presets** when DoH is off: Cloudflare `1.1.1.1`, Google `8.8.8.8`, Quad9 `9.9.9.9`, AdGuard `94.140.14.14`, OpenDNS `208.67.222.222`, or custom IP.
- **Cloudflare Solver / CloudScraper**
  - Browser profile emulation (`Chrome`, `Firefox` across Android, Windows, Linux, macOS, iOS) and per-host `cf_clearance` + `CfIdentity` persistence.
  - Supports built-in WebView (headless & interactive), **CloakBrowser** (Windows), or **FlareSolverr / Byparr**, plus human-like Turnstile clicking (`CfHumanize`).
- **Connection & Leak Check (`NetCheck`)**
  - In-app diagnostics for active route, public IP (`ipinfo.io/json`), Cloudflare WARP status (`cloudflare.com/cdn-cgi/trace`), Tor exit verification (`check.torproject.org/api/ip`), and active DNS resolver (`edns.ip-api.com/json`).
- **UI, Internationalization, Updates & Android 6.0 TLS Support**
  - **67 languages** (Vietnamese source + 66 translations, with RTL support for `ar`, `fa`, `he`, `ur`).
  - **Light / Dark / System** themes, **Liquid Glass** effects (blur, frost, corner radius), Android edge-to-edge **SafeArea** protection (`YomiSystemInsets`), **App Log** viewer, and in-app GitHub Releases updater (`UpdateService`).
  - Bundled Mozilla CA roots (`cacert.pem` via `YomiA6` + `a6_tls.dart`) and modern Let's Encrypt roots (`YomiExtraRoots`) for Android 6.0 and older devices.

---

### Supported Platforms

| Platform | OS / Architectures | Release Packages | Notes |
|---|---|---|---|
| **Android 7.0+** | API 24+ (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | Standard APKs (`Yomi-VPN-<ver>-<abi>.apk`) | Full support for all VPN engines, DoH, and diagnostics. |
| **Android 6.0** | API 23 (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | `android6` APKs (`Yomi-VPN-<ver>-android6-<abi>.apk`) | Built with API-23 embedding (`yh23`), patched `libflutter.so` + `libyhcompat.so`, and bundled Mozilla CA roots. |
| **Windows 10 / 11** | 64-bit **x64**; **ARM64** PCs run the x64 build through Windows 11 emulation (no native ARM64 package in 0.0.1) | `Setup.exe`, portable `.zip`, `.appxbundle` | Tor, WARP, WireGuard, and Xray run driverless; OpenVPN/SoftEther use OpenVPN GUI. |
| **Unsupported** | **Windows 7 and x86 (32-bit)** | — | **Windows 7 and x86 are not supported** (Windows manifest targets Windows 10/11 only; no 32-bit x86 packages are shipped). |

---

### Download v0.0.1

Release page: [github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.1](https://github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.1) · the newest build is always at [releases/latest](https://github.com/YomiHub-Project/Yomi-VPN/releases/latest).

| Device | File |
|---|---|
| Android 7.0+ (most phones) | [`Yomi-VPN-0.0.1-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-arm64-v8a.apk) |
| Android 7.0+ (32-bit ARM) | [`Yomi-VPN-0.0.1-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-armeabi-v7a.apk) |
| Android 7.0+ (x86_64 / emulator) | [`Yomi-VPN-0.0.1-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-x86_64.apk) |
| Android 6.0 (arm64-v8a) | [`Yomi-VPN-0.0.1-android6-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-android6-arm64-v8a.apk) |
| Android 6.0 (armeabi-v7a) | [`Yomi-VPN-0.0.1-android6-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-android6-armeabi-v7a.apk) |
| Android 6.0 (x86_64) | [`Yomi-VPN-0.0.1-android6-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-android6-x86_64.apk) |
| Windows 10/11 x64 – installer | [`Yomi-VPN-0.0.1-windows-x64-Setup.exe`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-windows-x64-Setup.exe) |
| Windows 10/11 x64 – portable | [`Yomi-VPN-0.0.1-windows-x64-portable.zip`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-windows-x64-portable.zip) |
| Windows 10/11 – AppX bundle (+ certificate, install scripts) | [`Yomi-VPN-0.0.1-windows.appxbundle`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-0.0.1-windows.appxbundle) |
| Certificate for the AppX bundle | [`Yomi-VPN-RootCA.cer`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Yomi-VPN-RootCA.cer) |
| AppX install script | [`Install-Yomi-VPN.bat`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/Install-Yomi-VPN.bat) |
| SHA-256 of every file | [`SHA256SUMS.txt`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.1/SHA256SUMS.txt) |

> **Windows 7 and x86 (32-bit) are not supported.** Windows 11 ARM64 PCs use the x64 build.

---

### Getting Started

1. Download the matching package from the [Latest GitHub Release](https://github.com/YomiHub-Project/Yomi-VPN/releases/latest):
   - **Android 7.0+**: pick the standard APK matching your CPU ABI (`arm64-v8a`, `armeabi-v7a`, or `x86_64`).
   - **Android 6.0**: pick the **`android6`** APK matching your CPU ABI.
   - **Windows 10 / 11 (x64 or ARM64)**: run `Setup.exe`, extract the portable `.zip`, or install the `.appxbundle` with its certificate.
2. In the app, open **Settings › Check for updates** to automatically detect and download future updates matching your OS and ABI.

---

### Usage

1. Open **VPN › VPN Services** and enable one service (Tor, Cloudflare WARP, OpenVPN, WireGuard, SoftEther / VPN Gate, Xray, AdGuard VPN, Urban VPN, or Custom Proxy).
2. Configure **Scope** (App only / Selected apps / Whole device on Android; App only / Whole computer on Windows) and optional **Destination Country**.
3. Open the **DNS** tab to enable **DNS-over-HTTPS (DoH)** or choose a plain DNS server.
4. Open the **Check** tab and tap **Check** to verify your public IP, Tor/WARP status, and DNS resolver; for device-wide checks, open `https://ipleak.net` or `https://www.dnsleaktest.com` in your browser.

---

### Testing

- **Unit & i18n tests**:
  - Version comparison & release asset picker tests: [`test/core_test.dart`](test/core_test.dart)
  - 66-language JSON & placeholder integrity tests: [`app/test/widget_test.dart`](app/test/widget_test.dart)
- **Device & Windows test artifacts**:
  - Multi-environment test records (Android 6 AVD `OOS_Android6_API23`, physical Android device, Windows 11) and external IP/DNS leak verification artifacts are in [`tests/test app/`](tests/test%20app/) (screenshots + videos; the tester's home IP is covered). See [`tests/test app/README.md`](tests/test%20app/README.md).

---

### Building from Source

- **Prerequisites**: Flutter `>= 3.47.0`, Dart `^3.13.4`, Android SDK + JDK 17 (for Android), MSVC C++17 + CMake + Windows 10 SDK (`makeappx`, `signtool`) + .NET Framework `csc.exe` + `yomihub_bin\` binaries (for Windows).

```powershell
# Load the toolchain (Flutter, Android SDK, JDK, nuget)
. .\scripts\lib\env.ps1

# Build everything: 3 Android 7+ APKs, 3 Android 6 APKs, Windows x64 (exe, Setup.exe, portable .zip),
# .appxbundle and SHA256SUMS.txt into the Output folder next to the repository
.\scripts\build\build_all.ps1

# Or one part at a time
.\scripts\build\build_android.ps1 -Only normal   # or -Only a6 (Android 6, minSdk 23)
.\scripts\build\build_windows.ps1 -Arch x64
.\scripts\packaging\make_installer_exe.ps1 -Arch x64
.\scripts\packaging\make_appxbundle.ps1
```

---

### Shared `yomihub_plugin_vpn` Plugin Package

The repository root provides the Dart package **`yomihub_plugin_vpn`** consumed by YomiHub under **Method A** (compiled AOT package + SHA-256 verified JSON data bundle):

- **Entrypoint**: [`lib/yomihub_plugin_vpn.dart`](lib/yomihub_plugin_vpn.dart) exporting `YomiPlugin`, [`YomiVpnPlugin`](lib/src/yomi_vpn_plugin.dart), `compareVersions`, `pickUpdateApk`, `pickWindowsInstaller`, and `YomiRelease`.
- **Plugin metadata**: `id: 'yomi-vpn'`, `name: 'Yomi VPN & DNS'`, `version: '0.6.9'`, `minAppVersion: '0.6.8'`, `navigationRoute: '/vpn'`, `supportedKinds` (9 transports), `jvmBridgePorts: {47350, 47360}`.
- **Data manifest**: [`manifest.json`](manifest.json) pointing to `data/vpn_presets.json` (1014 bytes, SHA-256 verified; contains zero credentials or private keys).
- **Source sync map**: [`SOURCE_MAP.md`](SOURCE_MAP.md) tracks **31 synced files** (`385760` bytes) from YomiHub's `overlay/` to `source/` with byte sizes and SHA-256 hashes.

---

### Built With

- **Flutter** (`>=3.47.0`) & **Dart** (`^3.13.4`), **Kotlin** (Android), **C++ / Win32** (Windows)
- `flutter_riverpod`, `hive`, `hive_flutter`, `flutter_secure_storage`, `flutter_inappwebview`, `http`, `http_interceptor`, `file_picker`, `url_launcher`, `crypto`, `ffi`
- **Core engines**: `tor-android` / Tor Expert Bundle + `lyrebird`, `wireguard-android` (`GoBackend`), `ics-openvpn` / OpenVPN GUI, `Xray-core`, `hev-socks5-tunnel`

---

### Authors

- **YomiHub-Project** — [https://github.com/YomiHub-Project/Yomi-VPN](https://github.com/YomiHub-Project/Yomi-VPN)

---

### License

Licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see [`LICENSE`](LICENSE).

---

### Acknowledgments

- **Tor Project** — Tor network and Tor Expert Bundle
- **Guardian Project (`tor-android`)** — Android Tor daemon & `jtorctl` integration
- **WireGuard** — WireGuard protocol and `wireguard-android` (`GoBackend`)
- **ics-openvpn** — OpenVPN client library for Android
- **Xray-core** — Multi-protocol proxy & user-space WireGuard outbound core
- **hev-socks5-tunnel** — High-performance `tun2socks` engine for Tor VPN mode
- **lyrebird** — Pluggable Transports (`snowflake`, `obfs4`, `meek`) for Tor
- **Flutter** — Cross-platform UI toolkit
