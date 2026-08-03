import 'package:flutter/material.dart';

/// A labelled row showing an integer [value] with minus/plus controls.
class StepperRow extends StatelessWidget {
  /// Creates a row for [label] displaying `value` followed by [suffix].
  const StepperRow({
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
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: onMinus,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 56,
          child: Text(
            '$value$suffix',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          onPressed: onPlus,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    ),
  );
}

/// A small bold header used to separate groups of fields on the sheet.
class SectionHeader extends StatelessWidget {
  /// Creates a header displaying [title].
  const SectionHeader(this.title, {super.key});

  /// Tekst nagłówka.
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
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
