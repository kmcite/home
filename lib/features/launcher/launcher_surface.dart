import 'package:flutter/material.dart';

/// Shared frosted-surface styling for rows, tiles, and panels.
abstract final class LauncherSurface {
  static const borderRadius = BorderRadius.all(Radius.circular(12));

  static Color fill([double alpha = 0.08]) =>
      Colors.white.withValues(alpha: alpha);

  static const border = BorderSide(color: Colors.white24);

  static BoxDecoration decoration({double fillAlpha = 0.08}) => BoxDecoration(
        color: fill(fillAlpha),
        border: const Border.fromBorderSide(border),
        borderRadius: borderRadius,
      );
}