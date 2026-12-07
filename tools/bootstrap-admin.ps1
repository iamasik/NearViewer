#Requires -RunAsAdministrator
<#
.SYNOPSIS
  One-time, admin-only machine setup for Setu development on Windows.

.DESCRIPTION
  Run once from an elevated PowerShell (right-click PowerShell -> Run as administrator):
    powershell -NoProfile -ExecutionPolicy Bypass -File "E:\Data\Projects\Remote Control\tools\bootstrap-admin.ps1"

  1. Enables Developer Mode: Flutter needs symlink support for plugins on Windows.
  2. Enables Win32 long paths: avoids MAX_PATH errors in deep Gradle/CMake build folders.
  3. Installs Visual Studio 2022 Build Tools with the C++ desktop workload (MSVC, Windows SDK, CMake):
     needed by `flutter build windows` and by Rust's MSVC target. About 6-8 GB; takes a while.
  Reboot afterwards if Windows asks for it, then run `flutter doctor -v`.
#>
[CmdletBinding()]
param([switch]$SkipVisualStudio)

$ErrorActionPreference = 'Stop'

Write-Host '==> Enabling Developer Mode'
$devKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock'
if (-not (Test-Path $devKey)) { New-Item -Path $devKey | Out-Null }
Set-ItemProperty -Path $devKey -Name 'AllowDevelopmentWithoutDevLicense' -Value 1 -Type DWord

Write-Host '==> Enabling long paths'
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name 'LongPathsEnabled' -Value 1 -Type DWord

if (-not $SkipVisualStudio) {
  Write-Host '==> Installing Visual Studio 2022 Build Tools (C++ workload)'
  & winget install --id Microsoft.VisualStudio.2022.BuildTools --exact --source winget `
    --accept-package-agreements --accept-source-agreements `
    --override '--quiet --wait --norestart --nocache --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended'
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "winget returned $LASTEXITCODE. If Build Tools are already installed, open the Visual Studio Installer and make sure 'Desktop development with C++' is ticked."
  }
}

Write-Host '==> Done. Reboot if asked, then in a new terminal: flutter doctor -v'
