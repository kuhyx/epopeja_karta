import 'dart:convert';

import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:flutter_test/flutter_test.dart';

import 'legacy_load_helpers.dart';

void main() {
  group('damaged or future save file', () {
    test('an unknown ChangeType degrades to nieznana', () async {
      final state = await loadFrom(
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
      final state = await loadFrom(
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
      final state = await loadFrom(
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
      final state = await loadFrom(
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
      final state = await loadFrom('{not json');
      expect(state.records, isEmpty);
      expect(state.lastCharacterId, isNull);
    });
  });
}
