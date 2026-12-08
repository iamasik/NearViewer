#ifndef FLUTTER_PLUGIN_SETU_WINDOWS_PLUGIN_H_
#define FLUTTER_PLUGIN_SETU_WINDOWS_PLUGIN_H_

#include <flutter/plugin_registrar_windows.h>

#include "messages.g.h"

namespace setu_windows {

// Answers SetuWindowsHostApi calls from Dart (lib/setu_windows.dart).
class SetuWindowsPlugin : public flutter::Plugin, public SetuWindowsHostApi {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar);

  SetuWindowsPlugin();
  ~SetuWindowsPlugin() override;

  // Disallow copy and assign.
  SetuWindowsPlugin(const SetuWindowsPlugin&) = delete;
  SetuWindowsPlugin& operator=(const SetuWindowsPlugin&) = delete;

  ErrorOr<WindowsCapabilities> GetCapabilities() override;
};

}  // namespace setu_windows

#endif  // FLUTTER_PLUGIN_SETU_WINDOWS_PLUGIN_H_
