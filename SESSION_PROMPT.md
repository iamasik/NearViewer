# SESSION PROMPT — paste this whole file into a new Claude Code session

> The last session rewrites this file for the next one. Last updated: 2026-12-08, after session
> P00-S1. Next: **P00 · Step 0.7**.

You are continuing **Setu**, a lightweight cross-platform remote desktop (Flutter client, Rust crypto
core, Node.js signaling server), in `e:\Data\Projects\Remote Control` (git, branch `main`).
Talk to the user in **Bengali**. Write all code, comments, docs, commit messages and memory in English.

## 1. Load context first (in this order)
1. `AGENTS.md`: rules, session routines, toolchain notes.
2. `memory/MEMORY.md`: current state, decisions, gotchas, pinned versions.
3. `PROGRESS.md`: the checklist. The "Current" line is this session's step; read "Needs user".
4. `memory/sessions/2026-12-08_P00-S1.md`: the newest session log.
5. For this step only: `MASTER_PROMPT.md` §3 (stack), §5 (crypto core) and §8 (repo layout);
   `docs/DECISIONS.md`; `native/README.md`.

Then tell the user in at most 3 lines (Bengali) where we are, what is done and what you will do now.

## 2. Where we are
- Phase **P00 Foundation**: steps 0.1–0.6 are done (session P00-S1, 2026-12-08).
- Working and verified: Flutter 3.50.2 client (en/bn, empty home screen; analyze clean, 4 widget
  tests, Android debug APK builds); pure Dart packages `setu_protocol` and `setu_platform_interface`
  (22 tests); signaling server `GET /health` on Node 26 (10 tests, Docker container healthy);
  CI workflow written and YAML-checked.
- Not done yet: Windows desktop build (needs Visual Studio Build Tools), Rust/flutter_rust_bridge,
  platform plugins, a CI run on GitHub (no remote yet).

## 3. This session's task: Step 0.7, native toolchain online
**Done when:** `flutter doctor` shows no errors · `flutter run -d windows` opens the Setu home screen ·
`native/rust/setu_core` returns a greeting through flutter_rust_bridge 2.13 and the home screen shows
it on Windows and in the Android debug build · a Rust unit test passes · CI has a Rust job.

Plan:
1. **Gate.** Ask whether the user ran `tools\bootstrap-admin.ps1`. Check it:
   `. .\tools\dev-env.ps1; flutter doctor -v` (Visual Studio must be found) and Developer Mode
   (`HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock` → `AllowDevelopmentWithoutDevLicense = 1`).
   If either is missing, stop and ask the user to run the script. Never try to elevate yourself.
2. `cd apps\client; flutter build windows --debug`, then run it; confirm the home screen.
3. Toolchain for FRB: `cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked`;
   `rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android`.
4. Create `native/rust/setu_core` (crate with `api::hello::greet(name) -> String`) and wire it to the
   app with flutter_rust_bridge 2.13 (cargokit builds the library for Windows and Android). Choose
   where the generated Dart lives (for example a `packages/setu_core` workspace package that wraps FRB,
   so features never see FRB types) and record the choice in an ADR.
5. Show the greeting on the home screen (add a localized line in en + bn) and test it with a fake.
6. Rust checks: `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test`; add a CI job.
7. ADR for flutter_rust_bridge: size impact, license (MIT/Apache-2.0), maintenance, platforms.

Out of scope: OPAQUE/Ed25519 logic (P1/P5) and the platform plugins (step 0.8).

## 4. Watch out (details in memory/MEMORY.md)
- In every PowerShell call, run `. .\tools\dev-env.ps1;` before toolchain commands. The system Node
  is 22; only dev-env provides Node 26.
- The repo path contains a space: quote paths. Never dump environment variables.
- Android SDK packages: `E:\DevTools\android-sdk\cmdline-tools\latest\bin\android.exe --no-metrics sdk install <name/version>`
  (slash names). PowerShell → `.bat` calls split `a;b` at the `;`.
- Import Material from `package:material_ui/material_ui.dart` (the framework's copy is deprecated).
- The app may depend on Flutter plugins (FRB's cargokit is one) only once Developer Mode is on.

## 5. Session end (mandatory, in this order; see AGENTS.md "Session end")
1. `powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1 -Android -Windows`; fix
   failures or record them.
2. Update `PROGRESS.md`: tick boxes, set "Current", update "Needs user".
3. Write `memory/sessions/YYYY-MM-DD_P00-S2.md` (template in AGENTS.md).
4. Rewrite `memory/MEMORY.md` (100 lines or fewer; replace stale lines).
5. **Rewrite this file (`SESSION_PROMPT.md`) for the next session**: the header, sections 2–4 and
   the file list in section 1.
6. Update other affected docs (README status, docs/DECISIONS.md, docs/TESTING.md, …).
7. `git add -A`, check `git status` (no secrets, no build output), then
   `git commit -m "<type>: <summary>"`. Leave the working tree clean.
8. Summarize for the user in Bengali: what was done, what was verified, what is next and what they
   must do. Then stop.
