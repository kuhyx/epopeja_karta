import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/labels.dart';
import 'package:epopeja_karta/state/app_state.dart';

/// Renders a single history entry [w] as a localised, human-readable line.
String describeChange(AppLocalizations l, Wersja w) {
  final a = w.args;
  return switch (w.typ) {
    ChangeType.utworzono => l.histCreated,
    ChangeType.liczba => l.histNumber(
      intFieldLabel(IntField.values.byName(a['pole']!)),
      a['stare']!,
      a['nowe']!,
    ),
    ChangeType.tekst => l.histText(
      stringFieldLabel(StringField.values.byName(a['pole']!)),
    ),
    ChangeType.ekwipunekSlot => l.histSlot(a['slot']!, a['nowe']!),
    ChangeType.stan =>
      a['wlaczony'] == 'true'
          ? l.histStanOn(stanLabel(Stan.values.byName(a['stan']!)))
          : l.histStanOff(stanLabel(Stan.values.byName(a['stan']!))),
    ChangeType.uslugaDodana => l.histUslugaAdded(a['nazwa']!, a['koszt']!),
    ChangeType.uslugaUsunieta => l.histUslugaRemoved(a['nazwa']!),
    ChangeType.testWiarygodnosci => l.histTestWG(
      a['nazwa']!,
      a['rzuty']!,
      a['straty']!,
    ),
    ChangeType.romansDodany => l.histRomansAdded(a['obiekt']!),
    ChangeType.romansUsuniety => l.histRomansRemoved(a['obiekt']!),
    ChangeType.uczucieObiektu => l.histUczucieObiektu(
      a['obiekt']!,
      uczucieObiektuLabel(UczucieObiektu.values.byName(a['nowe']!)),
    ),
    ChangeType.rzutUczucia => l.histRzutUczucia(
      a['obiekt']!,
      a['kosc']!,
      a['wynik']!,
      _efektLabel(l, EfektRzutu.values.byName(a['efekt']!)),
    ),
    ChangeType.jasnoscUmyslu => l.histJasnosc(
      a['obiekt']!,
      _wyborLabel(l, a['wybor']!),
    ),
    ChangeType.przywrocono => l.histRestored(
      formatCzas(DateTime.parse(a['czas']!)),
    ),
  };
}

String _efektLabel(AppLocalizations l, EfektRzutu efekt) => switch (efekt) {
  EfektRzutu.brak => l.efektBrak,
  EfektRzutu.poglebienie => l.efektPoglebienie,
  EfektRzutu.jasnoscUmyslu => l.efektJasnosc,
  EfektRzutu.frenezja => l.efektFrenezja,
};

/// Falls back to the raw value for anything other than the three choices
/// [AppState.applyJasnosc] ever records, so a manually edited save file
/// still renders instead of throwing.
String _wyborLabel(AppLocalizations l, String wybor) => switch (wybor) {
  'zachowanie' => l.wyborZachowanie,
  'oslabienie' => l.wyborOslabienie,
  'zakonczenie' => l.wyborZakonczenie,
  _ => wybor,
};
