<p align="center">
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/" rel="noopener">
    <img src="assets/icon/Yomi-VPN.png" alt="Yomi-VPN logo" width="128" />
  </a>
</p>

<h1 align="center">Yomi-VPN</h1>

<div align="center">

  [![Version](https://img.shields.io/badge/version-0.0.2%20%7C%20plugin%200.6.9-2f6fe4)](https://github.com/YomiHub-Project/Yomi-VPN/releases)
  [![License](https://img.shields.io/badge/license-GPL--3.0-blue)](LICENSE)
  [![Android](https://img.shields.io/badge/Android-6.0%2B%20(API%2023%2B)-3ddc84)](#nen-tang-ho-tro)
  [![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011%20x64%20%26%20ARM64-0078d4)](#nen-tang-ho-tro)
  [![i18n](https://img.shields.io/badge/i18n-67%20languages-orange)](#tinh-nang)
  [![GitHub Issues](https://img.shields.io/github/issues/YomiHub-Project/Yomi-VPN)](https://github.com/YomiHub-Project/Yomi-VPN/issues)

</div>

---

<p align="center">
  Ứng dụng VPN, Tor &amp; DNS-over-HTTPS (DoH) mã nguồn mở, miễn phí, không quảng cáo cho Android 6.0+ và Windows 10/11 — đồng thời cung cấp gói lõi <code>yomihub_plugin_vpn</code> dùng chung với YomiHub.<br/>
  <em>Free, ad-free, open-source VPN, Tor &amp; DNS-over-HTTPS (DoH) app for Android 6.0+ and Windows 10/11 — also shipping the shared <code>yomihub_plugin_vpn</code> package for YomiHub.</em>
</p>

<p align="center">
  <a href="https://github.com/YomiHub-Project/Yomi-VPN/releases/latest"><strong>⬇️ Tải xuống / Download (Latest Release)</strong></a>
</p>

<p align="center">
  <a href="#tieng-viet-vi">Tiếng Việt</a> •
  <a href="#english-en">English</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/">Trang chủ</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/download.html">Tải xuống</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/guide.html">Hướng dẫn</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/privacy.html">Quyền riêng tư</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/en/">Website (EN)</a> •
  <a href="https://yomihub-project.github.io/Yomi-Website/yomi-vpn/en/privacy.html">Privacy (EN)</a>
</p>

---

## Tiếng Việt (VI) <a name="tieng-viet-vi"></a>

### 📝 Mục lục

- [Giới thiệu](#gioi-thieu)
- [Tính năng](#tinh-nang)
- [Nền tảng hỗ trợ](#nen-tang-ho-tro)
- [Tải xuống v0.0.2](#tai-xuong-v002)
- [Bắt đầu](#bat-dau)
- [Kiểm thử](#kiem-thu)
- [Sử dụng](#su-dung)
- [Dựng từ mã nguồn & Triển khai](#trien-khai)
- [Gói plugin `yomihub_plugin_vpn` dùng chung với YomiHub](#plugin-yomihub)
- [Công nghệ](#cong-nghe)
- [Tác giả](#tac-gia)
- [Giấy phép](#giay-phep)
- [Ghi nhận](#ghi-nhan)

### 🧐 Giới thiệu <a name="gioi-thieu"></a>

**Yomi-VPN** là ứng dụng mạng & bảo mật độc lập phát triển bằng Flutter/Dart cho **Android 6.0+** và **Windows 10/11**, hợp nhất nhiều giao thức đường hầm VPN (Tor + Pluggable Transports, Cloudflare WARP, OpenVPN, WireGuard, SoftEther VPN / VPN Gate, Xray / Mihon Proxy, hỗ trợ AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield và proxy riêng), mã hoá DNS-over-HTTPS (DoH) và bộ kiểm tra kết nối / rò rỉ IP & DNS (`Kiểm tra kết nối`) trong cùng một giao diện 4 tab gọn nhẹ (`VPN`, `DNS`, `Kiểm tra`, `Cài đặt`), không quảng cáo và không thu thập dữ liệu cá nhân.

Kho mã nguồn này đồng thời là gói Flutter/Dart dùng chung **`yomihub_plugin_vpn`** (`0.6.9`, Phương án A — plugin `yomi-vpn`) cho ứng dụng [YomiHub](https://github.com/YomiHub-Project). Các mô-đun giải Cloudflare / CloudScraper / CloakBrowser / FlareSolverr trong `source/` thuộc lõi dùng chung đó để phục vụ YomiHub; ứng dụng Yomi-VPN độc lập không mở màn hình giải Cloudflare riêng.

### ✨ Tính năng <a name="tinh-nang"></a>

- **Tor & Cầu nối chống chặn (Pluggable Transports)**
  - Tích hợp sẵn `tor-android` (Android) và `tor.exe` + `lyrebird.exe` (Windows) hỗ trợ cầu nối `Snowflake`, `obfs4`, `meek`.
  - **Trên Android**: có chế độ cầu nối **`Tự động`** (kết nối thẳng rồi thử lần lượt `Snowflake → obfs4 → meek`) và công tắc **`Tự đổi cầu nối khi Tor bị kẹt`** (`TorBridgeFallback`, ghi nhớ cầu nối hiệu quả trong 3 ngày). **Trên Windows**: người dùng chọn thủ công `Tắt`, `Snowflake`, `obfs4` hoặc `meek`.
  - **Kill switch** (`127.0.0.1:9`) chặn kết nối định tuyến khi Tor chưa sẵn sàng; hỗ trợ **`Đổi danh tính (mạch Tor mới)`** (`NEWNYM`) và **`Tự động đổi danh tính`** với **`Thời gian làm mới danh tính`** chọn từ **`1, 5, 10, 15, 30, 60` phút** (1–60 phút).
  - Chế độ Tor cho ứng dụng ngoài / toàn thiết bị trên Android qua `YomiTorVpnService` (`hev-socks5-tunnel` + `mapdns` tránh rò rỉ DNS) hoặc proxy hệ thống trên Windows.
- **Cloudflare WARP**
  - Tự đăng ký thiết bị WARP miễn phí trực tiếp qua Cloudflare API với cặp khoá X25519 tạo và lưu cục bộ trên máy.
  - Trên **cả Android và Windows**, ứng dụng tự thử nhiều cổng UDP (`2408`, `500`, `4500`, `1701`, `854`) và xác minh thông tuyến qua `cloudflare.com/cdn-cgi/trace` (trên Android dùng `wireguard-android` `GoBackend`; trên Windows dùng lõi `xray.exe` WireGuard user-space không cần driver hay quyền quản trị, tự khởi động lại ở cổng kế tiếp nếu phiên bị kẹt). Hỗ trợ **`Tạo lại tài khoản WARP`**.
- **OpenVPN, WireGuard & SoftEther VPN / VPN Gate**
  - Nhập tệp `.ovpn` / `.conf` hoặc dán cấu hình; đặt tên và quốc gia cho từng hồ sơ (riêng **OpenVPN / SoftEther** có thêm ô **`Tài khoản (nếu có)`** và **`Mật khẩu (nếu có)`**); tương thích `data-ciphers` cho OpenVPN 2.6.
  - **SoftEther VPN**: tải danh sách máy chủ công khai **VPN Gate** (Đại học Tsukuba) lọc theo quốc gia đã chọn ở **VPN › Quốc gia đích**, hỗ trợ **`Tự động đổi máy chủ SoftEther`** và **`Thêm máy chủ SoftEther (.ovpn)`**.
  - OpenVPN/SoftEther dùng `ics-openvpn` trên Android và **OpenVPN GUI** (đường hầm toàn máy) trên Windows. WireGuard dùng `wireguard-android` (kiểm tra handshake 15 giây) trên Android và `xray.exe` (không cần driver) trên Windows.
- **Mihon Proxy (Xray)**
  - Nhập/dán liên kết `vless://` (TLS, REALITY), `vmess://`, `trojan://`, `ss://` với các transport `tcp`, `ws`, `grpc`, `h2`/`http`, `xhttp`/`splithttp`, `httpupgrade`.
  - Mở proxy cục bộ tại `127.0.0.1:10809` (HTTP) và `127.0.0.1:10808` (SOCKS5) qua `libxray.so` (Android) / `xray.exe` (Windows) và tự kiểm tra thông tuyến (`gstatic.com/generate_204`).
- **AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield & Proxy riêng**
  - **AdGuard VPN**: mở ứng dụng AdGuard VPN chính thức (toàn thiết bị), kiểm tra VPN thiết bị đang bật hoặc định tuyến qua proxy SOCKS5 cục bộ của AdGuard VPN (mặc định `127.0.0.1:1080`).
  - **Urban VPN**: nhập tệp `.ovpn` + tài khoản Urban VPN của người dùng (lưu trong `FlutterSecureStorage`) để kết nối **83 vị trí** qua lõi OpenVPN tích hợp.
  - **Windscribe / Hotspot Shield**: mở ứng dụng chính thức, mở trang Config Generator (Windscribe) hoặc nhập cấu hình `.conf` / `.ovpn` của người dùng.
  - **`Proxy riêng (thay cho HolaVPN)`**: hỗ trợ `http://`, `https://`, `socks5://`, `socks5h://` (tuỳ chọn `user:pass`) và **`Kiểm tra proxy`** qua `api.ipify.org`.
- **Phạm vi kết nối & Quốc gia đích**
  - Chỉ bật 1 dịch vụ VPN tại một thời điểm (hộp thoại cảnh báo và tự tắt dịch vụ cũ khi chuyển).
  - Android (`VPN › VPN cho ứng dụng ngoài / toàn thiết bị`): **`Chỉ Yomi-VPN`**, **`Yomi-VPN và các ứng dụng đã chọn`** (có bộ lọc **`Hiện ứng dụng hệ thống`**), hoặc **`Toàn bộ thiết bị`** (mặc định).
  - Windows (`VPN › VPN cho toàn bộ máy tính`): **`Chỉ Yomi-VPN`** hoặc **`Toàn bộ máy tính`** (mặc định; tự sao lưu và khôi phục proxy hệ thống WinINet `127.0.0.1:10809`).
  - **`VPN › Quốc gia đích`**: chọn Tự động + 26 quốc gia và **`Kết nối nhanh tới quốc gia này`**.
- **DNS-over-HTTPS (DoH) & DNS thường**
  - **15 nhà cung cấp DoH cài sẵn** (`Cloudflare`, `Cloudflare (Security)`, `Cloudflare (Family)`, `Google`, `AdGuard`, `AdGuard (AdBlock)`, `Quad9`, `AliDNS`, `DNSPod`, `360 DNS`, `Quad101`, `Mullvad`, `ControlD`, `Njalla`, `Shecan` — gồm 3 tùy chọn chặn quảng cáo/mã độc mới ở `0.0.2`) cùng **`Tuỳ chỉnh (URL DoH của bạn)`**, kèm bộ nhớ đệm TTL, giới hạn tốc độ và IP bootstrap.
  - **`DNS thường (khi tắt DoH)`**: `1.1.1.1`, `8.8.8.8`, `9.9.9.9`, `94.140.14.14`, `208.67.222.222` hoặc **`Nhập địa chỉ khác…`**.
- **Kiểm tra kết nối & Rò rỉ + Đo tốc độ (`Kiểm tra`)**
  - Kiểm tra `Đường đi của ứng dụng`, `Địa chỉ IP hiện tại` (`ipinfo.io/json` với dự phòng tự động sang `ip-api.com` và `api.ipify.org` khi nút thoát Tor bị chặn 403), `Cloudflare (WARP)` (`cloudflare.com/cdn-cgi/trace`), `Tor` (`check.torproject.org/api/ip`) và `Kiểm tra rò rỉ DNS` (`edns.ip-api.com/json`).
  - **`Đo tốc độ`** (mới ở `0.0.2`): đo **`Độ trễ`** (ms), **`Tải xuống`** (Mbps) và **`Tải lên`** (Mbps) qua đúng đường đi hiện tại của ứng dụng bằng `speed.cloudflare.com`.
- **Giao diện, Hiệu năng (0.0.2), Đa ngôn ngữ & Cập nhật tự động**
  - **67 ngôn ngữ** (tiếng Việt gốc + 66 bản dịch, hỗ trợ RTL cho `ar`, `fa`, `he`, `ur`).
  - Chủ đề **Sáng / Tối / Theo hệ thống**, hiệu ứng **Liquid Glass** (tách `ThemeModeNotifier` và bộ nhớ đệm `ThemeData` tránh dựng lại toàn app khi kéo thanh trượt, kết hợp watchdog `YomiPerf` tự hạ độ mờ khi khung hình chậm), **SafeArea** (`YomiSystemInsets`), **`Nhật ký ứng dụng`**, bộ biểu tượng chuẩn hoá mới (ICO 10 cỡ, Android mipmap 92% / adaptive 66dp, AppX 7 cỡ).
  - **Tự kiểm tra & cập nhật từ GitHub Releases** (`Cài đặt › Kiểm tra cập nhật`): **`Tự kiểm tra khi mở ứng dụng`** và **`Tự tải và cài bản mới`** (mới ở `0.0.2`, bật mặc định) tự kiểm tra mã băm **SHA-256** trước khi mở trình cài đặt (Windows chạy `Setup.exe /quiet /launch`, `.appxbundle` mở trang Release; Android mở cài đặt APK hoặc hiện nút **`Cài đặt ngay`** nếu cần cấp quyền).
  - Bản Android 6.0 (`minSdk 23`) tích hợp chứng chỉ gốc Mozilla (`cacert.pem` qua `YomiA6` + `a6_tls.dart`) và Let's Encrypt mới (`YomiExtraRoots`).

### 🖥️ Nền tảng hỗ trợ <a name="nen-tang-ho-tro"></a>

| Nền tảng | Phiên bản / Kiến trúc | Gói phát hành | Ghi chú |
|---|---|---|---|
| **Android 7.0+** | API 24+ (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | `Yomi-VPN-0.0.2-<abi>.apk` | Hỗ trợ đầy đủ tất cả dịch vụ VPN, DoH và bộ kiểm tra. |
| **Android 6.0** | API 23 (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | `Yomi-VPN-0.0.2-android6-<abi>.apk` | Dùng embedding API 23 (`yh23`), `libflutter.so` vá + `libyhcompat.so`, `vmSafeMode` và bộ CA Mozilla `cacert.pem`. |
| **Windows 10 / 11 (x64)** | 64-bit **x64** | `Setup.exe`, `portable.zip`, `.appxbundle` | Tor, WARP, WireGuard và Xray chạy không cần driver; OpenVPN/SoftEther dùng qua OpenVPN GUI. |
| **Windows 11 (ARM64)** | 64-bit **ARM64** | `windows-arm64-Setup.exe` / `portable.zip` *(qua CI `windows-11-arm`)* hoặc dùng bản **x64** qua giả lập | Có workflow `.github/workflows/windows-arm64.yml` dựng runner ARM64 gốc; các công cụ phụ trợ (`xray.exe`, `tor.exe`, `lyrebird.exe`) chạy qua giả lập x64. Nếu bản phát hành chưa kèm gói ARM64 riêng, trình cập nhật tự chọn bản `x64`. |
| **Chưa hỗ trợ** | **Windows 7 và kiến trúc x86 (32-bit)** | — | **Windows 7 và x86 (32-bit) chưa hỗ trợ** (manifest chỉ khai báo Windows 10/11; không phát hành gói x86 32-bit). |

### ⬇️ Tải xuống v0.0.2 <a name="tai-xuong-v002"></a>

Trang phát hành: [github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.2](https://github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.2) · bản mới nhất luôn ở [releases/latest](https://github.com/YomiHub-Project/Yomi-VPN/releases/latest) · kiểm tra toàn bộ mã băm tại [`SHA256SUMS.txt`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/SHA256SUMS.txt).

#### Android & Windows x64 + AppX

| Thiết bị / Nền tảng | Tệp phát hành (`v0.0.2`) |
|---|---|
| Android 7.0+ (ARM64 — phần lớn điện thoại) | [`Yomi-VPN-0.0.2-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-arm64-v8a.apk) |
| Android 7.0+ (ARM 32-bit) | [`Yomi-VPN-0.0.2-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-armeabi-v7a.apk) |
| Android 7.0+ (x86_64 / giả lập) | [`Yomi-VPN-0.0.2-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-x86_64.apk) |
| Android 6.0 (ARM64) | [`Yomi-VPN-0.0.2-android6-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-android6-arm64-v8a.apk) |
| Android 6.0 (ARM 32-bit) | [`Yomi-VPN-0.0.2-android6-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-android6-armeabi-v7a.apk) |
| Android 6.0 (x86_64) | [`Yomi-VPN-0.0.2-android6-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-android6-x86_64.apk) |
| Windows 10/11 x64 – trình cài đặt | [`Yomi-VPN-0.0.2-windows-x64-Setup.exe`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-x64-Setup.exe) |
| Windows 10/11 x64 – bản portable | [`Yomi-VPN-0.0.2-windows-x64-portable.zip`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-x64-portable.zip) |
| Windows 10/11 – gói AppX (x64 / gộp bundle) | [`Yomi-VPN-0.0.2-windows.appxbundle`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows.appxbundle) |
| Chứng chỉ tự ký cho gói AppX | [`Yomi-VPN-RootCA.cer`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-RootCA.cer) |
| Script cài gói AppX (chạy quyền Admin) | [`Install-Yomi-VPN.bat`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Install-Yomi-VPN.bat) |
| Script PowerShell đi kèm gói AppX | [`Install-Yomi-VPN.ps1`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Install-Yomi-VPN.ps1) |
| Mã băm SHA-256 mọi tệp phát hành | [`SHA256SUMS.txt`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/SHA256SUMS.txt) |

#### Windows 11 ARM64 *(khi bản phát hành kèm artifact từ GitHub Actions `windows-11-arm`)*

| Thiết bị / Nền tảng | Tệp phát hành (`v0.0.2`) |
|---|---|
| Windows 11 ARM64 – trình cài đặt | [`Yomi-VPN-0.0.2-windows-arm64-Setup.exe`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-arm64-Setup.exe) |
| Windows 11 ARM64 – bản portable | [`Yomi-VPN-0.0.2-windows-arm64-portable.zip`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-arm64-portable.zip) |

> **Lưu ý:**
> - **Windows 7 và x86 (32-bit) chưa hỗ trợ.**
> - Nếu mục Releases chỉ đăng gói x64, máy **Windows 11 ARM64** vẫn dùng tốt bản `windows-x64` qua lớp giả lập (bộ tự cập nhật `pickWindowsInstaller` tự rơi về `x64`).
> - Gói `.appxbundle` cần tải **cả 4 tệp** (`.appxbundle`, `Yomi-VPN-RootCA.cer`, `Install-Yomi-VPN.bat`, `Install-Yomi-VPN.ps1`) vào cùng một thư mục.

### 🏁 Bắt đầu <a name="bat-dau"></a>

#### Điều kiện tiên quyết

- **Android**: thiết bị Android 6.0 (API 23) trở lên, bật quyền cài đặt ứng dụng từ nguồn này khi cài APK trực tiếp hoặc tự cập nhật trong app (`REQUEST_INSTALL_PACKAGES`).
- **Windows**: Windows 10 hoặc 11 (64-bit). Nếu cần chạy **OpenVPN / SoftEther**, cài thêm **OpenVPN Community** (`openvpn.net/community-downloads`) để dùng OpenVPN GUI.

#### Cài đặt

1. Tải đúng gói cho thiết bị tại [Tải xuống v0.0.2](#tai-xuong-v002) hoặc trang [Tải xuống trên Website](https://yomihub-project.github.io/Yomi-Website/yomi-vpn/download.html):
   - **Android 7.0+**: cài APK thường đúng CPU (`arm64-v8a` cho phần lớn điện thoại; `armeabi-v7a` cho ARM 32-bit; `x86_64` cho giả lập).
   - **Android 6.0**: bắt buộc cài APK có nhãn **`android6`** đúng CPU.
   - **Windows 10 / 11**:
     - **Setup.exe** (khuyên dùng): cài vào `%LOCALAPPDATA%\Yomi-VPN`, không cần quyền Admin, tạo lối tắt Start Menu và trình gỡ cài đặt. Nếu Windows SmartScreen cảnh báo, chọn **More info › Run anyway**.
     - **Portable**: giải nén tệp `.zip` và chạy `Yomi-VPN.exe`.
     - **.appxbundle**: đặt đủ 4 tệp (`.appxbundle`, `Yomi-VPN-RootCA.cer`, `Install-Yomi-VPN.bat`, `Install-Yomi-VPN.ps1`) vào cùng thư mục rồi nhấp chuột phải `Install-Yomi-VPN.bat` › **Run as administrator**.
2. **Lưu ý về Smart App Control (Windows 11)**: cả **`Setup.exe`** lẫn **`Yomi-VPN.exe`** (trong bản portable) hiện chưa được ký số thương mại nên **đều bị chặn** nếu máy đang bật **Smart App Control**. Trong trường hợp đó, hãy thử gói `.appxbundle` (kèm chứng chỉ tự ký nếu Windows cho phép), hoặc chỉ tắt Smart App Control nếu bạn tin cậy bản phát hành này.
3. Trong ứng dụng, vào **Cài đặt › Kiểm tra cập nhật**: tính năng **`Tự kiểm tra khi mở ứng dụng`** và **`Tự tải và cài bản mới`** được bật mặc định (có thể tắt bất cứ lúc nào) và kiểm tra mã SHA-256 trước khi cài đặt (Windows bản `Setup.exe` chạy `/quiet /launch`, bản `.appxbundle` mở trang Release; Android qua hộp thoại xác nhận cài đặt hệ thống).

### 🔧 Kiểm thử <a name="kiem-thu"></a>

#### Kiểm thử đơn vị & tài nguyên i18n

- Kiểm tra logic so sánh phiên bản và bộ chọn APK / bộ cài Windows: [`test/core_test.dart`](test/core_test.dart)
- Kiểm tra tính toàn vẹn bộ khóa dùng thật (`KEYS.json`), tệp dịch 66 ngôn ngữ và placeholder `{p0}`, `{p1}`: [`app/test/widget_test.dart`](app/test/widget_test.dart)

```powershell
. .\scripts\lib\env.ps1
flutter test test/core_test.dart
Push-Location app; flutter analyze; flutter test; Pop-Location
```

#### Kiểm thử trên thiết bị thật, trình giả lập & Windows

- Hồ sơ, kịch bản và bằng chứng kiểm thử đa môi trường (AVD Android 6 `OOS_Android6_API23`, điện thoại Android thực tế Samsung Galaxy Note 9, Windows 11 x64 và Windows Sandbox) được lưu tại [`tests/test app/`](tests/test%20app/) (ảnh + video đã che IP nhà bằng `scripts/dev/redact_evidence.ps1`). Xem [`tests/test app/README.md`](tests/test%20app/README.md).

### 🎈 Sử dụng <a name="su-dung"></a>

1. **Bật một dịch vụ VPN** tại tab **VPN › Dịch vụ VPN**:
   - **Tor**: bật công tắc **`Bật Tor`**. Nếu mạng chặn kết nối thẳng, vào **`Cầu nối (khi mạng chặn Tor)`** — trên Android giữ **`Tự động`** (kèm **`Tự đổi cầu nối khi Tor bị kẹt`**) hoặc chọn `Snowflake` / `obfs4` / `meek`; trên Windows chọn thủ công `Snowflake` / `obfs4` / `meek`. Có thể bật **`Kill switch`**, bấm **`Đổi danh tính (mạch Tor mới)`**, hoặc bật **`Tự động đổi danh tính`** với **`Thời gian làm mới danh tính`** (`1, 5, 10, 15, 30, 60` phút).
   - **Cloudflare WARP**: bật công tắc **`Bật WARP`** (lần đầu tự đăng ký miễn phí và lưu khoá cục bộ; nếu lỗi hãy dùng **`Tạo lại tài khoản WARP`**).
   - **OpenVPN / WireGuard / SoftEther VPN / Mihon Proxy (Xray)**: chọn **`Chọn file`** (`.ovpn` / `.conf`), **`Dán cấu hình`**, hoặc **`Dán link`** (`vless://`, `vmess://`, `trojan://`, `ss://`). Để dùng **VPN Gate**, chọn quốc gia ở **VPN › Quốc gia đích**, rồi vào **`SoftEther VPN`** bấm **`Tải danh sách máy chủ VPN Gate`**.
   - **AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield, `Proxy riêng (thay cho HolaVPN)`**: mở ứng dụng chính thức, định tuyến qua cổng SOCKS5 của AdGuard VPN (`127.0.0.1:1080`), nhập `.ovpn` + tài khoản Urban VPN (83 vị trí), nhập cấu hình `.conf`/`.ovpn` Windscribe/Hotspot Shield, hoặc nhập `Proxy HTTP(S) / SOCKS5` và bấm **`Kiểm tra proxy`**.
2. **Chọn phạm vi & quốc gia đích**:
   - Android (**VPN › VPN cho ứng dụng ngoài / toàn thiết bị**): **`Chỉ Yomi-VPN`**, **`Yomi-VPN và các ứng dụng đã chọn`**, hoặc **`Toàn bộ thiết bị`**.
   - Windows (**VPN › VPN cho toàn bộ máy tính**): **`Chỉ Yomi-VPN`** hoặc **`Toàn bộ máy tính`** (proxy hệ thống `127.0.0.1:10809`; riêng OpenVPN/SoftEther qua OpenVPN GUI luôn áp cho toàn máy). Lưu ý ở chế độ proxy hệ thống, lưu lượng UDP/WebRTC của trình duyệt có thể không đi qua HTTP proxy — nên tắt WebRTC hoặc dùng đường hầm OpenVPN nếu cần che WebRTC.
   - **VPN › Quốc gia đích**: chọn quốc gia rồi bấm **`Kết nối nhanh tới quốc gia này`** để kết nối nhanh qua hồ sơ có sẵn hoặc VPN Gate.
3. **Cấu hình DNS** tại tab **DNS**: bật **`DNS-over-HTTPS (DoH)`** và chọn trong **`Nhà cung cấp DNS`** (15 nhà cung cấp hoặc **`Tuỳ chỉnh (URL DoH của bạn)`**), hoặc chọn **`DNS thường (khi tắt DoH)`**.
4. **Kiểm tra IP, rò rỉ DNS & tốc độ** tại tab **Kiểm tra** (`Kiểm tra kết nối`): bấm **`Kiểm tra`** để xác minh **`Đường đi của ứng dụng`**, **`Địa chỉ IP hiện tại`**, **`Cloudflare (WARP)`**, **`Tor`** và **`Kiểm tra rò rỉ DNS`**; hoặc bấm **`Bắt đầu`** trên thẻ **`Đo tốc độ`** để đo `Độ trễ`, `Tải xuống`, `Tải lên` qua đường đi hiện tại của ứng dụng. Để kiểm tra toàn thiết bị, mở `https://ipleak.net` hoặc `https://www.dnsleaktest.com` trên trình duyệt khi VPN đang bật.

### 🚀 Dựng từ mã nguồn & Triển khai <a name="trien-khai"></a>

#### Yêu cầu dựng

- **Flutter** `>= 3.47.0` và **Dart SDK** `^3.13.4` (`pubspec.yaml`, `app/pubspec.yaml`).
- **Android**: Android SDK (`compileSdk 37`, NDK, Java 17), `key.properties` khi ký phát hành. Bản Android 6.0 (`minSdk 23`) dùng cờ `-P yv.a6=true` với tài nguyên vá trong `app/android/a6/`.
- **Windows 10/11 (x64)**: Visual Studio Build Tools / MSVC C++17, CMake, NuGet (`flutter_inappwebview_windows`), Windows 10 SDK (`makeappx.exe`, `signtool.exe`), .NET Framework 4 `csc.exe`, và các tệp phụ trợ trong `yomihub_bin\` (`tor.exe`, `lyrebird.exe`, `xray.exe`).
- **Windows 11 ARM64**: dựng runner ARM64 gốc qua GitHub Actions `.github/workflows/windows-arm64.yml` (`windows-11-arm`) rồi kéo artifact về đóng gói bằng `scripts/build/fetch_ci_arm64.ps1`.
- **Biểu tượng ứng dụng (`scripts/dev/make_icons.py`)**: sinh đồng bộ ICO 10 cỡ (`16`–`256` px), Android mipmap (`92%`) + adaptive (`66dp`/`108dp`), và Windows AppX (`44`, `50`, `71`, `150`, `310`, `Wide310x150`, `SplashScreen 620x300`).
- **Định hướng `0.0.3+`** *(chưa có trong `0.0.2`)*: chế độ TUN Windows (`wintun`), Xray toàn thiết bị trên Android, WARP MASQUE, AmneziaWG / `wstunnel`, DoT / DoQ.

#### Lệnh dựng

```powershell
# Nạp môi trường công cụ (Flutter, Android SDK, JDK, nuget)
. .\scripts\lib\env.ps1

# Dựng tất cả: 3 APK Android 7+, 3 APK Android 6, Windows x64 (+ ARM64 nếu có -Arm64),
# Setup.exe, portable .zip, .appxbundle và SHA256SUMS.txt vào thư mục Output cạnh repo
.\scripts\build\build_all.ps1 [-Arm64]

# Hoặc dựng từng phần
.\scripts\build\build_android.ps1 -Only normal   # hoặc -Only a6 (Android 6, minSdk 23)
.\scripts\build\build_windows.ps1 -Arch x64
.\scripts\packaging\make_installer_exe.ps1 -Arch x64
.\scripts\packaging\make_appxbundle.ps1

# Đóng gói Windows ARM64 sau khi CI windows-arm64 hoàn tất
.\scripts\build\fetch_ci_arm64.ps1 -Branch dev-0.0.2
.\scripts\build\build_windows.ps1 -Arch arm64 -SkipBuild
.\scripts\packaging\make_installer_exe.ps1 -Arch arm64
```

### 🧩 Gói plugin `yomihub_plugin_vpn` dùng chung với YomiHub <a name="plugin-yomihub"></a>

Gốc repo là gói Dart **`yomihub_plugin_vpn`** (`0.6.9`) được YomiHub sử dụng theo **Phương án A (Method A)**:

- **Điểm vào gói**: [`lib/yomihub_plugin_vpn.dart`](lib/yomihub_plugin_vpn.dart) xuất `YomiPlugin`, `YomiVpnPlugin` và các helper `version_compare.dart`, `apk_variant_picker.dart`, `github_release.dart`.
- **Hợp đồng `YomiVpnPlugin`** ([`lib/src/yomi_vpn_plugin.dart`](lib/src/yomi_vpn_plugin.dart)):
  - `id`: `'yomi-vpn'` | `name`: `'Yomi VPN & DNS'` | `version`: `'0.6.9'` | `minAppVersion`: `'0.6.8'`
  - `dataManifestUrl`: `https://raw.githubusercontent.com/YomiHub-Project/Yomi-VPN/main/manifest.json`
  - `navigationRoute`: `'/vpn'`
  - `supportedKinds`: `['tor', 'warp', 'openvpn', 'wireguard', 'softether', 'xray', 'proxy', 'adguard', 'urban']`
  - `jvmBridgePorts`: `{47350, 47360}`
- **Tệp dữ liệu [`manifest.json`](manifest.json)**: khai báo `data/vpn_presets.json` (`1014` bytes, kiểm tra SHA-256; không chứa khoá riêng hay thông tin đăng nhập).
- **Ánh xạ mã nguồn ([`SOURCE_MAP.md`](SOURCE_MAP.md))**: theo dõi **31 tệp** (`385760` bytes) đồng bộ từ `overlay/` của YomiHub sang `source/`.

### ⛏️ Công nghệ <a name="cong-nghe"></a>

- **Framework & Ngôn ngữ**: Flutter (`>=3.47.0`), Dart (`^3.13.4`), Kotlin (Android), C++ / Win32 (Windows runner)
- **Quản lý trạng thái & Lưu trữ**: `flutter_riverpod`, `hive`, `hive_flutter`, `flutter_secure_storage`
- **Mạng & Hệ thống**: `http`, `http_interceptor`, `flutter_inappwebview`, `url_launcher`, `file_picker`, `crypto`, `ffi`
- **Lõi VPN & Đường hầm**: `tor-android` / Tor Expert Bundle (`tor.exe`) + `lyrebird`, `wireguard-android` (`GoBackend`), `ics-openvpn` / OpenVPN GUI, `Xray-core`, `hev-socks5-tunnel`

### ✍️ Tác giả <a name="tac-gia"></a>

- **YomiHub-Project** — [https://github.com/YomiHub-Project/Yomi-VPN](https://github.com/YomiHub-Project/Yomi-VPN)

### 📄 Giấy phép <a name="giay-phep"></a>

Phân phối theo giấy phép **GNU General Public License v3.0 (GPL-3.0)** — xem chi tiết tại [`LICENSE`](LICENSE).

### 🎉 Ghi nhận <a name="ghi-nhan"></a>

Dự án sử dụng và xin gửi lời cảm ơn tới các dự án mã nguồn mở:

- **Tor Project** — Mạng ẩn danh Tor & Tor Expert Bundle
- **Guardian Project (`tor-android`)** — Tích hợp Tor daemon & `jtorctl` cho Android
- **WireGuard** — Giao thức VPN & thư viện `wireguard-android` (`GoBackend`)
- **ics-openvpn** — Thư viện OpenVPN cho Android
- **Xray-core** — Lõi proxy đa giao thức & WireGuard user-space
- **hev-socks5-tunnel** — Động cơ `tun2socks` hiệu năng cao cho chế độ VPN Tor trên Android
- **lyrebird** — Pluggable Transports (`snowflake`, `obfs4`, `meek`) cho Tor
- **Flutter** — Bộ công cụ giao diện đa nền tảng

---

## English (EN) <a name="english-en"></a>

### 📝 Table of Contents

- [About](#about)
- [Features](#features)
- [Supported Platforms](#supported-platforms)
- [Download v0.0.2](#download-v002)
- [Getting Started](#getting_started)
- [Running the tests](#tests)
- [Usage](#usage)
- [Deployment / Building from Source](#deployment)
- [Shared `yomihub_plugin_vpn` Plugin Package](#shared-plugin)
- [Built Using](#built_using)
- [Authors](#authors)
- [License](#license)
- [Acknowledgments](#acknowledgement)

### 🧐 About <a name="about"></a>

**Yomi-VPN** is a free, ad-free, open-source standalone VPN, Tor, and DNS-over-HTTPS (DoH) application built with Flutter/Dart for **Android 6.0+** and **Windows 10/11**. It combines multiple tunnel engines (Tor + Pluggable Transports, Cloudflare WARP, OpenVPN, WireGuard, SoftEther VPN / VPN Gate, Mihon Proxy / Xray, plus integrations for AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield, and custom proxies), encrypted DNS, and an in-app IP & DNS leak checker (`Connection check`) in a lightweight 4-tab interface (`VPN`, `DNS`, `Check`, `Settings`) with no personal data collection.

This repository also ships **`yomihub_plugin_vpn`** (`0.6.9`), the shared Method A Dart package (`yomi-vpn`) consumed by [YomiHub](https://github.com/YomiHub-Project). The Cloudflare solver / CloudScraper / CloakBrowser / FlareSolverr modules in `source/` belong to that shared core for YomiHub; the standalone Yomi-VPN app does not expose a Cloudflare solver screen.

### ✨ Features <a name="features"></a>

- **Tor & Pluggable Transports**
  - Embedded `tor-android` (Android) and `tor.exe` + `lyrebird.exe` (Windows) supporting `Snowflake`, `obfs4`, and `meek` bridges.
  - **Android**: supports **`Automatic`** bridge mode (direct first, then `Snowflake → obfs4 → meek`) and **`Switch bridge automatically when Tor is stuck`** (`TorBridgeFallback`, remembering the last working transport for 3 days). **Windows**: manually select `Off`, `Snowflake`, `obfs4`, or `meek`.
  - **Kill switch** (`127.0.0.1:9`) blocks routed traffic when Tor is not ready; supports **`New identity (new Tor circuit)`** (`NEWNYM`) and **`Auto change identity`** with **`Identity refresh interval`** presets of **`1, 5, 10, 15, 30, 60` min** (1–60 min).
  - External-app / whole-device Tor VPN mode on Android via `YomiTorVpnService` (`hev-socks5-tunnel` + `mapdns` DNS-leak prevention) and system proxy integration on Windows.
- **Cloudflare WARP**
  - Registers a free WARP device via Cloudflare's client API with a locally generated X25519 key pair (keys never leave the device).
  - On **both Android and Windows**, the app probes multiple UDP ports (`2408`, `500`, `4500`, `1701`, `854`) and verifies connectivity via `cloudflare.com/cdn-cgi/trace` (using `wireguard-android` `GoBackend` on Android, and `xray.exe` user-space WireGuard outbound on Windows with automatic port restart and no driver/admin privileges required). Includes **`Recreate WARP account`**.
- **OpenVPN, WireGuard & SoftEther VPN / VPN Gate**
  - Import `.ovpn` / `.conf` files or paste configs; edit profile name and country (**OpenVPN / SoftEther** also include optional **`Username (if any)`** and **`Password (if any)`**); OpenVPN 2.6 `data-ciphers` compatibility patching.
  - **SoftEther VPN**: **`Load VPN Gate server list`** (University of Tsukuba) filtered by the country set in **VPN › Target country**, with **`Auto switch SoftEther server`** and **`Add SoftEther server (.ovpn)`**.
  - OpenVPN/SoftEther run via `ics-openvpn` on Android and **OpenVPN GUI** (whole computer) on Windows. WireGuard runs via `wireguard-android` (15-second handshake check) on Android and `xray.exe` (driverless) on Windows.
- **Mihon Proxy (Xray)**
  - Parse `vless://` (TLS, REALITY), `vmess://`, `trojan://`, and `ss://` share links with `tcp`, `ws`, `grpc`, `h2`/`http`, `xhttp`/`splithttp`, and `httpupgrade` transports.
  - Exposes local HTTP (`127.0.0.1:10809`) and SOCKS5 (`127.0.0.1:10808`) proxies via `libxray.so` (Android) / `xray.exe` (Windows) with reachability probing (`gstatic.com/generate_204`).
- **AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield & Custom Proxy**
  - **AdGuard VPN**: open the official app (whole device), detect an active device VPN, or route through AdGuard VPN's local SOCKS5 proxy (default `127.0.0.1:1080`).
  - **Urban VPN**: import the user's own `.ovpn` + credentials (stored in `FlutterSecureStorage`) across **83 locations** via the built-in OpenVPN engine.
  - **Windscribe / Hotspot Shield**: open the official apps, open Windscribe's Config Generator, or import `.conf` / `.ovpn` configs.
  - **`Custom proxy (instead of HolaVPN)`**: supports `http://`, `https://`, `socks5://`, `socks5h://` (with optional `user:pass`) and **`Test proxy`** via `api.ipify.org`.
- **Routing Scope & Target Country**
  - Single-active-service guard prevents tunnel conflicts.
  - Android (**VPN › VPN for external apps / whole device**): **`Yomi-VPN only`**, **`Yomi-VPN and the selected apps`** (with **`Show system apps`** filter), or **`Whole device`** (default).
  - Windows (**VPN › VPN for the whole computer**): **`Yomi-VPN only`** or **`Whole computer`** (default; WinINet system proxy `127.0.0.1:10809` with automatic backup & restore).
  - **VPN › Target country**: Auto + 26 countries and **`Quick connect to this country`**.
- **DNS-over-HTTPS (DoH) & Regular DNS**
  - **15 built-in DoH providers** (`Cloudflare`, `Cloudflare (Security)`, `Cloudflare (Family)`, `Google`, `AdGuard`, `AdGuard (AdBlock)`, `Quad9`, `AliDNS`, `DNSPod`, `360 DNS`, `Quad101`, `Mullvad`, `ControlD`, `Njalla`, `Shecan` — including 3 new ad/malware-blocking presets in `0.0.2`) plus **`Custom (your DoH URL)`**, with TTL caching, rate limiting, circuit breaker, and bootstrap IPs.
  - **`Regular DNS (when DoH is off)`**: `1.1.1.1`, `8.8.8.8`, `9.9.9.9`, `94.140.14.14`, `208.67.222.222`, or **`Enter another address…`**.
- **Connection & Leak Check + Speed Test (`Check`)**
  - In-app diagnostics for **`App route`**, **`Current IP address`** (`ipinfo.io/json` with automatic fallback to `ip-api.com` and `api.ipify.org` when Tor exit nodes return HTTP 403), **`Cloudflare (WARP)`**, **`Tor`**, and **`DNS leak test`** (`edns.ip-api.com/json`).
  - **`Speed test`** (new in `0.0.2`): measures **`Latency`** (ms), **`Download`** (Mbps), and **`Upload`** (Mbps) through the active app route via `speed.cloudflare.com`.
- **UI, Performance (0.0.2), Localization & Auto-Update**
  - **67 languages** (Vietnamese source + 66 translations, RTL support for `ar`, `fa`, `he`, `ur`).
  - **Light / Dark / System** themes, **Liquid Glass** effects (with isolated `ThemeModeNotifier` + cached `ThemeData` to stop slider rebuild lag, plus `YomiPerf` frame-time watchdog that reduces blur when frames miss budget), Android **SafeArea** (`YomiSystemInsets`), **`App log`**, and standardized multi-size icons (10-size ICO, Android 92% mipmap / 66dp adaptive, 7-size AppX).
  - **GitHub Releases updater** (**Settings › Check for updates**): **`Check automatically on launch`** and **`Download and install new versions automatically`** (enabled by default in `0.0.2`) verify **SHA-256** before launching the installer (Windows runs `Setup.exe /quiet /launch`; `.appxbundle` opens the Release page; Android launches the APK installer or offers **`Install now`** if permission is needed).
  - Android 6.0 (`minSdk 23`) bundles Mozilla CA roots (`cacert.pem` via `YomiA6` + `a6_tls.dart`) and modern Let's Encrypt roots (`YomiExtraRoots`).

### 🖥️ Supported Platforms <a name="supported-platforms"></a>

| Platform | OS / Architectures | Release Packages | Notes |
|---|---|---|---|
| **Android 7.0+** | API 24+ (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | `Yomi-VPN-0.0.2-<abi>.apk` | Full support for all VPN engines, DoH, and diagnostics. |
| **Android 6.0** | API 23 (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | `Yomi-VPN-0.0.2-android6-<abi>.apk` | Built with API-23 embedding (`yh23`), patched `libflutter.so` + `libyhcompat.so`, `vmSafeMode`, and Mozilla CA roots. |
| **Windows 10 / 11 (x64)** | 64-bit **x64** | `Setup.exe`, `portable.zip`, `.appxbundle` | Tor, WARP, WireGuard, and Xray run driverless; OpenVPN/SoftEther use OpenVPN GUI. |
| **Windows 11 (ARM64)** | 64-bit **ARM64** | `windows-arm64-Setup.exe` / `portable.zip` *(via `windows-11-arm` CI)* or **x64** build via emulation | `.github/workflows/windows-arm64.yml` builds the native ARM64 runner; bundled helper binaries (`xray.exe`, `tor.exe`, `lyrebird.exe`) run via x64 emulation. If a release only ships x64, the updater falls back to `x64`. |
| **Unsupported** | **Windows 7 and x86 (32-bit)** | — | **Windows 7 and x86 (32-bit) are not supported** (Windows manifest targets Windows 10/11 only; no 32-bit x86 builds are shipped). |

### ⬇️ Download v0.0.2 <a name="download-v002"></a>

Release page: [github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.2](https://github.com/YomiHub-Project/Yomi-VPN/releases/tag/v0.0.2) · latest release at [releases/latest](https://github.com/YomiHub-Project/Yomi-VPN/releases/latest) · verify all hashes against [`SHA256SUMS.txt`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/SHA256SUMS.txt).

#### Android & Windows x64 + AppX

| Device / Platform | Release File (`v0.0.2`) |
|---|---|
| Android 7.0+ (ARM64 — most phones) | [`Yomi-VPN-0.0.2-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-arm64-v8a.apk) |
| Android 7.0+ (32-bit ARM) | [`Yomi-VPN-0.0.2-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-armeabi-v7a.apk) |
| Android 7.0+ (x86_64 / emulator) | [`Yomi-VPN-0.0.2-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-x86_64.apk) |
| Android 6.0 (ARM64) | [`Yomi-VPN-0.0.2-android6-arm64-v8a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-android6-arm64-v8a.apk) |
| Android 6.0 (32-bit ARM) | [`Yomi-VPN-0.0.2-android6-armeabi-v7a.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-android6-armeabi-v7a.apk) |
| Android 6.0 (x86_64) | [`Yomi-VPN-0.0.2-android6-x86_64.apk`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-android6-x86_64.apk) |
| Windows 10/11 x64 – installer | [`Yomi-VPN-0.0.2-windows-x64-Setup.exe`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-x64-Setup.exe) |
| Windows 10/11 x64 – portable | [`Yomi-VPN-0.0.2-windows-x64-portable.zip`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-x64-portable.zip) |
| Windows 10/11 – AppX bundle | [`Yomi-VPN-0.0.2-windows.appxbundle`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows.appxbundle) |
| Certificate for the AppX bundle | [`Yomi-VPN-RootCA.cer`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-RootCA.cer) |
| AppX install script (Run as admin) | [`Install-Yomi-VPN.bat`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Install-Yomi-VPN.bat) |
| PowerShell helper for AppX install | [`Install-Yomi-VPN.ps1`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Install-Yomi-VPN.ps1) |
| SHA-256 of every release file | [`SHA256SUMS.txt`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/SHA256SUMS.txt) |

#### Windows 11 ARM64 *(when the release includes the `windows-11-arm` CI artifact)*

| Device / Platform | Release File (`v0.0.2`) |
|---|---|
| Windows 11 ARM64 – installer | [`Yomi-VPN-0.0.2-windows-arm64-Setup.exe`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-arm64-Setup.exe) |
| Windows 11 ARM64 – portable | [`Yomi-VPN-0.0.2-windows-arm64-portable.zip`](https://github.com/YomiHub-Project/Yomi-VPN/releases/download/v0.0.2/Yomi-VPN-0.0.2-windows-arm64-portable.zip) |

> **Notes:**
> - **Windows 7 and x86 (32-bit) are not supported.**
> - If a release ships only `x64` Windows packages, **Windows 11 ARM64** runs the `x64` build through Windows 11 emulation (`pickWindowsInstaller` falls back to `x64`).
> - For `.appxbundle`, put **all 4 files** (`.appxbundle`, `Yomi-VPN-RootCA.cer`, `Install-Yomi-VPN.bat`, `Install-Yomi-VPN.ps1`) in the same folder.

### 🏁 Getting Started <a name="getting_started"></a>

#### Prerequisites

- **Android**: Android 6.0 (API 23) or later; allow "Install unknown apps" when installing APKs directly or updating in-app (`REQUEST_INSTALL_PACKAGES`).
- **Windows**: Windows 10 or 11 (64-bit). To use **OpenVPN / SoftEther**, install **OpenVPN Community** (`openvpn.net/community-downloads`) for OpenVPN GUI.

#### Installing

1. Download the matching package from [Download v0.0.2](#download-v002) or the [Website Download page](https://yomihub-project.github.io/Yomi-Website/yomi-vpn/en/download.html):
   - **Android 7.0+**: install the standard APK matching your CPU ABI (`arm64-v8a`, `armeabi-v7a`, or `x86_64`).
   - **Android 6.0**: install the **`android6`** APK matching your CPU ABI.
   - **Windows 10 / 11**:
     - **Setup.exe** (recommended): installs to `%LOCALAPPDATA%\Yomi-VPN` without admin privileges, with Start Menu shortcut and uninstaller. If SmartScreen warns you, click **More info › Run anyway**.
     - **Portable**: extract the `.zip` archive and run `Yomi-VPN.exe`.
     - **.appxbundle**: place all 4 files (`.appxbundle`, `Yomi-VPN-RootCA.cer`, `Install-Yomi-VPN.bat`, `Install-Yomi-VPN.ps1`) in one folder, then right-click `Install-Yomi-VPN.bat` › **Run as administrator**.
2. **Smart App Control notice (Windows 11)**: both unsigned **`Setup.exe`** and unsigned **`Yomi-VPN.exe`** (inside `portable.zip`) are **blocked** when **Smart App Control** is enabled. Use the `.appxbundle` package with its certificate (if allowed by Windows), or disable Smart App Control only if you trust this release.
3. In the app, open **Settings › Check for updates**: **`Check automatically on launch`** and **`Download and install new versions automatically`** (with SHA-256 verification) are enabled by default and can be toggled off at any time (Windows `Setup.exe` runs `/quiet /launch`, `.appxbundle` opens the Release page, and Android triggers the system APK installer).

### 🔧 Running the tests <a name="tests"></a>

#### Unit & i18n tests

- Version comparison & release asset picker tests: [`test/core_test.dart`](test/core_test.dart)
- Used-key coverage (`KEYS.json`), 66 translation files & `{p0}`/`{p1}` placeholder checks: [`app/test/widget_test.dart`](app/test/widget_test.dart)

```powershell
. .\scripts\lib\env.ps1
flutter test test/core_test.dart
Push-Location app; flutter analyze; flutter test; Pop-Location
```

#### End-to-end & device tests

- Multi-environment test records (Android 6 AVD `OOS_Android6_API23`, physical Android device Samsung Galaxy Note 9, Windows 11 x64, and Windows Sandbox) are stored in [`tests/test app/`](tests/test%20app/) (screenshots + videos with home IP redacted via `scripts/dev/redact_evidence.ps1`). See [`tests/test app/README.md`](tests/test%20app/README.md).

### 🎈 Usage <a name="usage"></a>

1. Open **VPN › VPN service** and turn on one service:
   - **Tor**: turn on **`Enable Tor`**. If direct Tor is blocked, configure **`Bridges (when the network blocks Tor)`** — keep **`Automatic`** (plus **`Switch bridge automatically when Tor is stuck`**) on Android, or manually pick `Snowflake` / `obfs4` / `meek` on Windows. Use **`Kill switch`**, **`New identity (new Tor circuit)`**, or **`Auto change identity`** with **`Identity refresh interval`** (`1, 5, 10, 15, 30, 60` min).
   - **Cloudflare WARP**: turn on **`Enable WARP`** (registers a free device on first use; use **`Recreate WARP account`** if needed).
   - **OpenVPN / WireGuard / SoftEther VPN / Mihon Proxy (Xray)**: use **`Choose file`** (`.ovpn` / `.conf`), **`Paste config`**, or **`Paste link`** (`vless://`, `vmess://`, `trojan://`, `ss://`). For **VPN Gate**, pick a country in **VPN › Target country**, then open **`SoftEther VPN`** and tap **`Load VPN Gate server list`**.
   - **AdGuard VPN, Urban VPN, Windscribe, Hotspot Shield, `Custom proxy (instead of HolaVPN)`**: open the official app, route via AdGuard VPN's local SOCKS5 port (`127.0.0.1:1080`), import Urban VPN `.ovpn` + account (83 locations), import Windscribe/Hotspot Shield `.conf`/`.ovpn`, or configure `Proxy HTTP(S) / SOCKS5` and tap **`Test proxy`**.
2. Configure **Scope** and **Target country**:
   - Android (**VPN › VPN for external apps / whole device**): **`Yomi-VPN only`**, **`Yomi-VPN and the selected apps`**, or **`Whole device`**.
   - Windows (**VPN › VPN for the whole computer**): **`Yomi-VPN only`** or **`Whole computer`** (`127.0.0.1:10809` system proxy; OpenVPN/SoftEther via OpenVPN GUI always cover the whole computer). Under system-proxy mode, UDP/WebRTC traffic in browsers bypasses the HTTP proxy — disable WebRTC or use an OpenVPN tunnel if WebRTC leak protection is required.
   - **VPN › Target country**: choose a country and tap **`Quick connect to this country`**.
3. Open the **DNS** tab to enable **`DNS-over-HTTPS (DoH)`** and choose from **`DNS provider`** (15 presets or **`Custom (your DoH URL)`**), or pick **`Regular DNS (when DoH is off)`**.
4. Open the **Check** tab (**Connection check**) and tap **`Check`** to inspect **`App route`**, **`Current IP address`**, **`Cloudflare (WARP)`**, **`Tor`**, and **`DNS leak test`**, or tap **`Start`** on the **`Speed test`** card to measure **`Latency`**, **`Download`**, and **`Upload`** speeds through the app's current route; for whole-device checks, visit `https://ipleak.net` or `https://www.dnsleaktest.com` in your browser while the VPN is active.

### 🚀 Deployment / Building from Source <a name="deployment"></a>

#### Build Prerequisites

- **Flutter** `>= 3.47.0`, **Dart SDK** `^3.13.4` (`pubspec.yaml`, `app/pubspec.yaml`).
- **Android**: Android SDK (`compileSdk 37`, NDK, JDK 17), `key.properties` for release signing. Android 6.0 (`minSdk 23`) uses `-P yv.a6=true` with `app/android/a6/`.
- **Windows 10/11 (x64)**: MSVC C++17, CMake, NuGet (`flutter_inappwebview_windows`), Windows 10 SDK (`makeappx.exe`, `signtool.exe`), .NET Framework `csc.exe`, and `yomihub_bin\` binaries (`tor.exe`, `lyrebird.exe`, `xray.exe`).
- **Windows 11 ARM64**: built natively on GitHub Actions `.github/workflows/windows-arm64.yml` (`windows-11-arm`) and fetched locally via `scripts/build/fetch_ci_arm64.ps1`.
- **App Icons (`scripts/dev/make_icons.py`)**: generates the 10-size ICO (`16`–`256` px), Android mipmap (`92%`) + adaptive (`66dp`/`108dp`), and Windows AppX tile set (`44`, `50`, `71`, `150`, `310`, `Wide310x150`, `SplashScreen 620x300`).
- **Planned for `0.0.3+`** *(not in `0.0.2`)*: Windows TUN mode (`wintun`), whole-device Xray on Android, WARP MASQUE, AmneziaWG / `wstunnel`, and DoT / DoQ.

#### Build Commands

```powershell
# Load toolchain paths (Flutter, Android SDK, JDK, nuget)
. .\scripts\lib\env.ps1

# Build everything into ../Output (Android 7+, Android 6, Windows x64 + optional ARM64, SHA256SUMS.txt)
.\scripts\build\build_all.ps1 [-Arm64]

# Or build individual targets
.\scripts\build\build_android.ps1 -Only normal   # or -Only a6 (Android 6, minSdk 23)
.\scripts\build\build_windows.ps1 -Arch x64
.\scripts\packaging\make_installer_exe.ps1 -Arch x64
.\scripts\packaging\make_appxbundle.ps1

# Package Windows ARM64 after the windows-arm64 CI workflow completes
.\scripts\build\fetch_ci_arm64.ps1 -Branch dev-0.0.2
.\scripts\build\build_windows.ps1 -Arch arm64 -SkipBuild
.\scripts\packaging\make_installer_exe.ps1 -Arch arm64
```

### 🧩 Shared `yomihub_plugin_vpn` Plugin Package <a name="shared-plugin"></a>

The repository root provides the Dart package **`yomihub_plugin_vpn`** (`0.6.9`) consumed by YomiHub under **Method A**:

- **Entrypoint**: [`lib/yomihub_plugin_vpn.dart`](lib/yomihub_plugin_vpn.dart) exporting `YomiPlugin`, [`YomiVpnPlugin`](lib/src/yomi_vpn_plugin.dart), `compareVersions`, `pickUpdateApk`, `pickWindowsInstaller`, and `YomiRelease`.
- **Plugin contract**: `id: 'yomi-vpn'`, `name: 'Yomi VPN & DNS'`, `version: '0.6.9'`, `minAppVersion: '0.6.8'`, `navigationRoute: '/vpn'`, `supportedKinds` (9 transports), `jvmBridgePorts: {47350, 47360}`.
- **Data manifest**: [`manifest.json`](manifest.json) pointing to `data/vpn_presets.json` (`1014` bytes, SHA-256 verified; zero credentials or private keys).
- **Source sync map**: [`SOURCE_MAP.md`](SOURCE_MAP.md) tracks **31 synced files** (`385760` bytes) from YomiHub's `overlay/` to `source/`.

### ⛏️ Built Using <a name="built_using"></a>

- **Flutter** (`>=3.47.0`) & **Dart** (`^3.13.4`), **Kotlin** (Android), **C++ / Win32** (Windows)
- `flutter_riverpod`, `hive`, `hive_flutter`, `flutter_secure_storage`, `flutter_inappwebview`, `http`, `http_interceptor`, `file_picker`, `url_launcher`, `crypto`, `ffi`
- **Core engines**: `tor-android` / Tor Expert Bundle + `lyrebird`, `wireguard-android` (`GoBackend`), `ics-openvpn` / OpenVPN GUI, `Xray-core`, `hev-socks5-tunnel`

### ✍️ Authors <a name="authors"></a>

- **YomiHub-Project** — [https://github.com/YomiHub-Project/Yomi-VPN](https://github.com/YomiHub-Project/Yomi-VPN)

### 📄 License <a name="license"></a>

Licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see [`LICENSE`](LICENSE).

### 🎉 Acknowledgments <a name="acknowledgement"></a>

- **Tor Project** — Tor network and Tor Expert Bundle
- **Guardian Project (`tor-android`)** — Android Tor daemon & `jtorctl` integration
- **WireGuard** — WireGuard protocol and `wireguard-android` (`GoBackend`)
- **ics-openvpn** — OpenVPN client library for Android
- **Xray-core** — Multi-protocol proxy & user-space WireGuard outbound core
- **hev-socks5-tunnel** — High-performance `tun2socks` engine for Tor VPN mode
- **lyrebird** — Pluggable Transports (`snowflake`, `obfs4`, `meek`) for Tor
- **Flutter** — Cross-platform UI toolkit
