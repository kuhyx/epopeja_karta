import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_en.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/format.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter_test/flutter_test.dart';

final AppLocalizations pl = AppLocalizationsPl();
final AppLocalizations en = AppLocalizationsEn();

/// Asserts that [f] returns a distinct, non-empty label for every value of
/// [values], in both locales.
void expectTotalAndDistinct<T>(
  List<T> values,
  String Function(AppLocalizations, T) f,
) {
  for (final locale in <AppLocalizations>[pl, en]) {
    final labels = values.map((v) => f(locale, v)).toList();
    for (final label in labels) {
      expect(label, isNotEmpty);
    }
    expect(
      labels.toSet(),
      hasLength(values.length),
      reason: 'two values share a label in ${locale.localeName}',
    );
  }
}

/// Unit tests for the localised label resolvers, including the full
/// starter tables. Every switch arm is a line the coverage gate counts, so
/// these iterate over the enums rather than spot-checking.
void main() {
  group('field labels', () {
    test('every IntField has its own label', () {
      expectTotalAndDistinct(IntField.values, intFieldLabel);
    });

    test('every StringField has its own label', () {
      expectTotalAndDistinct(StringField.values, stringFieldLabel);
      expect(
        stringFieldLabel(pl, StringField.ekwipunekNotes),
        'Ekwipunek — Poza slotami',
      );
      expect(stringFieldLabel(en, StringField.notatki), 'Notes');
    });

    test('every Stan names the Współczynnik it hinders', () {
      expectTotalAndDistinct(Stan.values, stanLabel);
      expect(stanLabel(pl, Stan.zmeczenie), 'Zmęczenie (Ciało)');
      expect(stanLabel(en, Stan.poruszenie), 'Agitation (Will)');
    });

    test('every OkresUslugi has its own label', () {
      expectTotalAndDistinct(OkresUslugi.values, okresLabel);
    });

    test('every Uczucie carries its die', () {
      expectTotalAndDistinct(Uczucie.values, uczucieLabel);
      expect(uczucieLabel(pl, Uczucie.obsesja), 'Obsesja (k4)');
      expect(uczucieLabel(en, Uczucie.obsesja), 'Obsession (d4)');
    });

    test('every UczucieObiektu has its own label', () {
      expectTotalAndDistinct(UczucieObiektu.values, uczucieObiektuLabel);
    });

    test('dice notation follows the language of the rulebook', () {
      expect(koscLabel(pl, 6), 'k6');
      expect(koscLabel(en, 6), 'd6');
      for (final k in KoscBroni.values) {
        expect(koscLabel(pl, k.scianki), 'k${k.scianki}');
      }
    });
  });

  group('starter tables', () {
    test('the Pochodzenie table is the full 6x6 grid', () {
      expect(kPochodzenia, hasLength(36));
      expect(kPochodzenia.map((w) => w.id).toSet(), hasLength(36));
      for (var wg = 1; wg <= 6; wg++) {
        for (var ochr = 1; ochr <= 6; ochr++) {
          expect(
            kPochodzenia.where((w) => w.wg == wg && w.ochr == ochr),
            hasLength(1),
            reason: 'no entry at WG $wg / OCHR $ochr',
          );
        }
      }
    });

    test('starting PP match the printed table', () {
      int? pp(PochodzenieId id) =>
          kPochodzenia.firstWhere((w) => w.id == id).startowePP;
      expect(pp(PochodzenieId.suchotnik), 4);
      expect(pp(PochodzenieId.utracjusz), 3);
      expect(pp(PochodzenieId.plebejusz), 2);
      expect(pp(PochodzenieId.wloczega), 1);
      expect(pp(PochodzenieId.infamis), isNull);
      expect(pp(PochodzenieId.poeta), 3);
      expect(pp(PochodzenieId.bajarz), 2);
      expect(pp(PochodzenieId.urzednik), 1);
      expect(pp(PochodzenieId.fuksiarz), isNull);
      // Only the ten listed entries grant PP: 4 at WG 1, 3 at WG 2,
      // 2 at WG 3 and 1 at WG 4.
      expect(kPochodzenia.where((w) => w.startowePP != null), hasLength(10));
    });

    test('every Pochodzenie has a name and a description', () {
      expectTotalAndDistinct(PochodzenieId.values, pochodzenieNazwa);
      expectTotalAndDistinct(PochodzenieId.values, pochodzenieOpis);
      expect(pochodzenieNazwa(pl, PochodzenieId.lekarz), 'Lekarz');
      expect(pochodzenieNazwa(en, PochodzenieId.lekarz), 'Physician');
    });

    test('the Postawa table is the full k12', () {
      expect(kPostawy, hasLength(12));
      expectTotalAndDistinct(PostawaId.values, postawaNazwa);
      expectTotalAndDistinct(PostawaId.values, postawaPytanie);
      expect(postawaNazwa(pl, PostawaId.dandys), 'Dandys');
      expect(postawaNazwa(en, PostawaId.dandys), 'Dandy');
    });
  });

  group('what the sheet shows', () {
    const blank = Character(id: 'x', name: 'X');

    test('a rulebook pick wins over the free text and follows the locale', () {
      final c = blank.copyWith(
        pochodzenie: 'ignorowane',
        pochodzenieId: PochodzenieId.szlachcic,
      );
      expect(pochodzenieTekst(pl, c), 'Szlachcic');
      expect(pochodzenieTekst(en, c), 'Nobleman');
    });

    test('free text is shown when no table entry is picked', () {
      final c = blank.copyWith(pochodzenie: 'Bimbrownik');
      expect(pochodzenieTekst(pl, c), 'Bimbrownik');
    });

    test('an empty field is empty, not a word', () {
      expect(pochodzenieTekst(pl, blank), isEmpty);
    });

    test('every Postawa is named, the own one after the table ones', () {
      const wybor = <PostawaId>{PostawaId.dandys, PostawaId.medium};
      expect(postawyNazwy(pl, wybor, 'Ponury'), ['Dandys', 'Medium', 'Ponury']);
      expect(postawyNazwy(en, wybor, '').first, 'Dandy');
      expect(postawyNazwy(pl, const <PostawaId>{}, ''), isEmpty);
    });
  });

  test('formatCzas pads single digits to two columns', () {
    expect(formatCzas(DateTime(2026, 1, 2, 3, 4)), '2026-01-02 03:04');
    expect(formatCzas(DateTime(2026, 12, 31, 23, 59)), '2026-12-31 23:59');
  });

  group('EkwipunekSlot equality', () {
    test('slots with the same contents are equal', () {
      const a = EkwipunekSlot(nazwa: 'Nóż', kosc: KoscBroni.k6);
      const b = EkwipunekSlot(nazwa: 'Nóż', kosc: KoscBroni.k6);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('any differing field breaks equality', () {
      const a = EkwipunekSlot(nazwa: 'Nóż', kosc: KoscBroni.k6);
      expect(a, isNot(const EkwipunekSlot(nazwa: 'Pałka', kosc: KoscBroni.k6)));
      expect(a, isNot(const EkwipunekSlot(nazwa: 'Nóż', kosc: KoscBroni.k8)));
      expect(
        a,
        isNot(
          const EkwipunekSlot(nazwa: 'Nóż', kosc: KoscBroni.k6, palna: true),
        ),
      );
      expect(a, isNot('Nóż'));
    });
  });
}
