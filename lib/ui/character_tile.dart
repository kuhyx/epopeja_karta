import 'package:material_ui/material_ui.dart';

/// One character on the list grid: name over the headline stats, each a
/// glyph and its number.
///
/// Fills the cell the grid hands it, so tiles share the leftover height
/// instead of leaving a gap under the last row.
class CharacterTile extends StatelessWidget {
  /// Creates a tile showing [name] and [stats].
  const CharacterTile({
    required this.name,
    required this.stats,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  /// The name, or a glyph when the character has none.
  final Widget name;

  /// Headline stats: glyph, spoken name, value.
  final List<(IconData, String, int)> stats;

  /// Opens the character sheet.
  final VoidCallback onTap;

  /// Opens the secondary actions (delete).
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              DefaultTextStyle.merge(
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                child: name,
              ),
              const SizedBox(height: 4),
              // One line that shrinks on a narrow tile, so a two-line name
              // plus the stats still fit the cell height.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  spacing: 8,
                  children: <Widget>[
                    for (final (icon, label, value) in stats)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            icon,
                            size: 14,
                            semanticLabel: label,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 2),
                          Text('$value', style: theme.textTheme.bodySmall),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
