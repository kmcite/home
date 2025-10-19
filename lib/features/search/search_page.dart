import 'package:forui/forui.dart';
import 'package:home/features/search/list_of_searched_apps.dart';
import 'package:home/features/search/search_field.dart';
import 'package:states_rebuilder/states_rebuilder.dart';

import '../../main.dart';

class SearchSpark extends Spark {
  late final appsRepository = of<AppsRepository>();
  late final launch = appsRepository.launch;
  late final appsRM = RM.injectFuture(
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
    (app) => app.name.toUpperCase().contains(search.toUpperCase()),
  );

  void setSearch(String value) => searchRM.state = value;
}

class SearchPage extends Feature<SearchSpark> {
  static const route = '/search';
  const SearchPage({super.key});

  @override
  SearchSpark create() => SearchSpark();

  @override
  Widget build(BuildContext context, SearchSpark spark) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Search'),
      ),
      child: SafeArea(
        child: Column(
          children: [
            SearchField(),
            if (spark.noAppsFound)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text('No apps found ${spark.search}'),
              ),
            Expanded(
              child: ListOfSearchedApps(),
            ),
          ],
        ),
      ),
    );
  }
}
