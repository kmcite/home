import 'dart:io';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_app_manager/flutter_app_manager.dart';

import 'application_model.dart';

final appsRepository = () {
  if (kDebugMode) {
    return MockAppsRepository();
  } else if (Platform.isAndroid) {
    return AndroidAppsRepository();
  } else {
    return WindowsAppsRepository();
  }
}();

abstract class AppsRepository {
  Future<Iterable<ApplicationModel>> getInstalledApps();
  Future<void> launch(ApplicationModel appModel);
}

class AndroidAppsRepository extends AppsRepository {
  static final _appsCache = <String, Iterable<ApplicationModel>>{};

  @override
  Future<Iterable<ApplicationModel>> getInstalledApps() async {
    const cacheKey = 'apps';
    if (_appsCache.containsKey(cacheKey)) {
      return _appsCache[cacheKey]!;
    }

    final apps = (await FlutterAppManager.getInstalledApps()).map(
      (json) => ApplicationModel.fromJson(json),
    );
    _appsCache[cacheKey] = apps;
    return apps;
  }

  @override
  Future<void> launch(ApplicationModel appModel) async {
    await FlutterAppManager.openApp(appModel.packageName);
  }
}

class WindowsAppsRepository extends AppsRepository {
  @override
  Future<Iterable<ApplicationModel>> getInstalledApps() async {
    final result = await Process.run('powershell', [
      '-Command',
      '''
        Get-ItemProperty HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\* |
        Select-Object DisplayName, DisplayIcon | ConvertTo-Json
        ''',
    ]);

    if (result.exitCode == 0) {
      final jsonString = result.stdout.trim();
      if (jsonString.isEmpty) return [];

      final List<dynamic> appsJson = jsonDecode(jsonString);
      return appsJson.map((json) {
        return ApplicationModel(
          name: json['DisplayName'] ?? 'Unknown',
          packageName: json['DisplayName'] ?? '',
          iconPath: json['DisplayIcon'] ?? '',
        );
      }).toList();
    }
    return [];
  }

  @override
  Future<void> launch(ApplicationModel appModel) async {
    await Process.run('explorer', [appModel.packageName]);
  }
}

class MockAppsRepository extends AppsRepository {
  @override
  Future<Iterable<ApplicationModel>> getInstalledApps() async {
    return [
      ApplicationModel(
        name: 'Lena',
        packageName: 'app.package.lena',
        version: '1.3',
      ),
      ApplicationModel(
        name: 'Thiolax',
        packageName: 'app.package.thiolax',
        version: '1.5',
      ),
    ];
  }

  @override
  Future<void> launch(ApplicationModel appModel) async {
    log('App launched: ${appModel.name}');
  }
}
