@TestOn('vm')
library;

import 'dart:io';

import 'package:setu_core/setu_core.dart';
import 'package:test/test.dart';

/// End-to-end test through the real native library. It needs the release build of the crate
/// (`cargo build --release --locked` in native/rust/setu_core), which flutter_rust_bridge's loader
/// finds next to the crate; CI and tools/check.ps1 build it first. Skipped when it is missing.
void main() {
  final libName = Platform.isWindows
      ? 'setu_core.dll'
      : Platform.isMacOS
      ? 'libsetu_core.dylib'
      : 'libsetu_core.so';
  final built = File('../../native/rust/setu_core/target/release/$libName')
      .existsSync();

  group(
    'RustSetuCore',
    () {
      test('greets through the native library', () async {
        final core = await RustSetuCore.load();

        expect(core.version, matches(RegExp(r'^\d+\.\d+\.\d+$')));
        expect(
          await core.greet('  Ada '),
          'Hello, Ada! setu_core ${core.version} is ready.',
        );
      });

      test('loads the library once', () async {
        expect(
          identical(await RustSetuCore.load(), await RustSetuCore.load()),
          isTrue,
        );
      });
    },
    skip: built
        ? false
        : 'native library not built: cargo build --release --locked '
              '(native/rust/setu_core)',
  );
}
