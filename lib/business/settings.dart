import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:home/business/loading.dart';

final colorRM = ValueNotifier<MaterialColor>(Colors.blue);
final themeModeRM = ValueNotifier<ThemeMode>(ThemeMode.system);
final wallpaperRM = ValueNotifier<String?>(null);
bool get dark => themeModeRM.value == ThemeMode.dark;
void onThemeModeChanged(ThemeMode? themeMode) {
  themeModeRM.value = themeMode!;
}

void onColorChanged(MaterialColor? color) {
  colorRM.value = color!;
}

void onWallpaperUpdated() async {
  loadingRM.value = true;
  final result = FilePicker.platform.pickFiles(type: FileType.image);
  await result.then(
    (result) {
      if (result != null) {
        final path = result.files.single.path;
        if (path != null) {
          wallpaperRM.value = path;
          // settingsRepository.updateWallpaper(path);
        }
      }
    },
  );
  loadingRM.value = false;
}
