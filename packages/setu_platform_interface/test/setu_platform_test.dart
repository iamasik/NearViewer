import 'package:setu_platform_interface/setu_platform_interface.dart';
import 'package:test/test.dart';

final class _FakePlatform extends SetuPlatform {
  @override
  String get platformId => 'fake';

  @override
  Future<SetuCapabilities> capabilities() async =>
      const SetuCapabilities(screenCapture: true, clipboardSync: true);
}

final class _ImplementsPlatform implements SetuPlatform {
  @override
  String get platformId => 'bad';

  @override
  Future<SetuCapabilities> capabilities() async => SetuCapabilities.none;
}

void main() {
  late SetuPlatform original;

  setUp(() => original = SetuPlatform.instance);
  tearDown(() => SetuPlatform.instance = original);

  test('defaults to the unsupported platform with no capabilities', () async {
    expect(SetuPlatform.instance, isA<UnsupportedSetuPlatform>());
    expect(SetuPlatform.instance.platformId, 'unsupported');
    expect(await SetuPlatform.instance.capabilities(), SetuCapabilities.none);
  });

  test('accepts an implementation that extends SetuPlatform', () async {
    SetuPlatform.instance = _FakePlatform();

    expect(SetuPlatform.instance.platformId, 'fake');
    expect((await SetuPlatform.instance.capabilities()).supported, [
      'screenCapture',
      'clipboardSync',
    ]);
  });

  test('rejects an implementation that uses implements', () {
    expect(
      () => SetuPlatform.instance = _ImplementsPlatform(),
      throwsA(isA<AssertionError>()),
    );
  });

  group('SetuCapabilities', () {
    test('denies everything by default', () {
      expect(SetuCapabilities.none.supported, isEmpty);
      expect(const SetuCapabilities(), SetuCapabilities.none);
    });

    test('has value equality', () {
      const a = SetuCapabilities(inputInjection: true);
      const b = SetuCapabilities(inputInjection: true);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(SetuCapabilities.none));
      expect(
        const SetuCapabilities(displayCount: 2),
        isNot(const SetuCapabilities(displayCount: 1)),
      );
    });

    test('lists LAN discovery but not the display count as features', () {
      const caps = SetuCapabilities(lanDiscovery: true, displayCount: 3);

      expect(caps.supported, ['lanDiscovery']);
      expect(caps.toString(), 'SetuCapabilities(lanDiscovery; displays: 3)');
    });
  });
}
