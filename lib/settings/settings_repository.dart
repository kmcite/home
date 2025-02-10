import 'package:home/main.dart';

final settingsRepository = SettingsRepository();

class SettingsRepository {
  static const kWallpaperPath = 'kWallpaperPath';
  static const kThemeModeIndex = 'kThemeModeIndex';
  static const kMaterialColorIndex = 'kMaterialColorIndex';
  static const kSettingsModel = 'kSettingsModel';
  SettingsModel get settings => SettingsModel(
        color: color,
        themeMode: themeMode,
        wallpaperPath: wallpaperPath,
      );
  Future<void> update(SettingsModel model) async {
    await updateColor(model.color);
    await updateThemeMode(model.themeMode);
    await updateWallpaper(model.wallpaperPath!);
  }

  MaterialColor get color =>
      Colors.primaries[preferences.getInt(kMaterialColorIndex) ?? 0];

  Future<void> updateColor(MaterialColor color) => preferences.setInt(
        kMaterialColorIndex,
        Colors.primaries.indexOf(color),
      );

  String? get wallpaperPath => preferences.getString(kWallpaperPath);
  Future<void> updateWallpaper(String path) async =>
      await preferences.setString(kWallpaperPath, path);

  ThemeMode get themeMode =>
      ThemeMode.values[preferences.getInt(kThemeModeIndex) ?? 0];

  Future<void> updateThemeMode(ThemeMode theme) async =>
      await preferences.setInt(kThemeModeIndex, theme.index);
}

class SettingsModel {
  final ThemeMode themeMode;
  final MaterialColor color;
  final String? wallpaperPath;

  SettingsModel({
    required this.themeMode,
    required this.color,
    required this.wallpaperPath,
  });

  SettingsModel copyWith({
    ThemeMode? themeMode,
    MaterialColor? color,
    String? wallpaperPath,
  }) {
    return SettingsModel(
      themeMode: themeMode ?? this.themeMode,
      color: color ?? this.color,
      wallpaperPath: wallpaperPath ?? this.wallpaperPath,
    );
  }
}
