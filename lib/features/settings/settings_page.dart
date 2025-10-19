import 'package:file_picker/file_picker.dart';
import 'package:forui/forui.dart';

import 'package:home/main.dart';

class SettingsSpark extends Spark {
  late SettingsRepository settingsRepository = of();
  bool loading = false;
  ThemeMode themeMode = ThemeMode.system;
  MaterialColor color = Colors.blue;
  ViewMode viewMode = ViewMode.grid;
  String wallpaperPath = '';

  void onThemeModeChanged(ThemeMode? themeMode) {
    this.themeMode = themeMode!;
    notifyListeners();
  }

  void onColorChanged(MaterialColor? color) {
    this.color = color!;
    notifyListeners();
  }

  void onToggleViewMode() {
    viewMode = viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid;
    notifyListeners();
  }

  void onViewModeChanged(ViewMode? viewMode) {
    this.viewMode = viewMode!;
    notifyListeners();
  }

  void onWallpaperUpdated() async {
    loading = true;
    notifyListeners();
    final result = FilePicker.platform.pickFiles(type: FileType.image);
    await result.then(
      (result) {
        if (result != null) {
          final path = result.files.single.path;
          if (path != null) {
            wallpaperPath = path;
            notifyListeners();
            settingsRepository.updateWallpaper(path);
          }
        }
      },
    );
    loading = false;
    notifyListeners();
  }
}

class SettingsPage extends Feature<SettingsSpark> {
  static const route = '/settings';
  const SettingsPage({super.key});

  @override
  SettingsSpark create() => SettingsSpark();

  @override
  Widget build(BuildContext context, SettingsSpark spark) {
    return FScaffold(
      header: FHeader(
        title: const Text('Settings'),
        // leading: SizedBox(),
        // centerTitle: true,
        suffixes: [
          FButton.icon(
            onPress: navigator.back,
            child: const Icon(Icons.arrow_left),
          ),
        ],
      ),
      child: spark.loading
          ? Center(child: FCircularProgress.loader())
          : Column(
              children: [
                FSelect<ThemeMode>.rich(
                  initialValue: spark.themeMode,
                  format: (value) => value.name.toUpperCase(),
                  onChange: spark.onThemeModeChanged,
                  children: [
                    for (final themeMode in ThemeMode.values)
                      FSelectItem(
                        value: themeMode,
                        title: Text(themeMode.name.toUpperCase()),
                      ),
                  ],
                ),
                SizedBox(height: 8),
                FSelect<MaterialColor>.rich(
                  initialValue: spark.color,
                  format: (value) => value.colorName.toUpperCase(),
                  onChange: spark.onColorChanged,
                  children: [
                    for (final color in Colors.primaries)
                      FSelectItem(
                        value: color,
                        title: Text(color.colorName.toUpperCase()),
                      ),
                  ],
                ),
                SizedBox(height: 8),
                FSelect<ViewMode>.rich(
                  initialValue: spark.viewMode,
                  format: (value) => value.name.toUpperCase(),
                  onChange: spark.onViewModeChanged,
                  children: [
                    for (final viewMode in ViewMode.values)
                      FSelectItem(
                        value: viewMode,
                        title: Text(viewMode.name.toUpperCase()),
                      ),
                  ],
                ),
                SizedBox(height: 8),
                FButton.icon(
                  onPress: spark.onWallpaperUpdated,
                  child: const Icon(Icons.update),
                ),
              ],
            ),
    );
  }
}
