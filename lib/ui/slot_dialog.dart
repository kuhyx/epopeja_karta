import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/icon_dialog.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:material_ui/material_ui.dart';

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

  /// Tłumaczenia (etykiety mówione).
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
      icon: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          dialogGlyph(context, Icons.backpack_outlined, l.sekcjaEkwipunek),
          const SizedBox(width: 6),
          Text('${widget.slot + 1}'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _nazwa,
            autofocus: true,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.label_outline,
                semanticLabel: l.uslugaNazwa,
              ),
            ),
          ),
          DropdownButtonFormField<KoscBroni?>(
            initialValue: _kosc,
            decoration: InputDecoration(
              prefixIcon: Icon(kRollGlyph, semanticLabel: l.koscObrazen),
            ),
            items: <DropdownMenuItem<KoscBroni?>>[
              DropdownMenuItem<KoscBroni?>(
                child: Icon(Icons.block, semanticLabel: l.nieBron),
              ),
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
              title: Align(
                alignment: Alignment.centerLeft,
                child: Icon(kPalnaGlyph, semanticLabel: l.bronPalna),
              ),
              value: _palna,
              onChanged: (v) => setState(() => _palna = v),
            ),
        ],
      ),
      actions: iconActions(
        context,
        l,
        onSave: () => Navigator.pop(context, (
          _nazwa.text.trim(),
          _kosc,
          _kosc != null && _palna,
        )),
      ),
    );
  }
}
