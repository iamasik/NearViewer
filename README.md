# Setu

**Setu** (সেতু, "bridge") is a lightweight, task-specific alternative to AnyDesk and TeamViewer.
Any device can view and control any other: PC→PC, PC→phone, phone→PC, phone→phone. It works on a
local network with zero setup (auto-discovery, no internet needed) and over the internet by ID.
Screen, audio, input and files flow **peer-to-peer**; our servers only introduce devices to each
other and never store files, media, clipboard data or passwords.

## Status

**Phase 0 — Foundation, in progress** (see [PROGRESS.md](PROGRESS.md)).

| Piece | State |
|---|---|
| Flutter client (Windows + Android), en/bn, empty home screen | ✅ tests pass, Android debug APK builds; Windows build waits for VS Build Tools |
| `setu_protocol`, `setu_platform_interface` (pure Dart) | ✅ tested |
| Signaling server `GET /health` (Node 26, Fastify) | ✅ tested locally and in Docker |
| CI (GitHub Actions) | written; runs once the repo is on GitHub |
| `setu_core` Rust hello, platform plugins | next steps (0.7, 0.8) |

Platforms now: Windows 10/11 (x64) and Android 8.0+. Planned: macOS, Linux, iOS, browser viewer.

## Planned features

LAN auto-discovery (mDNS + UDP multicast) and manual IP · connect by 9-digit Setu ID or alias ·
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

## Working on Setu with an AI agent

`MASTER_PROMPT.md` is the scope; `AGENTS.md` the working rules; `PROGRESS.md` the checklist;
`memory/` the agent's memory. Start each session by pasting [SESSION_PROMPT.md](SESSION_PROMPT.md)
(or `/next-step` in Claude Code); every session ends by updating these files and committing to git.

## License

Not chosen yet (decided by the project owner before the first release).
