# Installers (local only)

Ready-to-install builds for the user's own devices. Everything in this folder except this README
is ignored by git (see `.gitignore`), so builds never reach GitHub.

| File | For | How to install |
|---|---|---|
| `NearViewer-<version>-arm64.apk` | Android phones (64-bit ARM, almost every phone since 2017) | Copy to the phone and open it, or `adb install -r <file>` with USB debugging on. Allow "Install unknown apps" for the file manager once. |
| `NearViewer-<version>-setup.exe` | Windows 10 22H2 and 11 (x64) | Run it; it installs per user and can start NearViewer with Windows. |

The agent refreshes these files whenever a session changes the app (from fast-track step FT1 on).
Builds are unsigned for now: Windows SmartScreen may warn ("More info" → "Run anyway") until code
signing is set up (docs/PLATFORM_NOTES.md).
