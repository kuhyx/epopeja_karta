import 'package:flutter/material.dart';

/// A compact cell showing one value with minus/plus controls.
///
/// The sheet packs four of these into a row, which is the whole reason the
/// old full-width `ListTile` rows are gone: the character's core state has
/// to be readable without scrolling.
class StatCell extends StatelessWidget {
  /// Creates a cell for [label] showing `value` followed by [suffix].
  const StatCell({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    super.key,
    this.suffix = '',
  });

  /// Etykieta pola.
  final String label;

  /// Aktualna wartość.
  final int value;

  /// Dopisek wyświetlany po wartości (np. ` / 6`).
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
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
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

/// A one-line row that stands in for a whole section: label, a summary of
/// what is inside, and a chevron opening the full editor in a dialog.
///
/// This is what keeps the sheet a fixed height — services and romances can
/// grow without end, but their footprint on screen cannot.
class SummaryRow extends StatelessWidget {
  /// Creates a row labelled [label] summarising its contents as [value].
  const SummaryRow({
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  /// Nazwa sekcji.
  final String label;

  /// Skrót zawartości sekcji.
  final String value;

  /// Otwiera pełny edytor sekcji.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 104,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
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

/// A small bold header used to separate groups of fields on the sheet.
class SectionHeader extends StatelessWidget {
  /// Creates a header displaying [title].
  const SectionHeader(this.title, {super.key});

  /// Tekst nagłówka.
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
    child: Text(
      title,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        letterSpacing: 1.2,
      ),
    ),
  );
}

/// Shows a single-field text editing dialog and returns the trimmed
/// result, or `null` if the user cancels or dismisses it.
Future<String?> showTextEditDialog(
  BuildContext context, {
  required String title,
  required String initial,
  required String cancelLabel,
  required String saveLabel,
  bool multiline = false,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: multiline ? 3 : 1,
        maxLines: multiline ? 6 : 1,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: Text(saveLabel),
        ),
      ],
    ),
  );
}
