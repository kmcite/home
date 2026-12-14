import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/features/home/add_tiles_sheet.dart';
import 'package:home/features/home/launcher_settings_button.dart';
import 'package:home/features/launcher/metro_tile.dart';
import 'package:home/features/launcher/metro_tile_grid.dart';

class HomeHub extends StatelessWidget {
  const HomeHub({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppsCubit>();
    return BlocBuilder<AppsCubit, AppsState>(
      builder: (context, state) {
        final pinned = state.pinnedApps;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      'Start',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const Spacer(),
                  _AddTilesButton(onPressed: () => showAddTilesSheet(context)),
                  const LauncherSettingsButton(),
                ],
              ),
            ),
            if (state.loading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
              )
            else if (pinned.isEmpty)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Pin your favorite apps as tiles on Start.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => showAddTilesSheet(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Add tiles'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white24,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: MetroTileGrid(
                  apps: pinned,
                  tileBuilder: (context, app, size) => MetroTile(
                    app: app,
                    size: size,
                    onTap: () => cubit.launchApplication(app),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AddTilesButton extends StatelessWidget {
  const _AddTilesButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Add tiles',
      child: FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Add'),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.2),
          foregroundColor: Colors.white,
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );
  }
}