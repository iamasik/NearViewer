# setu_protocol

Pure Dart implementation of the Setu wire protocol (docs/PROTOCOL.md): the JSON message envelope
`{"v": <int>, "t": "<snake_case type>", ...fields}`, version checks and, later, the binary codecs for
the `input`, `motion` and `file` data channels.

```dart
final hello = Envelope('hello', fields: {'name': 'Rahim PC'});
socket.add(hello.encode());

final incoming = Envelope.decode(text); // throws ProtocolException on bad input
if (!incoming.isSupportedVersion) { /* answer update_required */ }
```

Test: `dart test` (in this folder).
