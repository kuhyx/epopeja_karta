import 'package:flutter/material.dart';

/// One character on the list grid: name over the headline stats.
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

  /// Display name (already falling back to "Bez imienia").
  final String name;

  /// One-line summary of the main stats.
  final String stats;

  /// Opens the character sheet.
  final VoidCallback onTap;

  /// Opens the secondary actions (delete).
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
              Text(
                name,
                style: text.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                stats,
                style: text.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
