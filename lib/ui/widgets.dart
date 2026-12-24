import 'package:material_ui/material_ui.dart';

export 'package:epopeja_karta/ui/icon_dialog.dart';

/// A compact cell showing one value with minus/plus controls.
///
/// The sheet packs four of these into a row, which is the whole reason the
/// old full-width `ListTile` rows are gone: the character's core state has
/// to be readable without scrolling. The field is named by [icon]; [label]
/// is only spoken.
class StatCell extends StatelessWidget {
  /// Creates a cell for [icon] showing `value` followed by [suffix].
  const StatCell({
    required this.icon,
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    super.key,
    this.suffix = '',
  });

  /// Glyph of the field.
  final IconData icon;

  /// Spoken name of the field.
  final String label;

  /// Aktualna wartość.
  final int value;

  /// Dopisek wyświetlany po wartości (np. `/6`).
  final String suffix;

  /// Wywoływane po naciśnięciu minusa.
  final VoidCallback onMinus;

  /// Wywoływane po naciśnięciu plusa.
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 18,
            semanticLabel: label,
            color: theme.colorScheme.primary,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _Nudge(icon: Icons.remove, onPressed: onMinus),
              Expanded(
                child: Text(
                  '$value$suffix',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              _Nudge(icon: Icons.add, onPressed: onPlus),
            ],
          ),
        ],
      ),
    );
  }
}

// one-look: four steppers share one 320 px row; 48 px buttons do not fit
/// A small square tap target; [IconButton]'s default 48dp padding is far
/// too generous once four steppers share one row.
class _Nudge extends StatelessWidget {
  const _Nudge({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => InkResponse(
    onTap: onPressed,
    radius: 18,
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Icon(
        icon,
        size: 18,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// A one-line row that stands in for a whole section: its glyph, a summary
/// of what is inside, and a chevron opening the full editor.
///
/// This is what keeps the sheet a fixed height — services and romances can
/// grow without end, but their footprint on screen cannot.
class SummaryRow extends StatelessWidget {
  /// Creates a row for the section [icon] summarising it as [child].
  const SummaryRow({
    required this.icon,
    required this.label,
    required this.child,
    required this.onTap,
    super.key,
  });

  /// Glyph of the section.
  final IconData icon;

  /// Spoken name of the section.
  final String label;

  /// Skrót zawartości sekcji.
  final Widget child;

  /// Otwiera pełny edytor sekcji.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // one-look: a row of a sheet that must not scroll; no 56 px ListTile
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Row(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                icon,
                size: 20,
                semanticLabel: label,
                color: theme.colorScheme.primary,
              ),
            ),
            Expanded(
              child: DefaultTextStyle.merge(
                style: theme.textTheme.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: Align(alignment: Alignment.centerLeft, child: child),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
