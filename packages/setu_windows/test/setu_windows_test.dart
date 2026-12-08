import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';
import 'package:setu_windows/setu_windows.dart';
import 'package:setu_windows/src/messages.g.dart';

/// Pigeon API stand-in that returns a fixed probe result.
final class _FakeApi implements SetuWindowsHostApi {
  _FakeApi(this.result);

  final WindowsCapabilities result;

  @override
  Future<WindowsCapabilities> getCapabilities() async => result;

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}

WindowsCapabilities _probe({
  bool desktopDuplication = true,
  bool interactiveSession = true,
  int displayCount = 2,
  bool multicastAdapter = true,
}) => WindowsCapabilities(
  desktopDuplication: desktopDuplication,
  interactiveSession: interactiveSession,
  displayCount: displayCount,
  multicastAdapter: multicastAdapter,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps a full probe to capability flags', () async {
    final caps = await SetuWindows(api: _FakeApi(_probe())).capabilities();

    expect(caps.supported, [
      'screenCapture',
      'inputInjection',
      'multiMonitor',
      'lanDiscovery',
    ]);
    expect(caps.displayCount, 2);
  });

  test(
    'without Desktop Duplication there is no capture and no display',
    () async {
      final caps = await SetuWindows(
        api: _FakeApi(_probe(desktopDuplication: false)),
      ).capabilities();

      expect(caps.screenCapture, isFalse);
      expect(caps.multiMonitor, isFalse);
      expect(caps.displayCount, 0);
      expect(caps.supported, ['inputInjection', 'lanDiscovery']);
    },
  );

  test('a non-interactive session cannot inject input', () async {
    final caps = await SetuWindows(
      api: _FakeApi(_probe(interactiveSession: false, multicastAdapter: false)),
    ).capabilities();

    expect(caps.inputInjection, isFalse);
    expect(caps.lanDiscovery, isFalse);
  });

  test('registerWith installs the Windows implementation', () {
    final original = SetuPlatform.instance;
    addTearDown(() => SetuPlatform.instance = original);

    SetuWindows.registerWith();

    expect(SetuPlatform.instance, isA<SetuWindows>());
    expect(SetuPlatform.instance.platformId, 'windows');
  });

  test('reads the probe over the Pigeon channel', () async {
    const channel =
        'dev.flutter.pigeon.setu_windows.SetuWindowsHostApi.getCapabilities';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const codec = SetuWindowsHostApi.pigeonChannelCodec;
    var calls = 0;
    messenger.setMockMessageHandler(channel, (message) async {
      calls++;
      return codec.encodeMessage(<Object?>[_probe(displayCount: 3)]);
    });
    addTearDown(() => messenger.setMockMessageHandler(channel, null));

    final caps = await SetuWindows().capabilities();

    expect(calls, 1);
    expect(caps.displayCount, 3);
    expect(caps.screenCapture, isTrue);
  });

  test('surfaces a native error instead of inventing capabilities', () async {
    const channel =
        'dev.flutter.pigeon.setu_windows.SetuWindowsHostApi.getCapabilities';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler(
      channel,
      (message) async => SetuWindowsHostApi.pigeonChannelCodec.encodeMessage(
        <Object?>['probe-failed', 'DXGI unavailable', null],
      ),
    );
    addTearDown(() => messenger.setMockMessageHandler(channel, null));

    expect(
      SetuWindows().capabilities(),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'probe-failed'),
      ),
    );
  });
}
