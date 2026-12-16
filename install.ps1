# One-Ply Prosperity: one-command setup for Windows.
#
#   Open PowerShell (Start menu -> type PowerShell -> Enter) and paste:
#       irm https://raw.githubusercontent.com/One-Ply/.github/main/install.ps1 | iex
#
# No questions. It installs Git, uv (Python), Tailscale and VS Code if they're missing, signs you in to
# the team network, downloads the team repos to Documents\prosperity, installs willy, and checks
# everything. Windows may ask "allow changes?" a few times: click Yes. Safe to run again any time.

$Site   = "https://prosperity.tailb04e6a.ts.net"
$Org    = "https://github.com/One-Ply"
$Repos  = @("imc-prosperity-5", "prosperity-research")
$Folder = if ($env:PROSPERITY_DIR) { $env:PROSPERITY_DIR } else { Join-Path ([Environment]::GetFolderPath("MyDocuments")) "prosperity" }

function Step($n, $m) { Write-Host "`n[$n/7] $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "      OK  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "      !!  $m" -ForegroundColor Yellow }
function Have($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }
function RefreshPath {
  $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User") +
              ";$env:USERPROFILE\.local\bin;$env:ProgramFiles\Tailscale;$env:ProgramFiles\Git\cmd"
}
function WingetInstall($id, $name) {
  if (-not (Have winget)) { Warn "winget isn't available: install $name yourself, then run this again."; return $false }
  winget install --id $id -e --source winget --silent --accept-package-agreements --accept-source-agreements | Out-Null
  RefreshPath
  return $true
}

& {
  Write-Host "One-Ply Prosperity setup. Sit back: this takes 5-10 minutes the first time." -ForegroundColor White
  RefreshPath

  Step 1 "Git"
  if (-not (Have git)) { WingetInstall "Git.Git" "Git (https://git-scm.com)" | Out-Null }
  if (-not (Have git)) { Warn "Git didn't install. Close this window, open a new PowerShell and run the command again."; return }
  Ok (git --version)

  Step 2 "uv (installs Python and packages for you)"
  if (-not (Have uv)) { powershell -NoProfile -ExecutionPolicy ByPass -Command "irm https://astral.sh/uv/install.ps1 | iex" | Out-Null; RefreshPath }
  if (-not (Have uv)) { Warn "uv didn't install. Close this window, open a new PowerShell and run the command again."; return }
  Ok (uv --version)

  Step 3 "Tailscale (the team's private network)"
  if (-not (Have tailscale)) { WingetInstall "tailscale.tailscale" "Tailscale (https://tailscale.com/download)" | Out-Null; Start-Sleep 5 }
  if (-not (Have tailscale)) { Warn "Tailscale didn't install. Get it from https://tailscale.com/download, then run this again."; return }
  $state = try { (tailscale status --json | ConvertFrom-Json).BackendState } catch { "" }
  if ($state -ne "Running") {
    Write-Host "      A browser window opens: sign in with GitHub (the account that got the team invite) and click Connect."
    $log = Join-Path $env:TEMP "tailscale-up.txt"; $log2 = Join-Path $env:TEMP "tailscale-up-out.txt"
    Remove-Item $log, $log2 -ErrorAction SilentlyContinue
    Start-Process -FilePath (Get-Command tailscale).Source -ArgumentList "up" -RedirectStandardError $log -RedirectStandardOutput $log2 -NoNewWindow
    $opened = $false
    for ($i = 0; $i -lt 180; $i++) {                       # wait up to 6 minutes for the sign-in
      Start-Sleep 2
      if (-not $opened -and ((Test-Path $log) -or (Test-Path $log2))) {
        $url = (Select-String -Path @($log, $log2) -Pattern "https://login\.tailscale\.com/\S+" -ErrorAction SilentlyContinue | Select-Object -First 1).Matches.Value
        if ($url) { Start-Process $url; $opened = $true }
      }
      $state = try { (tailscale status --json | ConvertFrom-Json).BackendState } catch { "" }
      if ($state -eq "Running") { break }
    }
  }
  if ($state -ne "Running") { Warn "Not signed in to Tailscale yet. Open the Tailscale app (system tray), log in, then run this again."; return }
  Ok "on the team network"

  Step 4 "Team repos -> $Folder"
  Write-Host "      If a GitHub window pops up, sign in with your GitHub account."
  New-Item -ItemType Directory -Force -Path $Folder | Out-Null
  Set-Location $Folder
  foreach ($r in $Repos) {
    if (Test-Path (Join-Path $r ".git")) {
      git -C $r pull --ff-only -q 2>$null
      if ($LASTEXITCODE -eq 0) { Ok "$r updated" } else { Warn "$r has local changes, left as is" }
    } else {
      git clone -q "$Org/$r.git"
      if ($LASTEXITCODE -eq 0) { Ok "$r downloaded" }
      elseif ($r -eq "imc-prosperity-5") { Warn "Couldn't download $r. Accept the One-Ply invite at github.com/One-Ply first, then run this again."; return }
      else { Warn "$r not available to you yet, skipped" }
    }
  }

  Step 5 "willy and the Python packages (first time: a few minutes)"
  $repo = Join-Path $Folder "imc-prosperity-5"
  Set-Location $repo
  uv sync -q
  # The willy command: a small .cmd that runs willy through the project's Python. (uv's per-install willy.exe
  # gets blocked by Windows Smart App Control because no other computer has that exact file.)
  uv tool uninstall imc-prosperity-5 2>$null | Out-Null
  $bin = Join-Path $env:USERPROFILE ".local\bin"
  New-Item -ItemType Directory -Force -Path $bin | Out-Null
  Remove-Item (Join-Path $bin "willy.exe") -ErrorAction SilentlyContinue
  $shim = "@echo off`r`nset `"PYTHONPATH=$repo\tools;%PYTHONPATH%`"`r`n`"$repo\.venv\Scripts\python.exe`" -m willy.cli %*`r`n"
  Set-Content -Path (Join-Path $bin "willy.cmd") -Value $shim -Encoding ASCII -NoNewline
  uv tool update-shell 2>$null | Out-Null         # makes sure .local\bin is on PATH
  RefreshPath
  if (Have willy) { Ok "willy installed" } else { Warn "willy installed; it works in a NEW terminal" }
  $w = Join-Path $env:USERPROFILE ".local\bin\willy.cmd"
  & $w worker --autostart on 2>$null | Out-Null
  Ok "backtest helper on: this laptop runs teammates' backtests on spare CPU (stop any time: willy worker --stop)"

  Step 6 "VS Code (editor) and its Python + Jupyter extensions"
  if (-not (Have code)) { WingetInstall "Microsoft.VisualStudioCode" "VS Code (https://code.visualstudio.com)" | Out-Null }
  if (Have code) {
    foreach ($ext in @("ms-python.python", "ms-toolsai.jupyter")) { code --install-extension $ext --force 2>$null | Out-Null }
    Ok "VS Code ready"
  } else { Warn "VS Code not installed (optional)" }

  Step 7 "Checking everything"
  & (Join-Path $env:USERPROFILE ".local\bin\willy.cmd") doctor

  Write-Host "`nAll set!" -ForegroundColor Green
  Write-Host "  Your team folder: $Folder"
  Write-Host "  Opening VS Code and the team site..."
  if (Have code) { code (Join-Path $Folder "imc-prosperity-5") }
  Start-Process $Site
  Write-Host "  Next time, in a terminal:  willy  (lists every command)   ·   willy update  (get the latest)"
}
