import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setu_android/setu_android.dart';
import 'package:setu_android/src/messages.g.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';

/// Pigeon API stand-in that returns a fixed probe result.
final class _FakeApi implements SetuAndroidHostApi {
  _FakeApi(this.result);

  final AndroidCapabilities result;

  @override
  Future<AndroidCapabilities> getCapabilities() async => result;

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}

AndroidCapabilities _probe({
  bool mediaProjection = true,
  bool accessibilityServiceDeclared = false,
  bool multicastLock = true,
  int sdkInt = 36,
}) => AndroidCapabilities(
  mediaProjection: mediaProjection,
  accessibilityServiceDeclared: accessibilityServiceDeclared,
  multicastLock: multicastLock,
  sdkInt: sdkInt,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a phone today: capture and discovery, no input before P4', () async {
    final caps = await SetuAndroid(api: _FakeApi(_probe())).capabilities();

    expect(caps.supported, ['screenCapture', 'lanDiscovery']);
    expect(caps.inputInjection, isFalse);
    expect(caps.multiMonitor, isFalse);
    expect(caps.displayCount, 1);
  });

  test('a declared accessibility service enables remote input', () async {
    final caps = await SetuAndroid(
      api: _FakeApi(_probe(accessibilityServiceDeclared: true)),
    ).capabilities();

    expect(caps.inputInjection, isTrue);
  });

  test('without MediaProjection or Wi-Fi nothing is offered', () async {
    final caps = await SetuAndroid(
      api: _FakeApi(_probe(mediaProjection: false, multicastLock: false)),
    ).capabilities();

    expect(caps, SetuCapabilities.none);
  });

  test('registerWith installs the Android implementation', () {
    final original = SetuPlatform.instance;
    addTearDown(() => SetuPlatform.instance = original);

    SetuAndroid.registerWith();

    expect(SetuPlatform.instance, isA<SetuAndroid>());
    expect(SetuPlatform.instance.platformId, 'android');
  });

  test('reads the probe over the Pigeon channel', () async {
    const channel =
        'dev.flutter.pigeon.setu_android.SetuAndroidHostApi.getCapabilities';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const codec = SetuAndroidHostApi.pigeonChannelCodec;
    var calls = 0;
    messenger.setMockMessageHandler(channel, (message) async {
      calls++;
      return codec.encodeMessage(<Object?>[_probe(multicastLock: false)]);
    });
    addTearDown(() => messenger.setMockMessageHandler(channel, null));

    final caps = await SetuAndroid().capabilities();

    expect(calls, 1);
    expect(caps.screenCapture, isTrue);
    expect(caps.lanDiscovery, isFalse);
  });

  test('a missing plugin surfaces as an error, not as capabilities', () async {
    // No handler on the channel: what happens when the Kotlin side is not registered.
    expect(SetuAndroid().capabilities(), throwsA(isA<PlatformException>()));
  });
}
