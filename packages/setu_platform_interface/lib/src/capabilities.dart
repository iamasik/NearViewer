/// What the current device can do. The UI hides every feature whose flag is false.
final class SetuCapabilities {
  /// Creates a capability set; every flag defaults to false (deny by default).
  const SetuCapabilities({
    this.screenCapture = false,
    this.inputInjection = false,
    this.multiMonitor = false,
    this.systemAudioCapture = false,
    this.virtualMicrophone = false,
    this.clipboardSync = false,
    this.focusedTextFieldEvents = false,
    this.unattendedAccess = false,
  });

  /// No platform features: used before an implementation registers and on unknown platforms.
  static const SetuCapabilities none = SetuCapabilities();

  /// The host can capture and stream its screen.
  final bool screenCapture;

  /// The host can inject remote pointer, touch and keyboard input.
  final bool inputInjection;

  /// The host can enumerate and stream individual monitors.
  final bool multiMonitor;

  /// The host can capture system audio (WASAPI loopback, AudioPlaybackCapture).
  final bool systemAudioCapture;

  /// The host can expose the controller's microphone as a local microphone (virtual cable).
  final bool virtualMicrophone;

  /// Text clipboard can be synchronized.
  final bool clipboardSync;

  /// The host reports when an editable text field gets focus (smart keyboard).
  final bool focusedTextFieldEvents;

  /// The host stays reachable with nobody at the device (service or stay-available mode).
  final bool unattendedAccess;

  /// Names of the supported features, for diagnostics and logs.
  List<String> get supported => [
    if (screenCapture) 'screenCapture',
    if (inputInjection) 'inputInjection',
    if (multiMonitor) 'multiMonitor',
    if (systemAudioCapture) 'systemAudioCapture',
    if (virtualMicrophone) 'virtualMicrophone',
    if (clipboardSync) 'clipboardSync',
    if (focusedTextFieldEvents) 'focusedTextFieldEvents',
    if (unattendedAccess) 'unattendedAccess',
  ];

  @override
  bool operator ==(Object other) =>
      other is SetuCapabilities &&
      other.screenCapture == screenCapture &&
      other.inputInjection == inputInjection &&
      other.multiMonitor == multiMonitor &&
      other.systemAudioCapture == systemAudioCapture &&
      other.virtualMicrophone == virtualMicrophone &&
      other.clipboardSync == clipboardSync &&
      other.focusedTextFieldEvents == focusedTextFieldEvents &&
      other.unattendedAccess == unattendedAccess;

  @override
  int get hashCode => Object.hash(
    screenCapture,
    inputInjection,
    multiMonitor,
    systemAudioCapture,
    virtualMicrophone,
    clipboardSync,
    focusedTextFieldEvents,
    unattendedAccess,
  );

  @override
  String toString() => 'SetuCapabilities(${supported.join(', ')})';
}
