# NearViewer

**NearViewer** (internal codename **Setu**, সেতু, "bridge") is a lightweight, task-specific
alternative to AnyDesk and TeamViewer. Any device can view and control any other: PC→PC, PC→phone,
phone→PC, phone→phone. It works on a local network with zero setup (auto-discovery, no internet
needed) and over the internet by ID. Screen, audio, input and files flow **peer-to-peer**; our
servers only introduce devices to each other and never store files, media, clipboard data or
passwords. The brand and its domain (`nearviewer.com`) are placeholders: see
[docs/BRAND.md](docs/BRAND.md).

## Status

**Phase 0, Foundation: almost done; next is the fast track "phone controls PC"** (LAN first, then
from anywhere; see [PROGRESS.md](PROGRESS.md)).

| Piece | State |
|---|---|
| Flutter client (Windows + Android), English UI, home in the Figma design language | ✅ runs on Windows and Android; 11 widget tests |
| Rust core `setu_core` through flutter_rust_bridge 2.13 (Native Assets) | ✅ greets on Windows and Android (16 KB aligned); Rust + Dart tests |
| App icon, splash, brand ([docs/BRAND.md](docs/BRAND.md)) | ✅ "N Bridge" icon (adaptive + themed on Android, multi-size on Windows) |
| `setu_protocol`, `setu_platform_interface` (pure Dart) | ✅ tested |
| Signaling server `GET /health` (Node 26, Fastify) | ✅ tested locally and in Docker |
| CI (GitHub Actions: Dart, Rust, Android, Windows, server, Docker) | first run: server + Docker green, Rust toolchain step to fix (FT1) |
| Platform plugins `setu_windows` (C++), `setu_android` (Kotlin) through Pigeon | ✅ real capability probes shown as "Supports" chips; Dart tests |
| Fast track: Start with Windows, installers, LAN control, online mode (Cloudflare) | planned FT1–FT6 |

Platforms now: Windows 10/11 (x64) and Android 8.0 to 17. Planned: macOS, Linux, iOS, browser
viewer (support matrix in [docs/PLATFORM_NOTES.md](docs/PLATFORM_NOTES.md)).

## Screenshots

| Windows 10 | Android 16 (emulator, 16 KB pages) |
|---|---|
| ![Windows home](docs/screenshots/windows-home-capabilities.png) | ![Android home](docs/screenshots/android-home-capabilities.png) |

Design (Figma "App interface", target for the coming phases):
[Android home](docs/design/android_home.png) · [Windows home](docs/design/windows_home.png) ·
[Incoming request](docs/design/android_incoming_request.png) ·
[Session](docs/design/android_session.png) · [Icon directions](docs/design/icon_directions.jpg)

## Planned features

LAN auto-discovery (mDNS + UDP multicast) and manual IP · connect by 9-digit ID or alias ·
quality modes Auto, HD, Medium and Low that switch instantly ·
attended access, one-time codes, permanent passwords (OPAQUE), trusted devices · remote view and
control with a smart phone keyboard (Bengali and any IME) · multi-monitor · peer-to-peer file transfer
with resume · clipboard and chat · remote microphone and system audio · Windows unattended access ·
optional accounts (Firebase). Budgets: Windows installer ≤ 40 MB, Android APK ≤ 35 MB, LAN latency
≤ 100 ms at 1080p30.

## Quick start (Windows)

```powershell
# 1. Toolchain (once). User-space part, no admin needed:
powershell -NoProfile -ExecutionPolicy Bypass -File tools\bootstrap.ps1
#    Admin part (Developer Mode, long paths, Visual Studio C++ Build Tools), elevated PowerShell:
powershell -NoProfile -ExecutionPolicy Bypass -File tools\bootstrap-admin.ps1

# 2. In every new shell:
. .\tools\dev-env.ps1

# 3. Run things
cd apps\client; flutter run -d windows          # or: flutter build apk --debug
cd server\signaling; npm ci; npm start            # http://localhost:8080/health

# 4. All checks (what the session-end routine runs)
powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1
```

## Repository

| Path | What |
|---|---|
| `apps/client` | Flutter app (host + controller) |
| `packages/` | `setu_protocol`, `setu_platform_interface` (+ `setu_windows`, `setu_android` soon) |
| `native/rust/` | `setu_core` (crypto via flutter_rust_bridge), `setu_service_win` (later) |
| `server/` | `signaling` (Node 26), `firebase` (deny-all rules), `deploy` (Compose, P6) |
| `docs/` | [Architecture](docs/ARCHITECTURE.md) · [Protocol](docs/PROTOCOL.md) · [Security](docs/SECURITY.md) · [Platform notes](docs/PLATFORM_NOTES.md) · [Decisions](docs/DECISIONS.md) · [Testing](docs/TESTING.md) · [Roadmap](docs/ROADMAP.md) |
| `tools/` | bootstrap, dev-env and check scripts |

## Working on NearViewer with an AI agent

`MASTER_PROMPT.md` is the scope; `AGENTS.md` the working rules; `PROGRESS.md` the checklist;
`memory/` the agent's memory. Start each session by pasting [SESSION_PROMPT.md](SESSION_PROMPT.md)
(or `/next-step` in Claude Code); every session ends by updating these files and committing to git.

## License

Not chosen yet (decided by the project owner before the first release).
