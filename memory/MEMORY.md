# MEMORY — keep ≤ 100 lines; rewrite, don't append
Updated: 2026-12-08 · Phase P00 · next Step 0.7 (after session P00-S1)

## Current state
- P00 steps 0.1–0.6 done in one session (user asked for "all setup" in session 1). Branch `main`.
- Client `apps/client` (Flutter, package `setu`, applicationId `com.example.setu`): empty home screen
  (en/bn), footer = protocol version + capability count. Analyze clean, 4 widget tests green, Android
  debug APK builds. Windows build blocked: no Visual Studio Build Tools yet.
- Size baseline: release arm64 APK 15.7 MB (libflutter.so 11.1 MB + libapp.so 4.5 MB, stored
  uncompressed); budget 35 MB; WebRTC will add more (docs/TESTING.md).
- `packages/setu_protocol` (Envelope `{v,t,...fields}`, `kProtocolVersion = 1`) and
  `packages/setu_platform_interface` (`SetuPlatform`, `SetuCapabilities`, deny by default): 22 tests.
- `server/signaling`: `GET /health` → 200 `{"status":"ok"}` on Node 26 locally and in Docker
  (healthy, non-root). 10 vitest tests. No WebSocket yet.
- CI `.github/workflows/ci.yml` written and YAML-checked; never run (no GitHub remote yet).
- Not started: `native/rust/setu_core` + FRB (0.7), `setu_windows`/`setu_android` plugins (0.8).
- Open user items: run `tools/bootstrap-admin.ps1` (admin); confirm APP_NAME/ORG_ID; GitHub repo.

## Key decisions (docs/DECISIONS.md)
- ADR-0001 stack per MASTER_PROMPT §3. ADR-0002 one pub workspace (root `pubspec.yaml` lists
  `apps/client`, `packages/*`; one `pubspec.lock`; root `analysis_options.yaml`); server = own npm project.
- ADR-0003 toolchain pinned in `E:\DevTools` by `tools/bootstrap.ps1`; admin parts in `bootstrap-admin.ps1`.
- ADR-0004 Material = `package:material_ui` (Flutter ≥ 3.47 deprecates `package:flutter/material.dart`).
- ADR-0005 client deps: flutter_riverpod, go_router, material_ui, flutter_localizations + intl.
- ADR-0006 server runs `.ts` directly on Node 26 (type stripping, erasable syntax only, `.ts` imports),
  fastify + zod; env vars `SETU_HOST`, `SETU_PORT`, `SETU_LOG_LEVEL`; `.env` via `--env-file-if-exists`.
- ADR-0007 pure Dart platform interface on plugin_platform_interface. ADR-0008 CI with SHA-pinned actions.
- ADR-0009 compileSdk/targetSdk 36, minSdk 26, Gradle heap 4 GB. ADR-0010 dev-tool telemetry off.
- Defaults used without user confirmation (user was asleep, gave blanket setup permission):
  APP_NAME Setu, ORG_ID com.example.setu, placeholder server domain and Firebase.
- Draft protocol constants (PROTOCOL.md): LAN WS 47801/TCP, multicast 239.255.47.80:47802/UDP, mDNS `_setu._tcp`.

## Gotchas / never repeat
- Every PowerShell call is a fresh shell: start with `. .\tools\dev-env.ps1;`. User PATH changes need
  a VS Code restart to reach new sessions; dev-env works regardless.
- System Node is 22 (user PATH, other projects use it): never replace it; Node 26 only via dev-env.
- The user's environment contains secret-looking variables (e.g. one named `MyPass`): never print env.
- Repo path has a space ("Remote Control"): quote paths; watch native build tools (cargokit, CMake).
- PowerShell → `.bat`: cmd splits `a;b` at `;`. cmdline-tools 24 = new Android CLI (`android.exe`);
  `sdkmanager.bat` is a deprecated wrapper. Use `android.exe --no-metrics sdk install ndk/28.2.13676358`
  (slash names). The CLI collects metrics unless `--no-metrics` is passed.
- Flutter's Gradle plugin cannot auto-install the NDK with cmdline-tools 24 → pre-install the version
  in `flutter.ndkVersion` (28.2.13676358 for Flutter 3.50.2) whenever Flutter is upgraded.
- Developer Mode OFF → Flutter plugins break `flutter pub get` on Windows (symlinks). Until the admin
  script ran, the app may depend on pure Dart packages only.
- Dart 3.14 writes `pubspec.lock` as JSON (normal). `test` is capped at 1.32.0 by flutter_test.
- gen-l10n writes `apps/client/lib/l10n/generated/` on every `flutter pub get` (gitignored; uses
  material_ui delegates). Format width is the default 80.
- Commit messages: write to a file and `git commit -F <file>` (PowerShell mangles `-F -` / here-strings).
- Auto mode refused running a downloaded `actionlint.exe`; `docker run rhysd/actionlint` hung pulling.
  YAML was checked with PyYAML instead (run python without `-I`; PyYAML is in user site-packages).
- Docker Desktop is normally stopped; start it only when needed and stop it afterwards.
- Kotlin 2.x creates `android/.kotlin/` (gitignored).

## Versions & environment (verified 2026-12-08)
- Flutter 3.50.2 (Dart 3.14.2, DevTools 2.61.0) · AGP 9.3.1 · Kotlin 2.4.20 · Gradle 9.5.0
- JDK Temurin 21.0.13.1 · Android: platform 36, build-tools 36.1.0, NDK 28.2.13676358,
  platform-tools 37.0.3, cmdline-tools 24.0 (Android CLI 1.1.17123800)
- Rust 1.100.1 (MSVC host; linking needs VS Build Tools) · Node 26.14.0 LTS (npm 11.21.3) portable
- Dart deps: flutter_riverpod 3.5.0, go_router 18.2.0, material_ui 1.12.0, intl 0.20.3,
  plugin_platform_interface 2.1.8, flutter_lints 6.0.0, test 1.32.0
- For later phases: flutter_webrtc 1.7.0, bonsoir 7.1.6, flutter_rust_bridge 2.13.0, pigeon 30.0.4,
  firebase_auth 7.1.0, flutter_secure_storage 11.2.0, shared_preferences 2.5.6, path_provider 2.1.6
- Server: fastify 5.12.8, zod 4.6.7, typescript 7.0.2, vitest 5.1.2, @types/node 26.6.11; later
  @fastify/websocket 11.3.8, firebase-admin 14.5.1
- Crates (later): opaque-ke 4.0.1, ed25519-dalek 3.0.0, argon2 0.6.0, windows-service 0.8.1,
  sha2 0.11.3, zeroize 1.9.2
- CI actions: checkout v7.0.1, setup-node v7.2.0, setup-java v6.3.0, flutter-action v2.23.0,
  setup-buildx v4.4.1, build-push v7.4.0
- Platform rules: Play needs targetSdk 36 (since 2026-08-31); Android 17 (API 37) enforces
  `ACCESS_LOCAL_NETWORK` for targetSdk ≥ 37.
- Dev PC: Windows 10 Pro 22H2 (19045), 12 GB RAM, shell not elevated, UAC on, Developer Mode off,
  long paths off, no Visual Studio, Docker Desktop 29.10.1 installed, Chrome present.

## Next step
- 0.7 (after the user ran `tools/bootstrap-admin.ps1`): `flutter doctor`; `flutter run -d windows`;
  `native/rust/setu_core` + flutter_rust_bridge 2.13 hello on Windows and Android; Rust CI job.
- Then 0.8 (Pigeon plugins), 0.9 (CI green on GitHub, P0 checklist, backup) → ask before P01.
