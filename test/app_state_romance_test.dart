import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_state_helpers.dart';
import 'support.dart';

void main() {
  late AppState state;
  late String id;

  setUp(() async {
    final (s, i) = await freshState();
    state = s;
    id = i;
  });

  group('usługi', () {
    test('addUsluga appends a service', () async {
      await state.addUsluga(id, 'Koń', 1, OkresUslugi.tydzien);
      final u = state.characterOf(id).uslugi.single;
      expect(u.nazwa, 'Koń');
      expect(u.koszt, 1);
      expect(u.okres, OkresUslugi.tydzien);
    });

    test('removeUsluga removes by id', () async {
      await state.addUsluga(id, 'Koń', 1, OkresUslugi.tydzien);
      final uid = state.characterOf(id).uslugi.single.id;
      await state.removeUsluga(id, uid);
      expect(state.characterOf(id).uslugi, isEmpty);
      expect(state.recordOf(id).wersje.last.args['nazwa'], 'Koń');
    });

    test('testWiarygodnosci rolls koszt d6 and loses points on 1-2', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[0, 1, 5]));
      await s.adjustInt(i, IntField.wiarygodnosc, 100);
      await s.addUsluga(i, 'Koń', 3, OkresUslugi.tydzien);
      final uid = s.characterOf(i).uslugi.single.id;

      final result = await s.testWiarygodnosci(i, uid);
      expect(result.rzuty, <int>[1, 2, 6]);
      expect(result.straty, 2);
      expect(s.characterOf(i).wiarygodnosc, 10);
      final w = s.recordOf(i).wersje.last;
      expect(w.typ, ChangeType.testWiarygodnosci);
      expect(w.args['rzuty'], '1 2 6');
      expect(w.args['straty'], '2');
    });

    test('testWiarygodnosci clamps Wiarygodność at zero', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[0, 0]));
      await s.addUsluga(i, 'Koń', 2, OkresUslugi.tydzien);
      final uid = s.characterOf(i).uslugi.single.id;

      final result = await s.testWiarygodnosci(i, uid);
      expect(result.straty, 2);
      expect(s.characterOf(i).wiarygodnosc, 0);
    });
  });

  group('romanse', () {
    test('addRomans starts at Obojętny', () async {
      await state.addRomans(id, 'Anna', Uczucie.zauroczenie);
      final r = state.characterOf(id).romanse.single;
      expect(r.obiekt, 'Anna');
      expect(r.uczucieBG, Uczucie.zauroczenie);
      expect(r.uczucieObiektu, UczucieObiektu.obojetny);
    });

    test('removeRomans removes by id', () async {
      await state.addRomans(id, 'Anna', Uczucie.zauroczenie);
      final rid = state.characterOf(id).romanse.single.id;
      await state.removeRomans(id, rid);
      expect(state.characterOf(id).romanse, isEmpty);
      expect(state.recordOf(id).wersje.last.args['obiekt'], 'Anna');
    });

    test('adjustUczucieObiektu steps within bounds', () async {
      await state.addRomans(id, 'Anna', Uczucie.zauroczenie);
      final rid = state.characterOf(id).romanse.single.id;

      await state.adjustUczucieObiektu(id, rid, 1);
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.zainteresowanie,
      );

      await state.adjustUczucieObiektu(id, rid, -1);
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.obojetny,
      );
    });

    test('adjustUczucieObiektu clamps at both ends and no-ops there', () async {
      await state.addRomans(id, 'Anna', Uczucie.zauroczenie);
      final rid = state.characterOf(id).romanse.single.id;

      final before = state.recordOf(id).wersje.length;
      await state.adjustUczucieObiektu(id, rid, -1);
      expect(state.recordOf(id).wersje.length, before);

      for (var n = 0; n < UczucieObiektu.values.length; n++) {
        await state.adjustUczucieObiektu(id, rid, 1);
      }
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.obsesja,
      );
      final atMax = state.recordOf(id).wersje.length;
      await state.adjustUczucieObiektu(id, rid, 1);
      expect(state.recordOf(id).wersje.length, atMax);
    });
  });
}
