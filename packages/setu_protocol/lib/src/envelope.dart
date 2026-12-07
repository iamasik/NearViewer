import 'dart:convert';

import 'protocol_exception.dart';
import 'version.dart';

/// One Setu JSON message: protocol version `v`, message type `t` and the type's fields.
///
/// Wire form: `{"v": 1, "t": "hello", "name": "Rahim's PC"}`. The keys `v` and `t` are
/// reserved; every other top-level key belongs to the message type. See docs/PROTOCOL.md.
final class Envelope {
  /// Creates an envelope for an outgoing message.
  ///
  /// Throws [ArgumentError] if [type] is not a valid message type, [version] is below 1,
  /// or [fields] uses a reserved key.
  Envelope(
    this.type, {
    Map<String, Object?> fields = const {},
    this.version = kProtocolVersion,
  }) : fields = Map.unmodifiable(fields) {
    if (!isValidMessageType(type)) {
      throw ArgumentError.value(
        type,
        'type',
        'must match ${_typePattern.pattern}',
      );
    }
    if (version < 1) {
      throw ArgumentError.value(version, 'version', 'must be >= 1');
    }
    if (fields.containsKey(versionKey) || fields.containsKey(typeKey)) {
      throw ArgumentError.value(
        fields.keys,
        'fields',
        '"v" and "t" are reserved',
      );
    }
  }

  /// Parses an already decoded JSON value. Throws [ProtocolException] on any shape error.
  factory Envelope.fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      throw const ProtocolException('message must be a JSON object');
    }
    final v = json[versionKey];
    if (v is! int || v < 1) {
      throw const ProtocolException('"v" must be an integer >= 1');
    }
    final t = json[typeKey];
    if (t is! String || !isValidMessageType(t)) {
      throw const ProtocolException('"t" must be a snake_case message type');
    }
    return Envelope(
      t,
      version: v,
      fields: {
        for (final entry in json.entries)
          if (entry.key != versionKey && entry.key != typeKey)
            entry.key: entry.value,
      },
    );
  }

  /// Decodes JSON text. Throws [ProtocolException] on invalid JSON or shape.
  factory Envelope.decode(String source) {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      throw const ProtocolException('invalid JSON');
    }
    return Envelope.fromJson(json);
  }

  /// JSON key of the protocol version.
  static const String versionKey = 'v';

  /// JSON key of the message type.
  static const String typeKey = 't';

  static final RegExp _typePattern = RegExp(r'^[a-z][a-z0-9_]{0,63}$');

  /// Whether [type] is a valid message type: snake_case, starts with a letter, 1-64 chars.
  static bool isValidMessageType(String type) => _typePattern.hasMatch(type);

  /// Protocol version of the sender.
  final int version;

  /// Message type, for example `hello` or `update_required`.
  final String type;

  /// The message type's fields (unmodifiable, without `v` and `t`).
  final Map<String, Object?> fields;

  /// Whether this build can process the message's protocol version.
  bool get isSupportedVersion => isSupportedProtocolVersion(version);

  /// The wire form as a JSON-compatible map; `v` and `t` come first.
  Map<String, Object?> toJson() => {
    versionKey: version,
    typeKey: type,
    ...fields,
  };

  /// The wire form as JSON text.
  String encode() => jsonEncode(toJson());

  @override
  String toString() => 'Envelope(${encode()})';
}
