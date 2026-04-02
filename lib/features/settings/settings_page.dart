import 'package:forui/forui.dart';
import 'package:home/business/loading.dart';
import 'package:home/business/view_mode.dart';

import 'package:home/main.dart';
import 'package:home/business/navigator_key.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader(
        title: const Text('Settings'),
        suffixes: [
          FButton.icon(
            onPress: pop,
            child: const Icon(Icons.arrow_left),
          ),
        ],
      ),
      child: loadingRM.value
          ? Center(child: FCircularProgress.loader())
          : Column(
              children: [
                FSelect<ThemeMode>.rich(
                  initialValue: themeModeRM.value,
                  format: (value) => value.name.toUpperCase(),
                  onChange: onThemeModeChanged,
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
                  initialValue: colorRM.value,
                  format: (value) => value.colorName.toUpperCase(),
                  onChange: onColorChanged,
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
                  initialValue: viewModeRM.value,
                  format: (value) => value.name.toUpperCase(),
                  onChange: onViewModeChanged,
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
                  onPress: onWallpaperUpdated,
                  child: const Icon(Icons.update),
                ),
              ],
            ),
    );
  }
}
