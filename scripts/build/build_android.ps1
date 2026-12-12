# Builds the release APKs into <workspace>\Output:
#   Yomi-VPN-<ver>-<abi>.apk            minSdk 24 (Android 7+)
#   Yomi-VPN-<ver>-android6-<abi>.apk   minSdk 23 (Android 6), -Pyv.a6=true: vmSafeMode,
#                                        patched libflutter / libyhcompat, CA bundle for TLS
# The update picker in the app depends on these names: do not change them.
# Usage: .\scripts\build\build_android.ps1 [-Only normal|a6]
param([ValidateSet('all', 'normal', 'a6')][string]$Only = 'all')
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\lib\env.ps1"
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$app = "$repo\app"
$out = (Resolve-Path "$repo\..\Output").Path
$ver = (Select-String -Path "$app\pubspec.yaml" -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value
$name, $code = $ver -split '\+'
$abis = 'arm64-v8a', 'armeabi-v7a', 'x86_64'
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'

function Build([string]$prefix, [string[]]$extra) {
    Push-Location $app
    try {
        # through cmd: PowerShell 5 turns redirected stderr lines into errors
        $cmd = "flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64,android-x64 --build-name $name --build-number $code $($extra -join ' ') 2>&1"
        cmd /c $cmd
        if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed ($LASTEXITCODE)" }
    } finally { Pop-Location }
    foreach ($abi in $abis) {
        $src = "$app\build\app\outputs\flutter-apk\app-$abi-release.apk"
        $dst = "$out\Yomi-VPN-$name-$prefix$abi.apk"
        if (Test-Path $dst) { Rename-Item $dst "$dst.old-$ts" }
        Copy-Item $src $dst
        "{0}  {1:N2} MB" -f $dst, ((Get-Item $dst).Length / 1MB)
    }
}

if ($Only -in 'all', 'normal') { Build '' @() }
if ($Only -in 'all', 'a6') { Build 'android6-' @('--android-project-arg=yv.a6=true') }
