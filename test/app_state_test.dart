import 'dart:io';

import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/store/file_store.dart';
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
      final fresh = AppState(store: FileStore(dir));
      await fresh.load();
      expect(fresh.records, isEmpty);
    });

    test('a corrupt file yields an empty store instead of throwing', () async {
      final dir = Directory.systemTemp.createTempSync('epopeja_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/characters.json').writeAsStringSync('{not valid');
      final fresh = AppState(store: FileStore(dir));
      await fresh.load();
      expect(fresh.records, isEmpty);
    });

    test('a second AppState on the same directory sees saved data', () async {
      final dir = Directory.systemTemp.createTempSync('epopeja_test_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final first = AppState(
        store: FileStore(dir),
        clock: tickingClock(DateTime(2026, 8, 3, 12)),
      );
      final c = await first.addCharacter('Bogumił');
      await first.adjustInt(c.id, IntField.cialo, 2);

      final second = AppState(store: FileStore(dir));
      await second.load();
      expect(second.records, hasLength(1));
      expect(second.characterOf(c.id).name, 'Bogumił');
      expect(second.characterOf(c.id).cialo, 12);
      expect(second.recordOf(c.id).wersje.length, 2);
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
        store: FileStore(dir),
        clock: tickingClock(DateTime(2026, 8, 3)),
      );
      await first.load();
      final c = await first.addCharacter(nazwa);
      await first.setText(c.id, StringField.pochodzenie, wszystkie);

      final second = AppState(store: FileStore(dir));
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
          store: FileStore(dir),
          clock: tickingClock(DateTime(2026, 8, 3)),
        );
        await first.load();
        final c = await first.addCharacter('Test');
        await first.setText(c.id, StringField.name, nazwa);

        final second = AppState(store: FileStore(dir));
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
