#Requires -Version 5.1
<#
.SYNOPSIS
  Runs every local check (the same checks as CI where this machine allows). Used at session end.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1 -Android -Windows
#>
[CmdletBinding()]
param(
  [switch]$SkipRust,
  [switch]$SkipDart,
  [switch]$SkipServer,
  [switch]$Android,   # also build a debug APK
  [switch]$Windows    # also build the Windows app (needs Visual Studio C++ Build Tools)
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'dev-env.ps1')

$failures = New-Object System.Collections.Generic.List[string]

function Invoke-Check {
  # Runs one native command in $Dir and records a failure if it exits non-zero.
  param([string]$Name, [string]$Dir, [scriptblock]$Command)
  Write-Host "==> $Name" -ForegroundColor Cyan
  Push-Location (Join-Path $root $Dir)
  try {
    & $Command
    if ($LASTEXITCODE -ne 0) { $failures.Add($Name) }
  } catch {
    $failures.Add("$Name ($($_.Exception.Message))")
  } finally {
    Pop-Location
  }
}

if (-not $SkipRust) {
  $crate = 'native/rust/setu_core'
  Invoke-Check 'cargo fmt' $crate { cargo fmt --check }
  Invoke-Check 'cargo clippy' $crate { cargo clippy --all-targets --locked -- -D warnings }
  Invoke-Check 'cargo test' $crate { cargo test --locked }
  # Host library for the setu_core end-to-end Dart test (skipped there when missing).
  Invoke-Check 'cargo build --release' $crate { cargo build --release --locked }
}

if (-not $SkipDart) {
  Invoke-Check 'flutter pub get' '.' { flutter pub get }
  Invoke-Check 'dart format' '.' { dart format --output=none --set-exit-if-changed apps/client/lib apps/client/test packages }
  Invoke-Check 'flutter analyze' '.' { flutter analyze }
  Invoke-Check 'test setu_protocol' 'packages/setu_protocol' { dart test }
  Invoke-Check 'test setu_platform_interface' 'packages/setu_platform_interface' { dart test }
  Invoke-Check 'test setu_core' 'packages/setu_core' { dart test }
  Invoke-Check 'test setu_windows' 'packages/setu_windows' { flutter test }
  Invoke-Check 'test setu_android' 'packages/setu_android' { flutter test }
  Invoke-Check 'test client' 'apps/client' { flutter test }
}

if (-not $SkipServer) {
  $server = Join-Path $root 'server/signaling'
  $installed = Join-Path $server 'node_modules/.package-lock.json'
  $lock = Join-Path $server 'package-lock.json'
  if (-not (Test-Path $installed) -or (Get-Item $lock).LastWriteTime -gt (Get-Item $installed).LastWriteTime) {
    Invoke-Check 'server npm ci' 'server/signaling' { npm ci --no-fund --no-audit }
  }
  Invoke-Check 'server typecheck' 'server/signaling' { npm run typecheck }
  Invoke-Check 'server test' 'server/signaling' { npm test }
}

if ($Android) { Invoke-Check 'android debug build' 'apps/client' { flutter build apk --debug } }
if ($Windows) { Invoke-Check 'windows debug build' 'apps/client' { flutter build windows --debug } }

if ($failures.Count -gt 0) {
  Write-Host "FAILED: $($failures -join '; ')" -ForegroundColor Red
  exit 1
}
Write-Host 'All checks passed.' -ForegroundColor Green
