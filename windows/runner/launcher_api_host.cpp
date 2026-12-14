#include "launcher_api_host.h"

#include <flutter/encodable_value.h>

#include "launcher_bridge.h"

namespace {

using home_launcher_pigeon::InstalledApp;
using ::flutter::CustomEncodableValue;
using ::flutter::EncodableList;
using ::flutter::EncodableValue;

EncodableList ToEncodableList(const std::vector<LauncherBridgeApp>& apps) {
  EncodableList list;
  list.reserve(apps.size());
  for (const auto& app : apps) {
    list.push_back(EncodableValue(CustomEncodableValue(
        InstalledApp(app.name, app.package_name, app.icon_path))));
  }
  return list;
}

}  // namespace

void LauncherApiHost::GetInstalledApps(
    std::function<void(home_launcher_pigeon::ErrorOr<EncodableList> reply)> result) {
  result(ToEncodableList(LauncherBridge::GetInstalledApps()));
}

void LauncherApiHost::LaunchApp(
    const std::string& package_name,
    std::function<void(home_launcher_pigeon::ErrorOr<bool> reply)> result) {
  result(LauncherBridge::LaunchPackage(package_name));
}

void LauncherApiHost::IsDefaultHome(
    std::function<void(home_launcher_pigeon::ErrorOr<bool> reply)> result) {
  result(LauncherBridge::IsDefaultHome());
}

void LauncherApiHost::OpenDefaultHomeSettings(
    std::function<void(std::optional<home_launcher_pigeon::FlutterError> reply)> result) {
  LauncherBridge::OpenDefaultHomeSettings();
  result(std::nullopt);
}

void LauncherApiHost::GetRunningAppIds(
    std::function<void(home_launcher_pigeon::ErrorOr<EncodableList> reply)> result) {
  EncodableList list;
  for (const auto& id : LauncherBridge::GetRunningAppIds()) {
    list.push_back(EncodableValue(id));
  }
  result(list);
}

void LauncherApiHost::HasRunningAppsAccess(
    std::function<void(home_launcher_pigeon::ErrorOr<bool> reply)> result) {
  result(true);
}

void LauncherApiHost::OpenRunningAppsAccessSettings(
    std::function<void(std::optional<home_launcher_pigeon::FlutterError> reply)> result) {
  result(std::nullopt);
}