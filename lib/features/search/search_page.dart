import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:home/business/apps.dart';
import 'package:home/features/search/list_of_searched_apps.dart';
import 'package:home/features/search/search_field.dart';

import '../../main.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppsState appsState = context.watch<AppsCubit>().state;
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Search'),
      ),
      child: SafeArea(
        child: Column(
          children: [
            SearchField(),
            if (appsState.noAppsFound)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text('No apps found ${appsState.search}'),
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
