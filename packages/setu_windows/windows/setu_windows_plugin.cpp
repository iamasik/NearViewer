#include "setu_windows_plugin.h"

#include <flutter/plugin_registrar_windows.h>

#include <memory>

#include "capability_probe.h"
#include "messages.g.h"

namespace setu_windows {

// static
void SetuWindowsPlugin::RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar) {
  auto plugin = std::make_unique<SetuWindowsPlugin>();
  SetuWindowsHostApi::SetUp(registrar->messenger(), plugin.get());
  registrar->AddPlugin(std::move(plugin));
}

SetuWindowsPlugin::SetuWindowsPlugin() = default;

SetuWindowsPlugin::~SetuWindowsPlugin() = default;

ErrorOr<WindowsCapabilities> SetuWindowsPlugin::GetCapabilities() {
  return WindowsCapabilities(HasDesktopDuplication(), IsInteractiveSession(), DisplayCount(),
                             HasMulticastAdapter());
}

}  // namespace setu_windows
