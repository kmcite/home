#ifndef RUNNER_LAUNCHER_API_HOST_H_
#define RUNNER_LAUNCHER_API_HOST_H_

#include "launcher_api.g.h"

class LauncherApiHost : public home_launcher_pigeon::LauncherApi {
 public:
  LauncherApiHost() = default;
  ~LauncherApiHost() override = default;

  void GetInstalledApps(
      std::function<void(home_launcher_pigeon::ErrorOr<flutter::EncodableList> reply)> result) override;

  void LaunchApp(
      const std::string& package_name,
      std::function<void(home_launcher_pigeon::ErrorOr<bool> reply)> result) override;

  void IsDefaultHome(
      std::function<void(home_launcher_pigeon::ErrorOr<bool> reply)> result) override;

  void OpenDefaultHomeSettings(
      std::function<void(std::optional<home_launcher_pigeon::FlutterError> reply)> result) override;

  void GetRunningAppIds(
      std::function<void(home_launcher_pigeon::ErrorOr<flutter::EncodableList> reply)> result) override;

  void HasRunningAppsAccess(
      std::function<void(home_launcher_pigeon::ErrorOr<bool> reply)> result) override;

  void OpenRunningAppsAccessSettings(
      std::function<void(std::optional<home_launcher_pigeon::FlutterError> reply)> result) override;
};

#endif  // RUNNER_LAUNCHER_API_HOST_H_