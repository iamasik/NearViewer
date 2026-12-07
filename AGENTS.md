# AGENTS.md — working rules for any AI agent on Setu

Setu is a lightweight, cross-platform remote desktop: Flutter client, Rust crypto core, Node.js signaling
server. `MASTER_PROMPT.md` is the source of truth for scope. This file is the working protocol (keep it
at 150 lines or fewer). `SESSION_PROMPT.md` is the hand-off for the next session.

## Language
- The user often writes in Bengali. Reply in the user's language.
- Write all code, comments, docs, commit messages and memory files in English.

## Hard rules (MASTER_PROMPT §2, condensed)
1. **Lightweight first.** No Electron, WebView UI or heavy frameworks. Every dependency gets an ADR in
   docs/DECISIONS.md (size, license, maintenance, platforms). Idle = ~0% CPU and no traffic beyond a
   heartbeat. Create WebRTC objects only when a session starts.
2. **Budgets.** Windows installer ≤ 40 MB; Android arm64 APK ≤ 35 MB; idle RAM ≤ 120 MB desktop and
   ≤ 100 MB Android; LAN glass-to-glass latency ≤ 100 ms at 1080p30.
3. **Privacy.** Servers only introduce devices. No telemetry by default. Logs stay on the device.
4. **Security.** Deny by default. The host always sees who is connected and can disconnect in one tap.
   No hand-rolled crypto. Secrets never go into git, chat, logs or source code.
5. **Cross-platform.** Shared Dart code never imports platform code. OS features sit behind interfaces
   in `packages/setu_*` and expose capability flags; unsupported features are hidden, not broken.
6. **Small steps.** One PROGRESS.md step per session. Never start the next phase without the user's OK.
   Keep the app runnable on Windows and Android after every step.
7. **Licenses.** Never copy GPL/AGPL code (RustDesk, Sunshine, Moonlight). Prefer MIT, BSD, Apache-2.0.
8. **Verify, don't assume.** Check current versions and platform rules, pin them, record them in
   memory/MEMORY.md.

## Repository map
```text
apps/client/                     Flutter app (Windows + Android now; macOS, Linux, iOS later)
packages/setu_protocol/          pure Dart: message envelope {v, t}, codecs, versioning
packages/setu_platform_interface/ pure Dart: OS feature interfaces + capability flags
packages/setu_windows|android/   federated plugin implementations (Pigeon) — not created yet
native/rust/setu_core/           Rust crypto core through flutter_rust_bridge — not created yet
native/rust/setu_service_win/    Windows LocalSystem service (P12)
server/signaling/                Node 26 + TypeScript signaling server (Fastify, zod, vitest)
server/firebase/  server/deploy/ Firestore rules (deny all); Docker Compose deploy (P6)
docs/                            ARCHITECTURE PROTOCOL SECURITY PLATFORM_NOTES DECISIONS TESTING ROADMAP
memory/                          MEMORY.md (living summary), sessions/ (logs), backups/ (immutable)
tools/                           bootstrap, dev-env, check scripts
```
The Dart code is one pub workspace (root `pubspec.yaml`, one `pubspec.lock`, one root
`analysis_options.yaml`). The server is a separate npm project.

## Toolchain (Windows dev machine)
- Toolchain root: `E:\DevTools` (Flutter, JDK 21, Android SDK, Rust, portable Node 26, pub cache).
  Install or repair with `tools/bootstrap.ps1`; admin-only parts are in `tools/bootstrap-admin.ps1`.
- In every new PowerShell, first run `. .\tools\dev-env.ps1`. It puts the pinned tools first on PATH.
  The system Node is 22; the server needs Node 26, which only dev-env provides.
- Full local check (same as CI where possible): `powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1`.
- The repo path contains a space ("Remote Control"); quote paths in every command.

## Session start (`/next-step`, or the user pastes SESSION_PROMPT.md)
1. Read AGENTS.md, memory/MEMORY.md, PROGRESS.md, SESSION_PROMPT.md and the newest file in
   memory/sessions/.
2. Check "Needs user" in PROGRESS.md. If a blocker is still open, ask the user before working around it.
3. Tell the user in at most 3 lines, in their language: where we are, what is done, what you do now.
4. Do only the step named "Current" in PROGRESS.md. If it will not fit one session, split it in
   PROGRESS.md first.

## While working
- Small commits with Conventional Commit messages (`feat:`, `fix:`, `docs:`, `chore:`, `ci:`, `test:`,
  `refactor:`, `build:`), optionally scoped: `feat(client): …`.
- Before adding a dependency, check size, license, maintenance and platform support; add an ADR.
- Platform code lives only in `packages/setu_*` or `native/`; shared code uses interfaces and flags.
- Ask the user before paid services, credentials, licensing choices, deleting data, or anything
  irreversible.
- Never commit secrets: use a gitignored `.env` plus a committed `.env.example`.
- Keep docs current: messages → docs/PROTOCOL.md, auth → docs/SECURITY.md, OS rules →
  docs/PLATFORM_NOTES.md, choices → docs/DECISIONS.md.

## Session end (`/wrap-up`) — mandatory, in this order
1. Run `tools/check.ps1` (Flutter analyze + tests, Dart tests, server typecheck + tests). Fix failures
   or record them in PROGRESS.md and the session log.
2. Update PROGRESS.md: tick finished boxes, set "Current" to the next step, update "Needs user".
3. Write `memory/sessions/YYYY-MM-DD_PXX-SY.md` (template below).
4. Rewrite memory/MEMORY.md so it stays at 100 lines or fewer: replace stale lines, don't append.
5. Rewrite SESSION_PROMPT.md for the next session: status, the exact next task with its "done when",
   files to read, and what the user must do first.
6. Update every other .md the session affected (README status, docs/*).
7. If a phase is finished: copy MEMORY.md and PROGRESS.md into `memory/backups/PXX_YYYY-MM-DD/`
   (never edit backups), update the README status, and ask the user to run that phase's checklist in
   docs/TESTING.md.
8. Commit: `git add -A`, check `git status` (no secrets, no build output), then
   `git commit -m "<type>: <summary>"`. Every session ends with a clean working tree.
9. Stop and summarize for the user in their language: done, verified, next, and what they must do.

## Recovery
If memory is missing or contradicts the code, rebuild memory/MEMORY.md from the newest backup, the
session logs and `git log`. Never invent history.

## Templates
Session log `memory/sessions/2026-12-08_P01-S2.md` (P01 = phase, S2 = second session of that phase):
```markdown
# 2026-12-08 · P01 · Session 2
Goal: … | Done: … | Files: … | Decisions: … | Problems: … | Next: …
```
