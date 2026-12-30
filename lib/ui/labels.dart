/// Localised names for every rules concept the sheet shows.
///
/// These are switches over enums rather than a map keyed by name: the
/// analyser then proves every case is handled, so adding a Pochodzenie or a
/// Stan cannot silently render as a blank label.
library;

import 'package:epopeja_karta/content/pochodzenia_en.dart';
import 'package:epopeja_karta/content/pochodzenia_pl.dart';
import 'package:epopeja_karta/content/postawy_en.dart';
import 'package:epopeja_karta/content/postawy_pl.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';

/// Localised label of a numeric field.
String intFieldLabel(AppLocalizations l, IntField pole) => switch (pole) {
  IntField.cialo => l.poleCialo,
  IntField.rozum => l.poleRozum,
  IntField.wola => l.poleWola,
  IntField.fama => l.poleFama,
  IntField.ochr => l.poleOchr,
  IntField.ochrMax => l.poleOchrMaxSemantic,
  IntField.wiarygodnosc => l.poleWiarygodnosc,
  IntField.pp => l.polePP,
  IntField.poziom => l.polePoziom,
};

/// Localised label of a text field, as used by the history log.
String stringFieldLabel(AppLocalizations l, StringField pole) => switch (pole) {
  StringField.name => l.imie,
  StringField.pochodzenie => l.pochodzenie,
  StringField.postawa => l.postawa,
  StringField.ekwipunekNotes => '${l.sekcjaEkwipunek} — ${l.pozaSlotami}',
  StringField.notatki => l.sekcjaNotatki,
};

/// Localised label of a Stan, with the Współczynnik it hinders.
String stanLabel(AppLocalizations l, Stan stan) => switch (stan) {
  Stan.zmeczenie => l.stanZmeczenie,
  Stan.rozkojarzenie => l.stanRozkojarzenie,
  Stan.poruszenie => l.stanPoruszenie,
};

/// Localised label of a service period.
String okresLabel(AppLocalizations l, OkresUslugi okres) => switch (okres) {
  OkresUslugi.wachta => l.okresWachta,
  OkresUslugi.dzien => l.okresDzien,
  OkresUslugi.tydzien => l.okresTydzien,
  OkresUslugi.stala => l.okresStala,
};

/// Localised label of the BG's feeling level, with its die.
String uczucieLabel(AppLocalizations l, Uczucie uczucie) => switch (uczucie) {
  Uczucie.zainteresowanie => l.uczucieZainteresowanie,
  Uczucie.zauroczenie => l.uczucieZauroczenie,
  Uczucie.zakochanie => l.uczucieZakochanie,
  Uczucie.obsesja => l.uczucieObsesja,
};

/// Localised label of the Obiekt's feeling level.
String uczucieObiektuLabel(AppLocalizations l, UczucieObiektu uczucie) =>
    switch (uczucie) {
      UczucieObiektu.obojetny => l.obiektObojetny,
      UczucieObiektu.zainteresowanie => l.obiektZainteresowanie,
      UczucieObiektu.zauroczenie => l.obiektZauroczenie,
      UczucieObiektu.zakochanie => l.obiektZakochanie,
      UczucieObiektu.obsesja => l.obiektObsesja,
    };

/// Dice notation for [scianki] sides, localised (`k6` in Polish, `d6` in
/// English) so a printed sheet matches the book the table is using.
String koscLabel(AppLocalizations l, int scianki) => '${l.koscPrefiks}$scianki';

/// Rule book texts are content, not UI: they live in `lib/content/`.
(String, String) _pochodzenie(AppLocalizations l, PochodzenieId id) =>
    (l.localeName == 'en' ? kPochodzeniaEn : kPochodzeniaPl)[id]!;

(String, String) _postawa(AppLocalizations l, PostawaId id) =>
    (l.localeName == 'en' ? kPostawyEn : kPostawyPl)[id]!;

/// Localised name of a Pochodzenie from the starter table.
String pochodzenieNazwa(AppLocalizations l, PochodzenieId id) =>
    _pochodzenie(l, id).$1;

/// Localised description of a Pochodzenie from the starter table.
String pochodzenieOpis(AppLocalizations l, PochodzenieId id) =>
    _pochodzenie(l, id).$2;

/// Localised name of a Postawa from the starter table.
String postawaNazwa(AppLocalizations l, PostawaId id) => _postawa(l, id).$1;

/// Localised question a Postawa poses about the character.
String postawaPytanie(AppLocalizations l, PostawaId id) => _postawa(l, id).$2;

/// The character's Pochodzenie: the table entry when one is chosen,
/// otherwise the free text, empty when there is neither.
String pochodzenieTekst(AppLocalizations l, Character c) =>
    c.pochodzenieId != null
    ? pochodzenieNazwa(l, c.pochodzenieId!)
    : c.pochodzenie;

/// Names of every Postawa the character has: the table ones in table order,
/// then the player's own. Empty when there are none.
List<String> postawyNazwy(
  AppLocalizations l,
  Iterable<PostawaId> wybor,
  String wlasna,
) => <String>[
  for (final p in wybor) postawaNazwa(l, p),
  if (wlasna.isNotEmpty) wlasna,
];

/// How much [pancerz] takes off a damage roll, e.g. `−1`.
String pancerzLabel(int pancerz) => '−$pancerz';
