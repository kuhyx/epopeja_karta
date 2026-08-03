import 'package:epopeja_karta/l10n/generated/app_localizations_en.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/labels.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:flutter_test/flutter_test.dart';

const Character _snap = Character(id: 'c1', name: 'Test');

Wersja _w(ChangeType typ, Map<String, String> args) => Wersja(
  czas: DateTime(2026, 8, 3, 12),
  typ: typ,
  args: args,
  snapshot: _snap,
);

/// Unit tests for [describeChange]: every [ChangeType], every Stan
/// on/off variant, every Jasność Umysłu choice and every feeling-roll
/// effect, checked against both the Polish and English localisations.
void main() {
  final pl = AppLocalizationsPl();
  final en = AppLocalizationsEn();

  test('utworzono', () {
    final w = _w(ChangeType.utworzono, const <String, String>{});
    expect(describeChange(pl, w), pl.histCreated);
    expect(describeChange(en, w), en.histCreated);
  });

  test('liczba', () {
    final w = _w(ChangeType.liczba, const <String, String>{
      'pole': 'cialo',
      'stare': '10',
      'nowe': '12',
    });
    expect(
      describeChange(pl, w),
      pl.histNumber(intFieldLabel(IntField.cialo), '10', '12'),
    );
    expect(
      describeChange(en, w),
      en.histNumber(intFieldLabel(IntField.cialo), '10', '12'),
    );
  });

  test('tekst', () {
    final w = _w(ChangeType.tekst, const <String, String>{'pole': 'postawa'});
    expect(
      describeChange(pl, w),
      pl.histText(stringFieldLabel(StringField.postawa)),
    );
  });

  test('ekwipunekSlot', () {
    final w = _w(ChangeType.ekwipunekSlot, const <String, String>{
      'slot': '2',
      'nowe': 'Nóż',
    });
    expect(describeChange(pl, w), pl.histSlot('2', 'Nóż'));
  });

  test('stan on', () {
    final w = _w(ChangeType.stan, const <String, String>{
      'stan': 'zmeczenie',
      'wlaczony': 'true',
    });
    expect(describeChange(pl, w), pl.histStanOn(stanLabel(Stan.zmeczenie)));
  });

  test('stan off', () {
    final w = _w(ChangeType.stan, const <String, String>{
      'stan': 'zmeczenie',
      'wlaczony': 'false',
    });
    expect(describeChange(pl, w), pl.histStanOff(stanLabel(Stan.zmeczenie)));
  });

  test('uslugaDodana', () {
    final w = _w(ChangeType.uslugaDodana, const <String, String>{
      'nazwa': 'Koń',
      'koszt': '1',
    });
    expect(describeChange(pl, w), pl.histUslugaAdded('Koń', '1'));
  });

  test('uslugaUsunieta', () {
    final w = _w(ChangeType.uslugaUsunieta, const <String, String>{
      'nazwa': 'Koń',
    });
    expect(describeChange(pl, w), pl.histUslugaRemoved('Koń'));
  });

  test('testWiarygodnosci', () {
    final w = _w(ChangeType.testWiarygodnosci, const <String, String>{
      'nazwa': 'Koń',
      'rzuty': '1 2 6',
      'straty': '2',
    });
    expect(describeChange(pl, w), pl.histTestWG('Koń', '1 2 6', '2'));
  });

  test('romansDodany', () {
    final w = _w(ChangeType.romansDodany, const <String, String>{
      'obiekt': 'Anna',
    });
    expect(describeChange(pl, w), pl.histRomansAdded('Anna'));
  });

  test('romansUsuniety', () {
    final w = _w(ChangeType.romansUsuniety, const <String, String>{
      'obiekt': 'Anna',
    });
    expect(describeChange(pl, w), pl.histRomansRemoved('Anna'));
  });

  test('uczucieObiektu', () {
    final w = _w(ChangeType.uczucieObiektu, const <String, String>{
      'obiekt': 'Anna',
      'nowe': 'zauroczenie',
    });
    expect(
      describeChange(pl, w),
      pl.histUczucieObiektu(
        'Anna',
        uczucieObiektuLabel(UczucieObiektu.zauroczenie),
      ),
    );
  });

  group('rzutUczucia', () {
    test('brak', () {
      final w = _w(ChangeType.rzutUczucia, const <String, String>{
        'obiekt': 'Anna',
        'kosc': 'k10',
        'wynik': '6',
        'efekt': 'brak',
      });
      expect(
        describeChange(pl, w),
        pl.histRzutUczucia('Anna', 'k10', '6', pl.efektBrak),
      );
    });

    test('poglebienie', () {
      final w = _w(ChangeType.rzutUczucia, const <String, String>{
        'obiekt': 'Anna',
        'kosc': 'k10',
        'wynik': '1',
        'efekt': 'poglebienie',
      });
      expect(
        describeChange(pl, w),
        pl.histRzutUczucia('Anna', 'k10', '1', pl.efektPoglebienie),
      );
    });

    test('jasnoscUmyslu', () {
      final w = _w(ChangeType.rzutUczucia, const <String, String>{
        'obiekt': 'Anna',
        'kosc': 'k10',
        'wynik': '10',
        'efekt': 'jasnoscUmyslu',
      });
      expect(
        describeChange(pl, w),
        pl.histRzutUczucia('Anna', 'k10', '10', pl.efektJasnosc),
      );
    });

    test('frenezja', () {
      final w = _w(ChangeType.rzutUczucia, const <String, String>{
        'obiekt': 'Anna',
        'kosc': 'k4',
        'wynik': '1',
        'efekt': 'frenezja',
      });
      expect(
        describeChange(pl, w),
        pl.histRzutUczucia('Anna', 'k4', '1', pl.efektFrenezja),
      );
      expect(
        describeChange(en, w),
        en.histRzutUczucia('Anna', 'k4', '1', en.efektFrenezja),
      );
    });
  });

  group('jasnoscUmyslu wybor', () {
    test('zachowanie', () {
      final w = _w(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'zachowanie',
      });
      expect(
        describeChange(pl, w),
        pl.histJasnosc('Anna', pl.wyborZachowanie),
      );
    });

    test('oslabienie', () {
      final w = _w(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'oslabienie',
      });
      expect(
        describeChange(pl, w),
        pl.histJasnosc('Anna', pl.wyborOslabienie),
      );
    });

    test('zakonczenie', () {
      final w = _w(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'zakonczenie',
      });
      expect(
        describeChange(pl, w),
        pl.histJasnosc('Anna', pl.wyborZakonczenie),
      );
    });

    test('an unknown choice falls back to the raw value', () {
      final w = _w(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'coś-nieznanego',
      });
      expect(describeChange(pl, w), pl.histJasnosc('Anna', 'coś-nieznanego'));
    });
  });

  test('przywrocono', () {
    final czas = DateTime(2026, 8, 3, 12, 30);
    final w = _w(ChangeType.przywrocono, <String, String>{
      'czas': czas.toIso8601String(),
    });
    expect(describeChange(pl, w), pl.histRestored(formatCzas(czas)));
  });
}
