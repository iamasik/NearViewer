# AGENTS.md — working rules for any AI agent on Setu (brand: NearViewer)

Setu is the internal codename of **NearViewer**, a lightweight, cross-platform remote desktop: Flutter
client, Rust crypto core, Node.js signaling server. The brand and its domain (`nearviewer.com`) are
placeholders that may change: every brand value lives in docs/BRAND.md. `MASTER_PROMPT.md` is the
source of truth for scope. This file is the working protocol (keep it at 150 lines or fewer).
`SESSION_PROMPT.md` is the hand-off for the next session.

## Language
- The user often writes in Bengali. Reply in the user's language.
- Write all code, comments, docs, commit messages and memory files in English.
- App UI text: English only for now (ADR-0014); keep every string in ARB files.

## Hard rules (MASTER_PROMPT §2 condensed, plus the user's rules 9–11)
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
9. **Self-contained.** Installing our app is enough: no separate drivers, runtimes or other apps
   (Windows: ship the MSVC runtime next to the exe). A feature that truly needs a system component is
   optional, hidden by its capability flag, and explained in the UI.
10. **Platform standards and reach.** Follow each OS's current store, signing, privacy, accessibility
    and coding guidelines so publishing never needs a rewrite. Support Android 8.0 (API 26) to the
    newest, Windows 10 22H2 and 11, and macOS/iOS from mid-age to the newest (support matrix in
    docs/PLATFORM_NOTES.md).
11. **Brand in one place.** User-visible names, ids and domains come from docs/BRAND.md, which lists
    every file that uses them. Code names (`setu_*`, `SETU_*`) are internal and stay on a rebrand.

## Repository map
```text
apps/client/                     Flutter app (Windows + Android now; macOS, Linux, iOS later)
packages/setu_protocol/          pure Dart: message envelope {v, t}, codecs, versioning
packages/setu_platform_interface/ pure Dart: OS feature interfaces + capability flags
packages/setu_core/              Dart API of the Rust core; Native Assets hook builds the crate
packages/setu_windows|android/   federated plugin implementations (Pigeon) — not created yet
native/rust/setu_core/           Rust core through flutter_rust_bridge 2.13 (hello now, crypto later)
native/rust/setu_service_win/    Windows LocalSystem service (P12)
server/signaling/                Node 26 + TypeScript signaling server (Fastify, zod, vitest)
server/firebase/  server/deploy/ Firestore rules (deny all); Docker Compose deploy (P6)
docs/                            ARCHITECTURE PROTOCOL SECURITY PLATFORM_NOTES DECISIONS TESTING ROADMAP
                                 BRAND (+ brand/ sources), screenshots/
memory/                          MEMORY.md (living summary), sessions/ (logs), backups/ (immutable)
tools/                           bootstrap, dev-env, check, screenshot scripts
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
3. **Session plan (strict, before any work).** Post a short message in Bengali: where we are (1–2
   lines); numbered steps for this session, each with an estimated time; the total estimate; and what
   the user will be able to see at the end (screens, builds, screenshots).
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
  docs/PLATFORM_NOTES.md, choices → docs/DECISIONS.md, names/logo/colors → docs/BRAND.md.
- UI quality: polished screens with purposeful animation (entrances, transitions, feedback). Respect
  the OS "reduce motion" setting, and never leave an endless animation running when idle (rule 1).
- Visuals: after every UI change, capture screenshots on Windows and Android (emulator or phone) into
  `docs/screenshots/` and link them for the user (`tools/screenshot.ps1`).
- Design first: new screens and icons start in the Figma file "App interface" (memory/MEMORY.md) so the
  user can review them. No "AI slop": no em dashes in UI or design copy, no generic AI gradients;
  icons are realistic and tell a story; colours follow the documented colour psychology.
- Few agents (the user pays for them) and one heavy build at a time (the dev PC has 2 cores).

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
   `git commit -m "<type>: <summary>"`. Every session ends with a clean working tree. Then
   `git push` to GitHub (once the remote exists). Never push `.env` files, keys, keystores or
   credentials; if one was staged, unstage it and add it to `.gitignore` first.
9. **Session summary (strict).** Stop and post short Bengali points: steps finished this session and
   how they were verified; screenshots to look at; what the next session will do (with an estimate);
   what remains after that (rest of this phase and the later phases); what the user must do.

## Recovery
If memory is missing or contradicts the code, rebuild memory/MEMORY.md from the newest backup, the
session logs and `git log`. Never invent history.

## Templates
Session log `memory/sessions/2026-12-08_P01-S2.md` (P01 = phase, S2 = second session of that phase):
```markdown
# 2026-12-08 · P01 · Session 2
Goal: … | Done: … | Files: … | Decisions: … | Problems: … | Next: …
```
