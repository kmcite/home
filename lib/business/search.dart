
// final searchRM = ValueNotifier('');

// bool get noAppsFound => _searchedApps.isEmpty;

// Iterable<ApplicationModel> get appsToShow {
//   if (_searchedApps.isEmpty) {
//     return appsRM.value;
//   } else {
//     return _searchedApps;
//   }
// }

// Iterable<ApplicationModel> get _searchedApps {
//   return appsRM.value.where(
//     (app) => app.name.toUpperCase().contains(searchRM.value.toUpperCase()),
//   );
// }

// void onSearchTyped(String value) => searchRM.value = value;
