import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:setu/app/app.dart';
import 'package:setu/app/brand.dart';
import 'package:setu/core/native/core_providers.dart';
import 'package:setu/core/platform/platform_providers.dart';
import 'package:setu/features/home/nearby_card.dart';
import 'package:setu_core/setu_core.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';
import 'package:setu_protocol/setu_protocol.dart';

final class _FakePlatform extends SetuPlatform {
  @override
  String get platformId => 'fake';

  @override
  Future<SetuCapabilities> capabilities() async =>
      const SetuCapabilities(screenCapture: true, inputInjection: true);
}

final class _FakeCore implements SetuCore {
  @override
  String get version => '9.8.7';

  @override
  Future<String> greet(String name) async => 'Hello, $name! (fake core)';
}

Future<void> _pumpApp(
  WidgetTester tester, {
  SetuPlatform? platform,
  Future<SetuCore> Function()? core,
  Size size = const Size(412, 915),
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures.allOn;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (platform != null) setuPlatformProvider.overrideWithValue(platform),
        setuCoreProvider.overrideWith(
          (ref) => core != null ? core() : Future.value(_FakeCore()),
        ),
      ],
      child: const SetuApp(locale: Locale('en')),
    ),
  );
  await tester.pumpAndSettle();
}

String _textOf(WidgetTester tester, String key) {
  final widget = tester.widget(find.byKey(Key(key)));
  return switch (widget) {
    Text(:final data) => data!,
    SelectableText(:final data) => data!,
    _ => throw StateError('No text under $key'),
  };
}

void main() {
  testWidgets('shows the brand, tagline and empty nearby list on a phone', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text(Brand.name), findsOneWidget);
    expect(find.text('Lightweight remote desktop'), findsOneWidget);
    expect(find.text('This phone'), findsOneWidget);
    expect(find.text('Nearby on Wi-Fi'), findsOneWidget);
    expect(
      find.text('Devices on your network will appear here.'),
      findsOneWidget,
    );
    expect(
      _textOf(tester, 'home-footer'),
      'Protocol v$kProtocolVersion · no platform features',
    );
  });

  testWidgets('centres one readable column on wide screens', (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    final device = tester.getRect(find.byType(Card).first);
    expect(device.width, lessThanOrEqualTo(760));
    expect(device.center.dx, closeTo(640, 1));
    expect(find.text('This tablet'), findsOneWidget);
  });

  testWidgets('footer counts the platform capabilities', (tester) async {
    await _pumpApp(tester, platform: _FakePlatform());

    expect(
      _textOf(tester, 'home-footer'),
      'Protocol v$kProtocolVersion · 2 platform features',
    );
  });

  testWidgets('shows the greeting from the native core', (tester) async {
    await _pumpApp(tester);

    expect(_textOf(tester, 'core-status'), 'Secure core ready · v9.8.7');
    expect(
      _textOf(tester, 'core-greeting'),
      'Hello, ${Brand.name}! (fake core)',
    );
  });

  testWidgets('stays usable when the native core cannot load', (tester) async {
    await _pumpApp(
      tester,
      core: () => Future.error(StateError('no native library')),
    );

    expect(
      _textOf(tester, 'core-status'),
      'Secure core unavailable on this device',
    );
    expect(find.byKey(const Key('core-greeting')), findsNothing);
    expect(find.text(Brand.name), findsOneWidget);
  });

  testWidgets('discovery pulse runs a few times, then rests', (tester) async {
    await _pumpApp(tester);

    // pumpAndSettle returned, so no animation is left running: idle costs no frames.
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.byType(DiscoveryPulse), findsOneWidget);
  });

  testWidgets('respects reduce motion', (tester) async {
    await _pumpApp(tester, reduceMotion: true);

    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.text('Nearby on Wi-Fi'), findsOneWidget);
  });
}
