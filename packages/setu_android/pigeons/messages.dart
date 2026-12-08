// Pigeon definition of the Dart <-> Kotlin API of setu_android.
// Regenerate after editing (from packages/setu_android):
//   dart run pigeon --input pigeons/messages.dart
// The generated files are committed: lib/src/messages.g.dart and Messages.g.kt.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'setu_android',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/setu/platform/android/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'setu.platform.android'),
  ),
)
/// What this Android device offers right now, probed by the Kotlin side.
class AndroidCapabilities {
  AndroidCapabilities({
    required this.mediaProjection,
    required this.accessibilityServiceDeclared,
    required this.multicastLock,
    required this.sdkInt,
  });

  /// The MediaProjection service exists, so the screen can be captured after the user's consent
  /// for each session.
  bool mediaProjection;

  /// This app declares an AccessibilityService, needed to inject taps, swipes and Back (P4).
  bool accessibilityServiceDeclared;

  /// A Wi-Fi multicast lock can be taken: the device has Wi-Fi and the app holds
  /// CHANGE_WIFI_MULTICAST_STATE (needed to receive mDNS and the UDP discovery fallback).
  bool multicastLock;

  /// Build.VERSION.SDK_INT, for diagnostics.
  int sdkInt;
}

@HostApi()
abstract class SetuAndroidHostApi {
  /// Probes the capabilities. Cheap (no I/O); runs on the platform thread.
  AndroidCapabilities getCapabilities();
}
