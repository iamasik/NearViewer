// Pigeon definition of the Dart <-> C++ API of setu_windows.
// Regenerate after editing (from packages/setu_windows):
//   dart run pigeon --input pigeons/messages.dart
// The generated files are committed: lib/src/messages.g.dart, windows/messages.g.{h,cpp}.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'setu_windows',
    dartOut: 'lib/src/messages.g.dart',
    cppHeaderOut: 'windows/messages.g.h',
    cppSourceOut: 'windows/messages.g.cpp',
    cppOptions: CppOptions(namespace: 'setu_windows'),
  ),
)
/// What this Windows PC offers right now, probed by the C++ side.
class WindowsCapabilities {
  WindowsCapabilities({
    required this.desktopDuplication,
    required this.interactiveSession,
    required this.displayCount,
    required this.multicastAdapter,
  });

  /// DXGI Desktop Duplication is usable: an output attached to the desktop exposes IDXGIOutput1.
  bool desktopDuplication;

  /// The process runs on the interactive (visible) window station, so SendInput reaches the
  /// user's desktop. False in services and other non-interactive sessions.
  bool interactiveSession;

  /// Monitors that form the desktop (GetSystemMetrics(SM_CMONITORS)).
  int displayCount;

  /// A network adapter other than loopback and tunnels supports multicast.
  bool multicastAdapter;
}

@HostApi()
abstract class SetuWindowsHostApi {
  /// Probes the capabilities. Cheap (a few milliseconds); runs on the platform thread.
  WindowsCapabilities getCapabilities();
}
