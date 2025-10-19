export 'package:home/features/search/search_page.dart';
export 'package:shared_preferences/shared_preferences.dart';
export 'package:home/models/application_model.dart';
export 'package:home/repositories/home_repository.dart';
export 'package:colornames/colornames.dart';
export 'package:flutter/material.dart';
export 'package:spark/spark.dart';
export 'package:home/features/apps/apps_page.dart';
export 'package:home/features/home/home.dart';
export 'package:home/repositories/apps_repository.dart';
export 'package:home/repositories/settings_repository.dart';
export 'package:home/features/settings/settings_page.dart';
import 'package:forui/forui.dart';

import 'main.dart';

void main() async {
  runApp(HomeApplication());
}

class HomeApplication extends Injector {
  const HomeApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeApp();
  }

  @override
  Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    await SharedPreferences.getInstance().then((prefs) {
      putService(prefs);
    });
    putRepository(SettingsRepository());
    putRepository<AppsRepository>(MockAppsRepository());
  }
}

class HomeSpark extends Spark {
  late SettingsRepository settingsRepository = of();
  bool loading = false;

  ThemeMode get themeMode => settingsRepository.themeMode;
  MaterialColor get color => settingsRepository.color;
}

class HomeApp extends Feature<HomeSpark> {
  const HomeApp({super.key});

  @override
  HomeSpark create() => HomeSpark();

  @override
  Widget build(BuildContext context, HomeSpark spark) {
    return MaterialApp(
      navigatorKey: navigator.key,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: spark.color,
        ),
      ),

      builder: (context, child) => FTheme(
        data: spark.themeMode == ThemeMode.dark
            ? FThemes.blue.dark
            : FThemes.blue.light,
        child: child!,
      ),
      darkTheme: ThemeData.dark().copyWith(
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: spark.color,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: spark.themeMode,
      routes: {
        HomeView.route: (context) => HomeView(),
        AppsPage.route: (context) => AppsPage(),
        SettingsPage.route: (context) => SettingsPage(),
        SearchPage.route: (context) => SearchPage(),
      },
      initialRoute: HomeView.route,
    );
  }
}

typedef UI = StatelessWidget;
