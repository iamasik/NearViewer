#include "capability_probe.h"

// Order matters: winsock2.h before windows.h, iphlpapi.h after both.
#include <winsock2.h>
#include <windows.h>
#include <iphlpapi.h>
#include <dxgi1_2.h>
#include <wrl/client.h>

#include <vector>

namespace setu_windows {

using Microsoft::WRL::ComPtr;

bool HasDesktopDuplication() {
  ComPtr<IDXGIFactory1> factory;
  if (FAILED(CreateDXGIFactory1(IID_PPV_ARGS(factory.GetAddressOf())))) {
    return false;
  }
  ComPtr<IDXGIAdapter1> adapter;
  for (UINT a = 0;
       factory->EnumAdapters1(a, adapter.ReleaseAndGetAddressOf()) != DXGI_ERROR_NOT_FOUND;
       ++a) {
    ComPtr<IDXGIOutput> output;
    for (UINT o = 0;
         adapter->EnumOutputs(o, output.ReleaseAndGetAddressOf()) != DXGI_ERROR_NOT_FOUND;
         ++o) {
      DXGI_OUTPUT_DESC desc{};
      ComPtr<IDXGIOutput1> output1;
      if (SUCCEEDED(output->GetDesc(&desc)) && desc.AttachedToDesktop &&
          SUCCEEDED(output.As(&output1))) {
        return true;
      }
    }
  }
  return false;
}

bool IsInteractiveSession() {
  HWINSTA station = GetProcessWindowStation();
  if (station == nullptr) {
    return false;
  }
  USEROBJECTFLAGS flags{};
  if (!GetUserObjectInformationW(station, UOI_FLAGS, &flags, sizeof(flags), nullptr)) {
    return false;
  }
  return (flags.dwFlags & WSF_VISIBLE) != 0;
}

int64_t DisplayCount() {
  return GetSystemMetrics(SM_CMONITORS);
}

bool HasMulticastAdapter() {
  // Only the adapter list and its flags are needed, not the addresses.
  constexpr ULONG kFlags = GAA_FLAG_SKIP_UNICAST | GAA_FLAG_SKIP_ANYCAST |
                           GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER |
                           GAA_FLAG_SKIP_FRIENDLY_NAME;
  ULONG size = 16 * 1024;
  std::vector<unsigned char> buffer;
  ULONG result = ERROR_BUFFER_OVERFLOW;
  // The list can grow between calls (an adapter appears); retry a few times.
  for (int attempt = 0; attempt < 3 && result == ERROR_BUFFER_OVERFLOW; ++attempt) {
    buffer.resize(size);
    result = GetAdaptersAddresses(
        AF_UNSPEC, kFlags, nullptr,
        reinterpret_cast<IP_ADAPTER_ADDRESSES*>(buffer.data()), &size);
  }
  if (result != NO_ERROR) {
    return false;
  }
  for (auto* adapter = reinterpret_cast<IP_ADAPTER_ADDRESSES*>(buffer.data());
       adapter != nullptr; adapter = adapter->Next) {
    if (adapter->IfType == IF_TYPE_SOFTWARE_LOOPBACK || adapter->IfType == IF_TYPE_TUNNEL) {
      continue;
    }
    if ((adapter->Flags & IP_ADAPTER_NO_MULTICAST) != 0) {
      continue;
    }
    return true;
  }
  return false;
}

}  // namespace setu_windows
