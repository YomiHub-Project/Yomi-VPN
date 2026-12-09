# Yomi-VPN: build a signed .appxbundle (x64, plus arm64 when that Release folder exists).
#   .\scripts\packaging\make_appxbundle.ps1
# Same steps as YomiHub's make_appxbundle_069.ps1 (see BUILD_RECIPE_001.md §2.1), but signs
# with the certificate in Cert:\CurrentUser\My by thumbprint, so no .pfx or password is needed.
# Output (<workspace>\Output): Yomi-VPN-<ver>-windows.appxbundle, Yomi-VPN-RootCA.cer,
#                              Install-Yomi-VPN.bat / .ps1
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\..\lib\env.ps1"
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$ws = Split-Path $repo -Parent
$app = "$repo\app"
$out = "$ws\Output"
$ver = ((Select-String -Path "$app\pubspec.yaml" -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value)
$name = $ver.Split('+')[0]
$verQuad = "$name.0"
# newest SDK that actually ships makeappx (every folder is named x64: sort by the version folder)
$sdkBin = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin\10.*\x64" -Directory |
    Where-Object { Test-Path "$($_.FullName)\makeappx.exe" } |
    Sort-Object { [version]$_.Parent.Name } | Select-Object -Last 1
$makeappx = "$($sdkBin.FullName)\makeappx.exe"; $signtool = "$($sdkBin.FullName)\signtool.exe"
$subject = 'CN=Yomi-VPN, O=YomiHub Project, C=VN'

$cert = Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.Subject -eq $subject -and $_.NotAfter -gt (Get-Date) } | Select-Object -First 1
if (-not $cert) {
    $cert = New-SelfSignedCertificate -Type Custom -Subject $subject -KeyUsage DigitalSignature -FriendlyName 'Yomi-VPN AppX Certificate' `
        -CertStoreLocation Cert:\CurrentUser\My -NotAfter (Get-Date).AddYears(5) `
        -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
}
Export-Certificate -Cert $cert -FilePath "$out\Yomi-VPN-RootCA.cer" -Force | Out-Null

Add-Type -AssemblyName System.Drawing
function Save-Icon([string]$src, [string]$dst, [int]$w, [int]$h) {
    $img = [Drawing.Image]::FromFile($src)
    $bmp = New-Object Drawing.Bitmap $w, $h
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'; $g.Clear([Drawing.Color]::Transparent)
    $s = [Math]::Min($w, $h); $g.DrawImage($img, [int](($w - $s) / 2), [int](($h - $s) / 2), $s, $s)
    $bmp.Save($dst, [Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose(); $img.Dispose()
}

$staging = "$app\build\appx\bundle"
if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }   # build intermediate
New-Item -ItemType Directory -Force $staging | Out-Null
foreach ($arch in 'x64', 'arm64') {
    $rel = "$app\build\windows\$arch\runner\Release"
    if (-not (Test-Path "$rel\Yomi-VPN.exe")) { Write-Host "skip $arch (no Release build)"; continue }
    $layout = "$app\build\appx\layout-$arch"
    if (Test-Path $layout) { Remove-Item $layout -Recurse -Force }
    robocopy $rel $layout /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
    New-Item -ItemType Directory -Force "$layout\Assets" | Out-Null
    $icon = "$repo\assets\icon\Yomi-VPN_512.png"
    Save-Icon $icon "$layout\Assets\StoreLogo.png" 50 50
    Save-Icon $icon "$layout\Assets\Square150x150Logo.png" 150 150
    Save-Icon $icon "$layout\Assets\Square44x44Logo.png" 44 44
    Save-Icon $icon "$layout\Assets\Wide310x150Logo.png" 310 150
    Save-Icon $icon "$layout\Assets\SplashScreen.png" 620 300
    $desc = 'Yomi-VPN - Free, open-source VPN &amp; DNS (Tor, WARP, OpenVPN, WireGuard, Xray, DoH)'
    @"
<?xml version="1.0" encoding="utf-8"?>
<Package
  xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10"
  xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10"
  xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities">
  <Identity Name="YomiHubProject.YomiVPN" ProcessorArchitecture="$arch" Publisher="$subject" Version="$verQuad" />
  <Properties>
    <DisplayName>Yomi-VPN</DisplayName>
    <PublisherDisplayName>YomiHub Project</PublisherDisplayName>
    <Logo>Assets\StoreLogo.png</Logo>
    <Description>$desc</Description>
  </Properties>
  <Resources><Resource Language="en-US" /><Resource Language="vi-VN" /></Resources>
  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.17763.0" MaxVersionTested="10.0.26100.0" />
  </Dependencies>
  <Capabilities><rescap:Capability Name="runFullTrust" /></Capabilities>
  <Applications>
    <Application Id="App" Executable="Yomi-VPN.exe" EntryPoint="Windows.FullTrustApplication">
      <uap:VisualElements DisplayName="Yomi-VPN" Description="$desc" BackgroundColor="transparent"
        Square150x150Logo="Assets\Square150x150Logo.png" Square44x44Logo="Assets\Square44x44Logo.png">
        <uap:DefaultTile Wide310x150Logo="Assets\Wide310x150Logo.png" />
        <uap:SplashScreen Image="Assets\SplashScreen.png" />
      </uap:VisualElements>
    </Application>
  </Applications>
</Package>
"@ | Set-Content -Path "$layout\AppxManifest.xml" -Encoding UTF8
    $appx = "$staging\Yomi-VPN_$arch.appx"
    & $makeappx pack /d $layout /p $appx /nv /o | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "makeappx pack $arch failed" }
    & $signtool sign /fd SHA256 /sha1 $cert.Thumbprint /s My $appx | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "signtool $arch failed" }
}
$bundle = "$out\Yomi-VPN-$name-windows.appxbundle"
if (Test-Path $bundle) { Move-Item $bundle "$bundle.old-$(Get-Date -Format yyyyMMddHHmmss)" }
& $makeappx bundle /d $staging /p $bundle /o /bv $verQuad | Out-Null   # no /nv for bundle
if ($LASTEXITCODE -ne 0) { throw "makeappx bundle failed" }
& $signtool sign /fd SHA256 /sha1 $cert.Thumbprint /s My $bundle | Out-Null
if ($LASTEXITCODE -ne 0) { throw "signtool bundle failed" }

@"
@echo off
echo Yomi-VPN Windows AppX installer
net session >nul 2>&1
if %errorlevel% neq 0 ( powershell -Command "Start-Process '%~f0' -Verb RunAs" & exit /b )
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-Yomi-VPN.ps1"
pause
"@ | Set-Content -Path "$out\Install-Yomi-VPN.bat" -Encoding ASCII
@'
# Install-Yomi-VPN.ps1: trusts the Yomi-VPN certificate, then installs the .appxbundle
$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
$cer = Join-Path $dir 'Yomi-VPN-RootCA.cer'
if (Test-Path $cer) { Import-Certificate -FilePath $cer -CertStoreLocation 'Cert:\LocalMachine\TrustedPeople' | Out-Null }
$b = Get-ChildItem $dir -Filter 'Yomi-VPN-*-windows.appxbundle' | Select-Object -First 1
if (-not $b) { throw "Yomi-VPN .appxbundle not found in $dir" }
Add-AppxPackage -Path $b.FullName
Write-Host 'Done. Open Yomi-VPN from the Start menu.' -ForegroundColor Green
'@ | Set-Content -Path "$out\Install-Yomi-VPN.ps1" -Encoding UTF8
Write-Host ("AppX bundle: {0} ({1:N1} MB)" -f $bundle, ((Get-Item $bundle).Length / 1MB))
