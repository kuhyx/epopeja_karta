/// Localised names for every rules concept the sheet shows.
///
/// These are switches over enums rather than a map keyed by name: the
/// analyser then proves every case is handled, so adding a Pochodzenie or a
/// Stan cannot silently render as a blank label.
library;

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
  IntField.ochrMax => l.poleOchrMax,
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

/// Localised name of a Pochodzenie from the starter table.
String pochodzenieNazwa(AppLocalizations l, PochodzenieId id) => switch (id) {
  PochodzenieId.suchotnik => l.pochNazwaSuchotnik,
  PochodzenieId.utracjusz => l.pochNazwaUtracjusz,
  PochodzenieId.plebejusz => l.pochNazwaPlebejusz,
  PochodzenieId.wloczega => l.pochNazwaWloczega,
  PochodzenieId.infamis => l.pochNazwaInfamis,
  PochodzenieId.zeslaniec => l.pochNazwaZeslaniec,
  PochodzenieId.poeta => l.pochNazwaPoeta,
  PochodzenieId.student => l.pochNazwaStudent,
  PochodzenieId.buchalter => l.pochNazwaBuchalter,
  PochodzenieId.ogrodnik => l.pochNazwaOgrodnik,
  PochodzenieId.robotnik => l.pochNazwaRobotnik,
  PochodzenieId.dysydent => l.pochNazwaDysydent,
  PochodzenieId.bajarz => l.pochNazwaBajarz,
  PochodzenieId.dziennikarz => l.pochNazwaDziennikarz,
  PochodzenieId.pocztylion => l.pochNazwaPocztylion,
  PochodzenieId.etnograf => l.pochNazwaEtnograf,
  PochodzenieId.pracownikFabryczny => l.pochNazwaPracownikFabryczny,
  PochodzenieId.komiwojazer => l.pochNazwaKomiwojazer,
  PochodzenieId.urzednik => l.pochNazwaUrzednik,
  PochodzenieId.guwerner => l.pochNazwaGuwerner,
  PochodzenieId.lowczy => l.pochNazwaLowczy,
  PochodzenieId.kupiecKorzenny => l.pochNazwaKupiecKorzenny,
  PochodzenieId.szarak => l.pochNazwaSzarak,
  PochodzenieId.zolnierz => l.pochNazwaZolnierz,
  PochodzenieId.duchowny => l.pochNazwaDuchowny,
  PochodzenieId.prawnik => l.pochNazwaPrawnik,
  PochodzenieId.amant => l.pochNazwaAmant,
  PochodzenieId.przemyslowiec => l.pochNazwaPrzemyslowiec,
  PochodzenieId.plenipotent => l.pochNazwaPlenipotent,
  PochodzenieId.szlachcic => l.pochNazwaSzlachcic,
  PochodzenieId.uczony => l.pochNazwaUczony,
  PochodzenieId.lekarz => l.pochNazwaLekarz,
  PochodzenieId.dziedzic => l.pochNazwaDziedzic,
  PochodzenieId.polityk => l.pochNazwaPolityk,
  PochodzenieId.oficer => l.pochNazwaOficer,
  PochodzenieId.fuksiarz => l.pochNazwaFuksiarz,
};

