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

## ADR-0011 · Brand placeholder NearViewer, internal codename Setu (2026-12-08)
- **Context:** The user chose the brand **NearViewer** with the domain `nearviewer.com` as a
  placeholder that may change. Google Play rejects `com.example` ids, and an application id becomes
  permanent at the first upload.
- **Decision:** User-visible values (name NearViewer, id `com.nearviewer.app`, `nearviewer.exe`,
  publisher NearViewer) live in docs/BRAND.md, which lists every file that uses them: Dart
  `Brand` constants, Android `strings.xml` + `build.gradle.kts`, and Windows CMake variables
  (`APP_DISPLAY_NAME`, `APP_PUBLISHER`, `BINARY_NAME`) passed to `main.cpp` and `Runner.rc`.
  Internal names stay Setu (`setu_*` packages and crates, `SETU_*` env vars).
- **Consequences:** A rebrand is a checklist; internal code never churns. The brand is not
  translated, so ARB files hold no app name.

## ADR-0012 · Self-contained Windows bundle: app-local MSVC runtime (2026-12-08)
- **Context:** User rule (AGENTS.md rule 9): installing our app must be enough. Flutter Windows
  apps need `msvcp140.dll`, `vcruntime140.dll` and `vcruntime140_1.dll`; the Rust `cdylib` (MSVC
  target) also links `vcruntime140.dll`. The Universal CRT is part of Windows 10 and 11.
- **Decision:** `windows/CMakeLists.txt` copies exactly those three DLLs from the Visual Studio
  redist folder (`InstallRequiredSystemLibraries` with `CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS_SKIP`)
  next to the exe in every build. The installer (P15) ships the bundle folder as is.
- **Consequences:** About 0.7 MB more. App-local deployment is supported by Microsoft, but runtime
  security fixes then reach users only through our updates: the P15 self-updater must ship new
  runtime DLLs when the build machine's Visual Studio updates them.

## ADR-0013 · flutter_rust_bridge 2.13 through Native Assets (build hooks) (2026-12-08)
- **Context:** MASTER_PROMPT §3 puts `setu_core` behind flutter_rust_bridge 2.x. FRB 2.13.0
  (stable, 2026-08-23; latest stable on 2026-12-08, 2.14 is in beta) offers two backends:
  Cargokit (default; vendored scripts plus Gradle/CMake glue per platform) and Native Assets
  (Dart build hooks, stable in Flutter 3.50, whose Windows template already installs hook output).
- **Decision:** Native Assets. `packages/setu_core` is a pure Dart workspace package with the FRB
  runtime, the generated bindings (`lib/src/rust/`, committed) and `hook/build.dart`, which builds
  `native/rust/setu_core` with Cargo for the target platform during `flutter build`/`run`/`test`.
  Its public API is `SetuCore` / `RustSetuCore`, so FRB types never reach features (tests use a
  fake). The crate pins Rust 1.100.1 and its targets in `rust-toolchain.toml` (the hook requires
  an exact channel and refuses unlisted targets); release profile `opt-level = "s"`, thin LTO,
  stripped. Edition 2021 matches the generated code. Codegen 2.13.0 is installed with
  `cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked`.
- **Dependencies:** Dart: `flutter_rust_bridge` 2.13.0 (MIT), `flutter_rust_bridge_hooks` 2.13.0
  (MIT), transitively `native_toolchain_rust` 1.1.2 (MIT), `hooks`/`code_assets` (BSD-3, Dart
  team), `toml`, `petitparser` (MIT). Rust: `flutter_rust_bridge` 2.13.0 (MIT) with 83 crates in
  the graph, all MIT, Apache-2.0, BSD, Zlib or Unlicense (checked with `cargo metadata`).
  Maintenance: FRB releases monthly (2.13 betas June to August 2026, 2.14 betas since September).
  Platforms: Android, iOS, Windows, macOS, Linux (no web; `web: false`).
- **Size:** `setu_core.dll` = 369 KB (release Rust, Windows x64). Android `.so` sizes: TESTING.md.
- **Consequences:** No platform folders or vendored scripts; the 16 KB page alignment and the
  Android API level are handled by `native_toolchain_rust` with the NDK clang. Every machine that
  builds the app (CI included) needs rustup, Rust 1.100.1 and the listed targets; the first build
  per target is slow. After changing the Rust API run `flutter_rust_bridge_codegen generate` in
  `packages/setu_core` and commit the output. If the hook backend breaks, Cargokit is the fallback.

## ADR-0014 · English-only UI for now; design system from Figma (2026-12-08)
- **Context:** The user asked for English text only for now. The design lives in the Figma file
  "App interface" (Foundations, Android and Windows pages; prototype flows). MASTER_PROMPT asked
  for en + bn from day one.
- **Decision:** Ship only `app_en.arb`; keep gen-l10n and ARB keys so Bengali (or any language)
  returns by adding one file. Theme = Figma colour tokens as `NvColors` (ThemeExtension) mapped
  onto Material 3 roles; type scale, radii and motion tokens from Foundations; platform fonts only
  (no bundled font files, rule 1). Animations run once (entrances, a discovery pulse that rests
  after three sweeps), honour the OS reduce-motion setting, and never loop while idle.
