# MEMORY — keep ≤ 100 lines; rewrite, don't append
Updated: 2026-12-08 · Phase P00 · next Step 0.8 (after session P00-S2)

## Current state
- P00 steps 0.1–0.7 (+0.7b user requests) done. Branch `main`, remote `origin` =
  https://github.com/iamasik/NearViewer.git (push after every session commit; never secrets).
- Brand **NearViewer** (placeholder, may change; domain nearviewer.com planned), codename Setu.
  All brand values + the files using them: docs/BRAND.md. App id `com.nearviewer.app`, exe
  `nearviewer.exe`. Internal names stay `setu_*` / `SETU_*`.
- Client `apps/client` (Flutter package `setu`): English-only UI (ADR-0014); home in the Figma design
  language: realistic icon header, "This PC/phone" card with the Rust core status + greeting, "Nearby
  on Wi-Fi" empty state with a 3-pulse radar that rests; reduce-motion honoured. 7 widget tests.
- Rust core: `native/rust/setu_core` (greet, core_version; 3 tests) bridged by flutter_rust_bridge
  2.13.0 through Native Assets: `packages/setu_core` (pure Dart, `hook/build.dart`, generated code in
  `lib/src/rust/`, API `SetuCore`/`RustSetuCore`). Runs on Windows (`setu_core.dll` 369 KB) and
  Android (`libsetu_core.so` 394–594 KB, 16 KB aligned).
