# Copies test evidence (png/mp4) from the raw folder (outside git) into tests\test app,
# covering the tester's own home IP / location with solid boxes (not blur: blur can be undone).
# Boxes are pixel rectangles x:y:w:h of the original capture; every file not listed is copied as is.
# Raw evidence stays local: <workspace>\evidence_raw\<ver>\<device>\
param(
    [string]$Raw = "$PSScriptRoot\..\..\..\evidence_raw\0.0.1",
    [string]$Out = "$PSScriptRoot\..\..\tests\test app"
)
$ErrorActionPreference = 'Stop'
$ff = 'D:\yh\tools\ffmpeg-9.0.2-essentials_build\bin\ffmpeg.exe'
$boxes = @{
    'note9\03_netcheck_no_vpn_result.png'        = '190:1265:1100:170', '190:1585:1100:75', '190:1835:1100:75'
    'note9\04_netcheck_no_vpn_result_2.png'      = '190:1060:1100:170', '190:1385:1100:75', '190:1630:1100:75'
    'note9\v01_netcheck_no_vpn.mp4'              = '190:1000:1250:1000'
    'avd_android6\a02_netcheck_no_vpn.png'       = '140:925:820:110', '140:1130:820:110', '140:1360:820:60'
    'avd_android6\a03_netcheck_no_vpn_dns.png'   = '140:620:820:110', '140:825:820:110', '140:1050:820:60'
    'avd_android6\a02_netcheck_no_vpn.mp4'       = '140:550:820:900'
}
foreach ($f in Get-ChildItem $Raw -Recurse -File -Include *.png, *.mp4) {
    $rel = $f.FullName.Substring((Resolve-Path $Raw).Path.Length + 1)
    $dst = Join-Path $Out $rel
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    if ($boxes.ContainsKey($rel)) {
        $vf = ($boxes[$rel] | ForEach-Object { $b = $_ -split ':'; "drawbox=x=$($b[0]):y=$($b[1]):w=$($b[2]):h=$($b[3]):color=0x808080@1:t=fill" }) -join ','
        & $ff -v error -y -i $f.FullName -vf $vf $(if ($f.Extension -eq '.mp4') { '-an', '-c:v', 'libx264', '-crf', '28' }) $dst
        if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed: $rel" }
        "redacted  $rel"
    } else {
        Copy-Item $f.FullName $dst -Force
    }
}
