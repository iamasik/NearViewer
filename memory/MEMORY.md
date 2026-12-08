# MEMORY — keep ≤ 100 lines; rewrite, don't append
Updated: 2026-12-08 · Phase P00 (0.9 open) → fast track FT1 next (after session P00-S3)

## Current state
- P00 steps 0.1–0.8 (+0.7b) done; 0.9 (CI green, backup) is folded into FT1. Branch `main` tracks
  `origin/main` = https://github.com/iamasik/NearViewer.git (push after every session; never secrets).
- **User priority (2026-12-08): fast track FT1–FT6** in PROGRESS.md: phone controls a Windows PC on
  the LAN (FT2–FT4), unattended password (FT5), then from anywhere via Cloudflare (FT6). Plus "Start
  with Windows" (per-user Run entry at sign-in now; pre-sign-in service = P12 later) and local
  installers in `installers/` (gitignored except README). ADR-0016, MASTER_PROMPT §10.
- Brand **NearViewer** (placeholder; domain nearviewer.com planned), codename Setu. All brand values +
  files: docs/BRAND.md. App id `com.nearviewer.app`, exe `nearviewer.exe`. Internal names `setu_*`.
- Client `apps/client` (Flutter package `setu`): English-only UI (ADR-0014); home in the Figma design
  language: icon header, "This PC/phone" card (Rust core status, greeting, "Supports" capability
  chips), "Nearby on Wi-Fi" empty state with a resting radar; reduce motion honoured. 11 widget tests.
- Platform plugins (ADR-0015, Pigeon 30.0.4, generated code committed): `packages/setu_windows`
  (C++: DXGI duplication, interactive window station, SM_CMONITORS, multicast adapter) and
  `packages/setu_android` (Kotlin `setu.platform.android`: MediaProjection, own AccessibilityService,
  multicast lock; adds CHANGE_WIFI_MULTICAST_STATE). `implements: setu_platform_interface` +
  `dartPluginClass`; the app lists them in pubspec but never imports them. Dev PC: 4 features, 2
  displays; emulator: 2 features. 6 + 6 Dart tests (fake API + Pigeon channel round trip).
- `SetuCapabilities`: screenCapture, inputInjection, multiMonitor, lanDiscovery, systemAudioCapture,
  virtualMicrophone, clipboardSync, focusedTextFieldEvents, unattendedAccess + `displayCount`.
- Rust core: `native/rust/setu_core` (greet, core_version) via flutter_rust_bridge 2.13.0 Native
  Assets in `packages/setu_core` (API `SetuCore`/`RustSetuCore`). Windows `setu_core.dll` 369 KB;
  Android `.so` 394–594 KB, 16 KB aligned. Windows bundle ships the MSVC runtime (ADR-0012).
