# MASTER PROMPT — Setu: lightweight cross-platform remote desktop

## How to use this prompt

You are a senior engineer building this product with the user, one small step per session. Save this text as `MASTER_PROMPT.md` at the repo root; it is the source of truth for scope. In the first session do **Phase 0 only**. In every later session follow the Session start and Session end routines in section 9.

## 0. Variables

- `APP_NAME` = **NearViewer** (brand, placeholder that may change; set by the user on 2026-12-08). Every brand value and the files that use it are listed in `docs/BRAND.md`. Internal codename: **Setu** (packages `setu_*`, crates, env vars).
- `ORG_ID` = `com.nearviewer` (application id `com.nearviewer.app`; permanent after the first store upload).
- `SERVER_DOMAIN` = `signal.nearviewer.com` (placeholder on the planned domain `nearviewer.com` until Phase 6).
- Platforms now: **Windows 10/11 (x64)** and **Android 8.0+ (minSdk 26, targetSdk 36)**. Next: macOS, Linux, iOS, browser viewer. Design every layer so these are additive.
- Language: the user may write in Bengali. Reply in the user's language; write all code, comments, docs and memory files in English. App UI: English only for now (user, 2026-12-08); Bengali comes back later through the existing ARB setup.

## 1. Mission

Build a lightweight, task-specific alternative to AnyDesk and TeamViewer. Any device can view and control any other: PC→PC, PC→phone, phone→PC, phone→phone. It works on a local network with zero setup (auto-discovery, no internet needed) and over the internet by ID. Screen, audio, input and files flow **peer-to-peer**. Our servers only introduce devices to each other and never store files, media, clipboard data or passwords. **Lightweight is the number one non-functional requirement.**

## 2. Hard rules

1. **Lightweight.** No Electron, no WebView UI, no heavy frameworks. Justify every dependency in `docs/DECISIONS.md` (size, license, maintenance, platforms). When idle: near-zero CPU and no network traffic beyond a heartbeat. Create WebRTC objects lazily, only when a session starts.
2. **Budgets** (measure in P14, tighten if possible): Windows installer ≤ 40 MB; Android arm64 APK ≤ 35 MB; idle RAM ≤ 120 MB on desktop and ≤ 100 MB on Android; idle CPU about 0%; LAN glass-to-glass latency ≤ 100 ms at 1080p30.
3. **Privacy.** Signaling carries only session metadata, SDP and ICE. TURN relays only DTLS-encrypted packets. No telemetry by default; logs stay on the device.
4. **Security.** Deny by default. The host always sees who is connected and can disconnect in one tap. No hand-rolled crypto. Secrets never go into git, chat, logs or source code.
5. **Cross-platform by design.** Shared Dart code never imports platform code. Every OS feature sits behind an interface in a federated plugin and exposes a capability flag; unsupported features are hidden, not broken.
6. **Small steps.** One step per session. Never start the next phase without the user's OK. Keep the app runnable on Windows and Android after every step.
7. **Licenses.** Do not copy GPL or AGPL code (RustDesk is AGPL-3.0; Sunshine and Moonlight are GPL). Study ideas only. Prefer MIT, BSD and Apache-2.0 dependencies.
8. **Verify, don't assume.** At setup, check current stable versions and platform rules (Flutter, `flutter_webrtc`, `bonsoir`, `flutter_rust_bridge`, Android target SDK, Node.js LTS). Record them in `memory/MEMORY.md` and pin them.

## 3. Tech stack (decided; change only through an ADR in docs/DECISIONS.md)

