import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_state_helpers.dart';

void main() {
  late AppState state;
  late String id;

  setUp(() async {
    final (s, i) = await freshState();
    state = s;
    id = i;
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

  test('poziom starts at 1 and clamps to 1..20', () async {
    expect(state.characterOf(id).poziom, 1);
    await state.adjustInt(id, IntField.poziom, 100);
    expect(state.characterOf(id).poziom, 20);
    await state.adjustInt(id, IntField.poziom, -100);
    expect(state.characterOf(id).poziom, 1);
  });

  test('setPostawy keeps table order and skips a non-change', () async {
    const wybor = <PostawaId>{PostawaId.medium, PostawaId.dandys};
    await state.setPostawy(id, wybor, 'Ponury');
    expect(
      state.characterOf(id).postawyId.toList(),
      kPostawy.where(wybor.contains).toList(),
    );
    expect(state.characterOf(id).postawa, 'Ponury');
    final before = state.recordOf(id).wersje.length;
    await state.setPostawy(id, wybor.toList().reversed.toSet(), 'Ponury');
    expect(state.recordOf(id).wersje.length, before);
  });

  test('setPancerz clamps, records and leaves the weapon die alone', () async {
    await state.setEkwipunekSlot(id, 0, 'Tarcza');
    await state.setBron(id, 0, kosc: KoscBroni.k4, palna: false);
    await state.setPancerz(id, 0, 1);
    expect(state.characterOf(id).ekwipunek[0].pancerz, 1);
    expect(state.characterOf(id).ekwipunek[0].kosc, KoscBroni.k4);
    final w = state.recordOf(id).wersje.last;
    expect(w.typ, ChangeType.pancerzUstawiony);
    expect(w.args, {'slot': '1', 'nazwa': 'Tarcza', 'wartosc': '1'});
    await state.setPancerz(id, 0, 1);
    expect(state.recordOf(id).wersje.last, same(w));
    await state.setPancerz(id, 0, 99);
    expect(
      state.characterOf(id).ekwipunek[0].pancerz,
      EkwipunekSlot.maxPancerz,
    );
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
}
