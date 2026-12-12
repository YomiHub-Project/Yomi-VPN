# autosave_progress_002.ps1 - Yomi-VPN 0.0.2 (12/12/2026, yeu cau chu du an: tu luu tien do 5 phut/lan cho Claude + Google Antigravity)
# Moi 5 phut:
#  1) Chep tai lieu chung (TECHNICAL_UPDATE_NOTES.md, AGENTS.md, CLAUDE.md, Second Brain) tu thu muc lam viec vao repo
#  2) Claude: commit + push co chon loc len nhanh dev-0.0.2 (KHONG phai main; main chi cap nhat khi phat hanh)
#  3) Antigravity + PROGRESS: chup *.md/*.txt/*.json/*.mjs nho trong audit\audit-0.0.2\{antigravity,coordination,notes}
#     vao audit\audit-0.0.2\backup\autosave\<yyyyMMdd_HHmm>\ (audit\ khong len GitHub)
# Dung: tao tep jobs\STOP_AUTOSAVE_002 trong thu muc lam viec. Tu dung sau 24 gio.
$work = 'D:\A.I Project\A.I Project - Yomi-VPN'
$repo = Join-Path $work 'Yomi-VPN'
$branch = 'dev-0.0.2'
$env:Path = 'C:\Program Files\Git\cmd;' + $env:Path
$log = Join-Path $work 'logs\autosave_002.txt'
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null
function L($m){ Add-Content $log ("{0:dd/MM HH:mm:ss} {1}" -f (Get-Date), $m) -Encoding UTF8 }
$paths = @('TECHNICAL_UPDATE_NOTES.md','README.md','AGENTS.md','CLAUDE.md','.gitignore','A.I Brain - Second Brain',
           'app','lib','test','data','scripts','docs','tests','assets','source','manifest.json','pubspec.yaml','CHANGELOG.md','SOURCE_MAP.md','.github','.gitattributes')
$agentDirs = @('audit\audit-0.0.2\antigravity','audit\audit-0.0.2\coordination','audit\audit-0.0.2\notes')
$snapRoot = Join-Path $work 'audit\audit-0.0.2\backup\autosave'
New-Item -ItemType Directory -Force $snapRoot | Out-Null
$lastSig = ''
$end = (Get-Date).AddHours(24)
L "=== autosave 002 bat dau (PID $PID) ==="
while((Get-Date) -lt $end){
  if(Test-Path (Join-Path $work 'jobs\STOP_AUTOSAVE_002')){ L 'gap STOP_AUTOSAVE_002 - dung'; break }
  $stamp = Get-Date -Format 'yyyyMMdd_HHmm'
  # 1) tai lieu chung -> repo
  try {
    foreach($f in 'TECHNICAL_UPDATE_NOTES.md','AGENTS.md','CLAUDE.md'){
      $s = Join-Path $work $f; if(Test-Path $s){ Copy-Item $s (Join-Path $repo $f) -Force }
    }
    $sb = Join-Path $work 'A.I Brain - Second Brain'
    if(Test-Path $sb){
      $d = Join-Path $repo 'A.I Brain - Second Brain'; New-Item -ItemType Directory -Force $d | Out-Null
      Get-ChildItem $sb -File | ForEach-Object { Copy-Item $_.FullName (Join-Path $d $_.Name) -Force }
    }
  } catch { L "LOI chep tai lieu: $_" }
  # 2) commit + push
  try {
    Push-Location $repo
    if(Test-Path '.git\index.lock'){ L 'index.lock ton tai - bo qua luot' }
    else {
      $cur = (& git rev-parse --abbrev-ref HEAD).Trim()
      if($cur -ne $branch){ L "dang o nhanh $cur (khong phai $branch) - chi commit khi o $branch" }
      else {
        $ex = $paths | Where-Object { Test-Path $_ }
        & git add -A -- $ex 2>&1 | Out-Null
        $staged = & git diff --cached --name-only
        if($staged){
          $n = @($staged).Count
          & git commit -q -m ("wip(0.0.2): tu luu tien do {0:dd/MM HH:mm} ({1} tep)" -f (Get-Date), $n) 2>&1 | Out-Null
          $p = & git push -q -u origin $branch 2>&1
          L ("claude: commit {0} tep, push exit {1} {2}" -f $n, $LASTEXITCODE, "$p")
        } else { L 'claude: khong co thay doi' }
      }
    }
    Pop-Location
  } catch { L "LOI commit: $_"; try { Pop-Location } catch {} }
  # 3) chup ghi chu tac nhan
  try {
    $files = @()
    foreach($d in $agentDirs){
      $full = Join-Path $work $d
      if(Test-Path $full){
        $files += Get-ChildItem $full -File -Recurse -Include *.md,*.txt,*.json,*.mjs,*.csv -ErrorAction SilentlyContinue | Where-Object { $_.Length -lt 5MB }
      }
    }
    $sig = ($files | Sort-Object FullName | ForEach-Object { "$($_.FullName)|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }) -join ';'
    if($sig -ne $lastSig -and $files.Count -gt 0){
      $dst = Join-Path $snapRoot $stamp
      foreach($f in $files){
        $rel = $f.FullName.Substring($work.Length + 1)
        $to = Join-Path $dst $rel
        New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
        Copy-Item $f.FullName $to -Force
      }
      $lastSig = $sig
      L ("tac nhan: chup {0} tep -> backup\autosave\{1}" -f $files.Count, $stamp)
    } else { L 'tac nhan: ghi chu khong doi' }
  } catch { L "LOI chup ghi chu: $_" }
  Start-Sleep 300
}
L '=== autosave 002 ket thuc ==='
