import 'package:flutter/material.dart';
import 'package:home/features/launcher/launcher_surface.dart';

class LauncherAppRow extends StatelessWidget {
  const LauncherAppRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.margin = const EdgeInsets.only(bottom: 8),
    this.dense = false,
    this.isRunning = false,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsets margin;
  final bool dense;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final vertical = dense ? 10.0 : 14.0;
  final runningLabel = isRunning ? 'Running' : null;
    final detail =
        runningLabel ?? subtitle;

    return Padding(
      padding: margin,
      child: Material(
        color: LauncherSurface.fill(0.1),
        borderRadius: LauncherSurface.borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: LauncherSurface.borderRadius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: LauncherSurface.borderRadius,
              color: LauncherSurface.fill(0.1),
              border: Border.fromBorderSide(LauncherSurface.border),
              boxShadow: isRunning
                  ? [
                      BoxShadow(
                        color: Colors.lightGreenAccent.withValues(alpha: 0.25),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: vertical),
              child: Row(
                children: [
                  _LeadingWithRunningBadge(
                    leading: leading,
                    isRunning: isRunning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                        if (detail != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isRunning
                                  ? Colors.lightGreenAccent
                                  : Colors.white54,
                              fontSize: 11,
                              fontWeight: isRunning
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LeadingWithRunningBadge extends StatelessWidget {
  const _LeadingWithRunningBadge({
    required this.leading,
    required this.isRunning,
  });

  final Widget leading;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    if (!isRunning) {
      return leading;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        leading,
        const Positioned(
          right: -2,
          bottom: -2,
          child: _RunningDot(),
        ),
      ],
    );
  }
}

class _RunningDot extends StatelessWidget {
  const _RunningDot();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.lightGreenAccent,
        border: Border.all(color: Colors.black87, width: 1.5),
      ),
      child: const SizedBox(width: 10, height: 10),
    );
  }
}