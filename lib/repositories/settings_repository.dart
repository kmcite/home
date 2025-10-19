import 'dart:convert';

import 'package:home/main.dart';

class SettingsRepository extends ValueRepository<SettingsModel> {
  SettingsRepository() : super(SettingsModel());

  MaterialColor get color => state.color;

  Future<void> updateColor(MaterialColor color) async {
    emit(state..color = color);
  }

  String? get wallpaperPath => state.wallpaperPath;
  Future<void> updateWallpaper(String path) async {
    emit(state..wallpaperPath = path);
  }

  ThemeMode get themeMode => state.themeMode;

  Future<void> updateThemeMode(ThemeMode theme) async {
    emit(state..themeMode = theme);
  }

  @override
  SettingsModel fromJson(Map<String, dynamic> json) {
    return SettingsModel.fromJson(json);
  }

  @override
  String get key => 'settings';

  @override
  Map<String, dynamic> toJson(SettingsModel value) => value.toJson();
}

class SettingsModel {
  ThemeMode themeMode = ThemeMode.system;
  MaterialColor color = Colors.blue;
  String? wallpaperPath;

  Map<String, dynamic> toJson() => {
    'themeMode': themeMode.index,
    'color': Colors.primaries.indexOf(color),
    'wallpaperPath': wallpaperPath,
  };

  SettingsModel();
  SettingsModel.fromJson(Map<String, dynamic> json) {
    themeMode = ThemeMode.values[json['themeMode'] ?? 0];
    color = Colors.primaries[json['color'] ?? 0];
    wallpaperPath = json['wallpaperPath'];
  }
}

abstract class ValueRepository<T> extends TypedRepository<T> {
  late final preferences = of<SharedPreferences>();
  final T initialValue;
  ValueRepository(this.initialValue) : super(initialValue) {
    final preferencedValue = preferences.getString(key);
    if (preferencedValue == null) return;
    final mapped = jsonDecode(preferencedValue);
    if (mapped == null) return;
    state = fromJson(mapped);
  }

  T fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson(T value);
  String get key;

  @override
  void emit(T state) async {
    super.emit(state);
    await preferences.setString(key, jsonEncode(toJson(state)));
  }
}
