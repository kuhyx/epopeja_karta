// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Epopeja — Karta Postaci';

  @override
  String get charactersEmpty => 'Brak postaci. Dodaj pierwszą.';

  @override
  String get addCharacter => 'Dodaj postać';

  @override
  String get characterName => 'Imię postaci';

  @override
  String get unnamed => 'Bez imienia';

  @override
  String get deleteCharacterTitle => 'Usunąć postać?';

  @override
  String deleteCharacterBody(Object name) {
    return '$name zostanie trwale usunięta wraz z historią.';
  }

  @override
  String get cancel => 'Anuluj';

  @override
  String get save => 'Zapisz';

  @override
  String get delete => 'Usuń';

  @override
  String get ok => 'OK';

  @override
  String get undoTooltip => 'Cofnij';

  @override
  String get redoTooltip => 'Ponów';

  @override
  String get historyTooltip => 'Historia';

  @override
  String get historyTitle => 'Historia zmian';

  @override
  String get restore => 'Przywróć';

  @override
  String occupiedPoints(Object x) {
    return 'Zajęte punkty: $x';
  }

  @override
  String get addUsluga => 'Dodaj usługę';

  @override
  String get uslugaNazwa => 'Nazwa';

  @override
  String get uslugaKoszt => 'Koszt (WG)';

  @override
  String get uslugaOkres => 'Okres';

  @override
  String get addRomans => 'Dodaj romans';

  @override
  String get romansObiekt => 'Obiekt Uczuć';

  @override
  String get rollFeeling => 'Rzut kością uczucia';

  @override
  String feelingRoll(Object kosc, Object wynik) {
    return 'Rzut $kosc: $wynik';
  }

  @override
  String get efektBrak => 'Bez efektu';

  @override
  String get efektPoglebienie => 'Uczucie pogłębia się o jeden stopień';

  @override
  String get efektJasnosc => 'Jasność Umysłu!';

  @override
  String get efektFrenezja =>
      'Wynik 1 przy Obsesji — Tabela Frenezji (Wieszcz)!';

  @override
  String get jasnoscBody =>
      'Zachowaj uczucie albo osłab je o jeden poziom (+1 PP). Osłabienie z poziomu Zainteresowania kończy romans.';

  @override
  String get jasnoscKeep => 'Zachowaj';

  @override
  String get jasnoscWeaken => 'Osłab (+1 PP)';

  @override
  String testWGResult(Object rzuty, Object straty) {
    return 'Rzuty: $rzuty. Utracona Wiarygodność: $straty.';
  }

  @override
  String get histCreated => 'Utworzono postać';

  @override
  String histNumber(Object pole, Object stare, Object nowe) {
    return '$pole: $stare → $nowe';
  }

  @override
  String histText(Object pole) {
    return 'Zmieniono: $pole';
  }

  @override
  String histSlot(Object slot, Object nowe) {
    return 'Ekwipunek $slot: $nowe';
  }

  @override
  String histStanOn(Object stan) {
    return 'Stan nałożony: $stan';
  }

  @override
  String histStanOff(Object stan) {
    return 'Stan zdjęty: $stan';
  }

  @override
  String histUslugaAdded(Object nazwa, Object koszt) {
    return 'Usługa dodana: $nazwa ($koszt WG)';
  }

  @override
  String histUslugaRemoved(Object nazwa) {
    return 'Usługa usunięta: $nazwa';
  }

  @override
  String histTestWG(Object nazwa, Object rzuty, Object straty) {
    return 'Test Wiarygodności ($nazwa): [$rzuty], straty: $straty';
  }

  @override
  String histRomansAdded(Object obiekt) {
    return 'Romans: $obiekt';
  }

  @override
  String histRomansRemoved(Object obiekt) {
    return 'Romans usunięty: $obiekt';
  }

  @override
  String histUczucieObiektu(Object obiekt, Object nowe) {
    return 'Uczucie Obiektu ($obiekt): $nowe';
  }

  @override
  String histRzutUczucia(
    Object obiekt,
    Object kosc,
    Object wynik,
    Object efekt,
  ) {
    return 'Rzut uczucia ($obiekt): $kosc = $wynik, $efekt';
  }

  @override
  String histJasnosc(Object obiekt, Object wybor) {
    return 'Jasność Umysłu ($obiekt): $wybor';
  }

  @override
  String get wyborZachowanie => 'uczucie zachowane';

  @override
  String get wyborOslabienie => 'uczucie osłabione (+1 PP)';

  @override
  String get wyborZakonczenie => 'romans zakończony (+1 PP)';

  @override
  String histRestored(Object czas) {
    return 'Przywrócono wersję z $czas';
  }
}
