import 'package:colornames/colornames.dart';
import 'package:home/all_apps/apps/apps_rm.dart';
import 'package:home/all_apps/search/search_rm.dart';

import '../main.dart';

class SettingsPage extends UI {
  const SettingsPage({super.key});

  static const route = '/settings';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: SizedBox(),
        centerTitle: true,
      ),
      body: searchRM.loading
          ? Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DropdownButtonFormField<ThemeMode>(
                    value: settingsRM.settings.themeMode,
                    onChanged: settingsRM.updateThemeMode,
                    items: ThemeMode.values.map(
                      (themeMode) {
                        return DropdownMenuItem(
                          value: themeMode,
                          child: Text(
                            themeMode.name.toUpperCase(),
                          ),
                        );
                      },
                    ).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DropdownButtonFormField<MaterialColor>(
                    value: settingsRM.settings.color,
                    onChanged: settingsRM.updateColor,
                    items: Colors.primaries.map(
                      (color) {
                        return DropdownMenuItem(
                          value: color,
                          child: Text(
                            color.colorName.toUpperCase(),
                          ),
                        );
                      },
                    ).toList(),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Use Tile Layout'),
                  value: appsRM.viewMode == ViewMode.grid,
                  onChanged: (_) => appsRM.toggleViewMode(),
                ),
                ListTile(
                  title: const Text('Change Wallpaper'),
                  onTap: settingsRM.updateWallpaperPath,
                ),
              ],
            ),
    );
  }
}
