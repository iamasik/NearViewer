# Brand

The brand is a placeholder chosen on 2026-12-08 and may change. This file is the single place that
holds the brand values and lists every file that uses them, so a rebrand is a checklist, not a hunt.
Internal code names stay as they are on a rebrand: Dart packages and Rust crates `setu_*`, the
Flutter package `setu`, environment variables `SETU_*`, Docker image `setu-signaling`.

## Values

| Key | Value | Notes |
|---|---|---|
| Product name | **NearViewer** | Shown to users. Not translated (also in Bengali UI). |
| Domain | `nearviewer.com` | Planned purchase; until then a placeholder. |
| Application id / bundle id | `com.nearviewer.app` | Android `applicationId` + `namespace`; later iOS/macOS bundle id. Becomes permanent at the first Play Store upload, so settle the brand before P15. |
| Publisher / company | NearViewer | Windows version resource `CompanyName`. |
| Windows binary | `nearviewer.exe` | CMake `BINARY_NAME`. |
| Signaling server (P6) | `signal.nearviewer.com` | Placeholder; TURN later `turn.nearviewer.com`. |
| Codename | Setu (সেতু, "bridge") | Internal only. |

## Where the values live

| Value | File |
|---|---|
| Product name (Dart) | `apps/client/lib/app/brand.dart` (`Brand.name`, `Brand.domain`) |
| Product name (Android launcher) | `apps/client/android/app/src/main/res/values/strings.xml` (`app_name`) |
| Application id, namespace | `apps/client/android/app/build.gradle.kts` |
| Kotlin package folder | `apps/client/android/app/src/main/kotlin/com/nearviewer/app/MainActivity.kt` |
| Windows exe name, window title, version strings | `apps/client/windows/CMakeLists.txt` (`BINARY_NAME`, `APP_DISPLAY_NAME`, `APP_PUBLISHER`), used by `runner/main.cpp` and `runner/Runner.rc` |
| App description | `apps/client/pubspec.yaml` |
| Logo and app icons | `docs/brand/` (sources) and the generated icons listed below |
| Docs | `README.md` title, `AGENTS.md` intro, `MASTER_PROMPT.md` §0 |

Generated icons: `apps/client/android/app/src/main/res/mipmap-*` and `drawable*` (launcher, adaptive,
monochrome, splash), `apps/client/windows/runner/resources/app_icon.ico`.

## Rename checklist

1. Change the values above in every listed file (search the repo for the old name and domain).
2. Before the first Play Store upload only: change the application id and move `MainActivity.kt`.
3. Regenerate icons if the logo changes; update screenshots in `docs/screenshots/`.
4. Run `tools/check.ps1 -Android -Windows`; update this file and memory/MEMORY.md.
