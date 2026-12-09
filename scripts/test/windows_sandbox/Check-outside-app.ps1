# Checks the connection outside Yomi-VPN (system proxy / whole computer). Output: C:\evidence\sandbox_external_checks.txt
$o = 'C:\evidence\sandbox_external_checks.txt'
$is = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
"==== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  system proxy enable=$($is.ProxyEnable) server=$($is.ProxyServer)" | Out-File $o -Append -Encoding utf8
foreach ($u in 'https://www.cloudflare.com/cdn-cgi/trace', 'https://check.torproject.org/api/ip', 'http://ip-api.com/json/?fields=query,country,isp,proxy,hosting') {
    try { $r = Invoke-WebRequest $u -UseBasicParsing -TimeoutSec 30; "$u`n$($r.Content)`n" | Out-File $o -Append -Encoding utf8 }
    catch { "$u FAIL $($_.Exception.Message)`n" | Out-File $o -Append -Encoding utf8 }
}
Get-Content $o -Tail 40
Start-Sleep 8
