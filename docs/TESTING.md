# Testing

## Automated

| Layer | Command | Where |
|---|---|---|
| All local checks | `powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1` | dev machine |
| Dart format + analyze | `dart format --output=none --set-exit-if-changed …`, `flutter analyze` | workspace root |
| Pure Dart packages | `dart test` | `packages/setu_protocol`, `packages/setu_platform_interface` |
| Client widget tests | `flutter test` | `apps/client` |
| Server | `npm run typecheck`, `npm test` (vitest) | `server/signaling` (Node 26 via dev-env) |
| CI | `.github/workflows/ci.yml` | GitHub Actions: checks, Android build, Windows build, server, Docker |

Planned unit tests (MASTER_PROMPT §11): protocol codecs, OPAQUE flow, resume logic, ID formatting,
coordinate mapping, path sanitizer. Integration: two app instances on one Windows PC (loopback LAN);
Windows ↔ Android emulator; real phones; server WebSocket tests.

## Device matrix

| Device | OS | Monitors | Network | Status |
|---|---|---|---|---|
| Dev PC | Windows 10 Pro 22H2 (19045) | ? | LAN | toolchain installed 2026-12-08 |
| Windows 11 PC | Windows 11 | — | — | needed |
| Android phones | 10, 12, 14, 15, 16, 17 | — | Wi-Fi, mobile data | needed |

## Manual checklists per phase

### P0 Foundation

- [ ] `tools\bootstrap-admin.ps1` ran in an elevated PowerShell; `flutter doctor` shows no errors for
      Windows and Android.
- [ ] `flutter run -d windows` (in `apps/client`) opens the Setu home screen; title "Setu".
- [ ] Switching Windows display language to Bengali (or forcing `bn`) shows Bengali strings.
- [ ] `flutter build apk --debug` succeeds; the APK installs and opens on an Android 8+ phone.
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
