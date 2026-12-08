# Platform notes

Copied from MASTER_PROMPT §7 and kept current. Add the date when you verify or change a rule.

## Support matrix (user rule 10; verified 2026-12-08)

Flutter 3.50 supports Android API 24 to 37, iOS 15 to 27, Windows 10 and 11 (x64, Arm64) and
macOS 12 to 27 (Intel ends with macOS 26). Source: https://docs.flutter.dev/reference/supported-platforms

| Platform | We support | Notes |
|---|---|---|
| Android | 8.0 (API 26) to 17 (API 37); phones and tablets; arm64-v8a, armeabi-v7a, x86_64 | minSdk 26 per MASTER_PROMPT; Flutter would allow 24 if the user ever wants Android 7 |
| Windows | 10 22H2 and 11, x64 | Arm64 later (needs the `aarch64-pc-windows-msvc` Rust target) |
| macOS (later) | 12 Monterey to newest | Apple Silicon first; Intel only while Flutter supports it |
| iOS (later) | 15 to newest | Covers iPhone 6s/SE and newer |

Store and platform standards we follow from the start (so publishing never needs a rewrite):
- Android: adaptive + monochrome (themed) launcher icon; Android 12+ splash API; edge-to-edge
  (enforced at targetSdk 35+); predictive back (`enableOnBackInvokedCallback`); 16 KB page-aligned
  native libraries (required by Play for targetSdk 35+ apps since 2025-11-01; the Rust library is
  linked with the NDK 28 clang through the build hook); no `com.example` ids.
- Windows: PerMonitorV2 DPI manifest; version resource (product, publisher, version); multi-size
  `.ico`; MSVC runtime shipped app-local (ADR-0012); code signing at release (P15).
- Accessibility everywhere: text scaling, screen-reader labels, 4.5:1 contrast, reduce-motion.

## Android

- targetSdk **36** (Google Play requirement since 31 August 2026), minSdk **26**. Prepare for
  targetSdk 37: local-network access is blocked by default there and needs the
  `ACCESS_LOCAL_NETWORK` runtime permission (mDNS, NSD and local sockets included).
- Verified 2026-12-08:
  - Play: new apps and updates must target API 36+ (an extension to 1 Nov 2026 was available);
    existing apps must target 35+ to stay visible to new users on newer Android versions.
    Source: https://developer.android.com/google/play/requirements/target-sdk
  - Android 17 local network protection: enforced for targetSdk 37+; permission
    `ACCESS_LOCAL_NETWORK` (runtime); apps targeting < 37 get an implicit grant. IPs obtained through
    `NsdManager#resolveService` do not need the permission. Denied TCP connects usually time out.
    Test toggle: `adb shell am compat disable RESTRICT_LOCAL_NETWORK <package>`.
    Source: https://developer.android.com/privacy-and-security/local-network-permission
  - The SDK repository already ships `platforms;android-37.x` (Android 17) and `build-tools;37.0.0`;
    we compile and target 36 for now. Installed: `platforms/android-36`, `build-tools/36.0.0`
    (AGP 9.3.1 default; 36.1.0 also present), `ndk/28.2.13676358` (= `flutter.ndkVersion`),
    `platform-tools` 37.0.3.
  - cmdline-tools 24 replaced `sdkmanager` with the Android CLI (`android.exe`; package names use
    slashes: `android --no-metrics sdk install ndk/28.2.13676358`). Flutter's Gradle plugin still
    calls the deprecated `sdkmanager` wrapper and cannot auto-install the NDK, so pre-install it.
- MediaProjection: consent per session; the consent result is single-use; one `createVirtualDisplay`
  per projection; foreground service type `mediaProjection` plus `FOREGROUND_SERVICE_MEDIA_PROJECTION`;
  projection stops when the device locks (15 QPR1+); a status-bar chip shows that sharing is on.
- AccessibilityService: show a prominent in-app disclosure and get consent before sending the user to
  Settings; never set `isAccessibilityTool=true`; detect Android 17 Advanced Protection Mode and fall
  back to view-only with an explanation.
- Discovery: hold a `WifiManager.MulticastLock` (with `CHANGE_WIFI_MULTICAST_STATE`) for UDP
  multicast; NSD through `bonsoir`. `setu_android` declares that permission (normal, granted at
  install, no prompt) since step 0.8 and reports `lanDiscovery` when Wi-Fi, `WifiManager` and the
  permission are present.
- Capability probes (`setu_android`, step 0.8): MediaProjection = the system service exists;
  remote input = our own package declares an `AccessibilityService` (queried with `setPackage`, so
  no package-visibility `<queries>` entry is needed). No probe prompts or starts anything.
- Clipboard reads are limited to the focused app or the default IME (Android 10+).
- Distribution: Android developer verification also covers sideloaded apps (global rollout from
  2027), so register the package name early.

## Windows

- PerMonitorV2 DPI manifest (the Flutter runner template already declares it). `SendInput` is subject
  to UIPI, so elevated windows and UAC need the SYSTEM host engine (MASTER_PROMPT §6.6). SendSAS
  requires a service or uiAccess.
- The installer adds inbound firewall rules (LAN port, mDNS) for the Private profile; warn the user
  when the network is set to Public.
- A virtual microphone needs a virtual audio driver. Shipping our own kernel driver needs an EV
  certificate and Microsoft attestation signing (later, optional).
- Unsigned builds trigger SmartScreen warnings; Microsoft Artifact Signing for individuals is limited
  to the US and Canada.
- Capability probes (`setu_windows`, step 0.8): screen capture = DXGI Desktop Duplication (an
  output attached to the desktop exposes `IDXGIOutput1`); remote input = the process runs on the
  interactive window station (`WSF_VISIBLE`; a LocalSystem service in session 0 reports false and
  needs the P12 host engine); displays = `GetSystemMetrics(SM_CMONITORS)`; discovery = an adapter
  other than loopback/tunnel without `IP_ADAPTER_NO_MULTICAST`. Links only system libraries
  (`dxgi`, `iphlpapi`). C++ in plugins builds with `/W4 /WX` and without exceptions
  (`apply_standard_settings`); `winsock2.h` must precede `windows.h`, so Win32 networking code
  lives in its own translation unit, away from the Flutter headers.

### Windows development machine (verified 2026-12-08)

- Flutter Windows builds need Visual Studio 2022 (or Build Tools) with the "Desktop development with
  C++" workload. Rust's MSVC target needs the same linker.
- Flutter plugins on Windows need symlink support: enable **Developer Mode** (Settings → System →
  For developers), otherwise `flutter pub get` fails once the app depends on a plugin.
- Long paths (`LongPathsEnabled`) are off by default; keep build paths short or enable them.
- `tools/bootstrap-admin.ps1` does all three (needs an elevated PowerShell).

## Future platforms (design for them now)

- macOS: ScreenCaptureKit + CGEvent; Screen Recording and Accessibility permissions; recurring
  screen-recording re-approval prompts.
- Linux: X11 (XShm/XTest) first; Wayland through xdg-desktop-portal ScreenCast + RemoteDesktop (user
  consent, restore tokens) and libei for input.
- iOS: controller plus view-only host through a ReplayKit Broadcast Upload Extension (50 MB memory
  limit, so use hardware H.264 and downscale); no remote input.
- Browser viewer: plain browser WebRTC can reuse the same signaling (controller only).
