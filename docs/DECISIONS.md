# Decisions (ADR log)

Format: context → decision → consequences. Newest last. Every dependency needs an entry with size,
license, maintenance and platforms (AGENTS.md rule 1). Status: Accepted unless noted.

## ADR-0001 · Tech stack baseline (2026-12-08)
- **Context:** MASTER_PROMPT §3 fixes the stack. Versions were verified on 2026-12-08 (memory/MEMORY.md).
- **Decision:** Flutter stable (3.50.2) for every client; Riverpod, go_router, ARB l10n (en + bn);
  flutter_webrtc; federated plugins with Pigeon; Rust `setu_core` through flutter_rust_bridge 2.x;
  Rust Windows service; bonsoir + UDP multicast; Node.js 26 LTS + TypeScript + Fastify + zod + pino +
  vitest; coturn; Firebase Auth (server-only Firestore); Docker Compose + Caddy; Inno Setup; GitHub
  Actions.
- **Consequences:** Changing any layer needs a new ADR.

## ADR-0002 · Monorepo layout: one pub workspace + one npm project (2026-12-08)
- **Context:** Several Dart packages must agree on dependency versions; the server is Node.
- **Decision:** Root `pubspec.yaml` is a pub workspace (`apps/client`, `packages/*`), one
  `pubspec.lock`, one root `analysis_options.yaml` (flutter_lints + strict casts/inference/raw types).
  `server/signaling` is a standalone npm project with its own lockfile. No melos (one less tool).
- **Consequences:** `flutter pub get` anywhere resolves everything. New Dart packages must be added
  to the `workspace:` list and use `resolution: workspace`. `test` is capped by `flutter_test`'s pin
  (1.32.0 today). Pure Dart packages run `dart test`; the app runs `flutter test`.

## ADR-0003 · Pinned dev toolchain in user space (2026-12-08)
- **Context:** The dev PC had no Flutter, JDK, Android SDK, Rust or Visual Studio; the shell is not
  elevated; the system Node is 22 and other projects may rely on it.
- **Decision:** `tools/bootstrap.ps1` installs pinned, checksum-verified tools into `E:\DevTools`
  (no spaces): Flutter 3.50.2, Temurin JDK 21, Android SDK (platform 36, build-tools 36.1.0, NDK
  28.2.13676358), Rust 1.100.1, portable Node 26.14.0, and `PUB_CACHE` there too. It sets user env
  vars and appends user PATH entries (backup first). Node 26 is not put on PATH; `tools/dev-env.ps1`
  prepends it per shell. Admin-only steps (Developer Mode, long paths, VS 2022 Build Tools C++) live
  in `tools/bootstrap-admin.ps1`, run by the user.
- **Consequences:** Reproducible setup on a new PC; every shell must dot-source `tools/dev-env.ps1`
  first. Windows desktop builds and Rust linking wait for the admin script.

## ADR-0004 · Material from `package:material_ui` (2026-12-08)
- **Context:** Flutter 3.47 deprecated `package:flutter/material.dart`; Material now ships as the
  `material_ui` package (BSD-3-Clause, flutter.dev publisher). The 3.50 template, gen-l10n output and
  go_router 18 already use it.
- **Decision:** Import `package:material_ui/material_ui.dart` everywhere; never the deprecated library.
- **Consequences:** A dependency that still imports the legacy library needs
  `MaterialUiCompatibilityBridge` (from material_ui) around its subtree.

## ADR-0005 · Client dependencies for P0 (2026-12-08)
| Package | Version | License | Why | Size / platforms |
|---|---|---|---|---|
| flutter_riverpod | 3.5.0 | MIT | state + DI, testable overrides; no codegen | pure Dart, all platforms |
| go_router | 18.2.0 | BSD-3 | declarative routing, deep links later | pure Dart, all platforms |
| material_ui | 1.12.0 | BSD-3 | Material widgets (ADR-0004) | pure Dart + shaders |
| flutter_localizations, intl | SDK, 0.20.3 | BSD-3 | ARB l10n (en + bn) | pure Dart |
| flutter_lints (dev) | 6.0.0 | BSD-3 | lint set | dev only |
All are maintained by the Flutter team or Riverpod's author and are active (releases in 2026).
No native code is added, so APK/installer impact is small; P14 measures it.

## ADR-0006 · Signaling server runtime and dependencies (2026-12-08)
- **Context:** Lightweight first; Node 26 LTS runs TypeScript directly (type stripping) and loads
  `.env` files natively (`--env-file-if-exists`).
- **Decision:** No build step and no dotenv/tsx: `node src/server.ts`. Code must use erasable
  TypeScript only (`erasableSyntaxOnly`, `.ts` import extensions, `verbatimModuleSyntax`).
  Runtime deps: fastify 5.12.8 (MIT; bundles pino as its logger), zod 4.6.7 (MIT). Dev deps:
  typescript 7.0.2 (Apache-2.0, typecheck only), vitest 5.1.2 (MIT), @types/node 26.6.11 (MIT).
  Env vars are prefixed `SETU_`. `@fastify/websocket` and `firebase-admin` wait until P2/P6/P7.
- **Consequences:** Docker image = node:26.14.0-alpine + prod deps + `src/`, runs as `node`, with a
  wget health check. No enums/namespaces/parameter properties in server code.

## ADR-0007 · Pure Dart platform interface (2026-12-08)
- **Context:** Shared code needs OS features behind interfaces (AGENTS.md rule 5).
- **Decision:** `setu_platform_interface` is pure Dart (no Flutter dependency) on
  `plugin_platform_interface` 2.1.8 (BSD-3, flutter.dev) so implementations must `extend`
  `SetuPlatform`. `SetuCapabilities` flags default to false. `setu_protocol` has no dependencies.
- **Consequences:** Both packages test with `dart test`; Pigeon code lives only in `setu_<os>`.

## ADR-0008 · CI on GitHub Actions with SHA-pinned actions (2026-12-08)
- **Decision:** Jobs: Dart (format, analyze, tests) → Android release APKs per ABI + Windows release
  build; server (typecheck, tests) → Docker build + `/health` smoke test. Third-party actions pinned
  to full commit SHAs; `permissions: contents: read`.
- **Consequences:** Update SHAs deliberately (check release notes). Needs a GitHub remote to run.

## ADR-0009 · Android build settings (2026-12-08)
- **Decision:** compileSdk 36, targetSdk 36 (Play requirement), minSdk 26. Gradle heap 4 GB and
  Kotlin daemon 2 GB instead of the template's 8 GB (the dev PC has 12 GB RAM).
- **Consequences:** Bump compileSdk when a plugin needs 37; targetSdk 37 brings the local-network
  permission work (docs/PLATFORM_NOTES.md).

## ADR-0010 · Developer tool telemetry off (2026-12-08)
- **Decision:** `flutter --disable-analytics`, `dart --disable-analytics`; call the Android CLI with
  `--no-metrics`. Matches the product's no-telemetry stance; the user can re-enable at any time.
