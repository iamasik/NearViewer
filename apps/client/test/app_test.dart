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
  _FakePlatform([this.caps = SetuCapabilities.none]);

  final SetuCapabilities caps;

  @override
  String get platformId => 'fake';

  @override
  Future<SetuCapabilities> capabilities() async => caps;
}

final class _FailingPlatform extends SetuPlatform {
  @override
  String get platformId => 'failing';

  @override
  Future<SetuCapabilities> capabilities() =>
      Future.error(StateError('plugin not registered'));
}

/// What setu_windows reports on a PC with two monitors.
const _windowsCaps = SetuCapabilities(
  screenCapture: true,
  inputInjection: true,
  multiMonitor: true,
  lanDiscovery: true,
  displayCount: 2,
);

/// What setu_android reports on a phone before P4 (no accessibility service yet).
const _androidCaps = SetuCapabilities(
  screenCapture: true,
  lanDiscovery: true,
  displayCount: 1,
);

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
        // Always a fake: the real plugins have no native side in widget tests.
        setuPlatformProvider.overrideWithValue(platform ?? _FakePlatform()),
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
    await _pumpApp(
      tester,
      platform: _FakePlatform(
        const SetuCapabilities(screenCapture: true, inputInjection: true),
      ),
    );

    expect(
      _textOf(tester, 'home-footer'),
      'Protocol v$kProtocolVersion · 2 platform features',
    );
  });

  testWidgets(
    'a PC lists capture, input, its displays and discovery',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await _pumpApp(
        tester,
        platform: _FakePlatform(_windowsCaps),
        size: const Size(1280, 800),
      );

      expect(find.text('This PC'), findsOneWidget);
      expect(find.text('Supports'), findsOneWidget);
      for (final label in [
        'Screen capture',
        'Remote input',
        '2 displays',
        'Nearby discovery',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.byIcon(Icons.mouse_outlined), findsOneWidget);
      expect(
        _textOf(tester, 'home-footer'),
        'Protocol v$kProtocolVersion · 4 platform features',
      );
      // The chips' entrance ran once and stopped.
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('a phone hides what it does not support yet', (tester) async {
    await _pumpApp(tester, platform: _FakePlatform(_androidCaps));

    expect(find.text('Screen capture'), findsOneWidget);
    expect(find.text('Nearby discovery'), findsOneWidget);
    expect(find.text('Remote input'), findsNothing);
    expect(find.textContaining('display'), findsNothing);
    expect(
      _textOf(tester, 'home-footer'),
      'Protocol v$kProtocolVersion · 2 platform features',
    );
  });

  testWidgets('no chips when the device reports nothing', (tester) async {
    await _pumpApp(tester);

    expect(find.byKey(const Key('capability-chips')), findsNothing);
    expect(find.text('Supports'), findsNothing);
  });

  testWidgets('stays usable when the platform probe fails', (tester) async {
    await _pumpApp(tester, platform: _FailingPlatform());

    expect(find.byKey(const Key('capability-chips')), findsNothing);
    expect(
      _textOf(tester, 'home-footer'),
      'Protocol v$kProtocolVersion · no platform features',
    );
    expect(find.text(Brand.name), findsOneWidget);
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
    await _pumpApp(
      tester,
      platform: _FakePlatform(_androidCaps),
      reduceMotion: true,
    );

    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.text('Nearby on Wi-Fi'), findsOneWidget);
    expect(find.text('Screen capture'), findsOneWidget);
  });
}
