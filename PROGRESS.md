# PROGRESS
Current: P00 · Step 0.8 — Federated plugins `setu_windows` (C++) + `setu_android` (Kotlin) with Pigeon
Needs user:
0. **GitHub push is blocked** by a stale stored login ("Invalid username or token"). Remove the
   `git:https://github.com` entries in Windows Credential Manager (Control Panel → Credential Manager
   → Windows Credentials), then run `git push -u origin main` in the repo (a GitHub sign-in window
   opens) or ask the agent to push. The 3 commits of session P00-S2 are waiting locally.
1. Review the Figma file "App interface" (Foundations: icon directions A/B/C; Android and Windows
   screens; prototype flows) and send feedback. Pick an app icon direction (A "N Bridge" is applied).
2. Optional: connect an Android phone with USB debugging on, for real-device tests and screenshots
   (the API 36 emulator with 16 KB pages works on this PC).
3. Before P15: buy `nearviewer.com` (placeholder today) and register the package `com.nearviewer.app`
   for Android developer verification when it opens.

## P00 Foundation — in progress
- [x] 0.1 Versions verified and pinned; monorepo + docs skeletons; agent workflow (AGENTS, CLAUDE,
      README, PROGRESS, SESSION_PROMPT, memory/, skills); git init
- [x] 0.2 Toolchain: `tools/bootstrap.ps1` (user space, `E:\DevTools`), `dev-env.ps1`, `check.ps1`;
      admin part prepared in `bootstrap-admin.ps1`
- [x] 0.3 Pure Dart packages in a pub workspace: `setu_protocol` (envelope `{v,t}`, version check) and
      `setu_platform_interface` (`SetuPlatform`, `SetuCapabilities`)
- [x] 0.4 Flutter client (Windows + Android): Riverpod, go_router, material_ui, en/bn ARB, empty home
      screen, widget tests; Android debug APK builds
- [x] 0.5 Signaling server: Node 26 + Fastify + zod, `GET /health`, vitest, Dockerfile (container healthy)
- [x] 0.6 CI workflow written: Dart checks, Android + Windows builds, server tests, Docker smoke test
- [x] 0.7 Native toolchain online: `flutter doctor` clean; the Windows app runs; `setu_core` (Rust)
      greets through flutter_rust_bridge 2.13 (Native Assets hook) on Windows and Android (16 KB
      aligned); Rust unit tests; CI Rust job
- [x] 0.7b User requests (2026-12-08): brand NearViewer (`com.nearviewer.app`, docs/BRAND.md);
      Figma design (icon, tokens, screens, flows); realistic app icon + splash on Android and
      Windows; animated home in the design language; English-only UI; screenshots; app-local MSVC
      runtime; session plan/summary rules
- [ ] 0.8 Federated plugins `setu_windows` (C++) + `setu_android` (Kotlin) with Pigeon, registered via
      `dartPluginClass` (done when: the home footer counts real capability flags on both platforms)
- [ ] 0.9 Phase 0 acceptance (done when: CI is green on GitHub; P0 checklist in docs/TESTING.md passes;
      backup `memory/backups/P00_<date>/`; README status updated)

## Later phases (split into steps when the phase starts; never start one without the user's OK)
- [ ] P01 Identity & LAN discovery — two devices on one Wi-Fi see each other within 3 s; manual IP works
- [ ] P02 LAN session — PC↔PC and PC↔phone connect with the internet off and show live RTT
- [ ] P03 Screen streaming — all four directions show a live screen; quality Auto/HD/Medium/Low switches
      without renegotiation; LAN latency measured and logged
- [ ] P04 Remote input & smart keyboard — local cursor, instant clicks and keys, smooth pixel scrolling;
      Bengali typed on the phone appears in Notepad; PC taps, scrolls and presses Back on a phone
- [ ] P05 Security — wrong secrets always fail; a tampered fingerprint aborts; security checklist passes
- [ ] P06 Online mode — a phone on mobile data controls a home PC by ID; works through TURN
- [ ] P07 Accounts — after sign-in on two devices, each sees the other online and connects in one tap
- [ ] P08 Multi-monitor — 2–3 mixed-DPI monitors controlled accurately from phone and PC
- [ ] P09 File transfer — a 5 GB file survives a Wi-Fi drop and resumes; hashes match; zero bytes on server
- [ ] P10 Clipboard & chat — copy on the PC, paste on the phone, and back
- [ ] P11 Audio — phone speech types through Win+H on the PC; system audio only when enabled
- [ ] P12 Windows unattended — UAC and lock screen controllable; reconnects after reboot unattended
- [ ] P13 Android stay-available — reachable for 8 h with the screen unlocked; clear messages otherwise
- [ ] P14 Performance — report in docs/TESTING.md meets the budgets; input-to-photon latency beats
      TeamViewer and AnyDesk on the same LAN
- [ ] P15 Release — clean install, upgrade and uninstall pass on Windows 10, 11 and Android
