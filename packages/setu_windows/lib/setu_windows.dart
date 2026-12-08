/// Windows implementation of `setu_platform_interface`.
///
/// Flutter registers [SetuWindows] through `dartPluginClass`; the app never imports this library.
library;

import 'package:meta/meta.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';

import 'src/messages.g.dart';

/// [SetuPlatform] for Windows: the C++ side (windows/capability_probe.cpp) probes DXGI, the
/// window station, the monitors and the network adapters.
final class SetuWindows extends SetuPlatform {
  /// Creates the implementation; tests pass a fake [api].
  SetuWindows({@visibleForTesting SetuWindowsHostApi? api})
    : _api = api ?? SetuWindowsHostApi();

  final SetuWindowsHostApi _api;

  /// Called by Flutter's generated plugin registrant before `main()` runs.
  static void registerWith() {
    SetuPlatform.instance = SetuWindows();
  }

  @override
  String get platformId => 'windows';

  @override
  Future<SetuCapabilities> capabilities() async {
    final probe = await _api.getCapabilities();
    return SetuCapabilities(
      screenCapture: probe.desktopDuplication,
      // Desktop Duplication works per output, so every monitor can be streamed on its own.
      multiMonitor: probe.desktopDuplication,
      displayCount: probe.desktopDuplication ? probe.displayCount : 0,
      inputInjection: probe.interactiveSession,
      lanDiscovery: probe.multicastAdapter,
      // Reported from the phase that implements them: system audio (P11), clipboard (P10),
      // focused text fields (P4), unattended service (P12). No virtual microphone (no drivers).
    );
  }
}
