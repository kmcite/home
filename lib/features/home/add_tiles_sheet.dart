import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/business/apps.dart';
import 'package:home/features/launcher/launcher_app_icon.dart';
import 'package:home/features/launcher/launcher_app_row.dart';
import 'package:home/features/launcher/launcher_surface.dart';

Future<void> showAddTilesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const AddTilesSheet(),
  );
}

class AddTilesSheet extends StatefulWidget {
  const AddTilesSheet({super.key});

  @override
  State<AddTilesSheet> createState() => _AddTilesSheetState();
}

class _AddTilesSheetState extends State<AddTilesSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Material(
              color: LauncherSurface.fill(0.18),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white38,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                    child: Row(
                      children: [
                        Text(
                          'Add tiles',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      onChanged: (value) => setState(() => _query = value),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search apps to pin…',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: LauncherSurface.fill(0.12),
                        border: OutlineInputBorder(
                          borderRadius: LauncherSurface.borderRadius,
                          borderSide: LauncherSurface.border,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: LauncherSurface.borderRadius,
                          borderSide: LauncherSurface.border,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: BlocBuilder<AppsCubit, AppsState>(
                      builder: (context, state) {
                        final cubit = context.read<AppsCubit>();
                        final query = _query.trim().toUpperCase();
                        final available = state.installedExcludingLauncher
                            .where((app) => !state.isPinned(app))
                            .where(
                              (app) =>
                                  query.isEmpty ||
                                  app.name.toUpperCase().contains(query),
                            )
                            .toList();

                        if (available.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                query.isEmpty
                                    ? 'Every app is already on Start.'
                                    : 'No matching apps to add.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: available.length,
                          itemBuilder: (context, index) {
                            final app = available[index];
                            return LauncherAppRow(
                              leading: LauncherAppIcon(app: app),
                              title: app.name,
                              onTap: () => cubit.togglePin(app),
                              trailing: IconButton(
                                tooltip: 'Add to Start',
                                onPressed: () => cubit.togglePin(app),
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Colors.white,
                                ),
                              ),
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
      },
    );
  }
}