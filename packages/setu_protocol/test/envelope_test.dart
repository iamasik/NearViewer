import 'package:setu_protocol/setu_protocol.dart';
import 'package:test/test.dart';

void main() {
  group('Envelope', () {
    test('encodes v and t first, then the fields', () {
      final envelope = Envelope('hello', fields: {'name': 'Rahim PC'});

      expect(
        envelope.encode(),
        '{"v":$kProtocolVersion,"t":"hello","name":"Rahim PC"}',
      );
    });

    test('round-trips through JSON text', () {
      final original = Envelope(
        'sdp',
        fields: {
          'kind': 'offer',
          'nested': {'a': 1},
          'list': [1, 2, 3],
        },
      );

      final decoded = Envelope.decode(original.encode());

      expect(decoded.version, kProtocolVersion);
      expect(decoded.type, 'sdp');
      expect(decoded.fields, original.fields);
    });

    test('keeps unknown fields so newer optional fields survive', () {
      final decoded = Envelope.decode(
        '{"v":1,"t":"hello","future_field":true}',
      );

      expect(decoded.fields, {'future_field': true});
    });

    test('fields are unmodifiable', () {
      final envelope = Envelope('hello', fields: {'name': 'x'});

      expect(() => envelope.fields['name'] = 'y', throwsUnsupportedError);
    });

    test('rejects reserved keys, bad types and bad versions when building', () {
      expect(() => Envelope('hello', fields: {'v': 2}), throwsArgumentError);
      expect(() => Envelope('hello', fields: {'t': 'x'}), throwsArgumentError);
      expect(() => Envelope('Hello'), throwsArgumentError);
      expect(() => Envelope('1abc'), throwsArgumentError);
      expect(() => Envelope(''), throwsArgumentError);
      expect(() => Envelope('a' * 65), throwsArgumentError);
      expect(() => Envelope('hello', version: 0), throwsArgumentError);
    });

    test('accepts snake_case types up to 64 chars', () {
      expect(Envelope('update_required').type, 'update_required');
      expect(Envelope('a' * 64).type, hasLength(64));
    });
  });

  group('Envelope.decode rejects malformed input', () {
    final cases = <String, String>{
      'invalid JSON': '{"v":1,',
      'not an object': '[1,2]',
      'missing v': '{"t":"hello"}',
      'string v': '{"v":"1","t":"hello"}',
      'fractional v': '{"v":1.5,"t":"hello"}',
      'zero v': '{"v":0,"t":"hello"}',
      'missing t': '{"v":1}',
      'non-string t': '{"v":1,"t":5}',
      'bad t': '{"v":1,"t":"Hello World"}',
    };

    cases.forEach((name, source) {
      test(name, () {
        expect(
          () => Envelope.decode(source),
          throwsA(isA<ProtocolException>()),
        );
      });
    });
  });

  group('protocol version', () {
    test('accepts the supported range only', () {
      expect(isSupportedProtocolVersion(kProtocolVersion), isTrue);
      expect(isSupportedProtocolVersion(kMinSupportedProtocolVersion), isTrue);
      expect(
        isSupportedProtocolVersion(kMinSupportedProtocolVersion - 1),
        isFalse,
      );
      expect(isSupportedProtocolVersion(kProtocolVersion + 1), isFalse);
    });

    test('envelope reports whether its version is supported', () {
      expect(Envelope.decode('{"v":1,"t":"hello"}').isSupportedVersion, isTrue);
      expect(
        Envelope.decode('{"v":${kProtocolVersion + 1},"t":"hello"}')
            .isSupportedVersion,
        isFalse,
      );
    });
  });
}
