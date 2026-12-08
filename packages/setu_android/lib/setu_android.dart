/// Android implementation of `setu_platform_interface`.
///
/// Flutter registers [SetuAndroid] through `dartPluginClass`; the app never imports this library.
library;

import 'package:meta/meta.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';

import 'src/messages.g.dart';

/// [SetuPlatform] for Android: the Kotlin side (CapabilityProbe.kt) checks MediaProjection, the
/// app's accessibility service and the Wi-Fi multicast lock.
final class SetuAndroid extends SetuPlatform {
  /// Creates the implementation; tests pass a fake [api].
  SetuAndroid({@visibleForTesting SetuAndroidHostApi? api})
    : _api = api ?? SetuAndroidHostApi();

  final SetuAndroidHostApi _api;

  /// Called by Flutter's generated plugin registrant before `main()` runs.
  static void registerWith() {
    SetuPlatform.instance = SetuAndroid();
  }

  @override
  String get platformId => 'android';

  @override
  Future<SetuCapabilities> capabilities() async {
    final probe = await _api.getCapabilities();
    return SetuCapabilities(
      screenCapture: probe.mediaProjection,
      // MediaProjection mirrors the built-in display only: one display, no per-monitor choice.
      displayCount: probe.mediaProjection ? 1 : 0,
      // Taps and keys go through our AccessibilityService, declared from P4.
      inputInjection: probe.accessibilityServiceDeclared,
      lanDiscovery: probe.multicastLock,
      // Reported from the phase that implements them: playback capture (P11), clipboard (P10),
      // focused text fields (P4), stay-available mode (P13).
    );
  }
}
