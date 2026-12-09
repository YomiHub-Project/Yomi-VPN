# Creates (or reuses) GitHub Release v<ver> on YomiHub-Project/Yomi-VPN and uploads every
# asset listed in <workspace>\Output\SHA256SUMS.txt plus the AppX helper files.
# The token comes from Git Credential Manager and is never printed or written to disk.
# Usage: .\scripts\release\publish_github_release.ps1 -NotesFile <md> [-Target main] [-Draft]
param([Parameter(Mandatory)][string]$NotesFile, [string]$Target = 'main', [switch]$Draft)
$ErrorActionPreference = 'Stop'
$repo = 'YomiHub-Project/Yomi-VPN'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$out = (Resolve-Path "$root\..\Output").Path
$ver = ((Select-String -Path "$root\app\pubspec.yaml" -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value).Split('+')[0]
$tag = "v$ver"

# Feed `git credential fill` through a process stdin: piping a string from PowerShell 5
# breaks the protocol lines ("refusing to work with credential missing protocol field").
# A request file (LF, no BOM) redirected by cmd is the form git accepts reliably.
$reqFile = [IO.Path]::GetTempFileName()
[IO.File]::WriteAllText($reqFile, "protocol=https`nhost=github.com`n`n", (New-Object Text.ASCIIEncoding))
$cred = cmd /c "git credential fill < `"$reqFile`""
Remove-Item $reqFile -Force
$token = [string](($cred | Where-Object { $_ -like 'password=*' } | Select-Object -First 1) -replace '^password=', '')
$token = $token.Trim()
if (-not $token) { throw 'no GitHub credential in Git Credential Manager' }
$h = @{ Authorization = "Bearer $token"; Accept = 'application/vnd.github+json'; 'X-GitHub-Api-Version' = '2022-11-28'; 'User-Agent' = 'yomi-vpn-release' }

$rel = $null
try { $rel = Invoke-RestMethod -Headers $h "https://api.github.com/repos/$repo/releases/tags/$tag" } catch { }
if (-not $rel) {
    $body = @{ tag_name = $tag; target_commitish = $Target; name = "Yomi-VPN $ver"; body = [IO.File]::ReadAllText($NotesFile); draft = [bool]$Draft; prerelease = $false; make_latest = 'true' } | ConvertTo-Json
    $rel = Invoke-RestMethod -Method Post -Headers $h -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body)) "https://api.github.com/repos/$repo/releases"
    "created release $($rel.html_url)"
} else {
    # keep the notes of an existing release in step with -NotesFile
    $patch = @{ body = [IO.File]::ReadAllText($NotesFile) } | ConvertTo-Json
    $rel = Invoke-RestMethod -Method Patch -Headers $h -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($patch)) "https://api.github.com/repos/$repo/releases/$($rel.id)"
    "reusing release $($rel.html_url) (notes updated)"
}

$names = (Get-Content "$out\SHA256SUMS.txt" | ForEach-Object { ($_ -split '\s+', 2)[1] }) + 'SHA256SUMS.txt', 'Install-Yomi-VPN.bat', 'Install-Yomi-VPN.ps1'
$have = @{}; foreach ($a in $rel.assets) { $have[$a.name] = $a }
foreach ($n in ($names | Select-Object -Unique)) {
    $f = Join-Path $out $n
    if (-not (Test-Path $f)) { Write-Warning "missing $n"; continue }
    $len = (Get-Item $f).Length
    if ($have.ContainsKey($n)) {
        # GitHub gives each asset a "sha256:<hex>" digest: skip only a byte-identical file
        # (a rebuild can keep the size, so size alone is not enough).
        $sha = (Get-FileHash $f -Algorithm SHA256).Hash.ToLower()
        if ($have[$n].digest -eq "sha256:$sha" -or (-not $have[$n].digest -and $have[$n].size -eq $len)) { "skip (same file) $n"; continue }
        Invoke-RestMethod -Method Delete -Headers $h $have[$n].url | Out-Null
    }
    $up = "https://uploads.github.com/repos/$repo/releases/$($rel.id)/assets?name=$([uri]::EscapeDataString($n))"
    $r = Invoke-RestMethod -Method Post -Headers $h -ContentType 'application/octet-stream' -InFile $f -TimeoutSec 3600 $up
    "{0}  {1:N2} MB  {2}" -f $r.state, ($r.size / 1MB), $n
}
$final = Invoke-RestMethod -Headers $h "https://api.github.com/repos/$repo/releases/$($rel.id)"
$final.assets | Sort-Object name | ForEach-Object { '{0,-50} {1,12:N0}  {2}' -f $_.name, $_.size, $_.browser_download_url }
