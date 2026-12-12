# Yomi-VPN: compile the Windows Setup.exe (GUI installer + uninstaller), as YomiHub does it.
#   .\scripts\packaging\make_installer_exe.ps1 [-Arch x64|arm64]
# Needs the Release folder made by scripts\build\build_windows.ps1.
# Output: <workspace>\Output\Yomi-VPN-<ver>-windows-<arch>-Setup.exe
param([ValidateSet('x64', 'arm64')][string]$Arch = 'x64')
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$ws = Split-Path $repo -Parent
$app = "$repo\app"
$out = "$ws\Output"
$work = "$app\build\installer\$Arch"
New-Item -ItemType Directory -Force $out, $work | Out-Null
$ver = ((Select-String -Path "$app\pubspec.yaml" -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value)
$name, $code = $ver.Split('+')
$rel = "$app\build\windows\$Arch\runner\Release"
if (-not (Test-Path "$rel\Yomi-VPN.exe")) { throw "Missing $rel\Yomi-VPN.exe (run build_windows.ps1 first)" }
$pv = (Get-Item "$rel\Yomi-VPN.exe").VersionInfo.ProductVersion
if ($pv -ne "$name+$code") { Write-Warning "ProductVersion is '$pv', expected '$name+$code'" }

$csc = 'Framework64', 'FrameworkArm64', 'Framework' | ForEach-Object { "$env:WINDIR\Microsoft.NET\$_\v4.0.30319\csc.exe" } |
    Where-Object { Test-Path $_ } | Select-Object -First 1   # Windows on ARM may have only FrameworkArm64
if (-not $csc) { throw 'csc.exe (.NET Framework 4.x) not found' }
$plat = if ($Arch -eq 'arm64') { 'anycpu' } else { 'x64' }   # .NET Framework 4.8 runs AnyCPU natively on ARM64
$ico = "$app\windows\runner\resources\app_icon.ico"
$utf8bom = New-Object System.Text.UTF8Encoding $true
$csFile = "$work\Installer.cs"; $unFile = "$work\Uninstaller.cs"
foreach ($pair in @(@("$PSScriptRoot\installer\YomiVpnSetup.cs", $csFile), @("$PSScriptRoot\installer\YomiVpnUninstaller.cs", $unFile))) {
    $t = [IO.File]::ReadAllText($pair[0], [Text.Encoding]::UTF8).Replace('__VER__', $name).Replace('__BUILD__', $code).Replace('__ARCH__', $Arch)
    [IO.File]::WriteAllText($pair[1], $t, $utf8bom)
}

# Flat payload zip (Setup extracts entries straight into the install folder)
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$payload = "$work\payload.zip"
if (Test-Path $payload) { Remove-Item $payload -Force }   # build intermediate
$fs = [IO.File]::Open($payload, 'CreateNew')
$za = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
try {
    Get-ChildItem $rel -Recurse -File | ForEach-Object {
        $rp = $_.FullName.Substring($rel.Length + 1).Replace('\', '/')
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($za, $_.FullName, $rp, 'Optimal') | Out-Null
    }
} finally { $za.Dispose(); $fs.Dispose() }

$unExe = "$work\Uninstall Yomi-VPN.exe"
$common = @('/nologo', '/codepage:65001', '/target:winexe', '/optimize+', "/platform:$plat",
    '/reference:System.Windows.Forms.dll', '/reference:System.Drawing.dll', '/reference:Microsoft.CSharp.dll', "/win32icon:$ico")
& $csc ($common + @("/out:$unExe", $unFile))
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $unExe)) { throw "csc (uninstaller) failed: $LASTEXITCODE" }

$exeOut = "$out\Yomi-VPN-$name-windows-$Arch-Setup.exe"
if (Test-Path $exeOut) { Move-Item $exeOut "$exeOut.old-$(Get-Date -Format yyyyMMddHHmmss)" }
& $csc ($common + @('/reference:System.IO.Compression.dll', '/reference:System.IO.Compression.FileSystem.dll',
        "/resource:$unExe,Uninstaller", "/resource:$payload,AppZip", "/out:$exeOut", $csFile))
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $exeOut)) { throw "csc (setup) failed: $LASTEXITCODE" }
$b = [IO.File]::ReadAllBytes($exeOut)[0..1]
if ($b[0] -ne 0x4D -or $b[1] -ne 0x5A) { throw "Setup.exe is not a PE file" }
Write-Host ("Setup: {0} ({1:N1} MB)" -f $exeOut, ((Get-Item $exeOut).Length / 1MB))
