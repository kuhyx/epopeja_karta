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

  group('rzutUczucia', () {
    test('brak', () {
      final w = wersja(ChangeType.rzutUczucia, const <String, String>{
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
      final w = wersja(ChangeType.rzutUczucia, const <String, String>{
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
      final w = wersja(ChangeType.rzutUczucia, const <String, String>{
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
      final w = wersja(ChangeType.rzutUczucia, const <String, String>{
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
      final w = wersja(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'zachowanie',
      });
      expect(describeChange(pl, w), pl.histJasnosc('Anna', pl.wyborZachowanie));
    });

    test('oslabienie', () {
      final w = wersja(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'oslabienie',
      });
      expect(describeChange(pl, w), pl.histJasnosc('Anna', pl.wyborOslabienie));
    });

    test('zakonczenie', () {
      final w = wersja(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'zakonczenie',
      });
      expect(
        describeChange(pl, w),
        pl.histJasnosc('Anna', pl.wyborZakonczenie),
      );
    });

    test('an unknown choice falls back to the raw value', () {
      final w = wersja(ChangeType.jasnoscUmyslu, const <String, String>{
        'obiekt': 'Anna',
        'wybor': 'coś-nieznanego',
      });
      expect(describeChange(pl, w), pl.histJasnosc('Anna', 'coś-nieznanego'));
    });
  });

  test('przywrocono', () {
    final czas = DateTime(2026, 8, 3, 12, 30);
    final w = wersja(ChangeType.przywrocono, <String, String>{
      'czas': czas.toIso8601String(),
    });
    expect(describeChange(pl, w), pl.histRestored(formatCzas(czas)));
  });

  group('new change types', () {
    test('bronUstawiona names the die, or says it is not a weapon', () {
      final w = wersja(ChangeType.bronUstawiona, const <String, String>{
        'slot': '1',
        'nazwa': 'Nóż carskiego',
        'kosc': 'k6',
      });
      expect(describeChange(pl, w), pl.histBron('1', 'Nóż carskiego', 'k6'));
      expect(describeChange(en, w), en.histBron('1', 'Nóż carskiego', 'd6'));

      final zdjeta = wersja(ChangeType.bronUstawiona, const <String, String>{
        'slot': '1',
        'nazwa': 'Lina',
        'kosc': '',
      });
      expect(describeChange(pl, zdjeta), pl.histBron('1', 'Lina', pl.nieBron));
    });

    test('rzutObrazen records the roll', () {
      final w = wersja(ChangeType.rzutObrazen, const <String, String>{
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
        final w = wersja(ChangeType.wyborZTabeli, const <String, String>{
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
        final w = wersja(ChangeType.wyborZTabeli, const <String, String>{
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
        final w = wersja(ChangeType.wyborZTabeli, const <String, String>{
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
        final w = wersja(ChangeType.wyborZTabeli, const <String, String>{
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
      final w = wersja(ChangeType.nieznana, const <String, String>{});
      expect(describeChange(pl, w), pl.histNieznana);
      expect(describeChange(en, w), en.histNieznana);
    });
  });
}
