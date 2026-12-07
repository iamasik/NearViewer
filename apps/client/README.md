# Setu client (Flutter)

One app for every platform; every install can be a host and a controller. Platforms now: Windows
10/11 (x64) and Android 8.0+ (minSdk 26, targetSdk 36).

- Material comes from `package:material_ui` (Flutter 3.47+ deprecated `package:flutter/material.dart`).
- State: Riverpod 3 (no code generation). Routing: go_router. Strings: ARB files in `lib/l10n/`
  (`app_en.arb` is the template, `app_bn.arb` Bengali); generated classes go to `lib/l10n/generated/`
  on every `flutter pub get` and are not committed.
- Layout: `lib/app/` (theme, router, root widget), `lib/core/` (cross-cutting code),
  `lib/features/<feature>/` (screens and logic). Features import `setu_protocol` and
  `setu_platform_interface`, never `setu_windows` or `setu_android`.

```powershell
. ..\..\tools\dev-env.ps1
flutter test
flutter run -d windows          # needs Visual Studio C++ Build Tools (tools/bootstrap-admin.ps1)
flutter build apk --debug
```
