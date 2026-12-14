import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

final colorRM = ValueNotifier<MaterialColor>(Colors.blue);
final themeModeRM = ValueNotifier<ThemeMode>(ThemeMode.system);
final wallpaperRM = ValueNotifier<String?>(null);
final wallpaperPickerLoadingRM = ValueNotifier(false);

void onThemeModeChanged(ThemeMode? themeMode) {
  themeModeRM.value = themeMode!;
}

void onColorChanged(MaterialColor? color) {
  colorRM.value = color!;
}

Future<void> onWallpaperUpdated() async {
  wallpaperPickerLoadingRM.value = true;
  try {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result != null) {
      final path = result.files.single.path;
      if (path != null) {
        wallpaperRM.value = path;
      }
    }
  } finally {
    wallpaperPickerLoadingRM.value = false;
  }
}

void onWallpaperReset() {
  wallpaperRM.value = null;
}