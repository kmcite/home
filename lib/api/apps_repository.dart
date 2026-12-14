import 'package:home/api/application_model.dart';
import 'package:home/pigeon/launcher_api.g.dart';

abstract class AppsRepository {
  Future<List<ApplicationModel>> getInstalledApps();
  Future<List<String>> getRunningAppIds();
  Future<bool> hasRunningAppsAccess();
  Future<void> openRunningAppsAccessSettings();
  Future<void> launch(ApplicationModel app);
  Future<bool> isDefaultHome();
  Future<void> openDefaultHomeSettings();
}

/// Type-safe platform access via Pigeon ([LauncherApi]).
/// On Windows, [ApplicationModel.packageName] is the normalized path to the .exe.
class PigeonAppsRepository extends AppsRepository {
  PigeonAppsRepository({LauncherApi? api}) : _api = api ?? LauncherApi();

  final LauncherApi _api;

  @override
  Future<List<ApplicationModel>> getInstalledApps() async {
    final apps = await _api.getInstalledApps();
    return apps
        .map(
          (app) => ApplicationModel(
            name: app.name,
            packageName: app.packageName,
            iconPath: app.iconPath,
          ),
        )
        .toList();
  }

  @override
  Future<List<String>> getRunningAppIds() => _api.getRunningAppIds();

  @override
  Future<bool> hasRunningAppsAccess() => _api.hasRunningAppsAccess();

  @override
  Future<void> openRunningAppsAccessSettings() =>
      _api.openRunningAppsAccessSettings();

  @override
  Future<void> launch(ApplicationModel app) async {
    await _api.launchApp(app.packageName);
  }

  @override
  Future<bool> isDefaultHome() => _api.isDefaultHome();

  @override
  Future<void> openDefaultHomeSettings() => _api.openDefaultHomeSettings();
}