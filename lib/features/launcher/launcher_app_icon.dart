import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home/api/application_model.dart';

class LauncherAppIcon extends StatelessWidget {
  const LauncherAppIcon({super.key, required this.app});

  final ApplicationModel app;

  @override
  Widget build(BuildContext context) {
    final path = app.iconPath;
    if (path.isNotEmpty && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          File(path),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
        ),
      );
    }

    final hue = app.packageName.hashCode.abs() % 360;
    final color = HSLColor.fromAHSL(1, hue.toDouble(), 0.45, 0.45).toColor();
    final letter =
        app.name.isNotEmpty ? app.name.characters.first.toUpperCase() : '?';

    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(blurRadius: 12, color: Colors.black26, offset: Offset(0, 4)),
        ],
      ),
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}