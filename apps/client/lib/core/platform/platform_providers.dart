import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';

/// The registered platform implementation. Override it in tests with a fake.
final setuPlatformProvider = Provider<SetuPlatform>(
  (ref) => SetuPlatform.instance,
);

/// The current device's capabilities. Features whose flag is false stay hidden.
final capabilitiesProvider = FutureProvider<SetuCapabilities>(
  (ref) => ref.watch(setuPlatformProvider).capabilities(),
);
