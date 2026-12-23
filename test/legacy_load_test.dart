import 'dart:convert';

import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:flutter_test/flutter_test.dart';

import 'legacy_load_helpers.dart';

/// One character snapshot in the pre-weapons schema: `ekwipunek` is a list
/// of bare strings and there is no `pochodzenieId` / `postawaId`.
Map<String, Object?> _legacySnapshot({
  required String name,
  required int pp,
  required List<String> ekwipunek,
}) => <String, Object?>{
  'id': 'bogumil',
  'name': name,
  'cialo': 6,
  'rozum': 5,
  'wola': 5,
  'fama': 0,
  'ochr': 2,
  'ochrMax': 2,
  'wiarygodnosc': 4,
  'pp': pp,
  'pochodzenie': 'Lekarz',
  'postawa': 'Dandys',
  'ekwipunek': ekwipunek,
  'ekwipunekNotes': 'różne leki uspokajające',
  'notatki': 'nóż carskiego k6',
  'stany': <String>['zmeczenie'],
  'uslugi': <Object?>[
    <String, Object?>{
      'id': 'kon',
      'nazwa': 'Koń BENZ',
      'koszt': 1,
      'okres': 'tydzien',
    },
  ],
  'romanse': <Object?>[
    <String, Object?>{
      'id': 'm',
      'obiekt': 'Mercedes',
      'uczucieBG': 'zakochanie',
      'uczucieObiektu': 'zauroczenie',
    },
  ],
};

/// A real multi-version log — every [Wersja] carries a full snapshot, so an
/// old save holds one legacy `ekwipunek` array *per history entry*, not one
/// per character.
String _legacyStore() => jsonEncode(<String, Object?>{
  'version': 1,
  'characters': <Object?>[
    <String, Object?>{
      'kursor': 2,
      'wersje': <Object?>[
        <String, Object?>{
          'czas': '2026-01-01T10:00:00.000',
          'typ': 'utworzono',
          'args': <String, Object?>{},
          'snapshot': _legacySnapshot(
            name: 'Bogumił',
            pp: 0,
            ekwipunek: <String>['', '', '', ''],
          ),
        },
        <String, Object?>{
          'czas': '2026-01-01T10:01:00.000',
          'typ': 'ekwipunekSlot',
          'args': <String, Object?>{'slot': '1', 'nowe': 'nóż carskiego'},
          'snapshot': _legacySnapshot(
            name: 'Bogumił',
            pp: 0,
            ekwipunek: <String>['nóż carskiego', '', '', ''],
          ),
        },
        <String, Object?>{
          'czas': '2026-01-01T10:02:00.000',
          'typ': 'liczba',
          'args': <String, Object?>{'pole': 'pp', 'stare': '0', 'nowe': '3'},
          'snapshot': _legacySnapshot(
            name: 'Bogumił',
            pp: 3,
            ekwipunek: <String>['nóż carskiego', '', '', ''],
          ),
        },
      ],
    },
  ],
});

void main() {
  group('pre-weapons save file', () {
    test('survives loading with every version intact', () async {
      final state = await loadFrom(_legacyStore());

      expect(state.records, hasLength(1), reason: 'the store was wiped');
      final r = state.records.single;
      expect(r.wersje, hasLength(3));
      expect(r.kursor, 2);
      expect(r.canUndo, isTrue);
      expect(r.canRedo, isFalse);
    });

    test('turns bare-string slots into weapon-capable slots', () async {
      final state = await loadFrom(_legacyStore());
      final c = state.records.single.current;

      expect(c.ekwipunek, hasLength(Character.slotyEkwipunku));
      expect(c.ekwipunek[0].nazwa, 'nóż carskiego');
      expect(c.ekwipunek[0].kosc, isNull, reason: 'no die was recorded yet');
      expect(c.ekwipunek[0].palna, isFalse);
      expect(c.ekwipunek[3].pusty, isTrue);
    });

    test('keeps every other field and the older snapshots', () async {
      final state = await loadFrom(_legacyStore());
      final r = state.records.single;

      expect(r.current.name, 'Bogumił');
      expect(r.current.pp, 3);
      expect(r.current.pochodzenie, 'Lekarz');
      expect(r.current.pochodzenieId, isNull);
      expect(r.current.stany, <Stan>{Stan.zmeczenie});
      expect(r.current.uslugi.single.nazwa, 'Koń BENZ');
      expect(r.current.romanse.single.uczucieBG, Uczucie.zakochanie);
      // The first snapshot is a legacy one too, and undo must reach it.
      expect(r.wersje.first.snapshot.pp, 0);
      expect(r.wersje.first.snapshot.ekwipunek[0].pusty, isTrue);
    });

    test('undo still walks back through the legacy log', () async {
      final state = await loadFrom(_legacyStore());
      final id = state.records.single.id;

      await state.undo(id);
      expect(state.characterOf(id).pp, 0);
      expect(state.characterOf(id).ekwipunek[0].nazwa, 'nóż carskiego');
      await state.undo(id);
      expect(state.characterOf(id).ekwipunek[0].pusty, isTrue);
      expect(state.recordOf(id).canUndo, isFalse);
    });

    test('has no last character, so the app opens on the list', () async {
      final state = await loadFrom(_legacyStore());
      expect(state.lastCharacterId, isNull);
    });
  });

  group('saves from before level, several Postawy and armour', () {
    Character load(Map<String, Object?> extra) =>
        Character.fromJson(<String, Object?>{
          ..._legacySnapshot(name: 'B', pp: 0, ekwipunek: <String>['Kirys']),
          ...extra,
        });

    test('level is 1 and nothing is armour', () {
      final c = load(const <String, Object?>{});
      expect(c.poziom, 1);
      expect(c.ekwipunek.first.nazwa, 'Kirys');
      expect(c.ekwipunek.first.pancerz, 0);
      expect(c.postawyId, isEmpty);
      expect(c.postawa, 'Dandys');
    });

    test('the one chosen Postawa becomes the first of several', () {
      // The free text was hidden behind a chosen entry; it stays hidden.
      final c = load(const <String, Object?>{'postawaId': 'medium'});
      expect(c.postawyId, {PostawaId.medium});
      expect(c.postawa, isEmpty);
    });

    test('the new fields survive a round trip', () {
      final c = load(const <String, Object?>{}).copyWith(
        poziom: 4,
        postawa: 'Ponury',
        postawyId: const <PostawaId>{PostawaId.dandys, PostawaId.medium},
        ekwipunek: const <EkwipunekSlot>[
          EkwipunekSlot(nazwa: 'Kirys', pancerz: 2),
        ],
      );
      final z = Character.fromJson(
        jsonDecode(jsonEncode(c.toJson())) as Map<String, Object?>,
      );
      expect(z.poziom, 4);
      expect(z.postawa, 'Ponury');
      expect(z.postawyId, c.postawyId);
      expect(z.ekwipunek.first, c.ekwipunek.first);
    });
  });
}
