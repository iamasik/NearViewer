# PROGRESS
Current: FT1 — Close P0 (step 0.9) + "Start with Windows" + installers in `installers/`
Needs user:
1. Before FT6 (online mode): create a free Cloudflare account. During FT6 you run `wrangler login`
   once (a browser window) and create a TURN key in the dashboard (Realtime → TURN); keys go into
   Worker secrets, never into chat or git.
2. Check the home screen on your PC: it reports **2 displays**. Tell the agent if that is wrong.
3. Review the Figma file "App interface" (new: "Supports" chips on both Home frames; icon
   directions A/B/C) and pick an app icon direction (A "N Bridge" is applied).
4. After FT1: install `installers/NearViewer-*-arm64.apk` on your phone and the setup exe on your
   PC (or connect the phone with USB debugging and the agent installs it).
5. Before P15: buy `nearviewer.com` (placeholder today) and register the package `com.nearviewer.app`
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
- [x] 0.8 Federated plugins `setu_windows` (C++) + `setu_android` (Kotlin) with Pigeon 30.0.4
      (ADR-0015), registered via `dartPluginClass`; real capability probes; "Supports" chips and
      footer count on Windows (4 features, 2 displays) and the Android emulator (2 features)
- [ ] 0.9 Phase 0 acceptance — done inside FT1 (done when: CI is green on GitHub; P0 checklist in
      docs/TESTING.md passes; backup `memory/backups/P00_<date>/`; README status updated).
      First CI run (push of 2026-12-08) failed in the Dart and Rust jobs at "Rust toolchain
      (pinned)": likely `--target $RUST_TARGETS` unquoted (rustup reads extra targets as
      toolchain names); server jobs passed.

## Fast track: phone controls PC (user priority 2026-12-08, ADR-0016) — next
One step per session. LAN control is usable after FT4; control from anywhere after FT6.
- [ ] FT1 Close P0 (0.9) + Windows "Start with Windows" toggle in a Settings screen (per-user Run
      entry through `setu_windows`, starts minimized at sign-in) + `tools/package.ps1`: release
      arm64 APK and an Inno Setup installer (ADR) into `installers/` (gitignored)
      (done when: after a restart and sign-in the app is running; both installers exist and install)
- [ ] FT2 LAN session: host WebSocket signaling on port 47801, phone connects by IP or from the
      mDNS list, flutter_webrtc (ADR) PeerConnection + `ctrl` channel, host Accept dialog, host
      banner with one-tap disconnect, live RTT (done when: phone and PC connect with internet off)
- [ ] FT3 Screen streaming PC → phone: Windows capture of the primary monitor, viewer with pinch
      zoom and pan, quality Auto (done when: the phone shows the live PC screen on Wi-Fi)
- [ ] FT4 Remote input phone → PC: `SendInput` in `setu_windows` (mouse, wheel, keys, Unicode text),
      touchpad and direct-touch modes, keyboard bar (done when: the phone fully drives the PC on LAN)
- [ ] FT5 Unattended access password through a vetted PAKE in `setu_core` (no hand-rolled crypto),
      trusted devices, rate limits (done when: wrong passwords always fail; required before FT6)
- [ ] FT6 Online mode on Cloudflare: Worker + Durable Object signaling by device ID, Realtime TURN
      credentials, `wrangler` deploy (user login), path indicator (done when: a phone on mobile data
      controls the home PC by ID)

## Later phases (split into steps when the phase starts; never start one without the user's OK)
The fast track covers the core of P01–P06 for Windows hosts; each phase below then adds its rest.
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
      (pre-sign-in service; FT1 only starts the app at sign-in)
- [ ] P13 Android stay-available — reachable for 8 h with the screen unlocked; clear messages otherwise
- [ ] P14 Performance — report in docs/TESTING.md meets the budgets; input-to-photon latency beats
      TeamViewer and AnyDesk on the same LAN
- [ ] P15 Release — clean install, upgrade and uninstall pass on Windows 10, 11 and Android
