export 'package:home/features/search/search_page.dart';
export 'package:shared_preferences/shared_preferences.dart';
export 'package:home/api/application_model.dart';
export 'package:colornames/colornames.dart';
export 'package:flutter/material.dart';
export 'package:home/features/apps/apps_page.dart';
export 'package:home/features/home/home.dart';
export 'package:home/api/apps_repository.dart';
export 'package:home/business/settings.dart';
export 'package:home/features/settings/settings_page.dart';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:home/business/apps.dart';
import 'package:home/business/navigator_key.dart';

import 'main.dart';

void main() async {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppsRepository>(
          create: (context) {
            if (kDebugMode) {
              return MockAppsRepository();
            } else if (Platform.isAndroid) {
              return AndroidAppsRepository();
            } else {
              return WindowsAppsRepository();
            }
          },
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AppsCubit(
              context.read(),
            )..loadApplications(),
          ),
        ],
        child: HomeApplication(),
      ),
    ),
  );
}

class HomeApplication extends StatelessWidget {
  const HomeApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeModeRM, colorRM]),
      builder: (context, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light().copyWith(
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            colorScheme: ColorScheme.fromSwatch(primarySwatch: colorRM.value),
          ),

          builder: (context, child) => FTheme(
            data: dark ? FThemes.blue.dark : FThemes.blue.light,
            child: child!,
          ),
          darkTheme: ThemeData.dark().copyWith(
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            colorScheme: ColorScheme.fromSwatch(
              primarySwatch: colorRM.value,
              brightness: Brightness.dark,
            ),
          ),
          themeMode: themeModeRM.value,
          home: HomeScreen(),
        );
      },
    );
  }
}
