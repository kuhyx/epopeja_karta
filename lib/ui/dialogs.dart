import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/material.dart';

export 'package:epopeja_karta/ui/dialogs_romanse.dart';
export 'package:epopeja_karta/ui/dialogs_uslugi.dart';

/// Shows a plain informational dialog with a single OK button.
Future<void> showInfoDialog(
  BuildContext context,
  AppLocalizations l, {
  required String title,
  required String body,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: Text(body),
    actions: <Widget>[
      TextButton(onPressed: () => Navigator.pop(context), child: Text(l.ok)),
    ],
  ),
);

/// A full-height sheet used by the sections that would otherwise make the
/// character sheet scroll.
class SectionSheet extends StatelessWidget {
  /// Creates a sheet titled [title] wrapping [child].
  const SectionSheet({required this.title, required this.child, super.key});

  /// Nagłówek sekcji.
  final String title;

  /// Zawartość sekcji.
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.75,
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        Expanded(child: child),
      ],
    ),
  );
}

/// Picks a Pochodzenie from the starter table, or falls back to free text.
///
/// Returns `(id, text)`: a non-null id means a table entry, a null id with
/// text means a custom origin, and `null` means the player cancelled.
Future<(PochodzenieId?, String)?> showPochodzeniePicker(
  BuildContext context,
  AppLocalizations l,
  Character c,
) => showModalBottomSheet<(PochodzenieId?, String)>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SectionSheet(
    title: l.pochodzenie,
    child: ListView(
      children: <Widget>[
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(l.wlasne),
          onTap: () => unawaited(_pickCustom(context, l, c.pochodzenie)),
        ),
        const Divider(height: 1),
        for (final w in kPochodzenia)
          ListTile(
            selected: c.pochodzenieId == w.id,
            title: Text(pochodzenieNazwa(l, w.id)),
            subtitle: Text(
              '${l.wgOchr('${w.wg}', '${w.ochr}')}'
              '${w.startowePP == null ? '' : ' · '
                        '${l.startowePP('${w.startowePP}')}'}'
              '${w.wg == c.wiarygodnosc && w.ochr == c.ochrMax ? ' · '
                        '${l.pasujeDoPostaci}' : ''}'
              '\n${pochodzenieOpis(l, w.id)}',
            ),
            isThreeLine: true,
            onTap: () => Navigator.pop(context, (w.id, c.pochodzenie)),
          ),
      ],
    ),
  ),
);

Future<void> _pickCustom(
  BuildContext context,
  AppLocalizations l,
  String initial,
) async {
  final text = await showTextEditDialog(
    context,
    title: l.wlasneWpisz,
    initial: initial,
    cancelLabel: l.cancel,
    saveLabel: l.save,
  );
  if (text == null || !context.mounted) return;
  Navigator.pop(context, (null, text));
}

/// Picks a Postawa from the k12 table, or falls back to free text.
Future<(PostawaId?, String)?> showPostawaPicker(
  BuildContext context,
  AppLocalizations l,
  Character c,
) => showModalBottomSheet<(PostawaId?, String)>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SectionSheet(
    title: l.postawa,
    child: ListView(
      children: <Widget>[
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(l.wlasne),
          onTap: () => unawaited(_pickCustom(context, l, c.postawa)),
        ),
        const Divider(height: 1),
        for (var i = 0; i < kPostawy.length; i++)
          ListTile(
            selected: c.postawaId == kPostawy[i],
            leading: Text(l.kostka('${i + 1}')),
            title: Text(postawaNazwa(l, kPostawy[i])),
            subtitle: Text(postawaPytanie(l, kPostawy[i])),
            onTap: () => Navigator.pop(context, (kPostawy[i], c.postawa)),
          ),
      ],
    ),
  ),
);

/// Edits one equipment slot: its name and, per the starter, the damage die
/// it deals when the item is a weapon.
class EkwipunekSlotDialog extends StatefulWidget {
  /// Creates the editor for [slot] (0-based) holding [wartosc].
  const EkwipunekSlotDialog({
    required this.l,
    required this.slot,
    required this.wartosc,
    super.key,
  });

  /// Tłumaczenia.
  final AppLocalizations l;

  /// Numer slotu liczony od zera.
  final int slot;

  /// Aktualna zawartość slotu.
  final EkwipunekSlot wartosc;

  @override
  State<EkwipunekSlotDialog> createState() => _EkwipunekSlotDialogState();
}

class _EkwipunekSlotDialogState extends State<EkwipunekSlotDialog> {
  late final TextEditingController _nazwa = TextEditingController(
    text: widget.wartosc.nazwa,
  );
  late KoscBroni? _kosc = widget.wartosc.kosc;
  late bool _palna = widget.wartosc.palna;

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return AlertDialog(
      title: Text(l.slotTytul('${widget.slot + 1}')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _nazwa,
            autofocus: true,
            decoration: InputDecoration(labelText: l.uslugaNazwa),
          ),
          DropdownButtonFormField<KoscBroni?>(
            initialValue: _kosc,
            decoration: InputDecoration(labelText: l.koscObrazen),
            items: <DropdownMenuItem<KoscBroni?>>[
              DropdownMenuItem<KoscBroni?>(child: Text(l.nieBron)),
              for (final k in KoscBroni.values)
                DropdownMenuItem<KoscBroni?>(
                  value: k,
                  child: Text(koscLabel(l, k.scianki)),
                ),
            ],
            onChanged: (v) => setState(() => _kosc = v),
          ),
          if (_kosc != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.bronPalna),
              value: _palna,
              onChanged: (v) => setState(() => _palna = v),
            ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (
            _nazwa.text.trim(),
            _kosc,
            _kosc != null && _palna,
          )),
          child: Text(l.save),
        ),
      ],
    );
  }
}
