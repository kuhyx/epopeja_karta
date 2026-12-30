import 'package:epopeja_karta/models/character.dart';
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

  group('rollUczucie', () {
    test('the maximum roll grants Jasność Umysłu', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[9]));
      await s.addRomans(i, 'Anna', Uczucie.zainteresowanie);
      final rid = s.characterOf(i).romanse.single.id;

      final result = await s.rollUczucie(i, rid);
      expect(result.wynik, 10);
      expect(result.kosc, 10);
      expect(result.efekt, EfektRzutu.jasnoscUmyslu);
      expect(
        s.characterOf(i).romanse.single.uczucieBG,
        Uczucie.zainteresowanie,
      );
    });

    test('a roll of 1 deepens a non-Obsesja feeling', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[0]));
      await s.addRomans(i, 'Anna', Uczucie.zainteresowanie);
      final rid = s.characterOf(i).romanse.single.id;

      final result = await s.rollUczucie(i, rid);
      expect(result.wynik, 1);
      expect(result.efekt, EfektRzutu.poglebienie);
      expect(s.characterOf(i).romanse.single.uczucieBG, Uczucie.zauroczenie);
    });

    test('a roll of 2 also deepens a non-Obsesja feeling', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[1]));
      await s.addRomans(i, 'Anna', Uczucie.zauroczenie);
      final rid = s.characterOf(i).romanse.single.id;

      final result = await s.rollUczucie(i, rid);
      expect(result.wynik, 2);
      expect(result.efekt, EfektRzutu.poglebienie);
      expect(s.characterOf(i).romanse.single.uczucieBG, Uczucie.zakochanie);
    });

    test('a roll of 1 at Obsesja triggers Frenezja unchanged', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[0]));
      await s.addRomans(i, 'Anna', Uczucie.obsesja);
      final rid = s.characterOf(i).romanse.single.id;

      final result = await s.rollUczucie(i, rid);
      expect(result.wynik, 1);
      expect(result.efekt, EfektRzutu.frenezja);
      expect(s.characterOf(i).romanse.single.uczucieBG, Uczucie.obsesja);
    });

    test('a roll of 2 at Obsesja has no effect', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[1]));
      await s.addRomans(i, 'Anna', Uczucie.obsesja);
      final rid = s.characterOf(i).romanse.single.id;

      final result = await s.rollUczucie(i, rid);
      expect(result.wynik, 2);
      expect(result.efekt, EfektRzutu.brak);
      expect(s.characterOf(i).romanse.single.uczucieBG, Uczucie.obsesja);
    });

    test('a middling roll has no effect', () async {
      final (s, i) = await freshState(random: SeqRandom(<int>[5]));
      await s.addRomans(i, 'Anna', Uczucie.zainteresowanie);
      final rid = s.characterOf(i).romanse.single.id;

      final result = await s.rollUczucie(i, rid);
      expect(result.wynik, 6);
      expect(result.efekt, EfektRzutu.brak);
      expect(
        s.characterOf(i).romanse.single.uczucieBG,
        Uczucie.zainteresowanie,
      );
    });
  });

  group('applyJasnosc', () {
    test('keeping the feeling logs the choice without side effects', () async {
      await state.addRomans(id, 'Anna', Uczucie.zauroczenie);
      final rid = state.characterOf(id).romanse.single.id;
      final ppBefore = state.characterOf(id).pp;

      await state.applyJasnosc(id, rid, oslabienie: false);
      expect(
        state.characterOf(id).romanse.single.uczucieBG,
        Uczucie.zauroczenie,
      );
      expect(state.characterOf(id).pp, ppBefore);
      expect(state.recordOf(id).wersje.last.args['wybor'], 'zachowanie');
    });

    test('weakening above Zainteresowanie steps down and grants PP', () async {
      await state.addRomans(id, 'Anna', Uczucie.zauroczenie);
      final rid = state.characterOf(id).romanse.single.id;

      await state.applyJasnosc(id, rid, oslabienie: true);
      expect(
        state.characterOf(id).romanse.single.uczucieBG,
        Uczucie.zainteresowanie,
      );
      expect(state.characterOf(id).pp, 1);
      expect(state.characterOf(id).romanse, isNotEmpty);
      expect(state.recordOf(id).wersje.last.args['wybor'], 'oslabienie');
    });

    test('weakening from Zainteresowanie ends the romance', () async {
      await state.addRomans(id, 'Anna', Uczucie.zainteresowanie);
      final rid = state.characterOf(id).romanse.single.id;

      await state.applyJasnosc(id, rid, oslabienie: true);
      expect(state.characterOf(id).romanse, isEmpty);
      expect(state.characterOf(id).pp, 1);
      expect(state.recordOf(id).wersje.last.args['wybor'], 'zakonczenie');
    });

    test('PP granted by weakening clamps at the maximum', () async {
      await state.adjustInt(id, IntField.pp, 100);
      await state.addRomans(id, 'Anna', Uczucie.zauroczenie);
      final rid = state.characterOf(id).romanse.single.id;

      await state.applyJasnosc(id, rid, oslabienie: true);
      expect(state.characterOf(id).pp, 6);
    });
  });
}
