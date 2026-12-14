import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home/business/settings.dart';

class LauncherWallpaper extends StatelessWidget {
  const LauncherWallpaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: wallpaperRM,
      builder: (context, _) {
        final path = wallpaperRM.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            image: path != null
                ? DecorationImage(
                    image: FileImage(File(path)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.55),
                ],
              ),
            ),
            child: child,
          ),
        );
      },
    );
  }
}