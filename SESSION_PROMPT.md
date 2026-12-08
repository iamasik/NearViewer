> The last session rewrites this file for the next one. Last updated: 2026-12-08, after session
> P00-S3. Next: **FT1** (fast track step 1, which also closes P00 step 0.9).

You are continuing **NearViewer** (internal codename **Setu**), a lightweight cross-platform remote
desktop (Flutter client, Rust core through flutter_rust_bridge, Node.js signaling server), in
`e:\Data\Projects\Remote Control` (git, branch `main` tracking `origin/main` =
https://github.com/iamasik/NearViewer.git). Talk to the user in **Bengali**. Write all code,
comments, docs, commit messages and memory in English. The app UI is **English only** for now.

## 1. Load context first (in this order)
1. `AGENTS.md`: rules (incl. user rules 9–11), session routines, toolchain notes.
2. `memory/MEMORY.md`: current state, user rules, decisions, gotchas, pinned versions.
3. `PROGRESS.md`: the checklist. "Current" is this session's step; read "Needs user".
4. `memory/sessions/2026-12-08_P00-S3.md`: the newest session log.
5. For this step only: `MASTER_PROMPT.md` §10 "Fast track", §7 Windows; `docs/DECISIONS.md`
   ADR-0015 and ADR-0016; `packages/README.md`; `installers/README.md`; `docs/TESTING.md` P0
   checklist; `.github/workflows/ci.yml`.

Then post the **session plan** in Bengali (AGENTS.md "Session start" step 3): where we are, numbered
steps with time estimates, the total, and what the user will see at the end.

## 2. Where we are
- P00 0.1–0.8 done. Windows and Android apps show real capability chips from the new Pigeon
  plugins `setu_windows` (C++) and `setu_android` (Kotlin). GitHub push works again (GCM stores
  the login). The first CI run failed at "Rust toolchain (pinned)" (Dart and Rust jobs).
- The user changed priorities: a working "phone controls my PC" system as fast as possible, on the
  LAN and then from anywhere (fast track FT1–FT6 in PROGRESS.md, ADR-0016). Online mode will run on
  Cloudflare Workers + Durable Objects + Realtime TURN (FT6).

## 3. This session's task: FT1
**Done when:** CI is green on GitHub; P0 is closed (checklist items the agent can verify are ticked,
backup `memory/backups/P00_<date>/` with MEMORY.md + PROGRESS.md, README status updated); the
Windows app has a Settings screen with a "Start with Windows" switch that, when on, makes the app
start minimized after a restart and sign-in; `installers/` holds a release arm64 APK and a Windows
setup exe built by `tools/package.ps1`, and both install.

Plan:
1. CI: quote the targets in every `rustup toolchain install` step (for example
   `--target "${RUST_TARGETS// /,}"` or one `rustup target add $RUST_TARGETS` after installing the
   toolchain); push, watch the run (GitHub API without login works for run/job status). Fix until
   green. Then close 0.9: P0 checklist, backup, README status.
2. Design first: a small Settings screen in Figma (Windows; Android shows only what applies),
   reached from the home header. No em dashes, no gradients.
3. `setu_windows`: Pigeon methods `isLaunchAtStartupEnabled()` / `setLaunchAtStartup(bool)` writing
   `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` value `NearViewer` = `"<exe>" --autostart`
   (no admin). Expose it in `setu_platform_interface` behind a capability flag (`launchAtStartup`);
   Android reports false and hides the switch. When started with `--autostart`, the window starts
   minimized (runner `main.cpp` reads the flag). Dart tests with a fake API and a channel round trip.
4. Packaging (check versions and licenses first, ADR): Inno Setup 6 portable/user install in
   `E:\DevTools`, script in `tools/installer/` (per-user install, no admin, Start menu entry,
   optional "Start with Windows" task, uninstaller removes the Run value);
   `tools/package.ps1` builds `flutter build apk --release --split-per-abi` (copy arm64) and
   `flutter build windows --release`, then the installer, into `installers/` as
   `NearViewer-<version>-arm64.apk` and `NearViewer-<version>-setup.exe`. Record sizes in
   docs/TESTING.md (Windows installer budget ≤ 40 MB, arm64 APK ≤ 35 MB).
5. Verify: toggle on, restart (ask the user before rebooting their PC; or verify the Run value and
   launch the exact command line), screenshots on Windows and Android, `tools/check.ps1 -Android
   -Windows`.

Out of scope: discovery and sessions (FT2), streaming (FT3), input (FT4), Cloudflare (FT6).

## 4. Watch out (details in memory/MEMORY.md)
- `. .\tools\dev-env.ps1;` first in every PowerShell call. Quote paths (spaces in the repo path and
  the user profile). Never print environment variables. Avoid `Set-Location` (use Push/Pop-Location).
- The PC is slow (2 cores): one heavy build at a time. Android release Rust builds may take long the
  first time. Use few agents (at most one, for Figma).
- Emulator: `$env:ANDROID_AVD_HOME='E:\DevTools\avd'; & "$env:ANDROID_HOME\emulator\emulator.exe"
  -avd nv_api36`; wait for `sys.boot_completed`; give the debug app ~20 s before a screenshot.
- Never reboot the user's PC without asking. Never commit anything in `installers/` except README.
- UI copy: English only, no em dashes, follow the Figma design; animations run once and respect
  reduce motion.

## 5. Session end (mandatory, in this order; see AGENTS.md "Session end")
1. `powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1 -Android -Windows`; fix
   failures or record them.
2. Update `PROGRESS.md`: tick boxes, set "Current" (next: FT2), update "Needs user".
3. Write `memory/sessions/YYYY-MM-DD_FT1-S1.md` (template in AGENTS.md).
4. Rewrite `memory/MEMORY.md` (100 lines or fewer; replace stale lines).
5. **Rewrite this file (`SESSION_PROMPT.md`) for the next session.**
6. Update other affected docs (README status, docs/*, screenshots); P00 backup if not done.
7. `git add -A`, check `git status` and the staged diff (no secrets, no build output, nothing from
   `installers/` but README), commit, then `git push`. Leave the working tree clean.
8. Post the **session summary** in Bengali (AGENTS.md "Session end" step 9). Then stop.
