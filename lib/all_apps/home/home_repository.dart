import 'dart:convert';
import 'package:home/main.dart';

final homeRepository = HomeRepository();

class HomeRepository {
  static const String _key = 'home_apps';

  List<ApplicationModel> load() {
    return preferences.getStringList(_key)?.map(
          (json) {
            return ApplicationModel.fromJson(
              jsonDecode(json),
            );
          },
        ).toList() ??
        <ApplicationModel>[];
  }

  Future<void> save(List<ApplicationModel> apps) {
    return preferences.setStringList(
      _key,
      apps.map(
        (app) {
          return jsonEncode(
            app.toJson(),
          );
        },
      ).toList(),
    );
  }
}