- Windows bundle ships msvcp140/vcruntime140/vcruntime140_1 app-locally (ADR-0012).
- Icons: Figma direction A "N Bridge" (monitor + phone form an N, light beam = bridge). Sources in
  docs/brand/*.svg → `tools/brand/render-icons.ps1` (Chrome headless) → Android adaptive +
  monochrome mipmaps, Windows .ico, Play 512, in-app `assets/brand/app_icon.png` (1x/2x/3x).
  Launch screens use the vector glyph `drawable/splash_glyph.xml` (pre-12 layer-list, 12+ splash).
- Figma file "App interface" (fileKey 9RdFyHw6X8ryok2o80GFhC): Foundations (icon directions 19:488,
  colour 6:412, type/motion 7:412, components 8:412), Android page 3:2, Windows page 3:3, prototype
  flows. Exports in docs/design/. User picks the icon direction (A applied).
- Server `server/signaling`: `GET /health`, 10 vitest tests (unchanged this session).
- CI written (Dart, Rust, Android, Windows, server, Docker); never run yet (first push pending).
- Screenshots: docs/screenshots/ via `tools/screenshot.ps1 -Windows|-Android -Name <name>`.

## User rules (2026-12-08; AGENTS.md rules 9–11 + session rules)
- Session start: Bengali plan with steps, time estimates, and what the user will see. Session end:
  Bengali summary of finished steps, screenshots, next session, what remains, user to-dos.
- Self-contained installs (no drivers/runtimes/other apps); follow each OS's current store and coding
  standards; support Android 8–17, Windows 10 22H2/11, later macOS 12+ / iOS 15+ (mid to newest).
- Design first in Figma; no "AI slop" (no em dashes in UI/design copy, no generic AI gradients);
  realistic, story-telling icons; colour psychology; polished one-shot animations.
- Fewer agents (credits; the PC is slow: i5-6200U 2C/4T, 12 GB): run heavy builds one at a time.
- Product goal: smoother than TeamViewer/AnyDesk; quality modes Auto (default), HD, Medium, Low
  with fast switches via RTCRtpSender.setParameters (MASTER_PROMPT §6.1, §6.7).

## Key decisions (docs/DECISIONS.md)
- ADR-0001 stack · 0002 one pub workspace + npm server · 0003 toolchain in E:\DevTools · 0004
  `package:material_ui` · 0005 client deps · 0006 server runs .ts on Node 26 · 0007 pure Dart platform
  interface · 0008 SHA-pinned CI · 0009 SDK 36/minSdk 26 · 0010 dev telemetry off.
- ADR-0011 brand/codename split · 0012 app-local MSVC runtime · 0013 FRB 2.13 via Native Assets
  (Cargokit = fallback) · 0014 English-only UI, Figma tokens (`NvColors`), platform fonts only.

## Gotchas / never repeat
- Every PowerShell call is a fresh shell: start with `. .\tools\dev-env.ps1;`.
- System Node is 22; Node 26 only via dev-env. Never print env vars (secret-looking ones exist).
- Repo path has a space; the user profile too (`C:\Users\DH Asik`): `[IO.Path]::GetTempPath()` returns
  the long path, so quote paths passed to native tools (Chrome, cmd).
- Bash tool: backslash escapes inside heredocs get mangled (`\0`, `\a`, `\b` → control chars). For
  text with backslashes use the Write/Edit tools.
- Windows PowerShell 5.1: `$PSScriptRoot` is empty inside param() defaults; `return $bytes` unrolls
  arrays (use `return , $bytes`); Start-Process does not quote array args.
- native_toolchain_rust: rust-toolchain.toml needs an exact channel and must list every target the
  hook builds (Linux x64 for CI `flutter test`). First Android build ~18 min here (3 targets).
- Android CLI (cmdline-tools 24): `android.exe --no-metrics sdk install <slash/names>`; AVDs created by
  hand in E:\DevTools\avd (set `ANDROID_AVD_HOME`). Emulator works with WHPX.
- Flutter's Gradle plugin cannot auto-install the NDK → pre-install `flutter.ndkVersion` (28.2).
- .NET `System.Drawing.Icon` cannot read PNG ICO entries: keep DIB below 256 px.
- Commit messages: write to a file and `git commit -F <file>`.
- Docker Desktop is normally stopped; start it only when needed. Kotlin creates `android/.kotlin/`.
- Debug APKs are huge (Vulkan validation layer, JIT): judge size only on release split APKs.

## Versions & environment (verified 2026-12-08)
- Flutter 3.50.2 (Dart 3.14.2) · AGP 9.3.1 · Kotlin 2.4.20 · Gradle 9.5.0 · JDK Temurin 21.0.13.1
- Android: platform 36, build-tools 36.1.0, NDK 28.2.13676358, platform-tools 37.0.3, emulator
  37.3.10, image `system-images/android-36/google_apis_ps16k/x86_64`
- Rust 1.100.1 (+ Android ×3, windows-msvc, linux-gnu targets) · flutter_rust_bridge(_codegen) 2.13.0
  (2.14 in beta) · flutter_rust_bridge_hooks 2.13.0 · native_toolchain_rust 1.1.2 · hooks 2.2.0
- Node 26.14.0 · VS Build Tools 2022 17.14 (Windows SDK 10.0.26100)
- Dart deps: flutter_riverpod 3.5.0, go_router 18.2.0, material_ui 1.12.0, intl 0.20.3,
  plugin_platform_interface 2.1.8, flutter_lints 6.0.0, test 1.32.0
- Later: flutter_webrtc 1.7.0, bonsoir 7.1.6, pigeon 30.0.4, firebase_auth 7.1.0,
  flutter_secure_storage 11.2.0, shared_preferences 2.5.6, path_provider 2.1.6
- Server: fastify 5.12.8, zod 4.6.7, typescript 7.0.2, vitest 5.1.2; later @fastify/websocket 11.3.8
- Crates (later): opaque-ke 4.0.1, ed25519-dalek 3.0.0, argon2 0.6.0, windows-service 0.8.1
- Flutter 3.50 supports Android API 24–37, iOS 15–27, Windows 10/11, macOS 12–27.
- Play: targetSdk 36; 16 KB page support required for 64-bit native libs.
- Dev PC: Windows 10 Pro 22H2, i5-6200U, 12 GB, Developer Mode on, long paths on, WHPX on.

## Next step
- 0.8: `packages/setu_windows` (C++) + `packages/setu_android` (Kotlin) federated plugins with Pigeon
  30.0.4 (ADR), registered via `dartPluginClass`; home footer counts real capability flags.
- Then 0.9: CI green on GitHub, P0 checklist, backup → ask before P01.
