# env.ps1 - nap moi truong dung Yomi-VPN tren may du an (dung chung bo cong cu D:\yh\tools cua YomiHub)
# Dung: . .\scripts\lib\env.ps1
$global:YV_REPO = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$global:YV_WORK = Split-Path $global:YV_REPO -Parent
$yh = if ($env:YH_ROOT) { $env:YH_ROOT } else { 'D:\yh' }
$env:FLUTTER_ROOT = "$yh\tools\flutter"
$env:JAVA_HOME = "$yh\tools\jdk"
$env:ANDROID_HOME = "$yh\tools\android-sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:PUB_CACHE = "$yh\pub-cache"
$env:GRADLE_USER_HOME = "$yh\gradle-home"
$env:Path = "$env:FLUTTER_ROOT\bin;$env:JAVA_HOME\bin;$env:ANDROID_HOME\platform-tools;$env:ANDROID_HOME\cmdline-tools\latest\bin;$yh\tools\ffmpeg-9.0.2-essentials_build\bin;C:\Program Files\Git\cmd;$env:Path"
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$global:YV_EMU = "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe"
$global:YV_WINSDK = 'C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64'
