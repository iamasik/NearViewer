// Win32 probes behind SetuWindowsHostApi.getCapabilities. Plain functions without Flutter types,
// in their own translation unit: winsock2.h must come before windows.h, which the Flutter headers
// include first.
#ifndef SETU_WINDOWS_CAPABILITY_PROBE_H_
#define SETU_WINDOWS_CAPABILITY_PROBE_H_

#include <cstdint>

namespace setu_windows {

// True when DXGI Desktop Duplication is usable: an output attached to the desktop exposes
// IDXGIOutput1 (needed for IDXGIOutput1::DuplicateOutput).
bool HasDesktopDuplication();

// True when the process runs on the interactive (visible) window station, so SendInput reaches
// the user's desktop. Services and other non-interactive sessions return false.
bool IsInteractiveSession();

// Number of monitors that form the desktop.
int64_t DisplayCount();

// True when a network adapter other than loopback and tunnels supports multicast.
bool HasMulticastAdapter();

}  // namespace setu_windows

#endif  // SETU_WINDOWS_CAPABILITY_PROBE_H_
