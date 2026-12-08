#include "include/setu_windows/setu_windows_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "setu_windows_plugin.h"

void SetuWindowsPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  setu_windows::SetuWindowsPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
