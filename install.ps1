$ErrorActionPreference = "Stop"

$Repo = if ($env:YOUR_TEAM_REPO) { $env:YOUR_TEAM_REPO } else { "soraysharma7-stack/your-team-" }
$Branch = if ($env:YOUR_TEAM_BRANCH) { $env:YOUR_TEAM_BRANCH } else { "main" }
$InstallDir = if ($env:YOUR_TEAM_DIR) { $env:YOUR_TEAM_DIR } else { Join-Path $env:LOCALAPPDATA "YourTeam\app" }
$BinDir = Join-Path $env:LOCALAPPDATA "YourTeam\bin"

$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
if (-not $nodeCmd) { throw "Node.js 20+ is required. Install it from https://nodejs.org/ and re-run." }
$nodeMajor = [int]((node -v).TrimStart("v").Split(".")[0])
if ($nodeMajor -lt 20) { throw "Node.js 20+ is required (found $(node -v))." }

New-Item -ItemType Directory -Force -Path (Split-Path $InstallDir -Parent) | Out-Null
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if ($gitCmd) {
  if (Test-Path (Join-Path $InstallDir ".git")) {
    Write-Host "Updating Your Team in $InstallDir..."
    git -C $InstallDir pull --ff-only
  } else {
    if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
    git clone --depth 1 --branch $Branch "https://github.com/$Repo.git" $InstallDir
  }
} else {
  $zipPath = Join-Path $env:TEMP "your-team-$Branch.zip"
  $extractRoot = Join-Path $env:TEMP "your-team-extract"
  Invoke-WebRequest -Uri "https://github.com/$Repo/archive/refs/heads/$Branch.zip" -OutFile $zipPath
  if (Test-Path $extractRoot) { Remove-Item -Recurse -Force $extractRoot }
  Expand-Archive -Path $zipPath -DestinationPath $extractRoot -Force
  $innerDir = Get-ChildItem -Path $extractRoot -Directory | Select-Object -First 1
  if (-not $innerDir) { throw "Downloaded archive was empty." }
  if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
  Move-Item -Path $innerDir.FullName -Destination $InstallDir
  Remove-Item -Force $zipPath -ErrorAction SilentlyContinue
  Remove-Item -Recurse -Force $extractRoot -ErrorAction SilentlyContinue
}

$envFile = Join-Path $InstallDir ".env"
if (-not (Test-Path $envFile)) {
  Copy-Item (Join-Path $InstallDir ".env.your-team.example") $envFile
  Write-Host "Created $envFile. Edit AI_API_KEY and AI_MODEL before running." -ForegroundColor Yellow
}

$launcherPath = Join-Path $BinDir "your-team.cmd"
$launcherContent = @"
@echo off
setlocal
cd /d "$InstallDir"
start "" "http://127.0.0.1:8799"
node server\dev-server.mjs
"@
Set-Content -Path $launcherPath -Value $launcherContent -Encoding ASCII
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
if (($userPath -split ";") -notcontains $BinDir) {
  $newPath = if ($userPath) { "$userPath;$BinDir" } else { $BinDir }
  [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
}
Write-Host ""
Write-Host "Your Team installed to $InstallDir" -ForegroundColor Green
Write-Host "Run 'your-team' in a new terminal. Local URL: http://127.0.0.1:8799"
