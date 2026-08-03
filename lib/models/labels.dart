import 'package:epopeja_karta/models/character.dart';

/// Nagłówek sekcji Współczynników.
const String kSekcjaWspolczynniki = 'Współczynniki';

/// Nagłówek sekcji zasobów (OCHR, PP, Wiarygodność, Fama).
const String kSekcjaZasoby = 'Zasoby';

/// Nagłówek sekcji Stanów.
const String kSekcjaStany = 'Stany';

/// Nagłówek sekcji ekwipunku.
const String kSekcjaEkwipunek = 'Ekwipunek';

/// Nagłówek sekcji usług.
const String kSekcjaUslugi = 'Usługi (Wiarygodność)';

/// Nagłówek sekcji romansów.
const String kSekcjaRomanse = 'Romanse';

/// Nagłówek sekcji notatek.
const String kSekcjaNotatki = 'Notatki';

/// Etykieta akcji Testu Wiarygodności.
const String kTestWG = 'Test Wiarygodności';

/// Etykieta odznaki Wzajemności.
const String kWzajemnosc = 'Wzajemność';

/// Etykieta pola Pochodzenia.
const String kPochodzenie = 'Pochodzenie';

/// Etykieta pola Postawy.
const String kPostawa = 'Postawa';

/// Etykieta ekwipunku poza slotami.
const String kPozaSlotami = 'Poza slotami';

/// Etykieta pola imienia w historii i nagłówku.
const String kImie = 'Imię';

/// Locale-invariant label of a numeric field.
String intFieldLabel(IntField pole) => switch (pole) {
  IntField.cialo => 'Ciało',
  IntField.rozum => 'Rozum',
  IntField.wola => 'Wola',
  IntField.fama => 'Fama',
  IntField.ochr => 'OCHR',
  IntField.ochrMax => 'OCHR maks.',
  IntField.wiarygodnosc => 'Wiarygodność',
  IntField.pp => 'PP',
};

/// Locale-invariant label of a text field.
String stringFieldLabel(StringField pole) => switch (pole) {
  StringField.name => kImie,
  StringField.pochodzenie => kPochodzenie,
  StringField.postawa => kPostawa,
  StringField.ekwipunekNotes => '$kSekcjaEkwipunek — $kPozaSlotami',
  StringField.notatki => kSekcjaNotatki,
};

/// Locale-invariant label of a Stan, with the affected Współczynnik.
String stanLabel(Stan stan) => switch (stan) {
  Stan.zmeczenie => 'Zmęczenie (Ciało)',
  Stan.rozkojarzenie => 'Rozkojarzenie (Rozum)',
  Stan.poruszenie => 'Poruszenie (Wola)',
};

/// Locale-invariant label of a service period.
String okresLabel(OkresUslugi okres) => switch (okres) {
  OkresUslugi.wachta => 'wachta',
  OkresUslugi.dzien => 'dzień',
  OkresUslugi.tydzien => 'tydzień',
  OkresUslugi.stala => 'stała',
};

/// Locale-invariant label of the BG feeling level, with its die.
String uczucieLabel(Uczucie uczucie) => switch (uczucie) {
  Uczucie.zainteresowanie => 'Zainteresowanie (k10)',
  Uczucie.zauroczenie => 'Zauroczenie (k8)',
  Uczucie.zakochanie => 'Zakochanie (k6)',
  Uczucie.obsesja => 'Obsesja (k4)',
};

/// Locale-invariant label of the Obiekt feeling level.
String uczucieObiektuLabel(UczucieObiektu uczucie) => switch (uczucie) {
  UczucieObiektu.obojetny => 'Obojętny',
  UczucieObiektu.zainteresowanie => 'Zainteresowanie',
  UczucieObiektu.zauroczenie => 'Zauroczenie',
  UczucieObiektu.zakochanie => 'Zakochanie',
  UczucieObiektu.obsesja => 'Obsesja',
};

/// Formats a timestamp as `yyyy-MM-dd HH:mm`, locale-invariant.
String formatCzas(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} '
      '${two(t.hour)}:${two(t.minute)}';
}
