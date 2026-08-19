<#
.SYNOPSIS
  Stops the DeepSeek Harness Web UI server started by this package.
#>
$ErrorActionPreference = 'SilentlyContinue'
$Root = Split-Path -Parent $PSScriptRoot
$Harness = Join-Path $Root 'harness'
$ids = @()
$cims = Get-CimInstance Win32_Process | Where-Object {
  $_.Name -eq 'node.exe' -and $_.CommandLine -like '*apps*cli*src*bin.ts*'
}
foreach ($c in $cims) { $ids += [int]$c.ProcessId }
$pidFile = Join-Path $Harness 'dsh-web.pid'
if (Test-Path $pidFile) {
  foreach ($id in (Get-Content $pidFile)) {
    if ($id -match '^\d+$') { $ids += [int]$id }
  }
}
$ids = $ids | Sort-Object -Unique
if ($ids.Count -gt 0) {
  Stop-Process -Id $ids -Force -ErrorAction SilentlyContinue
  Write-Host "[harness] Stopped server process(es): $($ids -join ', ')" -ForegroundColor Green
} else {
  Write-Host '[harness] No running harness server found.' -ForegroundColor Yellow
}
Remove-Item -LiteralPath $pidFile -ErrorAction SilentlyContinue
