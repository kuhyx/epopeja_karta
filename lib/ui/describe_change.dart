import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/icon_dialog.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:material_ui/material_ui.dart';

/// One glyph of a history row and the name it is spoken as.
typedef ChangeGlyph = ({IconData icon, String label});

/// A history entry without words: what kind of change (glyphs) and the
/// values involved (`detail`: numbers, dice and names the player typed).
typedef ChangeView = ({List<ChangeGlyph> glyphs, String detail});

ChangeView _v(List<ChangeGlyph> glyphs, [String detail = '']) =>
    (glyphs: glyphs, detail: detail);

/// Renders a single history entry [w] as glyphs plus values.
///
/// Every lookup out of `w.args` is total: the log is persisted data, and a
/// value written by a newer version of the app must render as *something*
/// rather than throw inside a `ListView.builder`.
ChangeView describeChange(AppLocalizations l, Wersja w) {
  final a = w.args;
  String arg(String k) => a[k] ?? '';
  final dodano = (icon: Icons.add_circle_outline, label: l.histCreatedSemantic);
  final usunieto = (icon: Icons.remove_circle_outline, label: l.delete);
  final rzut = (icon: kRollGlyph, label: l.rollFeelingSemantic);
  final romans = (icon: kRomanseGlyph, label: l.sekcjaRomanse);
  final usluga = (icon: kUslugiGlyph, label: l.sekcjaUslugi);
  return switch (w.typ) {
    ChangeType.utworzono => _v([
      (icon: Icons.person_add_alt, label: l.histCreatedSemantic),
    ]),
    ChangeType.liczba => _v([
      _intField(l, arg('pole')),
    ], '${arg('stare')} → ${arg('nowe')}'),
    ChangeType.tekst => _v([_stringField(l, arg('pole'))]),
    ChangeType.ekwipunekSlot => _v([
      _stringField(l, StringField.ekwipunekNotes.name),
    ], '${arg('slot')} · ${_lubPusto(arg('nowe'))}'),
    ChangeType.bronUstawiona => _v([
      (icon: kRollGlyph, label: l.koscObrazen),
    ], '${arg('slot')} · ${arg('nazwa')} · ${_koscOr(l, arg('kosc'))}'),
    ChangeType.pancerzUstawiony => _v([
      (icon: kPancerzGlyph, label: l.pancerz),
    ], '${arg('slot')} · ${arg('nazwa')} · ${_pancerzOr(arg('wartosc'))}'),
    ChangeType.rzutObrazen => _v([
      (icon: kRollGlyph, label: l.rzutObrazenSemantic),
    ], '${arg('nazwa')} · ${arg('kosc')} = ${arg('wynik')}'),
    ChangeType.wyborZTabeli => _v(
      [_stringField(l, arg('pole'))],
      a.containsKey('wybory')
          ? _wyboryPostaw(l, arg('wybory'), arg('tekst'))
          : _wyborZTabeli(l, arg('pole'), arg('wybor'), arg('tekst')),
    ),
    ChangeType.stan => _v([
      if (a['wlaczony'] == 'true') dodano else usunieto,
      _stan(l, arg('stan')),
    ]),
    ChangeType.uslugaDodana => _v([
      dodano,
      usluga,
    ], '${arg('nazwa')} · ${arg('koszt')}'),
    ChangeType.uslugaUsunieta => _v([usunieto, usluga], arg('nazwa')),
    ChangeType.testWiarygodnosci => _v([
      (icon: kRollGlyph, label: l.testWGSemantic),
      (icon: intFieldGlyph(IntField.wiarygodnosc), label: l.poleWiarygodnosc),
    ], '${arg('nazwa')} · [${arg('rzuty')}] · −${arg('straty')}'),
    ChangeType.romansDodany => _v([dodano, romans], arg('obiekt')),
    ChangeType.romansUsuniety => _v([usunieto, romans], arg('obiekt')),
    ChangeType.uczucieObiektu => _v([
      romans,
      (icon: Icons.favorite_border, label: l.romansObiekt),
    ], '${arg('obiekt')} · ${_poziomObiektu(arg('nowe'))}'),
    ChangeType.rzutUczucia => _v([
      rzut,
      _efekt(l, enumByName(EfektRzutu.values, arg('efekt'))),
    ], '${arg('obiekt')} · ${arg('kosc')} = ${arg('wynik')}'),
    ChangeType.jasnoscUmyslu => _v([
      (icon: kJasnoscGlyph, label: l.efektJasnoscSemantic),
      _wybor(l, arg('wybor')),
    ], arg('obiekt')),
    ChangeType.przywrocono => _v(
      [(icon: Icons.restore, label: l.restore)],
      formatCzas(
        DateTime.tryParse(arg('czas')) ??
            DateTime.fromMillisecondsSinceEpoch(0),
      ),
    ),
    ChangeType.nieznana => _v([
      (icon: Icons.help_outline, label: l.histNieznanaSemantic),
    ]),
  };
}

