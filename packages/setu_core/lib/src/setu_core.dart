import 'rust/api/hello.dart' as hello;
import 'rust/api/system.dart' as system;
import 'rust/frb_generated.dart';

/// What the app needs from the native core.
abstract interface class SetuCore {
  /// Version of the native library, for diagnostics.
  String get version;

  /// A greeting from the native core; proves the bridge works end to end.
  Future<String> greet(String name);
}

/// [SetuCore] backed by the Rust library through flutter_rust_bridge.
final class RustSetuCore implements SetuCore {
  RustSetuCore._();

  static Future<RustSetuCore>? _loading;

  /// Loads the native library on first use and returns the shared instance.
  ///
  /// Throws if the library cannot be loaded, for example on a platform it was
  /// not built for. A later call tries again.
  static Future<RustSetuCore> load() => _loading ??= _load();

  static Future<RustSetuCore> _load() async {
    try {
      await RustLib.init();
      return RustSetuCore._();
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  @override
  String get version => system.coreVersion();

  @override
  Future<String> greet(String name) => hello.greet(name: name);
}
