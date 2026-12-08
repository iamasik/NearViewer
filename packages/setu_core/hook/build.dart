// Native Assets build hook: compiles native/rust/setu_core with Cargo for the target platform and
// bundles the library with the app (ADR-0013). Runs automatically on `flutter build` / `flutter run`.
import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    await const FlutterRustBridgeNativeAssetsBuilder(
      cratePath: '../../native/rust/setu_core',
    ).run(input: input, output: output);
  });
}
