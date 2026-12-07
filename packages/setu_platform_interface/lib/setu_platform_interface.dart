/// Interfaces and capability flags for Setu's platform-specific code.
///
/// Shared code depends only on this package. Each OS package (`setu_windows`, `setu_android`,
/// later `setu_macos`, `setu_linux`, `setu_ios`) extends [SetuPlatform] and registers itself.
library;

export 'src/capabilities.dart';
export 'src/setu_platform.dart';
