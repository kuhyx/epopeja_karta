import 'dart:convert';
import 'dart:io';

import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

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

Future<AppState> _loadFrom(String json) async {
  final dir = Directory.systemTemp.createTempSync('epopeja_legacy');
  addTearDown(() => dir.deleteSync(recursive: true));
  File('${dir.path}/characters.json').writeAsStringSync(json);
  final state = AppState(dir: dir);
  await state.load();
  return state;
}

void main() {
  group('pre-weapons save file', () {
    test('survives loading with every version intact', () async {
      final state = await _loadFrom(_legacyStore());

      expect(state.records, hasLength(1), reason: 'the store was wiped');
      final r = state.records.single;
      expect(r.wersje, hasLength(3));
      expect(r.kursor, 2);
      expect(r.canUndo, isTrue);
      expect(r.canRedo, isFalse);
    });

    test('turns bare-string slots into weapon-capable slots', () async {
      final state = await _loadFrom(_legacyStore());
      final c = state.records.single.current;

      expect(c.ekwipunek, hasLength(Character.slotyEkwipunku));
      expect(c.ekwipunek[0].nazwa, 'nóż carskiego');
      expect(c.ekwipunek[0].kosc, isNull, reason: 'no die was recorded yet');
      expect(c.ekwipunek[0].palna, isFalse);
      expect(c.ekwipunek[3].pusty, isTrue);
    });

    test('keeps every other field and the older snapshots', () async {
      final state = await _loadFrom(_legacyStore());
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
      final state = await _loadFrom(_legacyStore());
      final id = state.records.single.id;

      await state.undo(id);
      expect(state.characterOf(id).pp, 0);
      expect(state.characterOf(id).ekwipunek[0].nazwa, 'nóż carskiego');
      await state.undo(id);
      expect(state.characterOf(id).ekwipunek[0].pusty, isTrue);
      expect(state.recordOf(id).canUndo, isFalse);
    });

    test('has no last character, so the app opens on the list', () async {
      final state = await _loadFrom(_legacyStore());
      expect(state.lastCharacterId, isNull);
    });
  });

  group('damaged or future save file', () {
    test('an unknown ChangeType degrades to nieznana', () async {
      final state = await _loadFrom(
        jsonEncode(<String, Object?>{
          'characters': <Object?>[
            <String, Object?>{
              'kursor': 0,
              'wersje': <Object?>[
                <String, Object?>{
                  'czas': '2026-01-01T10:00:00.000',
                  'typ': 'zaklecieZWersji9',
                  'args': <String, Object?>{},
                  'snapshot': <String, Object?>{'id': 'x', 'name': 'X'},
                },
              ],
            },
          ],
        }),
      );
      expect(state.records.single.wersje.single.typ, ChangeType.nieznana);
      expect(state.records.single.current.name, 'X');
    });

    test('missing fields fall back to sheet defaults', () async {
      final state = await _loadFrom(
        jsonEncode(<String, Object?>{
          'characters': <Object?>[
            <String, Object?>{
              'wersje': <Object?>[
                <String, Object?>{
                  'typ': 'utworzono',
                  'snapshot': <String, Object?>{},
                },
              ],
            },
          ],
        }),
      );
      final c = state.records.single.current;
      expect(c.cialo, 10);
      expect(c.ochrMax, 1);
      expect(c.ekwipunek, hasLength(Character.slotyEkwipunku));
      expect(c.uslugi, isEmpty);
    });

    test('an empty version list degrades to a blank character', () async {
      final state = await _loadFrom(
        jsonEncode(<String, Object?>{
          'characters': <Object?>[
            <String, Object?>{'wersje': <Object?>[], 'kursor': 7},
          ],
        }),
      );
      final r = state.records.single;
      expect(r.wersje, hasLength(1));
      expect(r.kursor, 0);
      expect(r.current.name, isEmpty);
    });

    test('an unknown enum name in a field falls back', () async {
      final state = await _loadFrom(
        jsonEncode(<String, Object?>{
          'characters': <Object?>[
            <String, Object?>{
              'wersje': <Object?>[
                <String, Object?>{
                  'typ': 'utworzono',
                  'snapshot': <String, Object?>{
                    'id': 'x',
                    'stany': <String>['zmeczenie', 'zaraza'],
                    'pochodzenieId': 'nieistniejace',
                    'ekwipunek': <Object?>[
                      <String, Object?>{'nazwa': 'strzelba', 'kosc': 'k99'},
                      42,
                    ],
                    'uslugi': <Object?>[
                      <String, Object?>{'nazwa': 'Koń', 'okres': 'era'},
                    ],
                    'romanse': <Object?>[
                      <String, Object?>{'obiekt': 'M', 'uczucieBG': '???'},
                    ],
                  },
                },
              ],
            },
          ],
        }),
      );
      final c = state.records.single.current;
      expect(c.stany, <Stan>{Stan.zmeczenie});
      expect(c.pochodzenieId, isNull);
      expect(c.ekwipunek[0].nazwa, 'strzelba');
      expect(c.ekwipunek[0].kosc, isNull);
      expect(c.ekwipunek[1].pusty, isTrue);
      expect(c.uslugi.single.okres, OkresUslugi.tydzien);
      expect(c.romanse.single.uczucieBG, Uczucie.zainteresowanie);
    });

    test('a corrupt file still yields an empty store', () async {
      final state = await _loadFrom('{not json');
      expect(state.records, isEmpty);
      expect(state.lastCharacterId, isNull);
    });
  });
}
