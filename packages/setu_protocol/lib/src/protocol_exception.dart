/// Thrown when incoming data violates the protocol (bad JSON, wrong shape, bad version).
final class ProtocolException implements Exception {
  /// Creates an exception with a short, log-safe [message] (never include secrets).
  const ProtocolException(this.message);

  /// What was wrong with the input.
  final String message;

  @override
  String toString() => 'ProtocolException: $message';
}
