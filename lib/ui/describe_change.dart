import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/labels.dart';

/// Renders a single history entry [w] as a localised, human-readable line.
///
/// Every lookup out of `w.args` is total: the log is persisted data, and a
/// value written by a newer version of the app must render as *something*
/// rather than throw inside a `ListView.builder`.
String describeChange(AppLocalizations l, Wersja w) {
  final a = w.args;
  String arg(String k) => a[k] ?? '';
  return switch (w.typ) {
    ChangeType.utworzono => l.histCreated,
    ChangeType.liczba => l.histNumber(
      _intFieldOr(l, arg('pole')),
      arg('stare'),
      arg('nowe'),
    ),
    ChangeType.tekst => l.histText(_stringFieldOr(l, arg('pole'))),
    ChangeType.ekwipunekSlot => l.histSlot(arg('slot'), arg('nowe')),
    ChangeType.bronUstawiona => l.histBron(
      arg('slot'),
      arg('nazwa'),
      _koscOr(l, arg('kosc')),
    ),
    ChangeType.rzutObrazen => l.histRzutObrazen(
      arg('nazwa'),
      arg('kosc'),
      arg('wynik'),
    ),
    ChangeType.wyborZTabeli => l.histWybor(
      _stringFieldOr(l, arg('pole')),
      _wyborZTabeliLabel(l, arg('pole'), arg('wybor'), arg('tekst')),
    ),
    ChangeType.stan =>
      a['wlaczony'] == 'true'
          ? l.histStanOn(_stanOr(l, arg('stan')))
          : l.histStanOff(_stanOr(l, arg('stan'))),
    ChangeType.uslugaDodana => l.histUslugaAdded(arg('nazwa'), arg('koszt')),
    ChangeType.uslugaUsunieta => l.histUslugaRemoved(arg('nazwa')),
    ChangeType.testWiarygodnosci => l.histTestWG(
      arg('nazwa'),
      arg('rzuty'),
      arg('straty'),
    ),
    ChangeType.romansDodany => l.histRomansAdded(arg('obiekt')),
    ChangeType.romansUsuniety => l.histRomansRemoved(arg('obiekt')),
    ChangeType.uczucieObiektu => l.histUczucieObiektu(
      arg('obiekt'),
      _uczucieObiektuOr(l, arg('nowe')),
    ),
    ChangeType.rzutUczucia => l.histRzutUczucia(
      arg('obiekt'),
      arg('kosc'),
      arg('wynik'),
      _efektLabel(l, enumByName(EfektRzutu.values, arg('efekt'))),
    ),
    ChangeType.jasnoscUmyslu => l.histJasnosc(
      arg('obiekt'),
      _wyborLabel(l, arg('wybor')),
    ),
    ChangeType.przywrocono => l.histRestored(
      formatCzas(
        DateTime.tryParse(arg('czas')) ??
            DateTime.fromMillisecondsSinceEpoch(0),
      ),
    ),
    ChangeType.nieznana => l.histNieznana,
  };
}

String _intFieldOr(AppLocalizations l, String name) {
  final pole = enumByName(IntField.values, name);
  return pole == null ? name : intFieldLabel(l, pole);
}

String _stringFieldOr(AppLocalizations l, String name) {
  final pole = enumByName(StringField.values, name);
  return pole == null ? name : stringFieldLabel(l, pole);
}

String _stanOr(AppLocalizations l, String name) {
  final stan = enumByName(Stan.values, name);
  return stan == null ? name : stanLabel(l, stan);
}

String _uczucieObiektuOr(AppLocalizations l, String name) {
  final u = enumByName(UczucieObiektu.values, name);
  return u == null ? name : uczucieObiektuLabel(l, u);
}

String _koscOr(AppLocalizations l, String name) {
  final k = enumByName(KoscBroni.values, name);
  return k == null ? l.nieBron : koscLabel(l, k.scianki);
}

/// Renders the value chosen in a Pochodzenie / Postawa picker: a rulebook
/// id when one was picked, the typed text otherwise.
String _wyborZTabeliLabel(
  AppLocalizations l,
  String pole,
  String wybor,
  String tekst,
) {
  if (pole == StringField.pochodzenie.name) {
    final id = enumByName(PochodzenieId.values, wybor);
    return id == null ? _lubBrak(l, tekst) : pochodzenieNazwa(l, id);
  }
  final id = enumByName(PostawaId.values, wybor);
  return id == null ? _lubBrak(l, tekst) : postawaNazwa(l, id);
}

String _lubBrak(AppLocalizations l, String tekst) =>
    tekst.isEmpty ? l.brak : tekst;

String _efektLabel(AppLocalizations l, EfektRzutu? efekt) => switch (efekt) {
  EfektRzutu.brak || null => l.efektBrak,
  EfektRzutu.poglebienie => l.efektPoglebienie,
  EfektRzutu.jasnoscUmyslu => l.efektJasnosc,
  EfektRzutu.frenezja => l.efektFrenezja,
};

/// Falls back to the raw value for anything other than the three choices
/// [AppStateRomance.applyJasnosc] ever records, so a manually edited save file
/// still renders instead of throwing.
String _wyborLabel(AppLocalizations l, String wybor) => switch (wybor) {
  'zachowanie' => l.wyborZachowanie,
  'oslabienie' => l.wyborOslabienie,
  'zakonczenie' => l.wyborZakonczenie,
  _ => wybor,
};
