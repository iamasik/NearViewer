import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:setu/app/app.dart';
import 'package:setu/core/platform/platform_providers.dart';
import 'package:setu/l10n/generated/app_localizations.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';
import 'package:setu_protocol/setu_protocol.dart';

final class _FakePlatform extends SetuPlatform {
  @override
  String get platformId => 'fake';

  @override
  Future<SetuCapabilities> capabilities() async =>
      const SetuCapabilities(screenCapture: true, inputInjection: true);
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Locale? locale,
  SetuPlatform? platform,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (platform != null) setuPlatformProvider.overrideWithValue(platform),
      ],
      child: SetuApp(locale: locale),
    ),
  );
  await tester.pumpAndSettle();
}

String _footerText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('home-footer'))).data!;

void main() {
  test('supports English and Bengali', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode),
      containsAll(<String>['en', 'bn']),
    );
  });

  testWidgets('shows the empty home screen in English', (tester) async {
    await _pumpApp(tester, locale: const Locale('en'));

    expect(find.text('Setu'), findsOneWidget);
    expect(find.text('Lightweight remote desktop'), findsOneWidget);
    expect(
      find.text('Devices on your network will appear here.'),
      findsOneWidget,
    );
    expect(
      _footerText(tester),
      'Protocol v$kProtocolVersion · no platform features',
    );
  });

  testWidgets('shows the empty home screen in Bengali', (tester) async {
    await _pumpApp(tester, locale: const Locale('bn'));

    expect(find.text('সেতু'), findsOneWidget);
    expect(find.text('হালকা রিমোট ডেস্কটপ'), findsOneWidget);
    expect(_footerText(tester), startsWith('প্রোটোকল v$kProtocolVersion'));
  });

  testWidgets('footer counts the platform capabilities', (tester) async {
    await _pumpApp(
      tester,
      locale: const Locale('en'),
      platform: _FakePlatform(),
    );

    expect(
      _footerText(tester),
      'Protocol v$kProtocolVersion · 2 platform features',
    );
  });
}
