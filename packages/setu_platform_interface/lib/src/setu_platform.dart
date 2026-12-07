import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'capabilities.dart';

/// Base class for the platform implementations (`setu_windows`, `setu_android`, ...).
///
/// Implementations must `extend` this class (never `implements`, which [instance] rejects) and
/// register themselves from their `registerWith()` method: `SetuPlatform.instance = MyPlatform();`.
abstract class SetuPlatform extends PlatformInterface {
  /// Constructs a platform implementation.
  SetuPlatform() : super(token: _token);

  static final Object _token = Object();

  static SetuPlatform _instance = UnsupportedSetuPlatform();

  /// The registered implementation, or [UnsupportedSetuPlatform] when none registered.
  static SetuPlatform get instance => _instance;

  /// Registers [instance] as the implementation for the current platform.
  static set instance(SetuPlatform instance) {
    PlatformInterface.verify(instance, _token);
    _instance = instance;
  }

  /// Short platform id, for example `windows` or `android`.
  String get platformId;

  /// The features this device supports right now.
  Future<SetuCapabilities> capabilities();
}

/// Fallback used until an implementation registers: every feature is unsupported.
final class UnsupportedSetuPlatform extends SetuPlatform {
  @override
  String get platformId => 'unsupported';

  @override
  Future<SetuCapabilities> capabilities() async => SetuCapabilities.none;
}
