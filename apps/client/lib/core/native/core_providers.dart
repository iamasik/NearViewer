import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:setu_core/setu_core.dart';

import '../../app/brand.dart';

/// The native core, loaded on first use. Override it in tests with a fake [SetuCore].
final setuCoreProvider = FutureProvider<SetuCore>((ref) => RustSetuCore.load());

/// What the home screen shows about the native core: its version and greeting.
final coreStatusProvider = FutureProvider<CoreStatus>((ref) async {
  final core = await ref.watch(setuCoreProvider.future);
  return CoreStatus(
    version: core.version,
    greeting: await core.greet(Brand.name),
  );
});

/// Snapshot of the native core for the UI.
final class CoreStatus {
  /// Creates a status snapshot.
  const CoreStatus({required this.version, required this.greeting});

  /// Version of the native library, e.g. `0.1.0`.
  final String version;

  /// Greeting returned by the native core.
  final String greeting;
}
