/// What the current device can do. The UI hides every feature whose flag is false.
///
/// Flags describe what the operating system offers this app right now, probed by the platform
/// package (`setu_windows`, `setu_android`, ...). A flag stays false until the platform package
/// really checks it, so a missing probe never shows a broken feature.
final class SetuCapabilities {
  /// Creates a capability set; every flag defaults to false (deny by default).
  const SetuCapabilities({
    this.screenCapture = false,
    this.inputInjection = false,
    this.multiMonitor = false,
    this.lanDiscovery = false,
    this.systemAudioCapture = false,
    this.virtualMicrophone = false,
    this.clipboardSync = false,
    this.focusedTextFieldEvents = false,
    this.unattendedAccess = false,
    this.displayCount = 0,
  }) : assert(displayCount >= 0, 'displayCount must not be negative');

  /// No platform features: used before an implementation registers and on unknown platforms.
  static const SetuCapabilities none = SetuCapabilities();

  /// The host can capture and stream its screen.
  final bool screenCapture;

  /// The host can inject remote pointer, touch and keyboard input.
  final bool inputInjection;

  /// The host can enumerate its monitors and stream each one on its own.
  final bool multiMonitor;

  /// The device can send and receive local-network multicast (mDNS and the UDP discovery
  /// fallback), so it can find and announce nearby devices.
  final bool lanDiscovery;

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

  /// Displays the host can stream, counted when the capabilities were read; 0 when unknown.
  /// A number, not a feature, so [supported] does not include it.
  final int displayCount;

  /// Names of the supported features, for diagnostics and logs.
  List<String> get supported => [
    if (screenCapture) 'screenCapture',
    if (inputInjection) 'inputInjection',
    if (multiMonitor) 'multiMonitor',
    if (lanDiscovery) 'lanDiscovery',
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
      other.lanDiscovery == lanDiscovery &&
      other.systemAudioCapture == systemAudioCapture &&
      other.virtualMicrophone == virtualMicrophone &&
      other.clipboardSync == clipboardSync &&
      other.focusedTextFieldEvents == focusedTextFieldEvents &&
      other.unattendedAccess == unattendedAccess &&
      other.displayCount == displayCount;

  @override
  int get hashCode => Object.hash(
    screenCapture,
    inputInjection,
    multiMonitor,
    lanDiscovery,
    systemAudioCapture,
    virtualMicrophone,
    clipboardSync,
    focusedTextFieldEvents,
    unattendedAccess,
    displayCount,
  );

  @override
  String toString() =>
      'SetuCapabilities(${supported.join(', ')}; displays: $displayCount)';
}
