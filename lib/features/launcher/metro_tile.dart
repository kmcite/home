import 'package:flutter/material.dart';
import 'package:home/api/application_model.dart';
import 'package:home/features/launcher/launcher_app_icon.dart';
import 'package:home/features/launcher/launcher_app_row.dart';
import 'package:home/features/launcher/launcher_surface.dart';

enum MetroTileSize { small, wide }

class MetroTile extends StatelessWidget {
  const MetroTile({
    super.key,
    required this.app,
    required this.size,
    required this.onTap,
  });

  final ApplicationModel app;
  final MetroTileSize size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (size == MetroTileSize.wide) {
      return LauncherAppRow(
        margin: EdgeInsets.zero,
        leading: LauncherAppIcon(app: app),
        title: app.name,
        onTap: onTap,
      );
    }

    return SizedBox(
      height: 108,
      child: Material(
        color: LauncherSurface.fill(0.1),
        borderRadius: LauncherSurface.borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: LauncherSurface.borderRadius,
          child: Ink(
            decoration: LauncherSurface.decoration(fillAlpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LauncherAppIcon(app: app),
                  const Spacer(),
                  Text(
                    app.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}