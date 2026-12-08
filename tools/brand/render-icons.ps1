#Requires -Version 5.1
<#
.SYNOPSIS
  Renders the brand SVGs in docs/brand/ into every app icon: Android adaptive (foreground,
  background, monochrome) and splash PNGs, the Windows .ico and the Play Store icon.

.DESCRIPTION
  Uses headless Chrome as the SVG rasterizer (no extra dependency on the dev PC) and
  System.Drawing to crop and pack. Re-run after changing a source SVG and commit the outputs.
  Sources (docs/brand/, see docs/BRAND.md):
    icon_adaptive_foreground.svg  108x108 artboard, artwork inside the 66x66 safe zone
    icon_adaptive_background.svg  108x108 artboard, full bleed
    icon_monochrome.svg           108x108 artboard, one colour (Android 13+ themed icons)
    icon_windows_tile.svg         square tile for Windows (all sizes)
    icon_windows_small.svg        optional simplified tile for 16 to 32 px
    icon_full.svg                 rounded tile with transparent corners (in-app header icon)
  The Play Store icon (512 px, full bleed) is the adaptive background + foreground composited.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\brand\render-icons.ps1
#>
[CmdletBinding()]
param(
  [string]$Chrome = (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe')
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSCommandPath))
$brand = Join-Path $root 'docs\brand'
$res = Join-Path $root 'apps\client\android\app\src\main\res'
$ico = Join-Path $root 'apps\client\windows\runner\resources\app_icon.ico'
$work = Join-Path ([IO.Path]::GetTempPath()) 'nearviewer-icons'
New-Item -ItemType Directory -Force -Path $work | Out-Null
if (-not (Test-Path $Chrome)) { throw "Chrome not found at $Chrome (pass -Chrome)." }

function Get-Source([string]$Name) {
  $path = Join-Path $brand $Name
  if (-not (Test-Path $path)) { throw "Missing brand source: $path" }
  return (Resolve-Path $path).Path
}