- **Consequences:** The bn widget tests were removed; `buildSetuTheme(bengali: true)` keeps the
  Bengali line heights ready. Design previews are exported to `docs/design/`; the app adopts each
  screen of the design in the phase that makes it real (unsupported parts stay hidden).

## ADR-0015 · Federated platform plugins through Pigeon 30 (2026-12-08)
- **Context:** MASTER_PROMPT §3 puts OS features in federated plugins (`setu_windows` C++/Win32,
  `setu_android` Kotlin) behind the pure Dart `setu_platform_interface` (ADR-0007). Hand-written
  method channels are stringly typed on three sides; the Flutter 3.50 plugin template itself now
  generates a Pigeon API.
- **Decision:** Pigeon **30.0.4** (latest stable, 2026-11-17; publisher flutter.dev; BSD-3; 160/160
  pub points; releases every few weeks) as a dev dependency of each plugin, pinned exactly.
  Definitions in `pigeons/messages.dart`; generated Dart, C++ and Kotlin are committed. No
  app-facing package: the app imports only `setu_platform_interface` and lists `setu_windows` and
  `setu_android` as dependencies so Flutter builds them and its generated registrant calls their
  `dartPluginClass` (`SetuWindows` / `SetuAndroid`), which sets `SetuPlatform.instance` before
  `main()`. Both declare `implements: setu_platform_interface` and `flutter: ">=3.50.0"`: for
  desktop, flutter_tools 3.50 accepts a plugin's own Dart class only with `implements` or a
  Flutter lower bound of 2.11+ (`_isEligibleDartSelfImpl`). Kotlin namespace and package
  `setu.platform.android` and C++ namespace `setu_windows` carry no brand (rule 11).
- **Dependencies:** Runtime: none new (`meta`, pinned by the Flutter SDK, for the generated
  code). Pigeon brings `analyzer`, `code_builder`, `dart_style` and friends at dev time only.
  Windows links the system `dxgi.lib` and `iphlpapi.lib` (nothing to ship, rule 9). Android adds
  the install-time permission `CHANGE_WIFI_MULTICAST_STATE` (needed for discovery in P1 anyway).
- **Size:** `setu_windows_plugin.dll` 1.0 MB in debug builds; release size in docs/TESTING.md.
  The Android plugin is a few Kotlin classes.
- **Consequences:** After editing a definition run `dart run pigeon --input pigeons/messages.dart`
  in that package and commit the output; a Pigeon upgrade means regenerating both packages. The
  Dart side is tested with `flutter test` in each package (fake API plus a round trip through the
  real Pigeon channel and codec). The native probes are checked on devices; native unit tests
  (gtest, JUnit) wait until the probes contain logic worth testing, because the template wires
  them to an example app we do not keep.

## ADR-0016 · Fast track to phone-controls-PC; online mode on Cloudflare (2026-12-08)
- **Context:** The user needs a working "phone controls my PC" system within days: on the local
  Wi-Fi and from another place, plus "Start with Windows" so the PC is reachable after a restart.
  The user asked to run the public part on Cloudflare Workers. MASTER_PROMPT §3 planned a Node
  server on a VPS because plain serverless functions drop long WebSockets.
- **Decision:** After P0 (finished by step 0.9), run the fast-track steps FT1–FT6 in PROGRESS.md
  before the remaining phase work (MASTER_PROMPT §10 "Fast track"). Autostart now = per-user
  `HKCU\...\Run` entry toggled in Settings (starts at sign-in, no admin); the pre-sign-in
  LocalSystem service stays P12 (user's choice, option A now and B later). Online mode = a
  Cloudflare Worker with one Durable Object per device ID for signaling over WebSockets with the
  Hibernation API (long-lived sockets, no duration billing while idle), plus Cloudflare Realtime
  TURN with short-lived credentials minted by the Worker; STUN at `stun.cloudflare.com`.
- **Limits checked 2026-12-08** (developers.cloudflare.com): Durable Objects on the Free plan use
  the SQLite backend; 100,000 requests per day including WebSocket messages, 13,000 GB-s duration
  per day, 5 GB storage; up to 32,768 hibernatable WebSockets per object. TURN: first 1,000 GB per
  month free (shared with the SFU), then USD 0.05 per GB of egress. A `workers.dev` subdomain needs
  no domain purchase. Heartbeats must stay sparse (WebSocket auto-response for pings) so that a
  few devices stay far below the daily request limit.
- **Consequences:** Needs the user's free Cloudflare account; `wrangler login` and the TURN key are
  done by the user, and secrets live in Worker secrets, never in git. The Worker gets its own ADR
  for wrangler and dependencies when FT5 starts. The Node signaling server stays for self-hosting
  and tests. Security work needed for internet exposure (access password via a vetted PAKE,
  host banner, one-tap disconnect) moves into the fast track instead of waiting for P5.
