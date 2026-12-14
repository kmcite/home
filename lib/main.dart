import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/api/apps_repository.dart';
import 'package:home/business/apps.dart';
import 'package:home/business/navigator_key.dart';
import 'package:home/business/settings.dart';
import 'package:home/features/home/home.dart';
import 'package:shared_database/shared_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedDatabase.open();
  final repository = PigeonAppsRepository();

  runApp(
    RepositoryProvider<AppsRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (context) => AppsCubit(repository)..bootstrap(),
        child: const HomeApplication(),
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
          home: const HomeScreen(),
        );
      },
    );
  }
}