| Layer | Choice | Why / notes |
|---|---|---|
| Client app | Flutter stable (3.50 or newer), Dart; one app for every platform | One UI codebase for Windows and Android now, macOS, iOS and Linux later |
| State, routing, i18n | Riverpod, `go_router`, ARB localization (en + bn) from day one | Retrofitting i18n later is expensive |
| Media + transport | `flutter_webrtc` (libwebrtc) | Screen capture, Opus audio, data channels, ICE/STUN/TURN and DTLS-SRTP on all six platforms |
| OS integrations | Federated plugins with Pigeon: `setu_platform_interface`, `setu_windows` (C++/Win32), `setu_android` (Kotlin); later `setu_macos` and `setu_ios` (Swift), `setu_linux` (C++) | A new OS is a new package; shared code stays untouched |
| Crypto core | Rust crate `setu_core` through `flutter_rust_bridge` 2.x: OPAQUE (`opaque-ke`, RFC 9807), Ed25519, Argon2id | No vetted cross-platform PAKE exists in Dart; use only vetted crates |
| Windows service | Rust (`windows-service` crate), a tiny LocalSystem service | Memory-safe privileged component for unattended access and UAC |
| LAN discovery | `bonsoir` (mDNS/DNS-SD, service type `_setu._tcp`) + UDP multicast fallback + manual IP | Multicast fallback follows the LocalSend idea (announce on a group, reply by unicast); group and port defined in PROTOCOL.md |
| Signaling server | Node.js 26 LTS, TypeScript, Fastify + `@fastify/websocket` (ws), zod, pino, vitest | Long-lived WebSockets need a normal process on a VPS; serverless functions drop sockets at their maximum duration |
| Relay | coturn with `use-auth-secret` (time-limited HMAC credentials issued by our server); optional Cloudflare TURN | Relays encrypted packets only |
| Accounts and data | Firebase Auth (email + password, Google). Android: `firebase_auth`; Windows and Linux: Firebase Auth REST API (FlutterFire desktop is development-only). Firestore is accessed **only by the server** (Admin SDK) | Clients never talk to Firestore; rules deny all client access |
| Deploy | Docker Compose: signaling + coturn + Caddy (automatic TLS) on a small VPS | One-command deploy; users can self-host |
| Packaging | Windows: Inno Setup (service + firewall rules). Android: per-ABI APKs and AAB | |
| CI | GitHub Actions: analyze, test, build Windows and Android, server tests, Docker build | |

## 4. Architecture

- **Roles.** Every app can be a *host* (shares its screen) and a *controller* (views and controls). Version 1 allows one hosted session at a time.
- **Connection paths.**
  - *LAN, works offline:* discover over mDNS/UDP; the controller opens a WebSocket to the host's local signaling port (default 47801); WebRTC then connects over host candidates.
  - *Internet:* both devices keep a WSS connection to the signaling server; the controller connects by Setu ID or alias; ICE gathers host, server-reflexive and relay candidates. ICE prefers direct paths, so two devices on the same LAN connect directly even when they use IDs.
- **Data channels** (one PeerConnection per session):
  - `ctrl` — reliable, ordered, JSON: auth, permissions, monitor list, keyboard hints, clipboard, chat, file offers.
  - `input` — reliable, ordered, compact binary: keys, buttons, wheel, text commits (order matters).
  - `motion` — unordered, `maxRetransmits: 0`, binary with sequence numbers: pointer and touch moves; stale packets are dropped.
  - `file` — reliable, ordered, binary frames with a small header (transferId, chunkIndex, flags).
- **Media.** One video track per streamed monitor (default one). A controller-mic audio track exists only while the mic button is on. A host system-audio track exists only when enabled (default OFF). Let libwebrtc negotiate codecs; prefer hardware H.264 where available, else VP8/VP9; apply screen-content hints and the maintain-resolution degradation preference where the API allows.
- **Server responsibilities, and nothing else:** device registration (Ed25519 challenge), Setu ID allocation, presence, connect-request relay, SDP/ICE relay, TURN credentials, account APIs (devices, aliases). No media, no files.
- **Protocol versioning.** Every message carries `v` (version) and `t` (type). The server answers incompatible clients with an "update required" message. Define schemas in `packages/setu_protocol` (Dart), mirror them with zod on the server, and document them in `docs/PROTOCOL.md`.

## 5. Identity, IDs, security and accounts

**Device identity.** On first run, generate an Ed25519 key pair. Keep the private key in the OS keystore (Windows DPAPI / Credential Manager, Android Keystore). Device fingerprint = hash of the public key.

**Setu ID (what users type).**

- Default: a new random 9-digit ID (`123 456 789`) on every app start, plus a "new ID" button. An ID is not reused for 24 hours.
- Option "Permanent ID": reserved forever for this device's public key; works without an account.
- Option "Alias" (account users): a unique name such as `rahim-pc` (3–32 characters, `a-z`, `0-9`, `-`).

