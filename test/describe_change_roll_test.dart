import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/ui/describe_change.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/icon_dialog.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'describe_change_helpers.dart';

/// Rolls, choices and restores: glyphs say what happened, the detail holds
/// only values (names, dice, results).
void main() {
  final pl = AppLocalizationsPl();

  List<IconData> icons(ChangeView v) => [for (final g in v.glyphs) g.icon];

  ChangeView rzut(String efekt, String kosc, String wynik) => describeChange(
    pl,
    wersja(ChangeType.rzutUczucia, <String, String>{
      'obiekt': 'Anna',
      'kosc': kosc,
      'wynik': wynik,
      'efekt': efekt,
    }),
  );

  group('rzutUczucia shows the outcome as its own glyph', () {
    final cases = <String, IconData>{
      'brak': Icons.horizontal_rule,
      'poglebienie': Icons.trending_up,
      'jasnoscUmyslu': kJasnoscGlyph,
      'frenezja': Icons.warning_amber,
    };
    for (final MapEntry(key: efekt, value: glyph) in cases.entries) {
      test(efekt, () {
        final v = rzut(efekt, 'k4', '1');
        expect(icons(v), [kRollGlyph, glyph]);
        expect(v.detail, 'Anna · k4 = 1');
      });
    }
  });

  group('jasnoscUmyslu choice', () {
    ChangeView jasnosc(String wybor) => describeChange(
      pl,
      wersja(ChangeType.jasnoscUmyslu, <String, String>{
        'obiekt': 'Anna',
        'wybor': wybor,
      }),
    );

    test('each recorded choice has its own glyph', () {
      expect(icons(jasnosc('zachowanie')), [kJasnoscGlyph, Icons.favorite]);
      expect(icons(jasnosc('oslabienie')), [
        kJasnoscGlyph,
        Icons.heart_broken_outlined,
      ]);
      expect(icons(jasnosc('zakonczenie')), [kJasnoscGlyph, Icons.close]);
      expect(jasnosc('zachowanie').detail, 'Anna');
    });

    test('an unknown choice renders as unknown', () {
      expect(icons(jasnosc('coś-nieznanego')).last, Icons.help_outline);
    });
  });

  test('przywrocono shows the restored timestamp', () {
    final czas = DateTime(2026, 8, 3, 12, 30);
    final v = describeChange(
      pl,
      wersja(ChangeType.przywrocono, <String, String>{
        'czas': czas.toIso8601String(),
      }),
    );
    expect(icons(v), [Icons.restore]);
    expect(v.detail, formatCzas(czas));
  });

  group('weapons', () {
    test('bronUstawiona shows slot, name and die, or a dash', () {
      final v = describeChange(
        pl,
        wersja(ChangeType.bronUstawiona, const <String, String>{
          'slot': '1',
          'nazwa': 'Nóż carskiego',
          'kosc': 'k6',
        }),
      );
      expect(icons(v), [kRollGlyph]);
      expect(v.detail, '1 · Nóż carskiego · ${koscLabel(pl, 6)}');
      final zdjeta = describeChange(
        pl,
        wersja(ChangeType.bronUstawiona, const <String, String>{
          'slot': '1',
          'nazwa': 'Lina',
          'kosc': '',
        }),
      );
      expect(zdjeta.detail, '1 · Lina · $kPusto');
    });

    test('rzutObrazen records the roll', () {
      final v = describeChange(
        pl,
        wersja(ChangeType.rzutObrazen, const <String, String>{
          'nazwa': 'Nóż carskiego',
          'kosc': 'k6',
          'wynik': '4',
        }),
      );
      expect(icons(v), [kRollGlyph]);
      expect(v.detail, 'Nóż carskiego · k6 = 4');
    });
  });

  group('wyborZTabeli', () {
    ChangeView wybor(String pole, String id, String tekst) => describeChange(
      pl,
      wersja(ChangeType.wyborZTabeli, <String, String>{
        'pole': pole,
        'wybor': id,
        'tekst': tekst,
      }),
    );

    test('a rulebook pick renders its rulebook name', () {
      final v = wybor('pochodzenie', 'lekarz', '');
      expect(icons(v), [stringFieldGlyph(StringField.pochodzenie)]);
      expect(v.detail, 'Lekarz');
      expect(wybor('postawa', 'dandys', '').detail, 'Dandys');
    });

    test('typed text shows when no rulebook entry was picked', () {
      expect(wybor('pochodzenie', '', 'Bimbrownik').detail, 'Bimbrownik');
    });

    test('clearing both shows a dash', () {
      expect(wybor('postawa', '', '').detail, kPusto);
    });
  });

  test('an entry from a newer app version renders instead of throwing', () {
    final v = describeChange(
      pl,
      wersja(ChangeType.nieznana, const <String, String>{}),
    );
    expect(icons(v), [Icons.help_outline]);
    expect(v.detail, isEmpty);
  });
}