const ChangeGlyph _nieznany = (icon: Icons.help_outline, label: '?');

ChangeGlyph _intField(AppLocalizations l, String name) {
  final pole = enumByName(IntField.values, name);
  return pole == null
      ? _nieznany
      : (icon: intFieldGlyph(pole), label: intFieldLabel(l, pole));
}

ChangeGlyph _stringField(AppLocalizations l, String name) {
  final pole = enumByName(StringField.values, name);
  return pole == null
      ? _nieznany
      : (icon: stringFieldGlyph(pole), label: stringFieldLabel(l, pole));
}

ChangeGlyph _stan(AppLocalizations l, String name) {
  final stan = enumByName(Stan.values, name);
  return stan == null
      ? _nieznany
      : (icon: stanGlyph(stan), label: stanLabel(l, stan));
}

/// The Obiekt's feeling as a count of hearts (0–4), or the raw value.
String _poziomObiektu(String name) {
  final u = enumByName(UczucieObiektu.values, name);
  return u == null ? name : '${u.index}/${UczucieObiektu.values.length - 1}';
}

String _koscOr(AppLocalizations l, String name) {
  final k = enumByName(KoscBroni.values, name);
  return k == null ? kPusto : koscLabel(l, k.scianki);
}

String _pancerzOr(String wartosc) {
  final p = int.tryParse(wartosc) ?? 0;
  return p == 0 ? kPusto : pancerzLabel(p);
}

/// Every Postawa held after the change; names this version does not know
/// are left out.
String _wyboryPostaw(AppLocalizations l, String wybory, String tekst) =>
    _lubPusto(
      postawyNazwy(l, <PostawaId>[
        for (final n in wybory.split(',')) ?enumByName(PostawaId.values, n),
      ], tekst).join(', '),
    );

/// The value chosen in a Pochodzenie / Postawa picker: a rulebook name
/// when one was picked, the typed text otherwise.
String _wyborZTabeli(
  AppLocalizations l,
  String pole,
  String wybor,
  String tekst,
) {
  if (pole == StringField.pochodzenie.name) {
    final id = enumByName(PochodzenieId.values, wybor);
    return id == null ? _lubPusto(tekst) : pochodzenieNazwa(l, id);
  }
  final id = enumByName(PostawaId.values, wybor);
  return id == null ? _lubPusto(tekst) : postawaNazwa(l, id);
}

String _lubPusto(String tekst) => tekst.isEmpty ? kPusto : tekst;

/// Glyph of a feeling roll's outcome.
ChangeGlyph efektGlyph(AppLocalizations l, EfektRzutu? efekt) =>
    _efekt(l, efekt);

ChangeGlyph _efekt(AppLocalizations l, EfektRzutu? efekt) => switch (efekt) {
  EfektRzutu.brak ||
  null => (icon: Icons.horizontal_rule, label: l.efektBrakSemantic),
  EfektRzutu.poglebienie => (
    icon: Icons.trending_up,
    label: l.efektPoglebienieSemantic,
  ),
  EfektRzutu.jasnoscUmyslu => (
    icon: kJasnoscGlyph,
    label: l.efektJasnoscSemantic,
  ),
  EfektRzutu.frenezja => (
    icon: Icons.warning_amber,
    label: l.efektFrenezjaSemantic,
  ),
};

/// Anything other than the three choices `AppStateRomance.applyJasnosc`
/// ever records renders as unknown, so a hand-edited save still loads.
ChangeGlyph _wybor(AppLocalizations l, String wybor) => switch (wybor) {
  'zachowanie' => (icon: Icons.favorite, label: l.wyborZachowanieSemantic),
  'oslabienie' => (
    icon: Icons.heart_broken_outlined,
    label: l.wyborOslabienieSemantic,
  ),
  'zakonczenie' => (icon: Icons.close, label: l.wyborZakonczenieSemantic),
  _ => _nieznany,
};
