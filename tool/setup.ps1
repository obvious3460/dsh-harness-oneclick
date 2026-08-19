<#
.SYNOPSIS
  One-click setup for DeepSeek Harness on Windows: downloads the official
  source, ensures Node.js, installs dependencies, builds, and starts the Web UI.
.PARAMETER Version
  Official tag to download (default dsh-v0.1.0-rc.7).
.PARAMETER Port
  Web UI port (default 3080).
#>
[CmdletBinding()]
param(
  [string]$Version = 'dsh-v0.1.0-rc.7',
  [int]$Port = 3080,
  [switch]$NoBrowser,
  [switch]$SkipDownload,
  [switch]$SkipInstall,
  [switch]$SkipBuild,
  [switch]$ForceDownload
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$ToolDir = Join-Path $Root 'tool'
$Harness = Join-Path $Root 'harness'
$NodeRoot = Join-Path $ToolDir 'node'
$PnpmStore = Join-Path $ToolDir '.pnpm-store'
$NodeVersion = 'v22.19.0'
$ExpectedVersion = '0.1.0-rc.7'
. (Join-Path $PSScriptRoot 'common.ps1')

# --- 1. Node.js -------------------------------------------------------------
$node = Get-NodeExe
if (-not $node) {
  Write-Step "Downloading portable Node.js $NodeVersion ..."
  $zip = Join-Path $ToolDir "node-$NodeVersion-win-x64.zip"
  Invoke-WebRequest -Uri "https://nodejs.org/dist/$NodeVersion/node-$NodeVersion-win-x64.zip" -OutFile $zip -UseBasicParsing
  New-Item -ItemType Directory -Force -Path $NodeRoot | Out-Null
  Expand-Archive -Path $zip -DestinationPath $NodeRoot -Force
  Remove-Item -LiteralPath $zip -Force
  $node = Join-Path $NodeRoot "node-$NodeVersion-win-x64\node.exe"
}
$env:PATH = "$(Split-Path -Parent $node);$env:PATH"
Write-Step "Node.js: $node ($(& $node --version))"

# --- 2. Harness source ------------------------------------------------------
$harnessPkg = Join-Path $Harness 'package.json'
$needDownload = $ForceDownload -or -not (Test-Path $harnessPkg)
if (-not $needDownload) {
  try {
    $current = (Get-Content -LiteralPath $harnessPkg -Raw | ConvertFrom-Json).version
    $needDownload = $current -ne $ExpectedVersion
    if ($needDownload) { Write-Step "Existing harness is version $current; expected $ExpectedVersion" }
  } catch {
    $needDownload = $true
  }
}
if ($needDownload) {
  if ($SkipDownload) { throw 'Harness source is missing or outdated and -SkipDownload was given.' }
  if (Test-Path $Harness) {
    $bak = "$Harness.backup-$(Get-Date -Format yyyyMMdd-HHmmss)"
    Write-Step "Moving existing harness to $bak"
    Move-Item -LiteralPath $Harness -Destination $bak
  }
  $zip = Join-Path $ToolDir "deepseek-harness-$Version.zip"
  Write-Step "Downloading DeepSeek Harness $Version from github.com/deepseek-ai/deepseek-harness ..."
  Invoke-WebRequest -Uri "https://github.com/deepseek-ai/deepseek-harness/archive/refs/tags/$Version.zip" -OutFile $zip -UseBasicParsing
  $extract = Join-Path $ToolDir 'harness-src'
  if (Test-Path $extract) { Remove-Item -LiteralPath $extract -Recurse -Force }
  Expand-Archive -Path $zip -DestinationPath $extract -Force
  New-Item -ItemType Directory -Force -Path $Harness | Out-Null
  $inner = Get-ChildItem -LiteralPath $extract -Directory | Select-Object -First 1
  if (-not $inner) { throw "Unexpected zip layout in $extract" }
  Copy-Item -Path (Join-Path $inner.FullName '*') -Destination $Harness -Recurse -Force
  Remove-Item -LiteralPath $extract -Recurse -Force
  Remove-Item -LiteralPath $zip -Force
}
$installed = (Get-Content -LiteralPath $harnessPkg -Raw | ConvertFrom-Json).version
Write-Step "Harness source: $Harness (version $installed)"

# --- 3. API key -------------------------------------------------------------
$envFile = Join-Path $Harness '.env'
$hasKey = $false
if (Test-Path $envFile) {
  $hasKey = [bool](Select-String -Path $envFile -Pattern '^\s*DEEPSEEK_API_KEY\s*=' -Quiet)
}
if (-not $hasKey) {
  Write-Step 'DeepSeek API key not configured yet - prompting once...'
  & (Join-Path $PSScriptRoot 'configure.ps1') -Prompt
  if ($LASTEXITCODE -ne 0) { throw 'Failed to save the API key.' }
}

# --- 4. Dependencies --------------------------------------------------------
function Invoke-Pnpm {
  param([Parameter(ValueFromRemainingArguments = $true)][string[]]$PnpmArgs)
  $pnpm = Get-Command pnpm -ErrorAction SilentlyContinue
  $rc = 0
  if ($pnpm) {
    & $pnpm.Source @PnpmArgs
    $rc = $LASTEXITCODE
  } else {
    $npm = Get-Command npm -ErrorAction SilentlyContinue
    if (-not $npm) { throw 'Neither pnpm nor npm is available.' }
    & $npm.Source exec --yes --package=pnpm@11.7.0 -- pnpm @PnpmArgs
    $rc = $LASTEXITCODE
  }
  if ($rc -ne 0) { throw "pnpm exited with code $rc" }
}
$marker = Join-Path $Harness 'node_modules\.modules.yaml'
$lock = Join-Path $Harness 'pnpm-lock.yaml'
$needInstall = -not (Test-Path (Join-Path $Harness 'node_modules'))
if (-not $needInstall -and (Test-Path $lock) -and (Test-Path $marker)) {
  $needInstall = (Get-Item $lock).LastWriteTime -gt (Get-Item $marker).LastWriteTime
}
if ($needInstall -and -not $SkipInstall) {
  Write-Step 'Installing dependencies (first run; needs Internet; 3-8 minutes)...'
  Push-Location $Harness
  try { Invoke-Pnpm install --store-dir $PnpmStore } finally { Pop-Location }
} elseif ($needInstall) {
  Write-Host '[warn] Dependencies are missing but -SkipInstall was given.' -ForegroundColor Yellow
} else {
  Write-Step 'Dependencies already installed.'
}

# --- 5. Build ---------------------------------------------------------------
$webDist = Join-Path $Harness 'apps\web\dist\index.html'
if (-not (Test-Path $webDist) -and -not $SkipBuild) {
  Write-Step 'Building workspace packages and web frontend (several minutes)...'
  Push-Location $Harness
  try {
    Invoke-Pnpm run build:lib:host
    Invoke-Pnpm run build:lib:client
    Invoke-Pnpm '--filter' '@deepseek-ai/dsh-web-frontend' 'run' 'build'
  } finally { Pop-Location }
} elseif (-not (Test-Path $webDist)) {
  Write-Host '[warn] Build outputs are missing but -SkipBuild was given; startup will likely fail.' -ForegroundColor Yellow
} else {
  Write-Step 'Build outputs already present.'
}

# --- 6. Start ---------------------------------------------------------------
Write-Step "Starting Web UI on port $Port ..."
& (Join-Path $PSScriptRoot 'start-server.ps1') -Port $Port -NoBrowser:$NoBrowser
if ($LASTEXITCODE -ne 0) { throw 'Server failed to start.' }
