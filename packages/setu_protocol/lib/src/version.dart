/// Protocol version spoken by this build.
///
/// Bump it when a message changes incompatibly (a field is removed or changes meaning).
/// Adding an optional field does not need a bump.
const int kProtocolVersion = 1;

/// Oldest protocol version this build still accepts.
const int kMinSupportedProtocolVersion = 1;

/// Whether a peer that speaks protocol [version] can talk to this build.
bool isSupportedProtocolVersion(int version) =>
    version >= kMinSupportedProtocolVersion && version <= kProtocolVersion;
