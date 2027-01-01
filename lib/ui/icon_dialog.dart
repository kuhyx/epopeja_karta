import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shown where a value is empty: a dash instead of a word like "brak".
const String kPusto = '—';

/// A dialog's title glyph, spoken as [label].
Widget dialogGlyph(BuildContext context, IconData icon, String label) => Icon(
  icon,
  size: 28,
  semanticLabel: label,
  color: Theme.of(context).colorScheme.primary,
);

/// Close and confirm as glyphs: `x` pops `null`, the check calls [onSave].
List<Widget> iconActions(
  BuildContext context,
  AppLocalizations l, {
  required VoidCallback onSave,
  IconData saveIcon = Icons.check,
  String? saveLabel,
}) => <Widget>[
  IconButton(
    onPressed: () => Navigator.pop(context),
    icon: Icon(Icons.close, semanticLabel: l.cancel),
  ),
  IconButton.filled(
    onPressed: onSave,
    icon: Icon(saveIcon, semanticLabel: saveLabel ?? l.save),
  ),
];

/// Shows [content] under the glyph [icon], closed by one check button.
Future<void> showInfoDialog(
  BuildContext context,
  AppLocalizations l, {
  required IconData icon,
  required String label,
  required Widget content,
  Color? iconColor,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    icon: Icon(icon, size: 28, semanticLabel: label, color: iconColor),
    content: content,
    actionsAlignment: MainAxisAlignment.center,
    actions: <Widget>[
      IconButton.filled(
        onPressed: () => Navigator.pop(context),
        icon: Icon(Icons.check, semanticLabel: l.ok),
      ),
    ],
  ),
);

/// A big centred number: the result of a roll.
Widget bigNumber(String value) => Builder(
  // The dialog's own theme, which can change while it is open.
  builder: (context) => Text(
    value,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.displaySmall,
  ),
);

/// Shows a single-field text editing dialog under the glyph [icon] and
/// returns the trimmed result, or `null` if the user cancels.
Future<String?> showTextEditDialog(
  BuildContext context,
  AppLocalizations l, {
  required IconData icon,
  required String label,
  required String initial,
  bool multiline = false,
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      icon: dialogGlyph(context, icon, label),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: multiline ? 3 : 1,
        maxLines: multiline ? 6 : 1,
      ),
      actions: iconActions(
        context,
        l,
        onSave: () => Navigator.pop(context, controller.text.trim()),
      ),
    ),
  );
}

/// A full-height sheet used by the sections that would otherwise make the
/// character sheet scroll; its glyph names it.
class SectionSheet extends StatelessWidget {
  /// Creates a sheet under the glyph [icon] wrapping [child].
  const SectionSheet({
    required this.icon,
    required this.label,
    required this.child,
    super.key,
  });

  /// Glyph of the section.
  final IconData icon;

  /// Spoken name of the section.
  final String label;

  /// Zawartość sekcji.
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.75,
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(12),
          child: dialogGlyph(context, icon, label),
        ),
        Expanded(child: child),
      ],
    ),
  );
}
