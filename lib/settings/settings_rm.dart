import 'package:file_picker/file_picker.dart';
import 'package:home/main.dart';

import 'settings_repository.dart';

final settingsRM = SettingsRM();

class SettingsRM {
  /// 1
  final settingsRM = RM.inject(() => settingsRepository.settings);

  SettingsModel get settings => settingsRM.state;

  Future<void> update(SettingsModel value) async {
    await settingsRepository.update(value);
    await settingsRM.refresh();
  }

  Future<void> updateColor(MaterialColor? color) async {
    await update(
      settings.copyWith(
        color: color,
      ),
    );
  }

  Future<void> updateWallpaperPath() async {
    return FilePicker.platform.pickFiles(type: FileType.image).then(
      (result) async {
        final path = result?.files.single.path;
        if (path != null) {
          await update(
            settings.copyWith(wallpaperPath: path),
          );
        }
      },
    );
  }

  Future<void> updateThemeMode(ThemeMode? value) async {
    if (value == null || value == settings.themeMode) return;
    await update(
      settings.copyWith(themeMode: value),
    );
  }
}
