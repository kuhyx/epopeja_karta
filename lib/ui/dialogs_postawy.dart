import 'dart:async';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Every Postawa of the k12 table with a tick on the ones the character has.
///
/// The sheet stays open and saves each tap, because an advanced character
/// has several: awans may give "dodatkową Postawę z listy lub uzgodnioną
/// z Wieszczem" (s. 25). The agreed one is the text behind the pencil.
class PostawySheet extends StatelessWidget {
  /// Creates the picker for character [id] backed by [state].
  const PostawySheet({required this.state, required this.id, super.key});

  /// Globalny stan aplikacji.
  final AppState state;

  /// Identyfikator postaci.
  final String id;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: state,
    builder: (context, _) {
      final l = AppLocalizations.of(context);
      final c = state.characterOf(id);
      return SectionSheet(
        icon: stringFieldGlyph(StringField.postawa),
        label: l.postawy,
        child: ListView(
          children: <Widget>[
            ListTile(
              leading: Icon(Icons.edit_outlined, semanticLabel: l.wlasne),
              title: c.postawa.isEmpty ? null : ContentText(c.postawa),
              onTap: () => unawaited(_wlasna(context, l, c)),
            ),
            const Divider(height: 1),
            for (var i = 0; i < kPostawy.length; i++)
              CheckboxListTile(
                value: c.postawyId.contains(kPostawy[i]),
                secondary: Text('${i + 1}'),
                title: ContentText(postawaNazwa(l, kPostawy[i])),
                subtitle: ContentText(postawaPytanie(l, kPostawy[i])),
                onChanged: (_) => unawaited(_przelacz(c, kPostawy[i])),
              ),
          ],
        ),
      );
    },
  );

  Future<void> _przelacz(Character c, PostawaId p) => state.setPostawy(
    id,
    c.postawyId.contains(p)
        ? c.postawyId.difference(<PostawaId>{p})
        : <PostawaId>{...c.postawyId, p},
    c.postawa,
  );

  Future<void> _wlasna(
    BuildContext context,
    AppLocalizations l,
    Character c,
  ) async {
    final tekst = await showTextEditDialog(
      context,
      l,
      icon: Icons.edit_outlined,
      label: l.wlasneWpiszSemantic,
      initial: c.postawa,
    );
    if (tekst == null) return;
    await state.setPostawy(id, c.postawyId, tekst.trim());
  }
}
