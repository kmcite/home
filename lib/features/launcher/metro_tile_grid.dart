import 'package:flutter/material.dart';
import 'package:home/api/application_model.dart';
import 'package:home/features/launcher/metro_tile.dart';

typedef MetroTileBuilder = Widget Function(
  BuildContext context,
  ApplicationModel app,
  MetroTileSize size,
);

/// Windows Phone–style start layout: periodic wide tiles and paired squares.
class MetroTileGrid extends StatelessWidget {
  const MetroTileGrid({
    super.key,
    required this.apps,
    required this.tileBuilder,
    this.padding = const EdgeInsets.fromLTRB(12, 8, 12, 16),
  });

  final List<ApplicationModel> apps;
  final MetroTileBuilder tileBuilder;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (apps.isEmpty) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    var index = 0;
    while (index < apps.length) {
      if (index % 5 == 0) {
        rows.add(
          tileBuilder(context, apps[index], MetroTileSize.wide),
        );
        rows.add(const SizedBox(height: 8));
        index++;
        continue;
      }

      final left = apps[index];
      final right = index + 1 < apps.length ? apps[index + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: tileBuilder(context, left, MetroTileSize.small)),
            const SizedBox(width: 8),
            Expanded(
              child: right != null
                  ? tileBuilder(context, right, MetroTileSize.small)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
      rows.add(const SizedBox(height: 8));
      index += right != null ? 2 : 1;
    }

    return ListView(
      padding: padding,
      children: rows,
    );
  }
}