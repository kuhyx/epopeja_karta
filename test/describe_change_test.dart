import 'package:epopeja_karta/l10n/generated/app_localizations_en.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/labels.dart';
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
      pl.histNumber(intFieldLabel(pl, IntField.cialo), '10', '12'),
    );
    expect(
      describeChange(en, w),
      en.histNumber(intFieldLabel(en, IntField.cialo), '10', '12'),
    );
  });

  test('tekst', () {
    final w = _w(ChangeType.tekst, const <String, String>{'pole': 'postawa'});
    expect(
      describeChange(pl, w),
      pl.histText(stringFieldLabel(pl, StringField.postawa)),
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
    expect(
      describeChange(pl, w),
      pl.histStanOn(stanLabel(pl, Stan.zmeczenie)),
    );
  });

  test('stan off', () {
    final w = _w(ChangeType.stan, const <String, String>{
      'stan': 'zmeczenie',
      'wlaczony': 'false',
    });
    expect(
      describeChange(pl, w),
      pl.histStanOff(stanLabel(pl, Stan.zmeczenie)),
    );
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
        uczucieObiektuLabel(pl, UczucieObiektu.zauroczenie),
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

  group('new change types', () {
    test('bronUstawiona names the die, or says it is not a weapon', () {
      final w = _w(ChangeType.bronUstawiona, const <String, String>{
        'slot': '1',
        'nazwa': 'Nóż carskiego',
        'kosc': 'k6',
      });
      expect(describeChange(pl, w), pl.histBron('1', 'Nóż carskiego', 'k6'));
      expect(describeChange(en, w), en.histBron('1', 'Nóż carskiego', 'd6'));

      final zdjeta = _w(ChangeType.bronUstawiona, const <String, String>{
        'slot': '1',
        'nazwa': 'Lina',
        'kosc': '',
      });
      expect(describeChange(pl, zdjeta), pl.histBron('1', 'Lina', pl.nieBron));
    });

    test('rzutObrazen records the roll', () {
      final w = _w(ChangeType.rzutObrazen, const <String, String>{
        'nazwa': 'Nóż carskiego',
        'kosc': 'k6',
        'wynik': '4',
      });
      expect(
        describeChange(pl, w),
        pl.histRzutObrazen('Nóż carskiego', 'k6', '4'),
      );
    });

    group('wyborZTabeli', () {
      test('a Pochodzenie pick renders its localised name', () {
        final w = _w(ChangeType.wyborZTabeli, const <String, String>{
          'pole': 'pochodzenie',
          'wybor': 'lekarz',
          'tekst': '',
        });
        expect(
          describeChange(pl, w),
          pl.histWybor(stringFieldLabel(pl, StringField.pochodzenie), 'Lekarz'),
        );
        expect(
          describeChange(en, w),
          en.histWybor(
            stringFieldLabel(en, StringField.pochodzenie),
            'Physician',
          ),
        );
      });

      test('a Postawa pick renders its localised name', () {
        final w = _w(ChangeType.wyborZTabeli, const <String, String>{
          'pole': 'postawa',
          'wybor': 'dandys',
          'tekst': '',
        });
        expect(
          describeChange(pl, w),
          pl.histWybor(stringFieldLabel(pl, StringField.postawa), 'Dandys'),
        );
      });

      test('custom text is shown when no table entry was picked', () {
        final w = _w(ChangeType.wyborZTabeli, const <String, String>{
          'pole': 'pochodzenie',
          'wybor': '',
          'tekst': 'Bimbrownik',
        });
        expect(
          describeChange(pl, w),
          pl.histWybor(
            stringFieldLabel(pl, StringField.pochodzenie),
            'Bimbrownik',
          ),
        );
      });

      test('clearing both reads as "brak"', () {
        final w = _w(ChangeType.wyborZTabeli, const <String, String>{
          'pole': 'postawa',
          'wybor': '',
          'tekst': '',
        });
        expect(
          describeChange(pl, w),
          pl.histWybor(stringFieldLabel(pl, StringField.postawa), pl.brak),
        );
      });
    });

    test('an entry from a newer app version renders instead of throwing', () {
      final w = _w(ChangeType.nieznana, const <String, String>{});
      expect(describeChange(pl, w), pl.histNieznana);
      expect(describeChange(en, w), en.histNieznana);
    });
  });

  group('values a newer version could have written', () {
    test('unknown field, Stan and Uczucie names fall back to the raw text', () {
      expect(
        describeChange(
          pl,
          _w(ChangeType.liczba, const <String, String>{
            'pole': 'przenikliwosc',
            'stare': '1',
            'nowe': '2',
          }),
        ),
        pl.histNumber('przenikliwosc', '1', '2'),
      );
      expect(
        describeChange(
          pl,
          _w(ChangeType.tekst, const <String, String>{'pole': 'herb'}),
        ),
        pl.histText('herb'),
      );
      expect(
        describeChange(
          pl,
          _w(ChangeType.stan, const <String, String>{
            'stan': 'zaraza',
            'wlaczony': 'true',
          }),
        ),
        pl.histStanOn('zaraza'),
      );
      expect(
        describeChange(
          pl,
          _w(ChangeType.uczucieObiektu, const <String, String>{
            'obiekt': 'Anna',
            'nowe': 'wrogosc',
          }),
        ),
        pl.histUczucieObiektu('Anna', 'wrogosc'),
      );
      expect(
        describeChange(
          pl,
          _w(ChangeType.rzutUczucia, const <String, String>{
            'obiekt': 'Anna',
            'kosc': 'k10',
            'wynik': '6',
            'efekt': 'olsnienie',
          }),
        ),
        pl.histRzutUczucia('Anna', 'k10', '6', pl.efektBrak),
      );
    });

    test('a missing argument renders as empty rather than throwing', () {
      expect(
        describeChange(
          pl,
          _w(ChangeType.uslugaUsunieta, const <String, String>{}),
        ),
        pl.histUslugaRemoved(''),
      );
    });

    test('an unparseable timestamp falls back to the epoch', () {
      final w = _w(ChangeType.przywrocono, const <String, String>{
        'czas': 'wczoraj',
      });
      expect(
        describeChange(pl, w),
        pl.histRestored(formatCzas(DateTime.fromMillisecondsSinceEpoch(0))),
      );
    });
  });
}
