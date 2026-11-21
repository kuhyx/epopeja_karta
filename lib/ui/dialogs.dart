import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

export 'package:epopeja_karta/ui/dialogs_romanse.dart';
export 'package:epopeja_karta/ui/dialogs_uslugi.dart';
export 'package:epopeja_karta/ui/slot_dialog.dart';

/// The first row of a picker: a pencil that opens free-text entry.
Widget _customTile(BuildContext context, AppLocalizations l, String initial) =>
    ListTile(
      leading: Icon(Icons.edit_outlined, semanticLabel: l.wlasne),
      onTap: () => unawaited(_pickCustom(context, l, initial)),
    );

/// Picks a Pochodzenie from the starter table, or falls back to free text.
///
/// Returns `(id, text)`: a non-null id means a table entry, a null id with
/// text means a custom origin, and `null` means the player cancelled.
/// Each entry shows its WG and OCHR as glyph + number, its starting PP, and
/// a check when it matches the character's current WG and OCHR maks.
Future<(PochodzenieId?, String)?> showPochodzeniePicker(
  BuildContext context,
  AppLocalizations l,
  Character c,
) => showModalBottomSheet<(PochodzenieId?, String)>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SectionSheet(
    icon: stringFieldGlyph(StringField.pochodzenie),
    label: l.pochodzenie,
    child: ListView(
      children: <Widget>[
        _customTile(context, l, c.pochodzenie),
        const Divider(height: 1),
        for (final w in kPochodzenia)
          ListTile(
            selected: c.pochodzenieId == w.id,
            title: Row(
              children: <Widget>[
                Expanded(child: ContentText(pochodzenieNazwa(l, w.id))),
                if (w.wg == c.wiarygodnosc && w.ochr == c.ochrMax)
                  Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    semanticLabel: l.pasujeDoPostaci,
                  ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 12,
                  children: <Widget>[
                    GlyphValue(
                      icon: intFieldGlyph(IntField.wiarygodnosc),
                      semanticLabel: l.poleWiarygodnosc,
                      value: '${w.wg}',
                    ),
                    GlyphValue(
                      icon: intFieldGlyph(IntField.ochr),
                      semanticLabel: l.poleOchr,
                      value: '${w.ochr}',
                    ),
                    if (w.startowePP != null)
                      GlyphValue(
                        icon: intFieldGlyph(IntField.pp),
                        semanticLabel: l.polePP,
                        value: '${w.startowePP}',
                      ),
                  ],
                ),
                ContentText(pochodzenieOpis(l, w.id)),
              ],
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
    l,
    icon: Icons.edit_outlined,
    label: l.wlasneWpisz,
    initial: initial,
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
    icon: stringFieldGlyph(StringField.postawa),
    label: l.postawa,
    child: ListView(
      children: <Widget>[
        _customTile(context, l, c.postawa),
        const Divider(height: 1),
        for (var i = 0; i < kPostawy.length; i++)
          ListTile(
            selected: c.postawaId == kPostawy[i],
            leading: Text('${i + 1}'),
            title: ContentText(postawaNazwa(l, kPostawy[i])),
            subtitle: ContentText(postawaPytanie(l, kPostawy[i])),
            onTap: () => Navigator.pop(context, (kPostawy[i], c.postawa)),
          ),
      ],
    ),
  ),
);
