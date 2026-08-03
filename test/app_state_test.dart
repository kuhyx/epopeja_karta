import 'dart:io';
import 'dart:math';

import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Creates a fresh [AppState] in a scratch directory with one character
/// named [name] already added, returning the state and the character id.
/// The scratch directory is removed automatically after the test.
Future<(AppState, String)> freshState({
  String name = 'Test',
  Random? random,
}) async {
  final dir = Directory.systemTemp.createTempSync('epopeja_test_');
  addTearDown(() => dir.deleteSync(recursive: true));
  final state = AppState(
    dir: dir,
    random: random,
    clock: tickingClock(DateTime(2026, 8, 3, 12)),
  );
  final c = await state.addCharacter(name);
  return (state, c.id);
}

/// Unit tests for [AppState]: persistence, every field mutation and its
/// clamping/no-op behaviour, services, romances and undo/redo/restore.
void main() {
  late AppState state;
  late String id;

  setUp(() async {
    final (s, i) = await freshState();
    state = s;
    id = i;
  });

  test('mutations notify listeners', () async {
    var notified = 0;
    state.addListener(() => notified++);
    await state.adjustInt(id, IntField.cialo, 1);
    expect(notified, 1);
  });

  group('addCharacter / deleteCharacter', () {
    test('addCharacter uses sheet defaults and grows the record list', () {
      expect(state.records, hasLength(1));
      final c = state.characterOf(id);
      expect(c.name, 'Test');
      expect(c.cialo, 10);
      expect(c.rozum, 10);
      expect(c.wola, 10);
      expect(state.recordOf(id).wersje.single.typ, ChangeType.utworzono);
    });

    test('deleteCharacter removes the record', () async {
      await state.deleteCharacter(id);
      expect(state.records, isEmpty);
    });
  });

  group('load', () {
    test('a missing file yields an empty store', () async {
      final dir = Directory.systemTemp.createTempSync('epopeja_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final fresh = AppState(dir: dir);
      await fresh.load();
      expect(fresh.records, isEmpty);
    });

    test('a corrupt file yields an empty store instead of throwing', () async {
      final dir = Directory.systemTemp.createTempSync('epopeja_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/characters.json').writeAsStringSync('{not valid');
      final fresh = AppState(dir: dir);
      await fresh.load();
      expect(fresh.records, isEmpty);
    });

    test('a second AppState on the same directory sees saved data', () async {
      final dir = Directory.systemTemp.createTempSync('epopeja_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final first = AppState(
        dir: dir,
        clock: tickingClock(DateTime(2026, 8, 3, 12)),
      );
      final c = await first.addCharacter('Bogumił');
      await first.adjustInt(c.id, IntField.cialo, 2);

      final second = AppState(dir: dir);
      await second.load();
      expect(second.records, hasLength(1));
      expect(second.characterOf(c.id).name, 'Bogumił');
      expect(second.characterOf(c.id).cialo, 12);
      expect(second.recordOf(c.id).wersje.length, 2);
    });
  });

  group('adjustInt', () {
    test('cialo clamps to 0..20', () async {
      await state.adjustInt(id, IntField.cialo, -100);
      expect(state.characterOf(id).cialo, 0);
      await state.adjustInt(id, IntField.cialo, 100);
      expect(state.characterOf(id).cialo, 20);
    });

    test('rozum clamps to 0..20', () async {
      await state.adjustInt(id, IntField.rozum, -100);
      expect(state.characterOf(id).rozum, 0);
      await state.adjustInt(id, IntField.rozum, 100);
      expect(state.characterOf(id).rozum, 20);
    });

    test('wola clamps to 0..20', () async {
      await state.adjustInt(id, IntField.wola, -100);
      expect(state.characterOf(id).wola, 0);
      await state.adjustInt(id, IntField.wola, 100);
      expect(state.characterOf(id).wola, 20);
    });

    test('fama clamps to 0..99', () async {
      await state.adjustInt(id, IntField.fama, -100);
      expect(state.characterOf(id).fama, 0);
      await state.adjustInt(id, IntField.fama, 200);
      expect(state.characterOf(id).fama, 99);
    });

    test('ochr clamps to 0..ochrMax', () async {
      await state.adjustInt(id, IntField.ochr, 100);
      expect(state.characterOf(id).ochr, 1);
      await state.adjustInt(id, IntField.ochr, -100);
      expect(state.characterOf(id).ochr, 0);
    });

    test('ochrMax clamps to 0..99 and drags ochr down when lowered', () async {
      await state.adjustInt(id, IntField.ochrMax, 4);
      await state.adjustInt(id, IntField.ochr, 4);
      expect(state.characterOf(id).ochr, 5);

      await state.adjustInt(id, IntField.ochrMax, -3);
      expect(state.characterOf(id).ochrMax, 2);
      expect(state.characterOf(id).ochr, 2);

      await state.adjustInt(id, IntField.ochrMax, 500);
      expect(state.characterOf(id).ochrMax, 99);
    });

    test('wiarygodnosc clamps to 0..12', () async {
      await state.adjustInt(id, IntField.wiarygodnosc, 100);
      expect(state.characterOf(id).wiarygodnosc, 12);
      await state.adjustInt(id, IntField.wiarygodnosc, -100);
      expect(state.characterOf(id).wiarygodnosc, 0);
    });

    test('pp clamps to 0..6', () async {
      await state.adjustInt(id, IntField.pp, 100);
      expect(state.characterOf(id).pp, 6);
      await state.adjustInt(id, IntField.pp, -100);
      expect(state.characterOf(id).pp, 0);
    });

    test('is a no-op when the value does not change', () async {
      final before = state.recordOf(id).wersje.length;
      await state.adjustInt(id, IntField.cialo, 0);
      expect(state.recordOf(id).wersje.length, before);
    });

    test('records old and new values in the history entry', () async {
      await state.adjustInt(id, IntField.cialo, 2);
      final w = state.recordOf(id).wersje.last;
      expect(w.typ, ChangeType.liczba);
      expect(w.args['pole'], 'cialo');
      expect(w.args['stare'], '10');
      expect(w.args['nowe'], '12');
    });
  });

  group('setText', () {
    test('updates every field', () async {
      await state.setText(id, StringField.name, 'Nowe Imię');
      expect(state.characterOf(id).name, 'Nowe Imię');
      expect(state.recordOf(id).wersje.last.args['pole'], 'name');

      await state.setText(id, StringField.pochodzenie, 'Lekarz');
      expect(state.characterOf(id).pochodzenie, 'Lekarz');

      await state.setText(id, StringField.postawa, 'Dandys');
      expect(state.characterOf(id).postawa, 'Dandys');

      await state.setText(id, StringField.ekwipunekNotes, 'drobiazgi');
      expect(state.characterOf(id).ekwipunekNotes, 'drobiazgi');

      await state.setText(id, StringField.notatki, 'notatka');
      expect(state.characterOf(id).notatki, 'notatka');
    });

    test('is a no-op when the value is unchanged', () async {
      final before = state.recordOf(id).wersje.length;
      await state.setText(id, StringField.name, 'Test');
      expect(state.recordOf(id).wersje.length, before);
    });
  });

  group('setEkwipunekSlot', () {
    test('sets a slot and records the change', () async {
      await state.setEkwipunekSlot(id, 0, 'Nóż');
      expect(state.characterOf(id).ekwipunek[0].nazwa, 'Nóż');
      final w = state.recordOf(id).wersje.last;
      expect(w.args['slot'], '1');
      expect(w.args['nowe'], 'Nóż');
    });

    test('is a no-op when the value is unchanged', () async {
      final before = state.recordOf(id).wersje.length;
      await state.setEkwipunekSlot(id, 0, '');
      expect(state.recordOf(id).wersje.length, before);
    });
  });

  group('toggleStan', () {
    test('toggles every Stan on and off', () async {
      for (final s in Stan.values) {
        await state.toggleStan(id, s);
        expect(state.characterOf(id).stany.contains(s), isTrue);
        expect(state.recordOf(id).wersje.last.args['wlaczony'], 'true');

        await state.toggleStan(id, s);
        expect(state.characterOf(id).stany.contains(s), isFalse);
        expect(state.recordOf(id).wersje.last.args['wlaczony'], 'false');
      }
    });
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
      final (s, i) = await freshState(
        random: SeqRandom(<int>[0, 1, 5]),
      );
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

  group('undo / redo / restore', () {
    test('undo and redo move the cursor', () async {
      await state.adjustInt(id, IntField.cialo, 1);
      await state.adjustInt(id, IntField.cialo, 1);
      expect(state.characterOf(id).cialo, 12);

      await state.undo(id);
      expect(state.characterOf(id).cialo, 11);
      expect(state.recordOf(id).canUndo, isTrue);
      expect(state.recordOf(id).canRedo, isTrue);

      await state.undo(id);
      expect(state.characterOf(id).cialo, 10);
      expect(state.recordOf(id).canUndo, isFalse);

      await state.redo(id);
      expect(state.characterOf(id).cialo, 11);
      await state.redo(id);
      expect(state.characterOf(id).cialo, 12);
      expect(state.recordOf(id).canRedo, isFalse);
    });

    test('undo at the start and redo at the end are no-ops', () async {
      final wersjeBefore = state.recordOf(id).wersje.length;
      final kursorBefore = state.recordOf(id).kursor;

      await state.undo(id);
      expect(state.recordOf(id).kursor, kursorBefore);
      await state.redo(id);
      expect(state.recordOf(id).kursor, kursorBefore);
      expect(state.recordOf(id).wersje.length, wersjeBefore);
    });

    test('a new edit after undo truncates the redo tail', () async {
      await state.adjustInt(id, IntField.cialo, 1);
      await state.adjustInt(id, IntField.cialo, 1);
      await state.undo(id);
      expect(state.recordOf(id).canRedo, isTrue);

      await state.adjustInt(id, IntField.rozum, 1);
      expect(state.recordOf(id).canRedo, isFalse);
      expect(state.characterOf(id).cialo, 11);
      expect(state.characterOf(id).rozum, 11);
      expect(state.recordOf(id).wersje.length, 3);
    });

    test('restore appends a version instead of rewriting history', () async {
      await state.adjustInt(id, IntField.cialo, 1);
      await state.adjustInt(id, IntField.cialo, 1);
      final lengthBefore = state.recordOf(id).wersje.length;

      await state.restore(id, 0);
      expect(state.characterOf(id).cialo, 10);
      expect(state.recordOf(id).wersje.length, lengthBefore + 1);
      expect(state.recordOf(id).wersje[0].snapshot.cialo, 10);
      expect(state.recordOf(id).wersje[1].snapshot.cialo, 11);
      expect(state.recordOf(id).wersje.last.typ, ChangeType.przywrocono);
    });

    test('restoring a version beyond the cursor works', () async {
      await state.adjustInt(id, IntField.cialo, 1);
      await state.adjustInt(id, IntField.cialo, 1);
      await state.undo(id);

      await state.restore(id, 2);
      expect(state.characterOf(id).cialo, 12);
    });
  });

  group('polskie znaki', () {
    // Every name in this game has diacritics in it, so the whole
    // TextField -> AppState -> JSON -> disk -> reload path has to be
    // byte-exact. `writeAsStringSync`/`readAsStringSync` default to UTF-8 and
    // `jsonEncode` escapes non-ASCII, so this is really a check that nothing
    // downstream re-encodes as Latin-1 and silently eats the ogonki.
    const nazwa = 'Bogumił Mercedes';
    const wszystkie = 'ąćęłńóśźż ĄĆĘŁŃÓŚŹŻ';

    test('survive a save/reload round trip on disk', () async {
      final dir = Directory.systemTemp.createTempSync('epopeja_pl_');
      addTearDown(() => dir.deleteSync(recursive: true));

      final first = AppState(
        dir: dir,
        clock: tickingClock(DateTime(2026, 8, 3)),
      );
      await first.load();
      final c = await first.addCharacter(nazwa);
      await first.setText(c.id, StringField.pochodzenie, wszystkie);

      final second = AppState(dir: dir);
      await second.load();
      final reloaded = second.characterOf(c.id);
      expect(reloaded.name, nazwa);
      expect(reloaded.pochodzenie, wszystkie);
      // Not just equal — the same code points, so a normalisation change
      // (precomposed vs combining) would fail here too.
      expect(reloaded.name.codeUnits, nazwa.codeUnits);
    });

    test(
      'survive in the history log, not only in the live character',
      () async {
        final dir = Directory.systemTemp.createTempSync('epopeja_pl_hist_');
        addTearDown(() => dir.deleteSync(recursive: true));

        final first = AppState(
          dir: dir,
          clock: tickingClock(DateTime(2026, 8, 3)),
        );
        await first.load();
        final c = await first.addCharacter('Test');
        await first.setText(c.id, StringField.name, nazwa);

        final second = AppState(dir: dir);
        await second.load();
        // A text change records only which field moved (`histText` takes just
        // `pole`); the value itself lives in the snapshot, so that is where
        // the diacritics have to survive.
        final wersje = second.recordOf(c.id).wersje;
        expect(wersje.last.args['pole'], 'name');
        expect(wersje.last.snapshot.name, nazwa);
        expect(wersje.first.snapshot.name, 'Test');
      },
    );
  });
}