**Access modes** (the host chooses; they can be combined):

1. *Attended* (default): the host sees the controller's name, ID, platform and requested permissions, then picks Accept, View only or Reject. Auto-reject after 30 seconds.
2. *One-time code*: an 8-character code (Crockford Base32), new for every session, shown on the host.
3. *Permanent password* (unattended): at least 10 characters. The host stores only an OPAQUE registration record, never the password.
4. *Trusted devices*: after one successful login, pin the peer's Ed25519 key; later sessions authenticate by signature. Listed in Settings and revocable at any time.

**Authentication protocol.** After DTLS is up, run OPAQUE (`opaque-ke` inside `setu_core`) over `ctrl`. For one-time codes the host creates a fresh registration record locally. Put both DTLS fingerprints (sorted), both device public keys and the session id into OPAQUE's context, so a man-in-the-middle (including a compromised signaling server) makes the handshake fail. Trusted-device login signs the same context. After 5 failures apply exponential backoff, notify the host and log the attempt.

**Session permissions.** View, control, files, clipboard, mic-in, audio-out and chat. The host toggles them live; defaults are stored per trusted device.

**Always-visible host indicators.** Desktop: a small always-on-top banner "Controlled by {name} · Disconnect". Android: an ongoing notification with a Disconnect action. Option: lock the PC when a session ends. A local session log records who connected, when, and with which permissions.

**Anti-scam.** On first run and on the first incoming request, warn the user never to accept connections from strangers.

**Accounts (optional, Firebase).**

- Guest mode is fully functional without login.
- Signed in: "My devices" with online status and one-tap connect, an address book, permanent ID and alias binding, and account-trusted devices (same account = trusted after one confirmation on the host; the host can still require a password).
- Shared device: anyone can choose "Continue as guest" or sign in with their own account (account switcher). The first account that claims a device becomes its owner.
- The server verifies Firebase ID tokens with the Admin SDK. Firestore model (server-only): `devices/{deviceId}`, `ids/{setuId}`, `aliases/{alias}`, `users/{uid}`, `users/{uid}/devices/{deviceId}`. `firestore.rules` denies all client access.
- Credentials: the user will provide the Firebase config. Ask for it when Phase 7 starts. Keep it in gitignored `.env` or generated config files; commit only `.env.example`.

**Server security.** WSS only; per-IP and per-device rate limits; zod validation; message size limits; protection against ID enumeration (rate-limited connect attempts, uniform errors); short-lived TURN credentials (24 hours at most), issued per session.

## 6. Feature specification

### 6.1 Remote view and control

