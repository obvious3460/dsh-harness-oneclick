<#
.SYNOPSIS
  Starts the DeepSeek Harness Web UI from the local harness source and opens
  the browser when ready. Assumes Setup-and-Start.bat has run at least once.
.PARAMETER Port
  Web UI port (default 3080).
.PARAMETER NoBrowser
  Do not open the browser after startup.
#>
[CmdletBinding()]
param(
  [int]$Port = 3080,
  [switch]$NoBrowser
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Harness = Join-Path $Root 'harness'
. (Join-Path $PSScriptRoot 'common.ps1')
$node = Get-NodeExe
if (-not $node) { throw 'Node.js not found. Run Setup-and-Start.bat first.' }
$env:PATH = "$(Split-Path -Parent $node);$env:PATH"
$bin = Join-Path $Harness 'apps\cli\src\bin.ts'
if (-not (Test-Path $bin)) { throw "Harness source missing ($Harness). Run Setup-and-Start.bat first." }

$url = "http://127.0.0.1:$Port"
function Test-Web([string]$u) {
  try {
    $r = Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 3
    return ($r.StatusCode -ge 200 -and $r.StatusCode -lt 500)
  } catch {
    return $false
  }
}
if (Test-Web $url) {
  Write-Host "[harness] Already running at $url" -ForegroundColor Green
  if (-not $NoBrowser) { Start-Process $url }
  exit 0
}

$argsList = @('--import', 'tsx/esm', 'apps/cli/src/bin.ts', 'web')
if ($Port -ne 3080) { $argsList += @('--port', "$Port") }
$outLog = Join-Path $Harness 'dsh-web.out.log'
$errLog = Join-Path $Harness 'dsh-web.err.log'
$p = Start-Process -FilePath $node -ArgumentList $argsList -WorkingDirectory $Harness -RedirectStandardOutput $outLog -RedirectStandardError $errLog -WindowStyle Hidden -PassThru
Set-Content -Path (Join-Path $Harness 'dsh-web.pid') -Value $p.Id
Write-Host "[harness] Starting server (PID $($p.Id)) on port $Port ..." -ForegroundColor Cyan

$deadline = (Get-Date).AddSeconds(600)
$ok = $false
while ((Get-Date) -lt $deadline) {
  Start-Sleep -Seconds 5
  if ($p.HasExited) { break }
  if (Test-Web $url) { $ok = $true; break }
}
if (-not $ok) {
  Write-Host '[harness] Server did not become ready in time. Recent output:' -ForegroundColor Yellow
  Get-Content $outLog -ErrorAction SilentlyContinue | Select-Object -Last 20
  Get-Content $errLog -ErrorAction SilentlyContinue | Select-Object -Last 20
  exit 1
}
Write-Host "[harness] Web UI ready: $url" -ForegroundColor Green
if (-not $NoBrowser) { Start-Process $url }
exit 0
