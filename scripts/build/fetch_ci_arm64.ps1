# Yomi-VPN 0.0.2: downloads the newest successful "windows-arm64" GitHub Actions
# artifact of -Branch into app\build\windows\arm64\runner\Release, so the ARM64
# packages can be made on the x64 project PC:
#   git commit --allow-empty -m "ci: build Windows ARM64 [arm64]"; git push   (starts the run)
#   .\scripts\build\fetch_ci_arm64.ps1 [-Branch dev-0.0.2]               (after it succeeded)
#   .\scripts\build\build_windows.ps1 -Arch arm64 -SkipBuild
#   .\scripts\packaging\make_installer_exe.ps1 -Arch arm64
# The token comes from Git Credential Manager and is never printed or written.
param([string]$Branch = 'dev-0.0.2', [switch]$Dispatch)
$ErrorActionPreference = 'Stop'
$repo = 'YomiHub-Project/Yomi-VPN'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$reqFile = [IO.Path]::GetTempFileName()
[IO.File]::WriteAllText($reqFile, "protocol=https`nhost=github.com`n`n", (New-Object Text.ASCIIEncoding))
$cred = cmd /c "git credential fill < `"$reqFile`""
Remove-Item $reqFile -Force
$token = ([string](($cred | Where-Object { $_ -like 'password=*' } | Select-Object -First 1) -replace '^password=', '')).Trim()
if (-not $token) { throw 'no GitHub credential in Git Credential Manager' }
$h = @{ Authorization = "Bearer $token"; Accept = 'application/vnd.github+json'; 'X-GitHub-Api-Version' = '2022-11-28'; 'User-Agent' = 'yomi-vpn-build' }
$api = "https://api.github.com/repos/$repo"

if ($Dispatch) {
    $body = @{ ref = $Branch } | ConvertTo-Json
    Invoke-RestMethod -Method Post -Headers $h -ContentType 'application/json' -Body $body "$api/actions/workflows/windows-arm64.yml/dispatches" | Out-Null
    "dispatched windows-arm64 on $Branch; run again without -Dispatch when it has finished"
    return
}
# a workflow that is not on the default branch yet is not listed by file name:
# search every run of the branch for the "windows-arm64" workflow instead
$runs = Invoke-RestMethod -Headers $h "$api/actions/runs?branch=$Branch&status=success&per_page=50"
$run = $runs.workflow_runs | Where-Object { $_.name -eq 'windows-arm64' } | Select-Object -First 1
if (-not $run) { throw "no successful windows-arm64 run on $Branch (push a commit whose message contains [arm64])" }
"run #$($run.run_number) $($run.head_sha.Substring(0,7)) $($run.updated_at)"
$arts = Invoke-RestMethod -Headers $h "$api/actions/runs/$($run.id)/artifacts"
$art = $arts.artifacts | Where-Object { $_.name -eq 'yomi-vpn-windows-arm64-release' -and -not $_.expired } | Select-Object -First 1
if (-not $art) { throw 'artifact missing or expired' }
$zip = Join-Path ([IO.Path]::GetTempPath()) 'yomi-vpn-arm64.zip'
Invoke-WebRequest -Headers $h -Uri $art.archive_download_url -OutFile $zip
$dst = "$root\app\build\windows\arm64\runner\Release"
if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }   # build output, rebuilt from the artifact
New-Item -ItemType Directory -Force $dst | Out-Null
Expand-Archive $zip $dst -Force
Remove-Item $zip -Force
if (-not (Test-Path "$dst\Yomi-VPN.exe")) { throw 'artifact has no Yomi-VPN.exe' }
"ARM64 Release folder ready: $dst (commit $($run.head_sha.Substring(0,7)))"
