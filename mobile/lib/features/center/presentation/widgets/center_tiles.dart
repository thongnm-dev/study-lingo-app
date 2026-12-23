import 'package:flutter/material.dart';

/// A titled card of a center home.
class CenterCard extends StatelessWidget {
  const CenterCard({
    super.key,
    required this.title,
    required this.children,
    this.intro,
  });

  final String title;
  final String? intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            if (intro case final intro?) ...[
              const SizedBox(height: 4),
              Text(
                intro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Lays tiles out in rows of equal height: [columns] on a phone, all in one
/// row on a tablet.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.columns, required this.tiles});

  final int columns;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final perRow = constraints.maxWidth >= 560 ? tiles.length : columns;
      return Column(
        children: [
          for (var i = 0; i < tiles.length; i += perRow) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + perRow; j++) ...[
                    if (j > i) const SizedBox(width: 12),
                    Expanded(child: tiles[j]),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// An outlined tile. Tappable when [onTap] is given.
class CenterTile extends StatelessWidget {
  const CenterTile({
    super.key,
    required this.title,
    required this.about,
    this.badge,
    this.onTap,
  });

  final Widget? badge;
  final String title;
  final String about;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (badge case final badge?) ...[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    child: badge,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                about,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
