$ev = 'C:\evidence'; $log = "$ev\sandbox_setup_log.txt"
function L($m) { "$(Get-Date -Format HH:mm:ss) $m" | Out-File $log -Append -Encoding utf8 }
"=== run $(Get-Date -Format o)  $([Environment]::OSVersion.VersionString)" | Out-File $log -Encoding utf8
Copy-Item C:\Output\*-windows-x64-Setup.exe, C:\Output\*-windows-x64-portable.zip $env:TEMP
$setup = Get-ChildItem $env:TEMP -Filter '*-Setup.exe' | Select-Object -First 1
L "setup $($setup.Name) $($setup.Length)"
L "dotnet release=$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction SilentlyContinue).Release)"
$ci = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -ErrorAction SilentlyContinue
L "sandbox Smart App Control state (VerifiedAndReputablePolicyState)=$($ci.VerifiedAndReputablePolicyState) mp=$((Get-MpComputerStatus -ErrorAction SilentlyContinue).SmartAppControlState)"
# 1st try: as a user with Smart App Control on would (expected: blocked, unsigned exe)
try { $p0 = Start-Process $setup.FullName -ArgumentList '/quiet' -PassThru -ErrorAction Stop; $p0.WaitForExit(); L "with SAC: setup exit $($p0.ExitCode)" } catch { L "with SAC: setup start FAILED: $($_.Exception.Message)" }
# this throw-away VM only: turn Smart App Control off (same as the host PC) and refresh the CI policy
Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -Name VerifiedAndReputablePolicyState -Value 0 -Type DWord -ErrorAction SilentlyContinue
$r = & CiTool.exe --refresh --json 2>&1; L "CiTool refresh: $($r -join ' ')"; Start-Sleep 3
try { $p = Start-Process $setup.FullName -ArgumentList '/quiet' -PassThru -ErrorAction Stop; $p.WaitForExit(); L "setup exit $($p.ExitCode) hasExited=$($p.HasExited)" } catch { L "setup start FAILED: $($_.Exception.Message)" }
L "setup file still present=$(Test-Path $setup.FullName)"
try { Get-MpThreatDetection -ErrorAction Stop | ForEach-Object { L "DEFENDER: $($_.ThreatID) $($_.Resources -join ',') $($_.ActionSuccess)" } } catch { L "no Get-MpThreatDetection: $($_.Exception.Message)" }
Get-WinEvent -LogName Application -MaxEvents 20 -ErrorAction SilentlyContinue | Where-Object { $_.LevelDisplayName -eq 'Error' } | ForEach-Object { L "EVT $($_.ProviderName): $(($_.Message -replace '\s+',' ').Substring(0, [Math]::Min(300, $_.Message.Length)))" }
$app = "$env:LOCALAPPDATA\Yomi-VPN"; $t = 0
while ($t -lt 60 -and -not (Test-Path "$app\Yomi-VPN.exe")) { Start-Sleep 2; $t += 2 }
Copy-Item "$env:TEMP\Yomi-VPN-Setup.log" "$ev\installer_log.txt" -ErrorAction SilentlyContinue
if (-not (Test-Path "$app\Yomi-VPN.exe")) {
  $out = & $setup.FullName /quiet 2>&1; L "second run (call operator): exit=$LASTEXITCODE $out"; Start-Sleep 30
  Copy-Item "$env:TEMP\Yomi-VPN-Setup.log" "$ev\installer_log.txt" -ErrorAction SilentlyContinue
  Get-WinEvent -LogName Application -MaxEvents 15 -ErrorAction SilentlyContinue | Where-Object LevelDisplayName -eq 'Error' | ForEach-Object { L "EVT $($_.ProviderName): $($_.Message.Substring(0, [Math]::Min(400, $_.Message.Length)))" }
}
if (-not (Test-Path "$app\Yomi-VPN.exe")) {
  $app = 'C:\YomiVPN-portable'
  Expand-Archive (Get-ChildItem $env:TEMP -Filter '*portable.zip')[0].FullName $app -Force
  $app = "$app\Yomi-VPN"; L "fallback: portable extracted to $app"
}
L "exe present=$(Test-Path "$app\Yomi-VPN.exe") ($app) after ${t}s"
L ((Get-ChildItem $app -File -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name)=$($_.Length)" }) -join ', ')
L "uninstall key=$([bool](Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Yomi-VPN' -ErrorAction SilentlyContinue)) startmenu=$(Test-Path "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Yomi-VPN")"
if (-not (Get-Process Yomi-VPN -ErrorAction SilentlyContinue)) { Start-Process "$app\Yomi-VPN.exe" }
Start-Sleep 25
$yp = Get-Process Yomi-VPN -ErrorAction SilentlyContinue | Select-Object -First 1; L "running=$([bool]$yp) title=$($yp.MainWindowTitle)"
L ((Get-Content "$env:APPDATA\YomiHub Project\Yomi-VPN\win_render_state.txt" -ErrorAction SilentlyContinue) -join '; ')
Copy-Item C:\job\Check-outside-app.ps1 "$env:USERPROFILE\Desktop\" -ErrorAction SilentlyContinue
$lnk = (New-Object -ComObject WScript.Shell).CreateShortcut("$env:USERPROFILE\Desktop\Check outside app.lnk")
$lnk.TargetPath = 'powershell.exe'; $lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$env:USERPROFILE\Desktop\Check-outside-app.ps1`""; $lnk.Save()
L "done"
