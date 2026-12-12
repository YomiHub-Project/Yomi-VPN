# Yomi-VPN: build the Windows release folder (x64 by default) and the portable zip.
#   .\scripts\build\build_windows.ps1 [-Arch x64|arm64] [-SkipBuild]
# Output: <workspace>\Output\Yomi-VPN-<ver>-windows-<arch>-portable.zip
# Helpers (xray, tor, lyrebird) come from D:\yh\win_deps (same set as YomiHub).
param([ValidateSet('x64', 'arm64')][string]$Arch = 'x64', [switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\lib\env.ps1"
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$ws = Split-Path $repo -Parent
$app = "$repo\app"
$out = "$ws\Output"
New-Item -ItemType Directory -Force $out | Out-Null
$ver = ((Select-String -Path "$app\pubspec.yaml" -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value)
$name, $code = $ver.Split('+')

if (-not $SkipBuild) {
    # flutter_inappwebview_windows needs nuget.exe on PATH (YomiHub keeps it in D:\yh\tools\nuget)
    $env:PATH = "D:\yh\tools\nuget;" + $env:PATH
    $cache = "$app\build\windows\$Arch\CMakeCache.txt"
    if (Test-Path $cache) { Remove-Item $cache -Force }   # may hold NUGET-NOTFOUND from an earlier run
    Push-Location $app
    try {
        # PowerShell 5 + ErrorAction Stop turns flutter's stderr lines into a terminating
        # error when the output is redirected: run it through cmd instead.
        cmd /c "flutter build windows --release --build-name $name --build-number $code 2>&1"
        if ($LASTEXITCODE -ne 0) { throw "flutter build windows failed ($LASTEXITCODE)" }
    } finally { Pop-Location }
}
$rel = "$app\build\windows\$Arch\runner\Release"
if (-not (Test-Path "$rel\Yomi-VPN.exe")) { throw "Missing $rel\Yomi-VPN.exe" }

# VC++ runtime next to the exe (machines without the redistributable)
$crt = Get-ChildItem "C:\Program Files*\Microsoft Visual Studio\*\*\VC\Redist\MSVC\*\$Arch\Microsoft.VC14*.CRT" -Directory -ErrorAction SilentlyContinue |
    Sort-Object FullName | Select-Object -Last 1
if ($crt) {
    foreach ($n in 'msvcp140.dll', 'msvcp140_1.dll', 'msvcp140_2.dll', 'vcruntime140.dll', 'vcruntime140_1.dll', 'concrt140.dll') {
        if (Test-Path "$($crt.FullName)\$n") { Copy-Item "$($crt.FullName)\$n" $rel -Force }
    }
    Write-Host "VC++ runtime: $($crt.FullName)"
} else { Write-Warning "VC++ runtime not found for $Arch" }

# VPN helpers. The folder keeps YomiHub's name (yomihub_bin): the shared
# Dart code (win_process.dart) looks for it next to the exe.
$deps = 'D:\yh\win_deps'
$bin = "$rel\yomihub_bin"
if (Test-Path $bin) { Remove-Item $bin -Recurse -Force }   # build output, rebuilt every run
New-Item -ItemType Directory -Force "$bin\tor\pluggable_transports" | Out-Null
if ($Arch -eq 'x64') {
    Copy-Item "$deps\xray\xray.exe" $bin
    Copy-Item "$deps\xray\LICENSE" "$bin\LICENSE-xray.txt"
    Copy-Item "$deps\tor\tor\tor.exe" "$bin\tor"
    Copy-Item "$deps\tor\data\geoip" "$bin\tor" -ErrorAction SilentlyContinue
    Copy-Item "$deps\tor\tor\pluggable_transports\lyrebird.exe" "$bin\tor\pluggable_transports"
    Copy-Item "$deps\tor\tor\pluggable_transports\pt_config.json" "$bin\tor\pluggable_transports"
    Copy-Item "$deps\tor\docs\tor.txt" "$bin\tor\LICENSE-tor.txt" -ErrorAction SilentlyContinue
    Copy-Item "$deps\tor\docs\lyrebird.txt" "$bin\tor\LICENSE-lyrebird.txt" -ErrorAction SilentlyContinue
} else {
    # x64 helpers run under ARM64 emulation on Windows 11 ARM64.
    Copy-Item "$deps\xray\xray.exe" $bin
    Copy-Item "$deps\tor\tor\tor.exe" "$bin\tor"
    Copy-Item "$deps\tor\tor\pluggable_transports\lyrebird.exe" "$bin\tor\pluggable_transports"
    Copy-Item "$deps\tor\tor\pluggable_transports\pt_config.json" "$bin\tor\pluggable_transports"
}

$vj = '{"app_name":"Yomi-VPN","version":"' + $name + '","build_number":"' + $code + '","package_name":"com.yomihub.vpn"}'
[IO.File]::WriteAllText("$rel\data\flutter_assets\version.json", $vj, (New-Object System.Text.UTF8Encoding($false)))

# Portable zip with '/' separators (works with every unzip tool)
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$zip = "$out\Yomi-VPN-$name-windows-$Arch-portable.zip"
if (Test-Path $zip) { Move-Item $zip "$zip.old-$(Get-Date -Format yyyyMMddHHmmss)" }
$fs = [IO.File]::Open($zip, 'CreateNew')
$za = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
try {
    Get-ChildItem $rel -Recurse -File | ForEach-Object {
        $rp = $_.FullName.Substring($rel.Length + 1).Replace('\', '/')
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($za, $_.FullName, "Yomi-VPN/$rp", 'Optimal') | Out-Null
    }
} finally { $za.Dispose(); $fs.Dispose() }
Write-Host ("Portable zip: {0} ({1:N1} MB)" -f $zip, ((Get-Item $zip).Length / 1MB))
