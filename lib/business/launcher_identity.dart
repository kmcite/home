import 'dart:io' show Platform;

/// Android package id of this launcher (excluded from the all-apps hub).
const launcherPackageName = 'dev.loner.home';

bool isLauncherApp(String packageName) {
  if (packageName == launcherPackageName) {
    return true;
  }
  if (Platform.isWindows) {
    final normalized = packageName.replaceAll('/', '\\').toLowerCase();
    return normalized.endsWith(r'\home.exe');
  }
  return false;
}