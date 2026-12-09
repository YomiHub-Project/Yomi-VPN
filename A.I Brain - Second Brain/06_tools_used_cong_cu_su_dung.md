# 06 — Công cụ và đường dẫn

Nạp môi trường: `. .\scripts\lib\env.ps1` (từ gốc repo, PowerShell).

| Công cụ | Đường dẫn / ghi chú |
|---|---|
| Flutter 3.47.6 / Dart 3.13.5 | `D:\yh\tools\flutter` |
| JDK 17 | `D:\yh\tools\jdk…` (JAVA_HOME do env.ps1 đặt) |
| Android SDK | `D:\yh\tools\android-sdk` (+ emulator ở `%LOCALAPPDATA%\Android\Sdk\emulator`) |
| PUB_CACHE / GRADLE_USER_HOME | `D:\yh\pub-cache`, `D:\yh\gradle-home` |
| ffmpeg 9.0.2 | `D:\yh\tools\ffmpeg-9.0.2` (quay màn hình Windows: `-f gdigrab`) |
| Node v24 | `C:\Program Files\nodejs` (không có Python) |
| VS 2022 BuildTools | MSVC 14.44, có Hostx64\arm64 |
| Windows SDK 10.0.26100 | makeappx, signtool |
| csc .NET 4 | `C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe` (Setup.exe) |
| git + Git Credential Manager | không có `gh` CLI → GitHub API qua token của GCM (không in token) |
| Trợ giúp Windows | `D:\yh\win_deps` (xray, tor, lyrebird) |
| Khoá ký Android | `D:\yh\yomihub-release.jks` qua `app/android/key.properties` (git-ignore, không đọc/in mật khẩu) |

## AVD
`OOS_Android6_API23` (x86_64), `YH_Android10_API29`, `YomiHub056_Phone_API34`, `YomiHub_TV_API34`, `Medium_Phone_API_37.0`.

## Thiết bị thật
Samsung Note 9 SM-N960N (Android 10, arm64) qua adb.
