// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Epopeja — Character Sheet';

  @override
  String get charactersEmpty => 'No characters yet. Add the first one.';

  @override
  String get addCharacter => 'Add character';

  @override
  String get characterName => 'Character name';

  @override
  String get unnamed => 'Unnamed';

  @override
  String get deleteCharacterTitle => 'Delete character?';

  @override
  String deleteCharacterBody(Object name) {
    return '$name and its history will be deleted forever.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get ok => 'OK';

  @override
  String get undoTooltip => 'Undo';

  @override
  String get redoTooltip => 'Redo';

  @override
  String get historyTooltip => 'History';

  @override
  String get historyTitle => 'Change history';

  @override
  String get restore => 'Restore';

  @override
  String occupiedPoints(Object x) {
    return 'Occupied points: $x';
  }

  @override
  String get addUsluga => 'Add service';

  @override
  String get uslugaNazwa => 'Name';

  @override
  String get uslugaKoszt => 'Cost (WG)';

  @override
  String get uslugaOkres => 'Period';

  @override
  String get addRomans => 'Add romance';

  @override
  String get romansObiekt => 'Obiekt Uczuć';

  @override
  String get rollFeeling => 'Roll the feeling die';

  @override
  String feelingRoll(Object kosc, Object wynik) {
    return 'Roll $kosc: $wynik';
  }

  @override
  String get efektBrak => 'No effect';

  @override
  String get efektPoglebienie => 'The feeling deepens by one level';

  @override
  String get efektJasnosc => 'Jasność Umysłu!';

  @override
  String get efektFrenezja =>
      'Rolled 1 on Obsesja — Tabela Frenezji (Wieszcz)!';

  @override
  String get jasnoscBody =>
      'Keep the feeling or weaken it one level (+1 PP). Weakening from Zainteresowanie ends the romance.';

  @override
  String get jasnoscKeep => 'Keep';

  @override
  String get jasnoscWeaken => 'Weaken (+1 PP)';

  @override
  String testWGResult(Object rzuty, Object straty) {
    return 'Rolls: $rzuty. Wiarygodność lost: $straty.';
  }

  @override
  String get histCreated => 'Character created';

  @override
  String histNumber(Object pole, Object stare, Object nowe) {
    return '$pole: $stare → $nowe';
  }

  @override
  String histText(Object pole) {
    return 'Edited: $pole';
  }

  @override
  String histSlot(Object slot, Object nowe) {
    return 'Ekwipunek $slot: $nowe';
  }

  @override
  String histStanOn(Object stan) {
    return 'Stan applied: $stan';
  }

  @override
  String histStanOff(Object stan) {
    return 'Stan removed: $stan';
  }

  @override
  String histUslugaAdded(Object nazwa, Object koszt) {
    return 'Service added: $nazwa ($koszt WG)';
  }

  @override
  String histUslugaRemoved(Object nazwa) {
    return 'Service removed: $nazwa';
  }

  @override
  String histTestWG(Object nazwa, Object rzuty, Object straty) {
    return 'Test Wiarygodności ($nazwa): [$rzuty], losses: $straty';
  }

  @override
  String histRomansAdded(Object obiekt) {
    return 'Romance: $obiekt';
  }

  @override
  String histRomansRemoved(Object obiekt) {
    return 'Romance removed: $obiekt';
  }

  @override
  String histUczucieObiektu(Object obiekt, Object nowe) {
    return 'Obiekt\'s feeling ($obiekt): $nowe';
  }

  @override
  String histRzutUczucia(
    Object obiekt,
    Object kosc,
    Object wynik,
    Object efekt,
  ) {
    return 'Feeling roll ($obiekt): $kosc = $wynik, $efekt';
  }

  @override
  String histJasnosc(Object obiekt, Object wybor) {
    return 'Jasność Umysłu ($obiekt): $wybor';
  }

  @override
  String get wyborZachowanie => 'feeling kept';

  @override
  String get wyborOslabienie => 'feeling weakened (+1 PP)';

  @override
  String get wyborZakonczenie => 'romance ended (+1 PP)';

  @override
  String histRestored(Object czas) {
    return 'Restored version from $czas';
  }
}
