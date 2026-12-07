#Requires -Version 5.1
<#
.SYNOPSIS
  Installs the Setu development toolchain on Windows without admin rights. Safe to re-run.

.DESCRIPTION
  Installs into -ToolsRoot (default E:\DevTools; the path must not contain spaces):
    flutter\                 Flutter SDK (stable, pinned below)
    jdk-21\                  Eclipse Temurin JDK 21 (Gradle / Android builds)
    android-sdk\             Android SDK: cmdline-tools, platform-tools, platform, build-tools
    node-v26.x-win-x64\      Portable Node.js 26 LTS for the server (not put on PATH; see tools/dev-env.ps1)
    rustup\  cargo\          Rust toolchain through rustup
    pub-cache\               Dart/Flutter package cache (keeps spaces out of plugin build paths)
  Then it stores user environment variables (JAVA_HOME, ANDROID_HOME, PUB_CACHE, CARGO_HOME,
  RUSTUP_HOME) and appends the tool folders to the user PATH, unless -NoUserEnv is given.
  The previous user PATH is backed up to <ToolsRoot>\_backup\ first.

  Steps that need admin rights (Developer Mode, long paths, Visual Studio Build Tools) are in
  tools/bootstrap-admin.ps1.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\bootstrap.ps1
#>
[CmdletBinding()]
param(
  [string]$ToolsRoot = 'E:\DevTools',
  [switch]$NoUserEnv,
  [switch]$SkipRust,
  [switch]$SkipAndroid
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

if ($ToolsRoot -match '\s') { throw "ToolsRoot must not contain spaces: $ToolsRoot" }

# Pinned versions, verified 2026-12-08. Change them together with memory/MEMORY.md.
$Pins = [ordered]@{
  FlutterVersion   = '3.50.2'
  FlutterUrl       = 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.50.2-stable.zip'
  FlutterSha256    = '66e36808bef44e7eea605e13cb18e809ff6529d4fbda8bb330a0a1e6603775e8'
  JdkUrl           = 'https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jdk_x64_windows_hotspot_21.0.13.1_2.zip'
  JdkSha256        = 'bbebea1469996b276683c9299c227b294f85c847039c82633218186a4ad4fbf2'
  CmdlineToolsUrl  = 'https://dl.google.com/android/repository/commandlinetools-win-17093898_latest.zip'
  CmdlineToolsSha1 = '967ec3b35648fec8bb5720e2745b04073767a1ce'
  # Package names use the Android CLI syntax (slashes), not the old sdkmanager syntax (semicolons).
  # The NDK must match flutter.ndkVersion of the pinned Flutter: Flutter's Gradle plugin cannot
  # auto-install it through the deprecated sdkmanager wrapper (it splits "ndk;<version>").
  # build-tools 36.0.0 is the default of AGP 9.3.1 (the Flutter 3.50.2 template).
  AndroidPackages  = @('platform-tools', 'platforms/android-36', 'build-tools/36.0.0', 'ndk/28.2.13676358')
  NodeVersion      = '26.14.0'
  NodeSha256       = '3a86e25cddbf8d669289f91130c59ba6b0d4a0f4726a5a1d85f26ea50806920c'
  RustToolchain    = '1.100.1'
}

function Write-Step([string]$Message) { Write-Host "==> $Message" }

function Get-VerifiedFile {
  param([string]$Url, [string]$Path, [string]$Algorithm, [string]$Hash)
  if (Test-Path $Path) {
    if ((Get-FileHash -Algorithm $Algorithm -Path $Path).Hash -ieq $Hash) { return }
    Remove-Item $Path -Force
  }
  Write-Step "Downloading $Url"
  & curl.exe --fail --location --retry 3 --silent --show-error --output $Path $Url
  if ($LASTEXITCODE -ne 0) { throw "Download failed: $Url" }
  $actual = (Get-FileHash -Algorithm $Algorithm -Path $Path).Hash
  if ($actual -ine $Hash) {
    Remove-Item $Path -Force
    throw "Checksum mismatch for $Url (expected $Hash, got $actual)"
  }
}

function Expand-ZipTo {
  param([string]$Zip, [string]$Destination)
  New-Item -ItemType Directory -Force -Path $Destination | Out-Null
  & "$env:SystemRoot\System32\tar.exe" -xf $Zip -C $Destination
  if ($LASTEXITCODE -ne 0) { throw "Extraction failed: $Zip" }
}

function Expand-SingleFolderZip {
  # Extracts a zip whose content is one top-level folder and renames that folder to $Target.
  param([string]$Zip, [string]$Target)
  $tmp = "$Target._tmp"
  if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
  Expand-ZipTo -Zip $Zip -Destination $tmp
  $inner = @(Get-ChildItem -Path $tmp -Directory)
  if ($inner.Count -ne 1) { throw "Unexpected layout in $Zip" }
  New-Item -ItemType Directory -Force -Path (Split-Path $Target -Parent) | Out-Null
  Move-Item -Path $inner[0].FullName -Destination $Target
  Remove-Item $tmp -Recurse -Force
}

function Invoke-Native {
  param([string]$FilePath, [string[]]$Arguments)
  & $FilePath @Arguments
  if ($LASTEXITCODE -ne 0) { throw "Command failed ($LASTEXITCODE): $FilePath $($Arguments -join ' ')" }
}

$downloads = Join-Path $ToolsRoot '_downloads'
New-Item -ItemType Directory -Force -Path $downloads | Out-Null

$flutterRoot = Join-Path $ToolsRoot 'flutter'
$jdkHome = Join-Path $ToolsRoot 'jdk-21'
$sdkRoot = Join-Path $ToolsRoot 'android-sdk'
$nodeDir = Join-Path $ToolsRoot "node-v$($Pins.NodeVersion)-win-x64"
$pubCache = Join-Path $ToolsRoot 'pub-cache'
$rustupHome = Join-Path $ToolsRoot 'rustup'
$cargoHome = Join-Path $ToolsRoot 'cargo'

# --- Node.js 26 LTS (portable) -------------------------------------------------------------
if (-not (Test-Path "$nodeDir\node.exe")) {
  $zip = Join-Path $downloads "node-v$($Pins.NodeVersion)-win-x64.zip"
  Get-VerifiedFile -Url "https://nodejs.org/dist/v$($Pins.NodeVersion)/node-v$($Pins.NodeVersion)-win-x64.zip" `
    -Path $zip -Algorithm SHA256 -Hash $Pins.NodeSha256
  Write-Step 'Extracting Node.js'
  Expand-ZipTo -Zip $zip -Destination $ToolsRoot
}
Write-Step "Node.js: $(& "$nodeDir\node.exe" --version)"

# --- JDK 21 --------------------------------------------------------------------------------
if (-not $SkipAndroid -and -not (Test-Path "$jdkHome\bin\java.exe")) {
  $zip = Join-Path $downloads 'temurin-jdk-21.zip'
  Get-VerifiedFile -Url $Pins.JdkUrl -Path $zip -Algorithm SHA256 -Hash $Pins.JdkSha256
  Write-Step 'Extracting JDK 21'
  Expand-SingleFolderZip -Zip $zip -Target $jdkHome
}

# --- Flutter SDK ---------------------------------------------------------------------------
if (-not (Test-Path "$flutterRoot\bin\flutter.bat")) {
  $zip = Join-Path $downloads "flutter_windows_$($Pins.FlutterVersion)-stable.zip"
  Get-VerifiedFile -Url $Pins.FlutterUrl -Path $zip -Algorithm SHA256 -Hash $Pins.FlutterSha256
  Write-Step 'Extracting Flutter SDK (takes a few minutes)'
  Expand-ZipTo -Zip $zip -Destination $ToolsRoot
}

# --- Android SDK ---------------------------------------------------------------------------
# cmdline-tools 17093898+ ship the new Android CLI (android.exe); sdkmanager.bat is a deprecated
# wrapper around it. The CLI accepts the SDK terms itself and collects usage metrics unless every
# call passes --no-metrics.
$androidCli = Join-Path $sdkRoot 'cmdline-tools\latest\bin\android.exe'
if (-not $SkipAndroid) {
  if (-not (Test-Path $androidCli)) {
    $zip = Join-Path $downloads 'android-cmdline-tools.zip'
    Get-VerifiedFile -Url $Pins.CmdlineToolsUrl -Path $zip -Algorithm SHA1 -Hash $Pins.CmdlineToolsSha1
    Write-Step 'Extracting Android command-line tools'
    Expand-SingleFolderZip -Zip $zip -Target (Join-Path $sdkRoot 'cmdline-tools\latest')
  }
  $env:JAVA_HOME = $jdkHome
  $env:ANDROID_HOME = $sdkRoot
  Write-Step "Installing Android SDK packages: $($Pins.AndroidPackages -join ', ')"
  Invoke-Native $androidCli (@('--no-metrics', "--sdk=$sdkRoot", 'sdk', 'install') + $Pins.AndroidPackages)
}

# --- Rust ----------------------------------------------------------------------------------
if (-not $SkipRust) {
  $env:RUSTUP_HOME = $rustupHome
  $env:CARGO_HOME = $cargoHome
  if (-not (Test-Path "$cargoHome\bin\rustup.exe")) {
    $init = Join-Path $downloads 'rustup-init.exe'
    $initUrl = 'https://static.rust-lang.org/rustup/dist/x86_64-pc-windows-msvc/rustup-init.exe'
    $initSha = ((& curl.exe --fail --location --silent --show-error "$initUrl.sha256") -split '\s+')[0]
    if (-not $initSha) { throw 'Could not read the rustup-init checksum' }
    Get-VerifiedFile -Url $initUrl -Path $init -Algorithm SHA256 -Hash $initSha
    Write-Step "Installing Rust $($Pins.RustToolchain) (MSVC host; linking needs VS Build Tools)"
    Invoke-Native $init @('-y', '--no-modify-path', '--profile', 'minimal',
      '--default-toolchain', $Pins.RustToolchain, '--component', 'rustfmt', '--component', 'clippy')
  }
  Write-Step "Rust: $(& "$cargoHome\bin\rustc.exe" --version)"
}

# --- Environment ---------------------------------------------------------------------------
$env:PUB_CACHE = $pubCache
New-Item -ItemType Directory -Force -Path $pubCache | Out-Null
$pathEntries = @(
  (Join-Path $flutterRoot 'bin'),
  (Join-Path $pubCache 'bin'),
  (Join-Path $jdkHome 'bin'),
  (Join-Path $sdkRoot 'platform-tools'),
  (Join-Path $sdkRoot 'cmdline-tools\latest\bin'),
  (Join-Path $cargoHome 'bin')
)
$env:Path = (($pathEntries + ($env:Path -split ';')) | Where-Object { $_ } | Select-Object -Unique) -join ';'

if (-not $NoUserEnv) {
  Write-Step 'Saving user environment variables'
  $backupDir = Join-Path $ToolsRoot '_backup'
  New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
  $envKey = Get-Item 'HKCU:\Environment'
  $rawPath = $envKey.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
  $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
  Set-Content -Path (Join-Path $backupDir "user-path-$stamp.txt") -Value $rawPath -Encoding utf8

  $vars = [ordered]@{ PUB_CACHE = $pubCache }
  if (-not $SkipAndroid) { $vars.JAVA_HOME = $jdkHome; $vars.ANDROID_HOME = $sdkRoot }
  if (-not $SkipRust) { $vars.RUSTUP_HOME = $rustupHome; $vars.CARGO_HOME = $cargoHome }
  foreach ($name in $vars.Keys) { [Environment]::SetEnvironmentVariable($name, $vars[$name], 'User') }

  $parts = @($rawPath -split ';' | Where-Object { $_ })
  $added = $false
  foreach ($entry in $pathEntries) {
    if ($parts -notcontains $entry) { $parts += $entry; $added = $true }
  }
  if ($added) {
    Set-ItemProperty -Path 'HKCU:\Environment' -Name 'Path' -Value ($parts -join ';') -Type ExpandString
    # A SetEnvironmentVariable round-trip broadcasts WM_SETTINGCHANGE so new processes see the change.
    [Environment]::SetEnvironmentVariable('SETU_BOOTSTRAP_TMP', '1', 'User')
    [Environment]::SetEnvironmentVariable('SETU_BOOTSTRAP_TMP', $null, 'User')
  }
}

# --- Flutter configuration -----------------------------------------------------------------
$flutter = Join-Path $flutterRoot 'bin\flutter.bat'
$dart = Join-Path $flutterRoot 'bin\dart.bat'
Write-Step 'Configuring Flutter (analytics off, JDK and Android SDK paths)'
& $flutter --disable-analytics
if ($LASTEXITCODE -ne 0) { Invoke-Native $flutter @('config', '--no-analytics') }
& $dart --disable-analytics
if ($LASTEXITCODE -ne 0) { Write-Warning 'dart --disable-analytics failed; run it manually.' }
if (-not $SkipAndroid) { Invoke-Native $flutter @('config', '--jdk-dir', $jdkHome, '--android-sdk', $sdkRoot) }
Invoke-Native $flutter @('--version')
& $flutter doctor -v

Write-Step 'Done. Open a new terminal (or restart VS Code) so the new PATH is picked up.'
Write-Step 'Admin-only steps: run tools\bootstrap-admin.ps1 from an elevated PowerShell.'
