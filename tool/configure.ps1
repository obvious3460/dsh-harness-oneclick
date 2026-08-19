<#
.SYNOPSIS
  Writes the DeepSeek API key into the package's harness\.env.
.PARAMETER ApiKey
  The key to store.
.PARAMETER Prompt
  Ask for the key interactively (masked input) instead of -ApiKey.
#>
[CmdletBinding()]
param(
  [string]$ApiKey,
  [switch]$Prompt
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Harness = Join-Path $Root 'harness'
if ($Prompt) {
  $sec = Read-Host -AsSecureString 'Enter your DeepSeek API key'
  if ($null -eq $sec -or $sec.Length -eq 0) { throw 'No key entered.' }
  $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
  try { $ApiKey = [Runtime.InteropServices.Marshal]::PtrToStringUni($bstr) }
  finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}
if ([string]::IsNullOrWhiteSpace($ApiKey)) { throw 'API key must not be empty.' }
$envFile = Join-Path $Harness '.env'
$lines = @()
if (Test-Path $envFile) { $lines = @(Get-Content $envFile) }
$lines = @($lines | Where-Object { $_ -notmatch '^\s*DEEPSEEK_API_KEY\s*=' })
$lines += "DEEPSEEK_API_KEY=$ApiKey"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($envFile, $lines, $utf8NoBom)
Write-Host "[harness] API key saved to $envFile" -ForegroundColor Green
