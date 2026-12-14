import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/pigeon/launcher_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'android/app/src/main/kotlin/dev/loner/home/LauncherApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'dev.loner.home',
    ),
    cppHeaderOut: 'windows/runner/launcher_api.g.h',
    cppSourceOut: 'windows/runner/launcher_api.g.cpp',
    cppOptions: CppOptions(
      namespace: 'home_launcher_pigeon',
    ),
  ),
)
class InstalledApp {
  InstalledApp({
    required this.name,
    required this.packageName,
    this.iconPath = '',
  });

  final String name;
  final String packageName;
  final String iconPath;
}

@HostApi()
abstract class LauncherApi {
  @async
  List<InstalledApp> getInstalledApps();

  @async
  bool launchApp(String packageName);

  @async
  bool isDefaultHome();

  @async
  void openDefaultHomeSettings();

  /// Package names (Android) or normalized exe paths (Windows) with a running process.
  @async
  List<String> getRunningAppIds();

  /// Android: Usage access granted. Other platforms: always true.
  @async
  bool hasRunningAppsAccess();

  /// Android: opens Usage access settings. No-op elsewhere.
  @async
  void openRunningAppsAccessSettings();
}