/// Localised description of a Pochodzenie from the starter table.
String pochodzenieOpis(AppLocalizations l, PochodzenieId id) => switch (id) {
  PochodzenieId.suchotnik => l.pochOpisSuchotnik,
  PochodzenieId.utracjusz => l.pochOpisUtracjusz,
  PochodzenieId.plebejusz => l.pochOpisPlebejusz,
  PochodzenieId.wloczega => l.pochOpisWloczega,
  PochodzenieId.infamis => l.pochOpisInfamis,
  PochodzenieId.zeslaniec => l.pochOpisZeslaniec,
  PochodzenieId.poeta => l.pochOpisPoeta,
  PochodzenieId.student => l.pochOpisStudent,
  PochodzenieId.buchalter => l.pochOpisBuchalter,
  PochodzenieId.ogrodnik => l.pochOpisOgrodnik,
  PochodzenieId.robotnik => l.pochOpisRobotnik,
  PochodzenieId.dysydent => l.pochOpisDysydent,
  PochodzenieId.bajarz => l.pochOpisBajarz,
  PochodzenieId.dziennikarz => l.pochOpisDziennikarz,
  PochodzenieId.pocztylion => l.pochOpisPocztylion,
  PochodzenieId.etnograf => l.pochOpisEtnograf,
  PochodzenieId.pracownikFabryczny => l.pochOpisPracownikFabryczny,
  PochodzenieId.komiwojazer => l.pochOpisKomiwojazer,
  PochodzenieId.urzednik => l.pochOpisUrzednik,
  PochodzenieId.guwerner => l.pochOpisGuwerner,
  PochodzenieId.lowczy => l.pochOpisLowczy,
  PochodzenieId.kupiecKorzenny => l.pochOpisKupiecKorzenny,
  PochodzenieId.szarak => l.pochOpisSzarak,
  PochodzenieId.zolnierz => l.pochOpisZolnierz,
  PochodzenieId.duchowny => l.pochOpisDuchowny,
  PochodzenieId.prawnik => l.pochOpisPrawnik,
  PochodzenieId.amant => l.pochOpisAmant,
  PochodzenieId.przemyslowiec => l.pochOpisPrzemyslowiec,
  PochodzenieId.plenipotent => l.pochOpisPlenipotent,
  PochodzenieId.szlachcic => l.pochOpisSzlachcic,
  PochodzenieId.uczony => l.pochOpisUczony,
  PochodzenieId.lekarz => l.pochOpisLekarz,
  PochodzenieId.dziedzic => l.pochOpisDziedzic,
  PochodzenieId.polityk => l.pochOpisPolityk,
  PochodzenieId.oficer => l.pochOpisOficer,
  PochodzenieId.fuksiarz => l.pochOpisFuksiarz,
};

/// Localised name of a Postawa from the starter table.
String postawaNazwa(AppLocalizations l, PostawaId id) => switch (id) {
  PostawaId.nieszczesliwieZakochany => l.postawaNazwaNieszczesliwieZakochany,
  PostawaId.spragnionyCzynu => l.postawaNazwaSpragnionyCzynu,
  PostawaId.ufnyOpatrznosci => l.postawaNazwaUfnyOpatrznosci,
  PostawaId.zdystansowanyTworca => l.postawaNazwaZdystansowanyTworca,
  PostawaId.odkrywcaNieznanego => l.postawaNazwaOdkrywcaNieznanego,
  PostawaId.zbiegZPrzeszlosci => l.postawaNazwaZbiegZPrzeszlosci,
  PostawaId.odkrywcaTradycji => l.postawaNazwaOdkrywcaTradycji,
  PostawaId.ezoteryk => l.postawaNazwaEzoteryk,
  PostawaId.badaczNatury => l.postawaNazwaBadaczNatury,
  PostawaId.dandys => l.postawaNazwaDandys,
  PostawaId.medium => l.postawaNazwaMedium,
  PostawaId.zatrwozonyObserwator => l.postawaNazwaZatrwozonyObserwator,
};

/// Localised question a Postawa poses about the character.
String postawaPytanie(AppLocalizations l, PostawaId id) => switch (id) {
  PostawaId.nieszczesliwieZakochany => l.postawaPytanieNieszczesliwieZakochany,
  PostawaId.spragnionyCzynu => l.postawaPytanieSpragnionyCzynu,
  PostawaId.ufnyOpatrznosci => l.postawaPytanieUfnyOpatrznosci,
  PostawaId.zdystansowanyTworca => l.postawaPytanieZdystansowanyTworca,
  PostawaId.odkrywcaNieznanego => l.postawaPytanieOdkrywcaNieznanego,
  PostawaId.zbiegZPrzeszlosci => l.postawaPytanieZbiegZPrzeszlosci,
  PostawaId.odkrywcaTradycji => l.postawaPytanieOdkrywcaTradycji,
  PostawaId.ezoteryk => l.postawaPytanieEzoteryk,
  PostawaId.badaczNatury => l.postawaPytanieBadaczNatury,
  PostawaId.dandys => l.postawaPytanieDandys,
  PostawaId.medium => l.postawaPytanieMedium,
  PostawaId.zatrwozonyObserwator => l.postawaPytanieZatrwozonyObserwator,
};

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
