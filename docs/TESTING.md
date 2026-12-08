# Testing

## Automated

| Layer | Command | Where |
|---|---|---|
| All local checks | `powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1` | dev machine |
| Dart format + analyze | `dart format --output=none --set-exit-if-changed …`, `flutter analyze` | workspace root |
| Pure Dart packages | `dart test` | `packages/setu_protocol`, `packages/setu_platform_interface` |
| Platform plugins (Dart side, Pigeon channel mocked) | `flutter test` | `packages/setu_windows`, `packages/setu_android` |
| Rust core | `cargo fmt --check`, `cargo clippy --all-targets --locked -- -D warnings`, `cargo test --locked` | `native/rust/setu_core` |
| Dart API over the real Rust library | `cargo build --release --locked` (crate), then `dart test` | `packages/setu_core` (skips when the library is not built) |
| Client widget tests | `flutter test` | `apps/client` |
| Server | `npm run typecheck`, `npm test` (vitest) | `server/signaling` (Node 26 via dev-env) |
| CI | `.github/workflows/ci.yml` | GitHub Actions: Dart checks, Rust, Android build, Windows build (checks the bundled DLLs), server, Docker |
| Screenshots | `tools/screenshot.ps1 -Windows` / `-Android` | `docs/screenshots/` after every UI change |

Planned unit tests (MASTER_PROMPT §11): protocol codecs, OPAQUE flow, resume logic, ID formatting,
coordinate mapping, path sanitizer. Integration: two app instances on one Windows PC (loopback LAN);
Windows ↔ Android emulator; real phones; server WebSocket tests.

## Device matrix

| Device | OS | Monitors | Network | Status |
|---|---|---|---|---|
| Dev PC | Windows 10 Pro 22H2 (19045), i5-6200U, 12 GB | 2 (`SM_CMONITORS`, 2026-12-08) | LAN | app runs; probes: capture, input, 2 displays, discovery (2026-12-08) |
| Emulator `nv_api36` | Android 16 (API 36), x86_64, **16 KB pages**, WHPX | — | NAT | AVD in `E:\DevTools\avd`; set `ANDROID_AVD_HOME` to it before `emulator -avd nv_api36` |
| Windows 11 PC | Windows 11 | — | — | needed |
| Android phones | 10, 12, 14, 15, 16, 17 | — | Wi-Fi, mobile data | needed |

## Manual checklists per phase

### P0 Foundation

- [x] `tools\bootstrap-admin.ps1` ran in an elevated PowerShell; `flutter doctor` shows no errors for
      Windows and Android. (2026-12-08)
- [x] `flutter run -d windows` (in `apps/client`) opens the home screen; title "NearViewer"; the core
      card shows "Secure core ready · v0.1.0" and the greeting from Rust. (2026-12-08)
- [ ] The Windows exe and taskbar show the NearViewer icon; the bundle holds `setu_core.dll` and the
      three MSVC runtime DLLs, and it starts on a PC without Visual Studio.
- [ ] The UI is English on every system language (English only for now, ADR-0014).
- [x] `flutter build apk --debug` succeeds; `libsetu_core.so` is 16 KB aligned for arm64 and x86_64
      (`zipalign -c -P 16` OK). (2026-12-08)
- [ ] The APK installs and opens on an Android 8+ phone: launcher icon (themed icon on Android 13+),
      splash, home with the core greeting.
- [ ] The home card "This PC" / "This phone" lists under "Supports" what the device really has:
      Windows: Screen capture, Remote input, the right number of displays, Nearby discovery;
      Android: Screen capture, Nearby discovery (Remote input arrives in P4). The footer count
      matches the chips (displays are not counted).
- [ ] `GET http://localhost:8080/health` returns 200 `{"status":"ok"}` (local Node 26 and Docker).
- [ ] CI is green on GitHub.

## Performance results (filled in P14)

| Metric | Budget | Result | Date |
|---|---|---|---|
| Windows installer size | ≤ 40 MB | — | — |
| Android arm64 APK size | ≤ 35 MB | 15.7 MB (P0 empty app baseline, no WebRTC yet) | 2026-12-08 |
| Idle RAM desktop / Android | ≤ 120 MB / ≤ 100 MB | — | — |
| Idle CPU | ~0% | — | — |
| LAN glass-to-glass latency, 1080p30 | ≤ 100 ms | — | — |

### Size baselines

- 2026-12-08, P0 empty app, `flutter build apk --release --split-per-abi` (Flutter 3.50.2):
  arm64-v8a 15.7 MB, armeabi-v7a 13.4 MB, x86_64 16.9 MB. In the arm64 APK, `libflutter.so` is
  11.1 MB and `libapp.so` (AOT Dart: framework, material_ui, Riverpod, go_router) is 4.5 MB, both stored
  uncompressed (AGP default, page-aligned for direct mmap). P14 option: `useLegacyPackaging = true`
  compresses native libs in the APK (smaller file, but they are extracted on install). flutter_webrtc
  will add its own libwebrtc per ABI, so track this number in every phase that adds native code.
- 2026-12-08, step 0.7, Rust core (`setu_core` 0.1.0, release profile `opt-level=s`, thin LTO,
  stripped): `libsetu_core.so` arm64-v8a 564 KB, armeabi-v7a 394 KB, x86_64 594 KB;
  `setu_core.dll` 369 KB. Windows bundle adds `msvcp140.dll` 545 KB, `vcruntime140.dll` 122 KB,
  `vcruntime140_1.dll` 49 KB (ADR-0012). App icon assets: adaptive layers 0.5 MB over all densities.
