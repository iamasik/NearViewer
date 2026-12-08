# Packages

| Package | Kind | Status |
|---|---|---|
| `setu_protocol` | pure Dart: message envelope `{v, t}`, codecs, versioning | P0 |
| `setu_platform_interface` | pure Dart: `SetuPlatform` interface + `SetuCapabilities` flags | P0 |
| `setu_core` | Dart API (`SetuCore`) of the Rust core; Native Assets hook builds `native/rust/setu_core` (ADR-0013) | P0 |
| `setu_windows` | federated plugin implementation, C++/Win32 + Pigeon | planned (P0 step 0.8) |
| `setu_android` | federated plugin implementation, Kotlin + Pigeon | planned (P0 step 0.8) |
| `setu_macos`, `setu_ios`, `setu_linux` | future platforms | backlog |

Rules: shared code (the app's `features/*`) imports only `setu_protocol`,
`setu_platform_interface` and `setu_core` (never flutter_rust_bridge types). Implementations register themselves through `dartPluginClass` and report
capability flags; the UI hides unsupported features.

All Dart packages are members of the pub workspace declared in the root `pubspec.yaml`.
