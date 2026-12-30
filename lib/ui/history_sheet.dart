import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/icon_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Every version of one character, newest first: glyphs say what changed,
/// numbers and names say to what. A restore arrow sits on every version
/// except the current one.
class HistorySheet extends StatelessWidget {
  /// Creates the sheet for [record]; [onRestore] gets the version index.
  const HistorySheet({
    required this.l,
    required this.record,
    required this.onRestore,
    super.key,
  });

  /// Tłumaczenia (etykiety mówione).
  final AppLocalizations l;

  /// Postać z historią.
  final CharacterRecord record;

  /// Przywraca wersję o podanym indeksie.
  final ValueChanged<int> onRestore;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final theme = Theme.of(context);
    final entries = r.wersje.reversed.toList();
    return SectionSheet(
      icon: Icons.history,
      label: l.historySemantic,
      child: ListView.builder(
        itemCount: entries.length,
        itemBuilder: (context, i) {
          final w = entries[i];
          final j = r.wersje.length - 1 - i;
          final isCurrent = j == r.kursor;
          final view = describeChange(l, w);
          void restore() {
            Navigator.pop(context);
            onRestore(j);
          }

          return ListTile(
            leading: Checkbox(
              value: isCurrent,
              semanticLabel: l.restore,
              onChanged: (_) => isCurrent ? null : restore(),
            ),
            title: Row(
              children: <Widget>[
                for (final g in view.glyphs)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(
                      g.icon,
                      size: 20,
                      semanticLabel: g.label,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                Expanded(
                  child: ContentText(
                    view.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            subtitle: Text(formatCzas(w.czas)),
            trailing: isCurrent
                ? null
                : IconButton(
                    tooltip: l.tooltip_restore,
                    icon: Icon(Icons.restore, semanticLabel: l.restore),
                    onPressed: restore,
                  ),
          );
        },
      ),
    );
  }
}
