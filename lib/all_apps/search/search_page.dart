import 'package:home/all_apps/search/search_rm.dart';

import '../../main.dart';

class SearchPage extends UI {
  const SearchPage({super.key});
  static const route = '/search';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            buildSearchField(context),
            if (searchRM.noAppsFound)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text('No apps found ${searchRM.search}'),
              ),
            Expanded(
              child: listOfSearchedApps(context),
            ),
          ],
        ),
      ),
    );
  }
}

Widget listOfSearchedApps(BuildContext context) {
  if (searchRM.loading) {
    return const Center(child: CircularProgressIndicator());
  }

  return ListView.builder(
    padding: const EdgeInsets.all(8),
    itemCount: searchRM.appsToShow.length,
    itemBuilder: (context, index) {
      final app = searchRM.appsToShow.elementAt(index);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ElevatedButton(
          onPressed: () => searchRM.launch(app),
          child: Text(app.name),
        ),
      );
    },
  );
}

Widget buildSearchField(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(8),
    child: TextField(
      onChanged: searchRM.setSearch,
      decoration: InputDecoration(
        hintText: 'Search...',
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        prefixIcon: const Icon(Icons.search),
      ),
    ),
  );
}
