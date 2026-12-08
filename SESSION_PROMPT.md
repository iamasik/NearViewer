> The last session rewrites this file for the next one. Last updated: 2026-12-08, after session
> P00-S2. Next: **P00 · Step 0.8**.

You are continuing **NearViewer** (internal codename **Setu**), a lightweight cross-platform remote
desktop (Flutter client, Rust core through flutter_rust_bridge, Node.js signaling server), in
`e:\Data\Projects\Remote Control` (git, branch `main`, remote `origin` =
https://github.com/iamasik/NearViewer.git). Talk to the user in **Bengali**. Write all code,
comments, docs, commit messages and memory in English. The app UI is **English only** for now.

## 1. Load context first (in this order)
1. `AGENTS.md`: rules (incl. user rules 9–11), session routines, toolchain notes.
2. `memory/MEMORY.md`: current state, user rules, decisions, gotchas, pinned versions.
3. `PROGRESS.md`: the checklist. The "Current" line is this session's step; read "Needs user".
4. `memory/sessions/2026-12-08_P00-S2.md`: the newest session log.
5. For this step only: `MASTER_PROMPT.md` §3 (stack), §7 (platform rules), §8 (layout);
   `docs/DECISIONS.md` (ADR-0007, 0013); `packages/README.md`; `docs/BRAND.md`.

Before the plan: if `git status -sb` shows `main` ahead of `origin/main`, the last push failed on a
stale GitHub login (PROGRESS.md "Needs user" 0). Ask the user to fix the login, then `git push`.

Then post the **session plan** in Bengali (AGENTS.md "Session start" step 3): where we are, numbered
steps with time estimates, the total, and what the user will see at the end.

## 2. Where we are
- P00 steps 0.1–0.7 done, plus 0.7b (the user's requests of 2026-12-08). Working and verified:
  Windows app `nearviewer.exe` and Android debug APK with the NearViewer icon and splash, a home
  screen in the Figma design language, and the Rust core (`setu_core` 0.1.0) greeting through
  flutter_rust_bridge 2.13 Native Assets (16 KB aligned on Android). Rust, Dart and server tests pass.
- Design: Figma file "App interface" (fileKey 9RdFyHw6X8ryok2o80GFhC). Icon direction A applied;
  the user may pick B or C (then re-export the SVGs into docs/brand/ and run
  `tools/brand/render-icons.ps1`).
- Not done: platform plugins (0.8), first CI run on GitHub (0.9).

## 3. This session's task: Step 0.8, federated platform plugins
**Done when:** `packages/setu_windows` (C++/Win32) and `packages/setu_android` (Kotlin) implement
`SetuPlatform` through Pigeon 30.0.4, register via `dartPluginClass`, and report real capability
flags; the home footer counts them on Windows and Android (emulator or phone); tests for the Dart
side of each plugin; ADR for Pigeon; screenshots on both platforms.

Plan:
1. Verify Pigeon's current version and the federated plugin layout for Flutter 3.50 (pub workspace
   members, `flutter: plugin: implements:`); record the ADR (size, license, maintenance).
2. Create `packages/setu_windows` and `packages/setu_android` with `flutter create
   --template=plugin` (keep only the needed platform), Pigeon definitions in `pigeons/`, generated
   code committed.
3. Capabilities to report now (true only when really available): Windows: screen capture (DXGI
   present), input injection (SendInput), multi-monitor count; Android: MediaProjection available,
   accessibility service declared (false until P4), multicast lock possible. Unsupported = false.
4. App: depend on the implementation packages only through the platform interface; the footer and
   a small capabilities list in the "This PC/phone" card show real values.
5. Check on Windows and the emulator (`nv_api36`), take screenshots, run `tools/check.ps1 -Android
   -Windows`.

Out of scope: discovery (P1), sessions (P2), streaming (P3).

## 4. Watch out (details in memory/MEMORY.md)
- `. .\tools\dev-env.ps1;` first in every PowerShell call. Quote paths (spaces in the repo path and
  in the user profile). Never print environment variables.
- The PC is slow (2 cores): one heavy build at a time; the first Android build compiles Rust for 3
  ABIs (~18 min), later builds reuse it. Use few agents.
- Emulator: `$env:ANDROID_AVD_HOME='E:\DevTools\avd'; emulator -avd nv_api36` (WHPX, 16 KB pages).
- Bash-tool heredocs mangle backslash escapes: write such text with the Write/Edit tools.
- UI copy: English only, no em dashes, follow the Figma design; animations run once and respect
  reduce motion.

## 5. Session end (mandatory, in this order; see AGENTS.md "Session end")
1. `powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1 -Android -Windows`; fix
   failures or record them.
2. Update `PROGRESS.md`: tick boxes, set "Current", update "Needs user".
3. Write `memory/sessions/YYYY-MM-DD_P00-S3.md` (template in AGENTS.md).
4. Rewrite `memory/MEMORY.md` (100 lines or fewer; replace stale lines).
5. **Rewrite this file (`SESSION_PROMPT.md`) for the next session.**
6. Update other affected docs (README status, docs/*, screenshots).
7. `git add -A`, check `git status` and the staged diff (no secrets, no build output), commit, then
   `git push`. Leave the working tree clean.
8. Post the **session summary** in Bengali (AGENTS.md "Session end" step 9). Then stop.
