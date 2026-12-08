/// Dart API of Setu's native core (`native/rust/setu_core`).
///
/// The app depends on [SetuCore] only. flutter_rust_bridge types stay inside this package
/// (ADR-0013), so features can use a fake core in tests.
library;

export 'src/setu_core.dart' show RustSetuCore, SetuCore;
