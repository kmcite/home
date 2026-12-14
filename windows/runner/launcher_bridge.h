#ifndef RUNNER_LAUNCHER_BRIDGE_H_
#define RUNNER_LAUNCHER_BRIDGE_H_

#include <string>
#include <vector>

struct LauncherBridgeApp {
  std::string name;
  std::string package_name;
  std::string icon_path;
};

class LauncherBridge {
 public:
  static void Init();
  static std::vector<LauncherBridgeApp> GetInstalledApps();
  static bool LaunchPackage(const std::string& package_name_utf8);
  static bool IsDefaultHome();
  static void OpenDefaultHomeSettings();
  static std::vector<std::string> GetRunningAppIds();
};

#endif  // RUNNER_LAUNCHER_BRIDGE_H_