import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'describe_change_helpers.dart';

/// History rows are glyphs (what changed) plus a detail of values only.
void main() {
  final pl = AppLocalizationsPl();

  List<IconData> icons(ChangeView v) => [for (final g in v.glyphs) g.icon];
  List<String> labels(ChangeView v) => [for (final g in v.glyphs) g.label];

  test('utworzono', () {
    final v = describeChange(
      pl,
      wersja(ChangeType.utworzono, const <String, String>{}),
    );
    expect(icons(v), [Icons.person_add_alt]);
    expect(labels(v), [pl.histCreatedSemantic]);
    expect(v.detail, isEmpty);
  });

  test('liczba', () {
    final v = describeChange(
      pl,
      wersja(ChangeType.liczba, const <String, String>{
        'pole': 'cialo',
        'stare': '10',
        'nowe': '12',
      }),
    );
    expect(icons(v), [intFieldGlyph(IntField.cialo)]);
    expect(labels(v), [intFieldLabel(pl, IntField.cialo)]);
    expect(v.detail, '10 → 12');
  });

  test('tekst', () {
    final v = describeChange(
      pl,
      wersja(ChangeType.tekst, const <String, String>{'pole': 'postawa'}),
    );
    expect(icons(v), [stringFieldGlyph(StringField.postawa)]);
    expect(v.detail, isEmpty);
  });

  test('ekwipunekSlot', () {
    final v = describeChange(
      pl,
      wersja(ChangeType.ekwipunekSlot, const <String, String>{
        'slot': '2',
        'nowe': 'Nóż',
      }),
    );
    expect(icons(v), [stringFieldGlyph(StringField.ekwipunekNotes)]);
    expect(v.detail, '2 · Nóż');
  });

  test('pancerz set and taken off', () {
    ChangeView pancerz(String ile) => describeChange(
      pl,
      wersja(ChangeType.pancerzUstawiony, <String, String>{
        'slot': '2',
        'nazwa': 'Kirys',
        'wartosc': ile,
      }),
    );
    expect(icons(pancerz('1')), [kPancerzGlyph]);
    expect(pancerz('1').detail, '2 · Kirys · −1');
    expect(pancerz('0').detail, '2 · Kirys · —');
  });

  test('several Postawy, and the single one older saves recorded', () {
    String detail(Map<String, String> args) =>
        describeChange(pl, wersja(ChangeType.wyborZTabeli, args)).detail;
    expect(
      detail(const <String, String>{
        'pole': 'postawa',
        'wybory': 'dandys,medium,zNowszejWersji',
        'tekst': 'Ponury',
      }),
      'Dandys, Medium, Ponury',
    );
    expect(
      detail(const <String, String>{
        'pole': 'postawa',
        'wybor': 'dandys',
        'tekst': '',
      }),
      'Dandys',
    );
  });

  test('stan on and off', () {
    ChangeView stan(String on) => describeChange(
      pl,
      wersja(ChangeType.stan, <String, String>{
        'stan': 'zmeczenie',
        'wlaczony': on,
      }),
    );
    expect(icons(stan('true')), [
      Icons.add_circle_outline,
      stanGlyph(Stan.zmeczenie),
    ]);
    expect(icons(stan('false')), [
      Icons.remove_circle_outline,
      stanGlyph(Stan.zmeczenie),
    ]);
  });

  test('uslugi added and removed', () {
    final dodana = describeChange(
      pl,
      wersja(ChangeType.uslugaDodana, const <String, String>{
        'nazwa': 'Koń',
        'koszt': '1',
      }),
    );
    expect(icons(dodana), [Icons.add_circle_outline, kUslugiGlyph]);
    expect(dodana.detail, 'Koń · 1');
    final usunieta = describeChange(
      pl,
      wersja(ChangeType.uslugaUsunieta, const <String, String>{'nazwa': 'Koń'}),
    );
    expect(icons(usunieta), [Icons.remove_circle_outline, kUslugiGlyph]);
    expect(usunieta.detail, 'Koń');
  });

  test('testWiarygodnosci', () {
    final v = describeChange(
      pl,
      wersja(ChangeType.testWiarygodnosci, const <String, String>{
        'nazwa': 'Koń',
        'rzuty': '1 2 6',
        'straty': '2',
      }),
    );
    expect(icons(v).first, kRollGlyph);
    expect(v.detail, 'Koń · [1 2 6] · −2');
  });

  test('romanse added, removed and feeling level', () {
    final dodany = describeChange(
      pl,
      wersja(ChangeType.romansDodany, const <String, String>{'obiekt': 'Anna'}),
    );
    expect(icons(dodany), [Icons.add_circle_outline, kRomanseGlyph]);
    expect(dodany.detail, 'Anna');
    final usuniety = describeChange(
      pl,
      wersja(ChangeType.romansUsuniety, const <String, String>{
        'obiekt': 'Anna',
      }),
    );
    expect(icons(usuniety), [Icons.remove_circle_outline, kRomanseGlyph]);
    final poziom = describeChange(
      pl,
      wersja(ChangeType.uczucieObiektu, const <String, String>{
        'obiekt': 'Anna',
        'nowe': 'zauroczenie',
      }),
    );
    expect(poziom.detail, 'Anna · 2/4');
  });

  group('values a newer version could have written', () {
    test('unknown field, Stan and Uczucie names render as unknown', () {
      final pole = describeChange(
        pl,
        wersja(ChangeType.liczba, const <String, String>{
          'pole': 'przenikliwosc',
          'stare': '1',
          'nowe': '2',
        }),
      );
      expect(icons(pole), [Icons.help_outline]);
      expect(pole.detail, '1 → 2');
      final stan = describeChange(
        pl,
        wersja(ChangeType.stan, const <String, String>{
          'stan': 'zaraza',
          'wlaczony': 'true',
        }),
      );
      expect(icons(stan).last, Icons.help_outline);
      final uczucie = describeChange(
        pl,
        wersja(ChangeType.uczucieObiektu, const <String, String>{
          'obiekt': 'Anna',
          'nowe': 'wrogosc',
        }),
      );
      expect(uczucie.detail, 'Anna · wrogosc');
      final efekt = describeChange(
        pl,
        wersja(ChangeType.rzutUczucia, const <String, String>{
          'obiekt': 'Anna',
          'kosc': 'k10',
          'wynik': '6',
          'efekt': 'olsnienie',
        }),
      );
      expect(labels(efekt).last, pl.efektBrakSemantic);
      expect(efekt.detail, 'Anna · k10 = 6');
    });

    test('a missing argument renders as empty rather than throwing', () {
      final v = describeChange(
        pl,
        wersja(ChangeType.uslugaUsunieta, const <String, String>{}),
      );
      expect(v.detail, isEmpty);
    });

    test('an unparseable timestamp falls back to the epoch', () {
      final v = describeChange(
        pl,
        wersja(ChangeType.przywrocono, const <String, String>{
          'czas': 'wczoraj',
        }),
      );
      expect(v.detail, formatCzas(DateTime.fromMillisecondsSinceEpoch(0)));
    });
  });
}
