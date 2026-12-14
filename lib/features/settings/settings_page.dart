import 'package:colornames/colornames.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/business/navigator_key.dart';
import 'package:home/business/settings.dart';
import 'package:home/features/launcher/launcher_app_row.dart';
import 'package:home/features/launcher/launcher_glass.dart';
import 'package:home/features/launcher/launcher_surface.dart';
import 'package:home/features/launcher/launcher_wallpaper.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static final _fieldDecoration = InputDecoration(
    filled: true,
    fillColor: LauncherSurface.fill(0.1),
    border: const OutlineInputBorder(
      borderRadius: LauncherSurface.borderRadius,
      borderSide: LauncherSurface.border,
    ),
    enabledBorder: const OutlineInputBorder(
      borderRadius: LauncherSurface.borderRadius,
      borderSide: LauncherSurface.border,
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: LauncherSurface.borderRadius,
      borderSide: BorderSide(color: Colors.white54),
    ),
    labelStyle: const TextStyle(color: Colors.white70),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LauncherWallpaper(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LauncherSubpageHeader(title: 'Settings', onBack: pop),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([
                    themeModeRM,
                    colorRM,
                    wallpaperRM,
                    wallpaperPickerLoadingRM,
                  ]),
                  builder: (context, _) {
                    if (wallpaperPickerLoadingRM.value) {
                      return const Center(
                        child: CircularProgressIndicator.adaptive(),
                      );
                    }
                    return BlocBuilder<AppsCubit, AppsState>(
                      builder: (context, state) {
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          children: [
                            LauncherGlassPanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Appearance',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  DropdownButtonFormField<ThemeMode>(
                                    initialValue: themeModeRM.value,
                                    dropdownColor: const Color(0xFF1E1E1E),
                                    style: const TextStyle(color: Colors.white),
                                    decoration: _fieldDecoration.copyWith(
                                      labelText: 'Theme',
                                    ),
                                    onChanged: onThemeModeChanged,
                                    items: [
                                      for (final mode in ThemeMode.values)
                                        DropdownMenuItem(
                                          value: mode,
                                          child: Text(mode.name.toUpperCase()),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  DropdownButtonFormField<MaterialColor>(
                                    initialValue: colorRM.value,
                                    dropdownColor: const Color(0xFF1E1E1E),
                                    style: const TextStyle(color: Colors.white),
                                    decoration: _fieldDecoration.copyWith(
                                      labelText: 'Accent color',
                                    ),
                                    onChanged: onColorChanged,
                                    items: [
                                      for (final color in Colors.primaries)
                                        DropdownMenuItem(
                                          value: color,
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 16,
                                                height: 16,
                                                decoration: BoxDecoration(
                                                  color: color,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                color.colorName.toUpperCase(),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            LauncherGlassPanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Launcher',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  LauncherAppRow(
                                    margin: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.image_outlined,
                                      color: Colors.white,
                                    ),
                                    title: 'Choose wallpaper',
                                    trailing: const Icon(
                                      Icons.chevron_right,
                                      color: Colors.white54,
                                    ),
                                    onTap: onWallpaperUpdated,
                                  ),
                                  if (wallpaperRM.value != null) ...[
                                    const SizedBox(height: 8),
                                    LauncherAppRow(
                                      margin: EdgeInsets.zero,
                                      leading: const Icon(
                                        Icons.hide_image_outlined,
                                        color: Colors.white,
                                      ),
                                      title: 'Reset wallpaper',
                                      subtitle: 'Use default background',
                                      trailing: const Icon(
                                        Icons.chevron_right,
                                        color: Colors.white54,
                                      ),
                                      onTap: onWallpaperReset,
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  LauncherAppRow(
                                    margin: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.home_outlined,
                                      color: Colors.white,
                                    ),
                                    title: state.isDefaultHome
                                        ? 'Default home app'
                                        : 'Set as default home app',
                                    trailing: const Icon(
                                      Icons.chevron_right,
                                      color: Colors.white54,
                                    ),
                                    onTap: () => context
                                        .read<AppsCubit>()
                                        .openDefaultHomeSettings(),
                                  ),
                                  if (state.isDefaultHome) ...[
                                    const SizedBox(height: 12),
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline,
                                          color: Colors.lightGreenAccent,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Home is your default launcher.',
                                            style: TextStyle(
                                              color: Colors.lightGreenAccent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}