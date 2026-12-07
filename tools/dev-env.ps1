<#
.SYNOPSIS
  Puts the pinned Setu toolchain first on PATH for the current PowerShell session.

.DESCRIPTION
  Dot-source it in every new shell:   . .\tools\dev-env.ps1
  Uses $env:SETU_TOOLS_ROOT if set, otherwise E:\DevTools (see tools/bootstrap.ps1).
  Portable Node.js 26 is only available through this script (the system Node may be older).
#>
param(
  [string]$ToolsRoot = $(if ($env:SETU_TOOLS_ROOT) { $env:SETU_TOOLS_ROOT } else { 'E:\DevTools' })
)

if (-not (Test-Path $ToolsRoot)) {
  Write-Warning "Toolchain folder not found: $ToolsRoot. Run tools\bootstrap.ps1 first."
  return
}

$env:JAVA_HOME = Join-Path $ToolsRoot 'jdk-21'
$env:ANDROID_HOME = Join-Path $ToolsRoot 'android-sdk'
$env:PUB_CACHE = Join-Path $ToolsRoot 'pub-cache'
$env:CARGO_HOME = Join-Path $ToolsRoot 'cargo'
$env:RUSTUP_HOME = Join-Path $ToolsRoot 'rustup'

$node = Get-ChildItem -Path $ToolsRoot -Directory -Filter 'node-v26.*-win-x64' -ErrorAction SilentlyContinue |
  Sort-Object { [version]($_.Name -replace '^node-v(\d+\.\d+\.\d+)-win-x64$', '$1') } -Descending |
  Select-Object -First 1

$prepend = @(
  $(if ($node) { $node.FullName }),
  (Join-Path $ToolsRoot 'flutter\bin'),
  (Join-Path $env:PUB_CACHE 'bin'),
  (Join-Path $env:JAVA_HOME 'bin'),
  (Join-Path $env:ANDROID_HOME 'platform-tools'),
  (Join-Path $env:ANDROID_HOME 'cmdline-tools\latest\bin'),
  (Join-Path $env:CARGO_HOME 'bin')
) | Where-Object { $_ -and (Test-Path $_) }

$env:Path = (($prepend + ($env:Path -split ';')) | Where-Object { $_ } | Select-Object -Unique) -join ';'
