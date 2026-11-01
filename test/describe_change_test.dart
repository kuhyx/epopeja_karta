import 'package:epopeja_karta/l10n/generated/app_localizations_en.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'describe_change_helpers.dart';

void main() {
  final pl = AppLocalizationsPl();
  final en = AppLocalizationsEn();

  test('utworzono', () {
    final w = wersja(ChangeType.utworzono, const <String, String>{});
    expect(describeChange(pl, w), pl.histCreated);
    expect(describeChange(en, w), en.histCreated);
  });

  test('liczba', () {
    final w = wersja(ChangeType.liczba, const <String, String>{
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
    final w = wersja(ChangeType.tekst, const <String, String>{
      'pole': 'postawa',
    });
    expect(
      describeChange(pl, w),
      pl.histText(stringFieldLabel(pl, StringField.postawa)),
    );
  });

  test('ekwipunekSlot', () {
    final w = wersja(ChangeType.ekwipunekSlot, const <String, String>{
      'slot': '2',
      'nowe': 'Nóż',
    });
    expect(describeChange(pl, w), pl.histSlot('2', 'Nóż'));
  });

  test('stan on', () {
    final w = wersja(ChangeType.stan, const <String, String>{
      'stan': 'zmeczenie',
      'wlaczony': 'true',
    });
    expect(describeChange(pl, w), pl.histStanOn(stanLabel(pl, Stan.zmeczenie)));
  });

  test('stan off', () {
    final w = wersja(ChangeType.stan, const <String, String>{
      'stan': 'zmeczenie',
      'wlaczony': 'false',
    });
    expect(
      describeChange(pl, w),
      pl.histStanOff(stanLabel(pl, Stan.zmeczenie)),
    );
  });

  test('uslugaDodana', () {
    final w = wersja(ChangeType.uslugaDodana, const <String, String>{
      'nazwa': 'Koń',
      'koszt': '1',
    });
    expect(describeChange(pl, w), pl.histUslugaAdded('Koń', '1'));
  });

  test('uslugaUsunieta', () {
    final w = wersja(ChangeType.uslugaUsunieta, const <String, String>{
      'nazwa': 'Koń',
    });
    expect(describeChange(pl, w), pl.histUslugaRemoved('Koń'));
  });

  test('testWiarygodnosci', () {
    final w = wersja(ChangeType.testWiarygodnosci, const <String, String>{
      'nazwa': 'Koń',
      'rzuty': '1 2 6',
      'straty': '2',
    });
    expect(describeChange(pl, w), pl.histTestWG('Koń', '1 2 6', '2'));
  });

  test('romansDodany', () {
    final w = wersja(ChangeType.romansDodany, const <String, String>{
      'obiekt': 'Anna',
    });
    expect(describeChange(pl, w), pl.histRomansAdded('Anna'));
  });

  test('romansUsuniety', () {
    final w = wersja(ChangeType.romansUsuniety, const <String, String>{
      'obiekt': 'Anna',
    });
    expect(describeChange(pl, w), pl.histRomansRemoved('Anna'));
  });

  test('uczucieObiektu', () {
    final w = wersja(ChangeType.uczucieObiektu, const <String, String>{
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

  group('values a newer version could have written', () {
    test('unknown field, Stan and Uczucie names fall back to the raw text', () {
      expect(
        describeChange(
          pl,
          wersja(ChangeType.liczba, const <String, String>{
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
          wersja(ChangeType.tekst, const <String, String>{'pole': 'herb'}),
        ),
        pl.histText('herb'),
      );
      expect(
        describeChange(
          pl,
          wersja(ChangeType.stan, const <String, String>{
            'stan': 'zaraza',
            'wlaczony': 'true',
          }),
        ),
        pl.histStanOn('zaraza'),
      );
      expect(
        describeChange(
          pl,
          wersja(ChangeType.uczucieObiektu, const <String, String>{
            'obiekt': 'Anna',
            'nowe': 'wrogosc',
          }),
        ),
        pl.histUczucieObiektu('Anna', 'wrogosc'),
      );
      expect(
        describeChange(
          pl,
          wersja(ChangeType.rzutUczucia, const <String, String>{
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
          wersja(ChangeType.uslugaUsunieta, const <String, String>{}),
        ),
        pl.histUslugaRemoved(''),
      );
    });

    test('an unparseable timestamp falls back to the epoch', () {
      final w = wersja(ChangeType.przywrocono, const <String, String>{
        'czas': 'wczoraj',
      });
      expect(
        describeChange(pl, w),
        pl.histRestored(formatCzas(DateTime.fromMillisecondsSinceEpoch(0))),
      );
    });
  });
}
