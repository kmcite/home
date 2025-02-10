export 'package:home/all_apps/search/search_page.dart';
export 'package:shared_preferences/shared_preferences.dart';
export 'package:home/all_apps/application_model.dart';
export 'package:home/all_apps/home/home_repository.dart';

import 'main.dart';
export 'package:states_rebuilder/states_rebuilder.dart';

export 'package:flutter/material.dart';

export 'all_apps/apps/apps_page.dart';
export 'all_apps/home/home_page.dart';
export 'settings/settings_rm.dart';
export 'settings/settings_page.dart';

late SharedPreferences preferences;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance().then(
    (prefs) {
      return preferences = prefs;
    },
  );
  runApp(HomeApp());
}

class HomeApp extends UI {
  const HomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      restorationScopeId: 'app',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: settingsRM.settings.color,
        ),
      ),
      darkTheme: ThemeData.dark().copyWith(
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: settingsRM.settings.color,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: settingsRM.settings.themeMode,
      routes: {
        HomePage.route: (context) => HomePage(),
        AppsPage.route: (context) => AppsPage(),
        SettingsPage.route: (context) => SettingsPage(),
        SearchPage.route: (context) => SearchPage(),
      },
      initialRoute: HomePage.route,
    );
  }
}

typedef UI = ReactiveStatelessWidget;





////////////////////
/// m - ashfq / ijaz
/// t - ijaz  / umair
/// w - itshm / itshm
/// t - itshm / ashfq
/// f - adn   / umair
/// s - ashfq / ijaz
/// s - ijaz  / adn