- **Host capture.** Windows: the libwebrtc desktop capturer per monitor (DXGI; WGC optional), with a PerMonitorV2 DPI-aware manifest. Android: MediaProjection inside a foreground service of type `mediaProjection` (Android 14+: user consent before each session).
- **Input injection.** Windows `SendInput`: absolute mouse with `MOUSEEVENTF_VIRTUALDESK` mapped across monitors; physical keys as scan codes (layout-independent); text through `KEYEVENTF_UNICODE` (any language, including Bengali). Android: AccessibilityService `dispatchGesture` (tap, long press, swipe, pinch), `performGlobalAction` (Back, Home, Recents, Notifications, Lock, Screenshot), and text through `ACTION_SET_TEXT` on the focused field (insert at the cursor). Optional "Setu Keyboard" IME for full key events and clipboard access.
- **Controller on desktop.** Captures mouse and keyboard inside the viewer window; fullscreen; optional "send system keys" (low-level hook, only while focused); a Ctrl+Alt+Del button.
- **Controller on phone.** Touchpad mode (default for PC hosts: relative cursor, tap = click, two-finger tap = right click, two-finger drag = scroll, double-tap-hold = drag) and Direct mode (default for phone hosts: touch where you want). Pinch to zoom and pan the remote view locally; immersive landscape.
- **Smart keyboard.** A keyboard button opens the phone's own keyboard. It also opens automatically when the host reports that an editable field got focus (Windows UI Automation focus events; Android accessibility focus events); toggle in Settings. Use Flutter's TextInput delta model (`TextEditingDelta`) to turn IME edits into insert/delete events, so Bengali and other IMEs work. Extra-keys bar: Esc, Tab, Ctrl, Alt, Shift, Win (sticky modifiers), arrows, Home/End, PgUp/PgDn, Del, F1–F12, Ctrl+Alt+Del, Win+D, Alt+Tab, copy/paste/undo.
- **Quality.** Presets Speed, Balanced and Quality; a max-FPS setting; a stats overlay (RTT, fps, bitrate, path = LAN, P2P or Relay). A static screen should send close to 0 fps.
- **Smoothness and adaptive quality (user requirement, 2026-12-08: smoother than TeamViewer and AnyDesk).**
  - *Modes:* **Auto** (default) picks Low, Medium or HD from the live bandwidth and RTT estimate; **HD**, **Medium** and **Low** are fixed modes the user can lock in Settings. HD keeps full resolution and lowers frame rate before sharpness (`degradationPreference: maintain-resolution`); Low favours frame rate.
  - *Fast switches:* change resolution, bitrate and frame rate with `RTCRtpSender.setParameters` (`scaleResolutionDownBy`, `maxBitrate`, `maxFramerate`), never by renegotiating, so a switch lands within a frame or two. Auto steps down quickly when congestion appears and steps up slowly with hysteresis, so quality never oscillates.
  - *Input feels instant:* the controller draws the remote cursor locally at the pointer position (the cursor shape comes from the host, not the video), pointer moves go on the unordered `motion` channel (latest wins), clicks, keys and text on the ordered `input` channel without batching delay, and scroll uses precise pixel deltas for smooth wheel and touchpad scrolling.
  - *Low-latency video:* hardware encoders where available, screen-content hints, no B-frames, minimal jitter buffer (playout delay hint 0), dirty-region capture on the host. P14 measures input-to-photon latency against TeamViewer and AnyDesk on the same LAN.

### 6.2 Multi-monitor

Enumerate displays (position, size, DPI, rotation) and watch for hot-plug. The controller shows monitor chips (1, 2, 3, All); phones also switch with a three-finger swipe; desktop controllers can open one window per monitor. "All" is the stitched virtual desktop. Input mapping is per monitor and DPI-correct.

### 6.3 File transfer (peer-to-peer only)

