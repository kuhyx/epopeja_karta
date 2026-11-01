import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