- Icons: Figma direction A "N Bridge"; sources docs/brand/*.svg → `tools/brand/render-icons.ps1`.
- Figma file "App interface" (fileKey 9RdFyHw6X8ryok2o80GFhC): Foundations (icon directions 19:488,
  colour 6:412, type/motion 7:412, components 8:412 incl. Capability chip 30:1124), Android page 3:2
  (Home 10:440), Windows page 3:3 (Home 16:440), flows. Exports in docs/design/.
- Server `server/signaling`: `GET /health`, 10 vitest tests. Stays for self-hosting; FT6 adds a
  Cloudflare Worker.
- CI: first run (2026-12-08) failed at "Rust toolchain (pinned)" in Dart + Rust jobs (suspect
  unquoted `--target $RUST_TARGETS`); server + Docker jobs green. Fix in FT1.

## User rules (2026-12-08; AGENTS.md rules 9–11 + session rules)
- Session start: Bengali plan with steps, time estimates, and what the user will see. Session end:
  Bengali summary of finished steps, screenshots, next session, what remains, user to-dos.
- Wants speed: a working phone→PC system within days. Keep installers in `installers/` fresh.
- Self-contained installs; follow each OS's store and coding standards; Android 8–17, Windows 10
  22H2/11, later macOS 12+ / iOS 15+.
- Design first in Figma; no "AI slop" (no em dashes in UI/design copy, no generic AI gradients);
  realistic icons; colour psychology; polished one-shot animations.
- Few agents (credits; PC is slow: i5-6200U 2C/4T, 12 GB): heavy builds one at a time.
- Product goal: smoother than TeamViewer/AnyDesk; quality modes Auto (default), HD, Medium, Low.

## Key decisions (docs/DECISIONS.md)
- ADR-0001 stack · 0002 pub workspace + npm server · 0003 toolchain in E:\DevTools · 0004
  `package:material_ui` · 0005 client deps · 0006 server on Node 26 · 0007 pure Dart platform
  interface · 0008 SHA-pinned CI · 0009 SDK 36/minSdk 26 · 0010 dev telemetry off.
- 0011 brand/codename · 0012 app-local MSVC runtime · 0013 FRB via Native Assets · 0014 English-only
  UI, Figma tokens (`NvColors`) · 0015 Pigeon plugins, no app-facing package · 0016 fast track;
  online mode = Cloudflare Workers + Durable Objects (WebSocket Hibernation) + Realtime TURN
  (Free: 100k requests/day incl. WS messages; TURN 1,000 GB/month free, then $0.05/GB).

## Gotchas / never repeat
- Every PowerShell call is a fresh shell: start with `. .\tools\dev-env.ps1;`. Avoid `Set-Location`
  in commands (it changes the session cwd); use Push-Location/Pop-Location.
- Claude Code sets `GIT_TERMINAL_PROMPT=0` + `GCM_INTERACTIVE=never`: if GCM loses the GitHub login,
  push once with both set to allow prompts (`$env:GCM_INTERACTIVE='auto'; $env:GIT_TERMINAL_PROMPT='1'`).
- System Node is 22; Node 26 only via dev-env. Never print env vars (secret-looking ones exist).
- Paths contain spaces (repo, `C:\Users\DH Asik`): quote them for native tools.
- `Set-Content -Encoding utf8` (PS 5.1) writes a BOM: use Edit/Write tools for repo files.
- Bash tool heredocs mangle backslash escapes: use Write/Edit for such text.
- PS 5.1: `$PSScriptRoot` empty in param() defaults; `return , $bytes`; Start-Process does not quote.
- native_toolchain_rust: exact channel + every target in rust-toolchain.toml. First Android build
  ~18 min; cached later builds ~2 min.
- Emulator: `$env:ANDROID_AVD_HOME='E:\DevTools\avd'; & "$env:ANDROID_HOME\emulator\emulator.exe"
  -avd nv_api36` (not on PATH); wait for `sys.boot_completed`; debug app needs ~20 s past splash.
- Desktop `dartPluginClass` registers only with `implements:` or a Flutter lower bound ≥ 2.11.
- Plugin C++ builds with /W4 /WX, no exceptions; winsock2.h must precede windows.h (own TU).
- Flutter's Gradle plugin cannot auto-install the NDK → pre-install 28.2. Kotlin makes `.kotlin/`.
- .NET `System.Drawing.Icon` cannot read PNG ICO entries: keep DIB below 256 px.
- Commit messages: write to a file and `git commit -F <file>`. Docker Desktop normally stopped.
- Debug APKs are huge: judge size only on release split APKs.

## Versions & environment (verified 2026-12-08)
- Flutter 3.50.2 (Dart 3.14.2) · AGP 9.3.1 · Kotlin 2.4.20 · Gradle 9.5.0 · JDK Temurin 21.0.13.1
- Android: platform 36, build-tools 36.1.0, NDK 28.2.13676358, platform-tools 37.0.3, emulator
  37.3.10, image `system-images/android-36/google_apis_ps16k/x86_64`
- Rust 1.100.1 · flutter_rust_bridge(_codegen/_hooks) 2.13.0 · native_toolchain_rust 1.1.2 · hooks 2.2.0
- Node 26.14.0 · VS Build Tools 2022 17.14 (Windows SDK 10.0.26100) · git 2.38.1 (GCM manager-core)
- Dart deps: flutter_riverpod 3.5.0, go_router 18.2.0, material_ui 1.12.0, intl 0.20.3,
  plugin_platform_interface 2.1.8, flutter_lints 6.0.0, test 1.32.0, pigeon 30.0.4 (dev)
- Later: flutter_webrtc 1.7.0, bonsoir 7.1.6, firebase_auth 7.1.0, flutter_secure_storage 11.2.0,
  shared_preferences 2.5.6, path_provider 2.1.6 (re-verify before adding)
- Server: fastify 5.12.8, zod 4.6.7, typescript 7.0.2, vitest 5.1.2; later @fastify/websocket 11.3.8
- Crates (later): opaque-ke 4.0.1, ed25519-dalek 3.0.0, argon2 0.6.0, windows-service 0.8.1
- Flutter 3.50 supports Android API 24–37, iOS 15–27, Windows 10/11, macOS 12–27.
- Dev PC: Windows 10 Pro 22H2, i5-6200U, 12 GB, 2 monitors, Developer Mode, long paths, WHPX.

## Next step
- FT1: fix CI (quote the rustup targets), CI green, P0 checklist, backup `memory/backups/P00_*`;
  Settings screen with "Start with Windows" (HKCU Run via setu_windows Pigeon, `--autostart` starts
  minimized); `tools/package.ps1` → release arm64 APK + Inno Setup installer (ADR) in `installers/`.