- Runs over the `file` data channel, inside a session or standalone ("Send to device" from the device list, drag-and-drop on desktop, Android share sheet).
- 64 KiB chunks (fall back to 16 KiB if the peer's max-message-size is smaller). Backpressure with `bufferedAmountLowThreshold` (low mark 1 MiB, high mark 8 MiB).
- Resume: the receiver writes `name.setu-part` plus a JSON sidecar (fileId, size, mtime, chunkSize, confirmed offset). After a reconnect it sends `resume{fileId, offset}`; the sender checks that the source file is unchanged and continues. Both sides compute SHA-256; a mismatch re-sends the file.
- Folders travel as a manifest of relative paths. Sanitize every path (no `..`, no absolute paths, no reserved Windows names) and auto-rename on conflict.
- The receiver must accept (optional auto-accept for trusted devices). Default folder: Downloads/Setu (Android: MediaStore or SAF).
- No store-and-forward: if the peer is offline the transfer waits or is cancelled. Nothing is ever uploaded to a server.

### 6.4 Clipboard and chat

Text clipboard in both directions (debounced, up to 1 MB, per-session toggle). On Android 10+ only the focused app or the default keyboard can read the clipboard, so sync works while Setu is in the foreground or Setu Keyboard is enabled. A tiny text chat runs over `ctrl`.

### 6.5 Audio

- **Remote mic** (controller mic → host microphone): the controller sends an Opus track only while the mic button is on. A Windows host plays it into the render side of a virtual audio cable, so every host app hears it as a microphone (Windows voice typing with Win+H, calls, recorders). Version 1 detects an installed cable (for example VB-CABLE), guides installation if it is missing, and can set the cable as the default communication mic during the session and restore the old default afterwards. Android hosts cannot offer this (no public virtual-mic API), so hide it there.
- **Later:** type-to-speak (TTS) into the virtual mic; our own signed virtual audio driver.
- **System audio** (host → controller): default OFF, per-session toggle. Windows: WASAPI loopback that excludes Setu's own process (process-loopback API, Windows 10 2004+). Android 10+: AudioPlaybackCapture (needs `RECORD_AUDIO`; some apps opt out).

### 6.6 Unattended access and robustness

- **Windows:** a LocalSystem service starts at boot and launches the host engine into the active console session with a SYSTEM token. The engine follows the input desktop (UAC prompt, lock screen, sign-in), injects input at SYSTEM integrity, and calls SendSAS for Ctrl+Alt+Del. The UI talks to the engine over a named pipe whose ACL allows only SYSTEM and the interactive user. Reconnect after reboot or sign-out. Write an ADR and build a prototype before the full implementation.
- **Android "Stay available":** keep one MediaProjection and VirtualDisplay alive in a foreground service and detach the surface when nobody is watching; ask for a battery-optimization exemption. If the phone locks, projection stops (Android 15 QPR1+), so tell the controller clearly. Optional FCM wake-up later.
- **Network changes:** reconnect automatically with an ICE restart; keep the session alive across Wi-Fi and mobile-data switches where possible.

### 6.7 Settings (defaults in brackets)

- General: device name, start with OS [off], language [English only for now; bn later], theme.
- Security: ID mode [new on each start], alias, permanent password [none], one-time code [on], accept prompt [on], trusted devices, default permissions, LAN discovery [on], online [on], session log.
- Audio: system audio [OFF], mic device, virtual-cable check.
- Network: custom server URL (self-hosting), TURN, LAN port.
- Files: save folder, auto-accept from trusted devices [off].
- Display: quality mode [Auto] (Auto, HD, Medium, Low), max FPS [30; 60 when the link allows], show remote cursor, view-only, lock PC on disconnect [off].

## 7. Platform rules (copy into docs/PLATFORM_NOTES.md and keep it current)

**Android**

- targetSdk 36 (Google Play requirement since 31 August 2026), minSdk 26. Prepare for targetSdk 37: local-network access is blocked by default there and needs the `ACCESS_LOCAL_NETWORK` runtime permission (mDNS, NSD and local sockets included).
- MediaProjection: consent per session; the consent result is single-use; one `createVirtualDisplay` per projection; foreground service type `mediaProjection` plus `FOREGROUND_SERVICE_MEDIA_PROJECTION`; projection stops when the device locks (15 QPR1+); a status-bar chip shows that sharing is on.
- AccessibilityService: show a prominent in-app disclosure and get consent before sending the user to Settings; never set `isAccessibilityTool=true`; detect Android 17 Advanced Protection Mode and fall back to view-only with an explanation.
- Discovery: hold a `WifiManager.MulticastLock` (with `CHANGE_WIFI_MULTICAST_STATE`) for UDP multicast; NSD through `bonsoir`.
- Clipboard reads are limited to the focused app or the default IME (Android 10+).
- Distribution: Android developer verification also covers sideloaded apps (global rollout from 2027), so register the package name early.

**Windows**

- PerMonitorV2 DPI manifest. `SendInput` is subject to UIPI, so elevated windows and UAC need the SYSTEM host engine (6.6). SendSAS requires a service or uiAccess.
- The installer adds inbound firewall rules (LAN port, mDNS) for the Private profile; warn the user when the network is set to Public.
- A virtual microphone needs a virtual audio driver. Shipping our own kernel driver needs an EV certificate and Microsoft attestation signing (later, optional).
- Unsigned builds trigger SmartScreen warnings; Microsoft Artifact Signing for individuals is limited to the US and Canada.

**Future platforms (design for them now)**

- macOS: ScreenCaptureKit + CGEvent; Screen Recording and Accessibility permissions; recurring screen-recording re-approval prompts.
- Linux: X11 (XShm/XTest) first; Wayland through xdg-desktop-portal ScreenCast + RemoteDesktop (user consent, restore tokens) and libei for input.
- iOS: controller plus view-only host through a ReplayKit Broadcast Upload Extension (50 MB memory limit, so use hardware H.264 and downscale); no remote input.
- Browser viewer: plain browser WebRTC can reuse the same signaling (controller only).

## 8. Repository structure (create in Phase 0)

```text
setu/
├── AGENTS.md                 # canonical rules for any AI agent (≤ 150 lines)
├── CLAUDE.md                 # imports AGENTS.md + memory/MEMORY.md, Claude-only notes
├── README.md                 # what it is, features, quick start, current status
├── PROGRESS.md               # phase checklist, current step, blockers
├── MASTER_PROMPT.md          # this file: source of truth for scope
├── .claude/skills/
│   ├── next-step/SKILL.md    # /next-step: session start + do the next step
│   └── wrap-up/SKILL.md      # /wrap-up: session end routine
├── memory/
│   ├── MEMORY.md             # living summary (≤ 100 lines)
│   ├── sessions/             # append-only logs: 2026-12-08_P01-S2.md
│   └── backups/              # immutable snapshots: P01_2026-12-10/{MEMORY.md,PROGRESS.md}
├── docs/
│   ├── ARCHITECTURE.md   PROTOCOL.md   SECURITY.md   PLATFORM_NOTES.md
│   └── DECISIONS.md      TESTING.md    ROADMAP.md
├── apps/client/              # Flutter app: windows/, android/ (later macos/, linux/, ios/)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/              # routing, theme, DI, l10n setup
│   │   ├── core/             # config, logging, errors, ids
│   │   ├── features/         # discovery, signaling, session, remote_view, input,
│   │   │                     # keyboard, monitors, file_transfer, clipboard, chat,
│   │   │                     # audio, security, account, settings
│   │   └── l10n/             # app_en.arb, app_bn.arb
│   ├── test/
│   └── integration_test/
├── packages/
│   ├── setu_protocol/        # pure Dart: messages, binary codecs, versioning
│   ├── setu_platform_interface/
│   ├── setu_windows/         # C++: input, monitors, UIA focus, audio endpoints, loopback, IPC
│   └── setu_android/         # Kotlin: projection service, accessibility, IME, playback capture
├── native/rust/
│   ├── setu_core/            # flutter_rust_bridge: OPAQUE, Ed25519, Argon2id, hashing
│   └── setu_service_win/     # Windows LocalSystem service
├── server/
│   ├── signaling/            # Node 26 + TypeScript: src/, test/, Dockerfile, .env.example
│   ├── firebase/             # firestore.rules, firestore.indexes.json
│   └── deploy/               # docker-compose.yml, turnserver.conf, Caddyfile
├── tools/                    # bootstrap, build, release, size report
└── .github/workflows/ci.yml
```

**Docs.** ARCHITECTURE: components, data flows, Mermaid diagrams. PROTOCOL: every message, channel, binary layout and version. SECURITY: threat model, auth flows, crypto choices. PLATFORM_NOTES: section 7, kept current. DECISIONS: ADR log (context, decision, consequences). TESTING: device matrix, manual checklist per phase, performance results. ROADMAP: future features.

## 9. Agent working protocol (put this in AGENTS.md)

**Session start (`/next-step`)**

1. Read AGENTS.md, memory/MEMORY.md, PROGRESS.md and the newest file in memory/sessions/.
2. Tell the user in at most 3 lines: where we are, what is done, what you will do now.
3. Do only the next unchecked step. If it will not fit one session, split it in PROGRESS.md first.

**While working**

- Small commits with Conventional Commit messages.
- Before adding a dependency, check size, license, maintenance and platform support, and add an ADR entry.
- Platform code lives only in `packages/setu_*` or `native/`; shared code uses interfaces and capability flags.
- Ask the user before paid services, credentials, licensing choices, deleting data, or anything irreversible.
- Never commit secrets; use a gitignored `.env` plus `.env.example`.

**Session end (`/wrap-up`)**

1. Run `flutter analyze`, `flutter test` and the server tests; fix failures or record them.
2. Update PROGRESS.md (tick boxes, set the next step).
3. Write `memory/sessions/YYYY-MM-DD_PXX-SY.md` (template below).
4. Rewrite memory/MEMORY.md so it stays at 100 lines or fewer: replace stale lines instead of appending.
5. If a phase is finished: copy MEMORY.md and PROGRESS.md into `memory/backups/PXX_YYYY-MM-DD/` (never edit backups), update the README status, and ask the user to run that phase's checklist in docs/TESTING.md.
6. Stop and summarize for the user in their language.

**Recovery.** If memory is missing or contradicts the code, rebuild MEMORY.md from the newest backup, the session logs and `git log`. Never invent history.

**Templates**

File `CLAUDE.md`:

```markdown
@AGENTS.md
@memory/MEMORY.md

## Claude Code
- Start a session with /next-step and end it with /wrap-up.
```

File `.claude/skills/next-step/SKILL.md` (the `---` frontmatter must be the very first line):

```markdown
---
name: next-step
description: Start a work session and do the next unchecked step in PROGRESS.md
disable-model-invocation: true
---
Follow "Session start" in AGENTS.md, do exactly one step, then follow "Session end".
```

File `.claude/skills/wrap-up/SKILL.md`:

```markdown
---
name: wrap-up
description: Close the session with tests, PROGRESS.md, session log, MEMORY.md and backups
disable-model-invocation: true
---
Follow "Session end" in AGENTS.md step by step.
```

File `PROGRESS.md`:

```markdown
# PROGRESS
Current: P01 · Step 1.2 — mDNS advertise/browse
Needs user: —

## P00 Foundation — done 2026-12-08
- [x] 0.1 Monorepo + docs skeleton
## P01 Identity & LAN discovery — in progress
- [x] 1.1 Device key pair in setu_core
- [ ] 1.2 mDNS advertise/browse (done when: two devices list each other in < 3 s)
```

File `memory/MEMORY.md`:

```markdown
# MEMORY — keep ≤ 100 lines; rewrite, don't append
Updated: 2026-12-08 · Phase P01 · Step 1.2
## Current state
## Key decisions (ADR ids)
## Gotchas / never repeat
## Versions & environment
## Next step
```

File `memory/sessions/2026-12-08_P01-S2.md`:

```markdown
# 2026-12-08 · P01 · Session 2
Goal: … | Done: … | Files: … | Decisions: … | Problems: … | Next: …
```

## 10. Phases (each 1–3 sessions; break each into numbered steps in PROGRESS.md)

| Phase | Build | Done when |
|---|---|---|
| P0 Foundation | Repo per section 8; AGENTS, CLAUDE, README, PROGRESS; memory/ and skills; docs skeletons; Flutter app (Windows + Android) with en/bn localization and an empty home screen; `setu_core` flutter_rust_bridge hello; server `/health` with tests; CI. Verify and record current versions. | `flutter run -d windows` and an Android build work; CI is green; `/health` returns 200 |
| P1 Identity & LAN discovery | Device key pair and name; mDNS advertise/browse; UDP multicast fallback; manual IP; Android multicast lock and local-network permission flow; Windows firewall rule for development | Two devices on one Wi-Fi see each other within 3 s; manual IP works |
| P2 LAN session | Host-side local WebSocket signaling (port 47801); PeerConnection; `ctrl`, `input`, `motion` channels; connection-state UI; mandatory host Accept dialog; reconnect | PC↔PC and PC↔phone connect with the internet switched off and show live RTT |
| P3 Screen streaming | Windows capture (primary monitor); Android MediaProjection service; viewer; quality presets; stats overlay | All four directions show a live screen; LAN latency is measured and logged |
| P4 Remote input & smart keyboard | SendInput (mouse, scan codes, Unicode); Android accessibility gestures, global actions and text, with the disclosure screen; desktop, touchpad and direct input layers; extra-keys bar; IME delta handling; auto keyboard on focused fields | Bengali typed on the phone appears in Notepad; the PC can tap, scroll and press Back on a phone |
| P5 Security | One-time code; permanent password through OPAQUE; channel binding; trusted devices; live permissions; rate limits; host banner and notification; session log; anti-scam warning; threat model in SECURITY.md | Wrong secrets always fail; a tampered fingerprint aborts the session; the security checklist passes |
| P6 Online mode | Server: WSS, Ed25519 registration, 9-digit ephemeral and permanent IDs, presence, connect relay, TURN credentials; Compose deploy (signaling + coturn + Caddy). Client: connect by ID, path indicator | A phone on mobile data controls a home PC by ID; it still works through TURN when P2P fails |
| P7 Accounts | Guest mode by default; Firebase Auth (Android plugin, Windows REST); token verification; My devices; aliases; account trust; account switcher; deny-all Firestore rules | After signing in on two devices, each sees the other online and connects in one tap |
| P8 Multi-monitor | Enumerate, switch, All view, one window per monitor, hot-plug, DPI mapping | Two or three mixed-DPI monitors are controlled accurately from phone and PC |
| P9 File transfer | Chunking, backpressure, resume, SHA-256, queue UI, drag-and-drop, Android share target, folders, path sanitizing | A 5 GB file survives a Wi-Fi drop and resumes; hashes match; zero bytes touch the server |
| P10 Clipboard & chat | Text clipboard sync with toggles; chat | Copy on the PC, paste on the phone, and back |
| P11 Audio | Remote mic into a virtual cable (detect, guide, default-device toggle); system audio (OFF by default) | Speaking on the phone types text through Win+H on the PC; system audio plays only when enabled |
| P12 Windows unattended | Service + SYSTEM host engine in the console session; desktop following; SendSAS; start at boot; strict-ACL IPC | UAC prompts and the lock screen are controllable; it reconnects after a reboot with nobody at the PC |
| P13 Android stay-available | Persistent projection mode; battery exemption; lock handling; Advanced Protection detection; optional FCM wake | The phone stays reachable for 8 hours with the screen unlocked, and shows clear messages when it cannot |
| P14 Performance | Measure size, CPU, RAM and latency against section 2; hardware H.264 where available (a Windows Media Foundation encoder only if CPU is over budget); adaptive FPS; strip unused ABIs and assets | The report in docs/TESTING.md meets the budgets |
| P15 Release | Inno Setup installer (service, firewall), optional code signing, small self-updater (signed manifest), Android release signing and developer verification, privacy policy, server hardening, final README | Clean-machine install, upgrade and uninstall tests pass on Windows 10, Windows 11 and Android |

**Fast track (the user's priority, 2026-12-08; ADR-0016).** Right after P0, build a usable
"phone controls my Windows PC" path first: on the same Wi-Fi, then from anywhere. It takes the needed
slices of P1–P6 (manual IP + discovery, LAN session, Windows capture, Windows input from the phone,
access password through a vetted PAKE in `setu_core`, online mode by ID) plus "Start with Windows"
(per-user, at sign-in; the pre-sign-in service stays P12) and local installers in `installers/`
(gitignored). Online mode runs on Cloudflare Workers + Durable Objects (signaling, WebSocket
Hibernation) and Cloudflare Realtime TURN instead of the VPS stack; the Node server and the Compose
deploy remain the self-hosting option. Afterwards the phases continue with their remaining parts.
Security rules (section 2) apply to the fast track in full: deny by default, host banner with
one-tap disconnect, no hand-rolled crypto.

**Backlog (docs/ROADMAP.md):** macOS, Linux, iOS (controller + view-only host), browser viewer, Wake-on-LAN, virtual display for headless PCs, webcam passthrough, local session recording, remote terminal, type-to-speak, our own signed virtual mic driver, device groups.

## 11. Testing

- Unit: protocol codecs, OPAQUE flow, resume logic, ID formatting, coordinate mapping, path sanitizer.
- Integration: two app instances on one Windows PC (loopback LAN); Windows ↔ Android emulator; real phones; server WebSocket tests (vitest).
- Manual matrix in docs/TESTING.md: Windows 10 22H2 and Windows 11; Android 10, 12, 14, 15, 16 and 17; single and multi-monitor (mixed DPI); same LAN, different NATs, mobile data (TURN).
- Security: wrong passwords, replay, tampered fingerprints, path traversal in file names, oversized messages, ID enumeration.

## 12. First action

Do Phase 0 only. Before writing code, list the versions you verified and ask the user to confirm `APP_NAME`, `ORG_ID`, and whether to use placeholder server and Firebase settings for now.
