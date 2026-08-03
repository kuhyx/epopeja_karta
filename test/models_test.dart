import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/labels.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests for the plain data models: JSON roundtrips, derived
/// getters, `copyWith` and every locale-invariant label function.
void main() {
  group('Usluga', () {
    test('toJson/fromJson roundtrip', () {
      const u = Usluga(
        id: 'u1',
        nazwa: 'Koń',
        koszt: 1,
        okres: OkresUslugi.tydzien,
      );
      final back = Usluga.fromJson(u.toJson());
      expect(back.id, u.id);
      expect(back.nazwa, u.nazwa);
      expect(back.koszt, u.koszt);
      expect(back.okres, u.okres);
    });
  });

  group('Romans', () {
    test('toJson/fromJson roundtrip', () {
      const r = Romans(
        id: 'r1',
        obiekt: 'Anna',
        uczucieBG: Uczucie.zauroczenie,
        uczucieObiektu: UczucieObiektu.zainteresowanie,
      );
      final back = Romans.fromJson(r.toJson());
      expect(back.id, r.id);
      expect(back.obiekt, r.obiekt);
      expect(back.uczucieBG, r.uczucieBG);
      expect(back.uczucieObiektu, r.uczucieObiektu);
    });

    test('wzajemnosc is true only when Obiekt matches BG exactly', () {
      const wzajemny = Romans(
        id: 'r1',
        obiekt: 'Anna',
        uczucieBG: Uczucie.zauroczenie,
        uczucieObiektu: UczucieObiektu.zauroczenie,
      );
      expect(wzajemny.wzajemnosc, isTrue);

      const niewzajemny = Romans(
        id: 'r1',
        obiekt: 'Anna',
        uczucieBG: Uczucie.zauroczenie,
        uczucieObiektu: UczucieObiektu.zainteresowanie,
      );
      expect(niewzajemny.wzajemnosc, isFalse);

      const domyslny = Romans(
        id: 'r1',
        obiekt: 'Anna',
        uczucieBG: Uczucie.zainteresowanie,
      );
      expect(domyslny.uczucieObiektu, UczucieObiektu.obojetny);
      expect(domyslny.wzajemnosc, isFalse);
    });

    test('copyWith replaces only the given fields', () {
      const r = Romans(
        id: 'r1',
        obiekt: 'Anna',
        uczucieBG: Uczucie.zakochanie,
      );

      final a = r.copyWith(uczucieBG: Uczucie.obsesja);
      expect(a.uczucieBG, Uczucie.obsesja);
      expect(a.uczucieObiektu, r.uczucieObiektu);

      final b = r.copyWith(uczucieObiektu: UczucieObiektu.zauroczenie);
      expect(b.uczucieBG, r.uczucieBG);
      expect(b.uczucieObiektu, UczucieObiektu.zauroczenie);

      final c = r.copyWith();
      expect(c.uczucieBG, r.uczucieBG);
      expect(c.uczucieObiektu, r.uczucieObiektu);
    });
  });

  group('Character', () {
    test('defaults match the starter sheet', () {
      const c = Character(id: 'c1', name: 'Test');
      expect(c.cialo, 10);
      expect(c.rozum, 10);
      expect(c.wola, 10);
      expect(c.fama, 0);
      expect(c.ochr, 1);
      expect(c.ochrMax, 1);
      expect(c.wiarygodnosc, 1);
      expect(c.pp, 0);
      expect(c.pochodzenie, isEmpty);
      expect(c.postawa, isEmpty);
      expect(c.ekwipunek, <String>['', '', '', '']);
      expect(c.ekwipunekNotes, isEmpty);
      expect(c.notatki, isEmpty);
      expect(c.stany, isEmpty);
      expect(c.uslugi, isEmpty);
      expect(c.romanse, isEmpty);
    });

    test('toJson/fromJson roundtrip with populated fields', () {
      const c = Character(
        id: 'c1',
        name: 'Bogumił',
        cialo: 6,
        rozum: 5,
        wola: 5,
        ochr: 2,
        ochrMax: 2,
        wiarygodnosc: 4,
        pp: 3,
        pochodzenie: 'Lekarz',
        postawa: 'Dandys',
        ekwipunek: <String>['Nóż carskiego k6', '', '', ''],
        ekwipunekNotes: 'różne leki uspokajające',
        notatki: 'notatka',
        stany: <Stan>{Stan.zmeczenie, Stan.poruszenie},
        uslugi: <Usluga>[
          Usluga(
            id: 'u1',
            nazwa: 'Koń',
            koszt: 1,
            okres: OkresUslugi.tydzien,
          ),
        ],
        romanse: <Romans>[
          Romans(id: 'r1', obiekt: 'Anna', uczucieBG: Uczucie.zauroczenie),
        ],
      );
      final back = Character.fromJson(c.toJson());
      expect(back.id, c.id);
      expect(back.name, c.name);
      expect(back.cialo, c.cialo);
      expect(back.rozum, c.rozum);
      expect(back.wola, c.wola);
      expect(back.fama, c.fama);
      expect(back.ochr, c.ochr);
      expect(back.ochrMax, c.ochrMax);
      expect(back.wiarygodnosc, c.wiarygodnosc);
      expect(back.pp, c.pp);
      expect(back.pochodzenie, c.pochodzenie);
      expect(back.postawa, c.postawa);
      expect(back.ekwipunek, c.ekwipunek);
      expect(back.ekwipunekNotes, c.ekwipunekNotes);
      expect(back.notatki, c.notatki);
      expect(back.stany, c.stany);
      expect(back.uslugi.single.nazwa, 'Koń');
      expect(back.romanse.single.obiekt, 'Anna');
    });

    test('zajetaWiarygodnosc sums every service cost', () {
      const c = Character(
        id: 'c1',
        name: 'Test',
        uslugi: <Usluga>[
          Usluga(id: 'u1', nazwa: 'A', koszt: 1, okres: OkresUslugi.tydzien),
          Usluga(id: 'u2', nazwa: 'B', koszt: 4, okres: OkresUslugi.stala),
        ],
      );
      expect(c.zajetaWiarygodnosc, 5);
    });

    test('zajetaWiarygodnosc is zero with no services', () {
      const c = Character(id: 'c1', name: 'Test');
      expect(c.zajetaWiarygodnosc, 0);
    });

    test('copyWith replaces every field and keeps the id', () {
      const c = Character(id: 'c1', name: 'A');
      final full = c.copyWith(
        name: 'B',
        cialo: 1,
        rozum: 2,
        wola: 3,
        fama: 4,
        ochr: 5,
        ochrMax: 6,
        wiarygodnosc: 7,
        pp: 8,
        pochodzenie: 'P',
        postawa: 'S',
        ekwipunek: <String>['x', '', '', ''],
        ekwipunekNotes: 'notes',
        notatki: 'n',
        stany: <Stan>{Stan.rozkojarzenie},
        uslugi: const <Usluga>[],
        romanse: const <Romans>[],
      );
      expect(full.id, c.id);
      expect(full.name, 'B');
      expect(full.cialo, 1);
      expect(full.rozum, 2);
      expect(full.wola, 3);
      expect(full.fama, 4);
      expect(full.ochr, 5);
      expect(full.ochrMax, 6);
      expect(full.wiarygodnosc, 7);
      expect(full.pp, 8);
      expect(full.pochodzenie, 'P');
      expect(full.postawa, 'S');
      expect(full.ekwipunek, <String>['x', '', '', '']);
      expect(full.ekwipunekNotes, 'notes');
      expect(full.notatki, 'n');
      expect(full.stany, <Stan>{Stan.rozkojarzenie});

      final untouched = c.copyWith();
      expect(untouched.name, c.name);
      expect(untouched.cialo, c.cialo);
    });
  });

  group('Wersja and CharacterRecord', () {
    test('Wersja toJson/fromJson roundtrip', () {
      final w = Wersja(
        czas: DateTime(2026, 8, 3, 12, 30),
        typ: ChangeType.liczba,
        args: const <String, String>{
          'pole': 'cialo',
          'stare': '10',
          'nowe': '11',
        },
        snapshot: const Character(id: 'c1', name: 'A'),
      );
      final back = Wersja.fromJson(w.toJson());
      expect(back.czas, w.czas);
      expect(back.typ, w.typ);
      expect(back.args, w.args);
      expect(back.snapshot.id, w.snapshot.id);
    });

    test('CharacterRecord getters and roundtrip', () {
      final w0 = Wersja(
        czas: DateTime(2026, 8, 3),
        typ: ChangeType.utworzono,
        args: const <String, String>{},
        snapshot: const Character(id: 'c1', name: 'A'),
      );
      final w1 = Wersja(
        czas: DateTime(2026, 8, 3, 1),
        typ: ChangeType.liczba,
        args: const <String, String>{
          'pole': 'cialo',
          'stare': '10',
          'nowe': '11',
        },
        snapshot: const Character(id: 'c1', name: 'A', cialo: 11),
      );
      final r = CharacterRecord(wersje: <Wersja>[w0, w1], kursor: 1);
      expect(r.current.cialo, 11);
      expect(r.id, 'c1');
      expect(r.canUndo, isTrue);
      expect(r.canRedo, isFalse);

      final atStart = CharacterRecord(wersje: <Wersja>[w0, w1], kursor: 0);
      expect(atStart.canUndo, isFalse);
      expect(atStart.canRedo, isTrue);

      final back = CharacterRecord.fromJson(r.toJson());
      expect(back.kursor, r.kursor);
      expect(back.wersje.length, r.wersje.length);
      expect(back.current.cialo, 11);
    });
  });

  group('labels', () {
    test('intFieldLabel covers every field', () {
      const expected = <IntField, String>{
        IntField.cialo: 'Ciało',
        IntField.rozum: 'Rozum',
        IntField.wola: 'Wola',
        IntField.fama: 'Fama',
        IntField.ochr: 'OCHR',
        IntField.ochrMax: 'OCHR maks.',
        IntField.wiarygodnosc: 'Wiarygodność',
        IntField.pp: 'PP',
      };
      for (final e in expected.entries) {
        expect(intFieldLabel(e.key), e.value);
      }
    });

    test('stringFieldLabel covers every field', () {
      expect(stringFieldLabel(StringField.name), kImie);
      expect(stringFieldLabel(StringField.pochodzenie), kPochodzenie);
      expect(stringFieldLabel(StringField.postawa), kPostawa);
      expect(
        stringFieldLabel(StringField.ekwipunekNotes),
        '$kSekcjaEkwipunek — $kPozaSlotami',
      );
      expect(stringFieldLabel(StringField.notatki), kSekcjaNotatki);
    });

    test('stanLabel covers every Stan', () {
      expect(stanLabel(Stan.zmeczenie), 'Zmęczenie (Ciało)');
      expect(stanLabel(Stan.rozkojarzenie), 'Rozkojarzenie (Rozum)');
      expect(stanLabel(Stan.poruszenie), 'Poruszenie (Wola)');
    });

    test('okresLabel covers every period', () {
      expect(okresLabel(OkresUslugi.wachta), 'wachta');
      expect(okresLabel(OkresUslugi.dzien), 'dzień');
      expect(okresLabel(OkresUslugi.tydzien), 'tydzień');
      expect(okresLabel(OkresUslugi.stala), 'stała');
    });

    test('uczucieLabel covers every level with its die', () {
      expect(uczucieLabel(Uczucie.zainteresowanie), 'Zainteresowanie (k10)');
      expect(uczucieLabel(Uczucie.zauroczenie), 'Zauroczenie (k8)');
      expect(uczucieLabel(Uczucie.zakochanie), 'Zakochanie (k6)');
      expect(uczucieLabel(Uczucie.obsesja), 'Obsesja (k4)');
    });

    test('Uczucie.kosc matches the starter dice', () {
      expect(Uczucie.zainteresowanie.kosc, 10);
      expect(Uczucie.zauroczenie.kosc, 8);
      expect(Uczucie.zakochanie.kosc, 6);
      expect(Uczucie.obsesja.kosc, 4);
    });

    test('uczucieObiektuLabel covers every level', () {
      expect(uczucieObiektuLabel(UczucieObiektu.obojetny), 'Obojętny');
      expect(
        uczucieObiektuLabel(UczucieObiektu.zainteresowanie),
        'Zainteresowanie',
      );
      expect(uczucieObiektuLabel(UczucieObiektu.zauroczenie), 'Zauroczenie');
      expect(uczucieObiektuLabel(UczucieObiektu.zakochanie), 'Zakochanie');
      expect(uczucieObiektuLabel(UczucieObiektu.obsesja), 'Obsesja');
    });

    test('formatCzas pads single digits to two columns', () {
      expect(formatCzas(DateTime(2026, 1, 2, 3, 4)), '2026-01-02 03:04');
      expect(formatCzas(DateTime(2026, 12, 31, 23, 59)), '2026-12-31 23:59');
    });
  });
}
