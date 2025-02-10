import 'package:home/all_apps/apps_repository.dart';

import '../../main.dart';

final searchRM = SearchRM();

class SearchRM {
  late final launch = appsRepository.launch;

  final appsRM = RM.injectFuture(
    () => appsRepository.getInstalledApps(),
    initialState: <ApplicationModel>[],
  );
  final searchRM = RM.inject(() => '');

  bool get loading => appsRM.isWaiting;
  String get search => searchRM.state;
  bool get noAppsFound => _searchedApps.isEmpty;

  Iterable<ApplicationModel> get appsToShow {
    if (noAppsFound) {
      return appsRM.state;
    } else {
      return _searchedApps;
    }
  }

  Iterable<ApplicationModel> get _searchedApps => appsRM.state.where(
        (app) => app.name.toUpperCase().contains(
              search.toUpperCase(),
            ),
      );

  void setSearch(String value) => searchRM.state = value;
}
