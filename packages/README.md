# Packages

| Package | Kind | Status |
|---|---|---|
| `setu_protocol` | pure Dart: message envelope `{v, t}`, codecs, versioning | P0 |
| `setu_platform_interface` | pure Dart: `SetuPlatform` interface + `SetuCapabilities` flags | P0 |
| `setu_core` | Dart API (`SetuCore`) of the Rust core; Native Assets hook builds `native/rust/setu_core` (ADR-0013) | P0 |
| `setu_windows` | federated plugin implementation, C++/Win32 + Pigeon (ADR-0015) | P0: capability probes |
| `setu_android` | federated plugin implementation, Kotlin + Pigeon (ADR-0015) | P0: capability probes |
| `setu_macos`, `setu_ios`, `setu_linux` | future platforms | backlog |

Rules: shared code (the app's `features/*`) imports only `setu_protocol`,
`setu_platform_interface` and `setu_core` (never flutter_rust_bridge types). Implementations register themselves through `dartPluginClass` and report
capability flags; the UI hides unsupported features.

All Dart packages are members of the pub workspace declared in the root `pubspec.yaml`.

## Platform plugins (`setu_<os>`)

- The app lists each `setu_<os>` package in its pubspec but never imports it. Flutter's generated
  plugin registrant calls `SetuWindows.registerWith()` / `SetuAndroid.registerWith()` before
  `main()`, which sets `SetuPlatform.instance`.
- Each package declares `flutter: plugin: implements: setu_platform_interface` with a
  `dartPluginClass`, and `environment: flutter: ">=3.50.0"` (needed for desktop registration).
- The Dart <-> native API is defined in `pigeons/messages.dart`. After editing it, run
  `dart run pigeon --input pigeons/messages.dart` in that package and commit the generated files.
- Tests: `flutter test` in the package (fake Pigeon API plus a round trip through the real
  channel and codec). Native probes are verified on a device or emulator.

### Capability flags reported today

| Flag | Windows (`setu_windows`) | Android (`setu_android`) |
|---|---|---|
| `screenCapture` | DXGI Desktop Duplication: an attached output exposes `IDXGIOutput1` | `MediaProjectionManager` exists |
| `inputInjection` | process on the interactive window station (`WSF_VISIBLE`), so `SendInput` works | our package declares an `AccessibilityService` (from P4) |
| `multiMonitor` + `displayCount` | Desktop Duplication works per output; count from `GetSystemMetrics(SM_CMONITORS)` | false; `displayCount` 1 (MediaProjection mirrors the built-in display) |
| `lanDiscovery` | a non-loopback, non-tunnel adapter supports multicast (`GetAdaptersAddresses`) | Wi-Fi feature + `WifiManager` + `CHANGE_WIFI_MULTICAST_STATE` granted |
| others | false until their phase (P4, P10, P11, P12) | false until their phase (P4, P10, P11, P13) |
