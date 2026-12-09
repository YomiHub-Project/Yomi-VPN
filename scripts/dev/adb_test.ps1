# Helpers for device tests with adb (dot-source):  . .\scripts\dev\adb_test.ps1 -Serial <id> -Evidence <folder>
#   Shot 'name'          screenshot -> <Evidence>\name.png (screencap on the device, then pull: no PowerShell byte mangling)
#   Tap x y / Swipe / Key BACK
#   Find 'text'          centre of the first UI node whose text/content-desc contains 'text' (uiautomator dump)
#   TapText 'text'       Find + Tap
#   RecStart 'name' / RecStop   adb screenrecord (max 180 s per clip) -> <Evidence>\name.mp4
param([string]$Serial = '281038ac31217ece', [string]$Evidence = "$PSScriptRoot\..\..\tests\test app\note9")
. "$PSScriptRoot\..\lib\env.ps1"
New-Item -ItemType Directory -Force $Evidence | Out-Null
$script:S = $Serial; $script:EV = (Resolve-Path $Evidence).Path
function A { adb -s $script:S @args }
function Shot([string]$n) { A shell screencap -p /sdcard/yv_shot.png; A pull /sdcard/yv_shot.png "$script:EV\$n.png" | Out-Null; "$script:EV\$n.png" }
function Tap([int]$x, [int]$y) { A shell input tap $x $y }
function Swipe([int]$x1, [int]$y1, [int]$x2, [int]$y2, [int]$ms = 300) { A shell input swipe $x1 $y1 $x2 $y2 $ms }
function Key([string]$k) { A shell input keyevent "KEYCODE_$k" }
function Dump { A shell uiautomator dump /sdcard/yv_ui.xml | Out-Null; [xml](A shell cat /sdcard/yv_ui.xml) }
function Find([string]$t) {
    $x = Dump
    $n = $x.SelectNodes('//node') | Where-Object { $_.text -like "*$t*" -or $_.'content-desc' -like "*$t*" } | Select-Object -First 1
    if (-not $n) { return $null }
    $m = [regex]::Matches($n.bounds, '\d+') | ForEach-Object { [int]$_.Value }
    @([int](($m[0] + $m[2]) / 2), [int](($m[1] + $m[3]) / 2))
}
function TapText([string]$t) { $p = Find $t; if ($p) { Tap $p[0] $p[1]; $true } else { Write-Warning "not found: $t"; $false } }
function RecStart([string]$n) {
    $script:RecName = $n
    $script:RecJob = Start-Job -ScriptBlock { param($adb, $s) & $adb -s $s shell screenrecord --bit-rate 6000000 --time-limit 180 /sdcard/yv_rec.mp4 } -ArgumentList (Get-Command adb).Source, $script:S
    Start-Sleep 1
}
function RecStop {
    A shell pkill -INT screenrecord | Out-Null
    Start-Sleep 2
    if ($script:RecJob) { Wait-Job $script:RecJob -Timeout 10 | Out-Null; Remove-Job $script:RecJob -Force }
    A pull /sdcard/yv_rec.mp4 "$script:EV\$script:RecName.mp4" | Out-Null
    "$script:EV\$script:RecName.mp4"
}
