#Requires -Version 5.1
<#
.SYNOPSIS
  Captures a screenshot of the running app on Windows or on an Android device/emulator.

.DESCRIPTION
  Windows: captures the main window of a running process with PrintWindow (works while the window is
  covered, no focus change) and crops it to the visible frame.
  Android: runs `adb exec-out screencap -p` on the first connected device (or -Serial).
  Screenshots go to docs/screenshots/ by default (AGENTS.md "Visuals").

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\screenshot.ps1 -Windows -Name windows-home
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\screenshot.ps1 -Android -Name android-home
#>
[CmdletBinding()]
param(
  [switch]$Windows,
  [switch]$Android,
  [string]$Name = 'screenshot',
  [string]$Process = 'nearviewer',
  [string]$Serial,
  [string]$OutDir
)

$ErrorActionPreference = 'Stop'
# $PSScriptRoot is not reliable inside param() defaults on Windows PowerShell 5.1.
if (-not $OutDir) { $OutDir = Join-Path (Split-Path -Parent $PSCommandPath) '..\docs\screenshots' }
if (-not ($Windows -or $Android)) { throw 'Pass -Windows and/or -Android.' }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

if ($Windows) {
  Add-Type -AssemblyName System.Drawing
  Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class SetuShot {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdc, uint flags);
  [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr hWnd, int attr, out RECT rect, int size);
}
'@
  [void][SetuShot]::SetProcessDPIAware()
  $proc = Get-Process -Name $Process -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
  if (-not $proc) { throw "No window found for process '$Process'. Start the app first." }
  $hwnd = $proc.MainWindowHandle

  $window = New-Object SetuShot+RECT
  [void][SetuShot]::GetWindowRect($hwnd, [ref]$window)
  $frame = New-Object SetuShot+RECT
  # 9 = DWMWA_EXTENDED_FRAME_BOUNDS: the visible frame without the invisible resize borders.
  if ([SetuShot]::DwmGetWindowAttribute($hwnd, 9, [ref]$frame, 16) -ne 0) { $frame = $window }

  $width = $window.Right - $window.Left
  $height = $window.Bottom - $window.Top
  $bitmap = New-Object System.Drawing.Bitmap $width, $height
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
  $hdc = $graphics.GetHdc()
  # 2 = PW_RENDERFULLCONTENT: needed for GPU-rendered (Flutter/ANGLE) content.
  [void][SetuShot]::PrintWindow($hwnd, $hdc, 2)
  $graphics.ReleaseHdc($hdc)
  $graphics.Dispose()

  $crop = New-Object System.Drawing.Rectangle ($frame.Left - $window.Left), ($frame.Top - $window.Top),
    ($frame.Right - $frame.Left), ($frame.Bottom - $frame.Top)
  $visible = $bitmap.Clone($crop, $bitmap.PixelFormat)
  $path = Join-Path $OutDir "$Name.png"
  $visible.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $visible.Dispose()
  $bitmap.Dispose()
  Write-Host "Saved $path ($($crop.Width)x$($crop.Height))"
}

if ($Android) {
  $adb = Get-Command adb -ErrorAction SilentlyContinue
  if (-not $adb) { throw 'adb not found. Dot-source tools\dev-env.ps1 first.' }
  $target = if ($Serial) { @('-s', $Serial) } else { @() }
  $path = Join-Path $OutDir "$Name.png"
  # cmd keeps the PNG bytes intact (PowerShell 5.1 pipes would re-encode them as text).
  $adbArgs = ($target + @('exec-out', 'screencap', '-p')) -join ' '
  cmd /c "`"$($adb.Source)`" $adbArgs > `"$path`""
  if ($LASTEXITCODE -ne 0 -or (Get-Item $path).Length -lt 1000) { throw 'adb screencap failed.' }
  Write-Host "Saved $path"
}
