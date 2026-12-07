# setu_platform_interface

Pure Dart interfaces for everything OS-specific in Setu, plus capability flags.

- `SetuPlatform.instance` — the registered implementation; `UnsupportedSetuPlatform` until one
  registers (everything off, so the UI hides every platform feature).
- `SetuCapabilities` — feature flags (screen capture, input injection, multi-monitor, system audio,
  virtual mic, clipboard, focused-text-field events, unattended access). Deny by default.

Implementations (`setu_windows`, `setu_android`, …) `extend SetuPlatform` and register in
`registerWith()` (Flutter calls it through `dartPluginClass`). Shared code never imports them.

Test: `dart test` (in this folder).