function ConvertTo-Png {
  # Rasterizes $Svg at $Size x $Size pixels (transparent background) into $Out.
  param([string]$Svg, [int]$Size, [string]$Out)
  $canvas = [Math]::Max(512, $Size)
  $html = Join-Path $work ('render_{0}.html' -f $Size)
  $svgUri = ([Uri]$Svg).AbsoluteUri
  $page = "<!doctype html><html><head><style>html,body{margin:0;background:transparent;overflow:hidden}" +
    "img{position:absolute;left:0;top:0;width:${Size}px;height:${Size}px}</style></head>" +
    "<body><img src=`"$svgUri`"></body></html>"
  [IO.File]::WriteAllText($html, $page)
  $shot = Join-Path $work ('shot_{0}.png' -f $Size)
  Remove-Item $shot -ErrorAction SilentlyContinue
  # One pre-quoted string: Windows PowerShell 5.1 does not quote array arguments with spaces,
  # and the temp folder can contain one (C:\Users\First Last\...).
  $chromeArgs = '--headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 ' +
    "--default-background-color=00000000 --window-size=$canvas,$canvas `"--screenshot=$shot`" " +
    "`"$(([Uri]$html).AbsoluteUri)`""
  $p = Start-Process -FilePath $Chrome -ArgumentList $chromeArgs -NoNewWindow -Wait -PassThru
  if ($p.ExitCode -ne 0 -or -not (Test-Path $shot)) { throw "Chrome failed to render $Svg at $Size px" }
  $full = [System.Drawing.Bitmap]::FromFile($shot)
  try {
    $crop = $full.Clone((New-Object System.Drawing.Rectangle 0, 0, $Size, $Size),
      [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null
    $crop.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
    $crop.Dispose()
  } finally { $full.Dispose() }
}

function Get-DibBytes([string]$Png) {
  # 32-bit BGRA DIB (bottom-up) + empty AND mask: the classic icon entry format for small sizes.
  $bmp = [System.Drawing.Bitmap]::FromFile($Png)
  try {
    $w = $bmp.Width; $h = $bmp.Height
    $ms = New-Object IO.MemoryStream
    $bw = New-Object IO.BinaryWriter $ms
    $maskStride = [int]([Math]::Ceiling($w / 32.0) * 4)
    $bw.Write([int]40); $bw.Write([int]$w); $bw.Write([int]($h * 2)); $bw.Write([int16]1); $bw.Write([int16]32)
    $bw.Write([int]0); $bw.Write([int]($w * $h * 4 + $maskStride * $h)); $bw.Write([int]0); $bw.Write([int]0)
    $bw.Write([int]0); $bw.Write([int]0)
    for ($y = $h - 1; $y -ge 0; $y--) {
      for ($x = 0; $x -lt $w; $x++) {
        $c = $bmp.GetPixel($x, $y)
        $bw.Write([byte]$c.B); $bw.Write([byte]$c.G); $bw.Write([byte]$c.R); $bw.Write([byte]$c.A)
      }
    }
    $bw.Write((New-Object byte[] ($maskStride * $h)))
    $bw.Flush()
    # The comma keeps PowerShell from unrolling the byte array into the pipeline.
    return , $ms.ToArray()
  } finally { $bmp.Dispose() }
}

function Write-Ico([string[]]$Pngs, [string]$Out) {
  # The classic layout: DIB entries up to 64 px, only the 256 px entry PNG-compressed.
  $entries = foreach ($png in $Pngs) {
    $img = [System.Drawing.Image]::FromFile($png); $size = $img.Width; $img.Dispose()
    [byte[]]$data = if ($size -lt 256) { Get-DibBytes $png } else { [IO.File]::ReadAllBytes($png) }
    [pscustomobject]@{ Size = $size; Data = $data }
  }
  $ms = New-Object IO.MemoryStream
  $bw = New-Object IO.BinaryWriter $ms
  $bw.Write([int16]0); $bw.Write([int16]1); $bw.Write([int16]$entries.Count)
  $offset = 6 + 16 * $entries.Count
  foreach ($e in $entries) {
    $dim = if ($e.Size -ge 256) { 0 } else { $e.Size }
    $bw.Write([byte]$dim); $bw.Write([byte]$dim); $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([int16]1); $bw.Write([int16]32); $bw.Write([int]$e.Data.Length); $bw.Write([int]$offset)
    $offset += $e.Data.Length
  }
  foreach ($e in $entries) { $bw.Write([byte[]]$e.Data) }
  $bw.Flush()
  [IO.File]::WriteAllBytes($Out, $ms.ToArray())
}

# --- Android: adaptive layers per density (108 dp), monochrome, splash icon -----------------------
$densities = [ordered]@{ mdpi = 1.0; hdpi = 1.5; xhdpi = 2.0; xxhdpi = 3.0; xxxhdpi = 4.0 }
$fg = Get-Source 'icon_adaptive_foreground.svg'
$bg = Get-Source 'icon_adaptive_background.svg'
$mono = Get-Source 'icon_monochrome.svg'
foreach ($d in $densities.GetEnumerator()) {
  $px = [int](108 * $d.Value)
  $dir = Join-Path $res "mipmap-$($d.Key)"
  ConvertTo-Png $fg $px (Join-Path $dir 'ic_launcher_foreground.png')
  ConvertTo-Png $bg $px (Join-Path $dir 'ic_launcher_background.png')
  ConvertTo-Png $mono $px (Join-Path $dir 'ic_launcher_monochrome.png')
  Remove-Item (Join-Path $dir 'ic_launcher.png') -ErrorAction SilentlyContinue  # old Flutter icon
}

# --- Windows .ico --------------------------------------------------------------------------------
$tile = Get-Source 'icon_windows_tile.svg'
$smallSource = Join-Path $brand 'icon_windows_small.svg'
$small = if (Test-Path $smallSource) { (Resolve-Path $smallSource).Path } else { $tile }
$pngs = foreach ($size in 16, 20, 24, 32, 40, 48, 64, 256) {
  $out = Join-Path $work "win_$size.png"
  ConvertTo-Png $(if ($size -le 32) { $small } else { $tile }) $size $out
  $out
}
Write-Ico $pngs $ico

# --- In-app icon (header): resolution-aware Flutter asset, 48 logical px ------------------------
$assets = Join-Path $root 'apps/client/assets/brand'
$full = Get-Source 'icon_full.svg'
ConvertTo-Png $full 48 (Join-Path $assets 'app_icon.png')
ConvertTo-Png $full 96 (Join-Path $assets '2.0x/app_icon.png')
ConvertTo-Png $full 144 (Join-Path $assets '3.0x/app_icon.png')

# --- Store icon: Play wants a full-bleed 512 px square (it applies its own mask) -----------------
$storeBg = Join-Path $work 'store_bg.png'
$storeFg = Join-Path $work 'store_fg.png'
ConvertTo-Png $bg 512 $storeBg
ConvertTo-Png $fg 512 $storeFg
$base = [System.Drawing.Bitmap]::FromFile($storeBg)
$layer = [System.Drawing.Bitmap]::FromFile($storeFg)
try {
  $store = New-Object System.Drawing.Bitmap 512, 512, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($store)
  $g.DrawImage($base, 0, 0, 512, 512)
  $g.DrawImage($layer, 0, 0, 512, 512)
  $g.Dispose()
  $storeOut = Join-Path $brand 'store\play-icon-512.png'
  New-Item -ItemType Directory -Force -Path (Split-Path $storeOut) | Out-Null
  $store.Save($storeOut, [System.Drawing.Imaging.ImageFormat]::Png)
  $store.Dispose()
} finally { $base.Dispose(); $layer.Dispose() }
Write-Host "Icons written: $res (mipmap-*, drawable-*), $ico, docs\brand\store\play-icon-512.png"
