import 'dart:convert';
import 'package:home/main.dart';

class HomeRepository extends TypedRepository<List<ApplicationModel>> {
  late final preferences = of<SharedPreferences>();

  static const String _key = 'home_apps';

  HomeRepository() : super([]);

  List<ApplicationModel> load() {
    return preferences.getStringList(_key)?.map((json) {
          return ApplicationModel.fromJson(jsonDecode(json));
        }).toList() ??
        <ApplicationModel>[];
  }

  Future<void> save(List<ApplicationModel> apps) {
    return preferences.setStringList(
      _key,
      apps.map((app) {
        return jsonEncode(app.toJson());
      }).toList(),
    );
  }

  @override
  Stream<List<ApplicationModel>> get stream => controller.stream;
}
