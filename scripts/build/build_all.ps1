# Release build of every package, one after another (flutter builds share app\build):
# Android (normal + android6), Windows x64 (+ arm64 when -Arm64), Setup.exe, appxbundle, SHA256SUMS.
param([switch]$Arm64)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
& "$here\build_android.ps1"
& "$here\build_windows.ps1" -Arch x64
& "$here\..\packaging\make_installer_exe.ps1" -Arch x64
if ($Arm64) {
    # ARM64 needs the MSVC ARM64 tools; a failure here must not lose the x64 packages
    try {
        & "$here\build_windows.ps1" -Arch arm64
        & "$here\..\packaging\make_installer_exe.ps1" -Arch arm64
    } catch { Write-Warning "ARM64 build failed: $_" }
}
& "$here\..\packaging\make_appxbundle.ps1"
$out = (Resolve-Path "$here\..\..\..\Output").Path
Get-ChildItem $out -File | Where-Object { $_.Name -match '\.(apk|exe|zip|appxbundle|cer)$' } | Sort-Object Name |
    ForEach-Object { '{0}  {1}' -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower(), $_.Name } |
    Set-Content "$out\SHA256SUMS.txt" -Encoding ascii
Get-Content "$out\SHA256SUMS.txt"
