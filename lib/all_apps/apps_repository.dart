import 'dart:developer';
import 'dart:io';

import 'package:flutter_app_manager/flutter_app_manager.dart';
import 'package:home/all_apps/application_model.dart';

final appsRepository = Platform.isAndroid ? AppsRepository() : MockRepository();

class AppsRepository {
  static final _appsCache = <String, List<ApplicationModel>>{};

  Future<List<ApplicationModel>> getInstalledApps() async {
    final appsKey = 'apps';
    if (_appsCache.containsKey(appsKey)) {
      return _appsCache[appsKey]!;
    }
    ApplicationModel convertJsonToModel(Map<String, String> json) {
      return ApplicationModel(
        name: json['name'] ?? '',
        packageName: json['packageName'] ?? '',
      );
    }

    final apps = (await FlutterAppManager.getInstalledApps())
        .map(convertJsonToModel)
        .toList();
    return apps;
  }

  Future<void> launch(ApplicationModel appModel) =>
      FlutterAppManager.openApp(appModel.packageName);
}

class MockRepository implements AppsRepository {
  @override
  Future<List<ApplicationModel>> getInstalledApps() async {
    return [
      ApplicationModel(
        name: 'Lena',
        packageName: 'app.packageName.com',
        version: '1.3',
      ),
      ApplicationModel(
        name: 'Thiolax',
        packageName: 'app.nemo.com',
        version: '1.5',
      ),
    ];
  }

  @override
  Future<void> launch(ApplicationModel appModel) async {
    log('App: $appModel launched');
  }
}
