import 'package:home/all_apps/apps_repository.dart';

import '../../main.dart';

final AppsRM appsRM = AppsRM();

class AppsRM {
  final launch = appsRepository.launch;

  /// 1
  final appsRM = RM.injectFuture(
    () => appsRepository.getInstalledApps(),
    initialState: <ApplicationModel>[],
  );
  bool get loading => appsRM.isWaiting;
  List<ApplicationModel> get applications => appsRM.state;

  /// 2
  final viewModeRM = RM.inject(() => ViewMode.grid);
  ViewMode get viewMode => viewModeRM.state;
  void toggleViewMode() => viewModeRM.state =
      viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid;
}

enum ViewMode { grid, list }
