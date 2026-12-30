import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'support.dart';
import 'widget_helpers.dart';

/// textgate: nothing on any screen paints a word unless it is content
/// (names the player typed, rulebook entries). Every screen and dialog
/// the app can show is opened here and checked.
void main() {
  group('no words on screen', () {
    testWidgets('empty character list', (tester) async {
      await pumpApp(tester);
      expectNoWords();
    });

    testWidgets('list, long-press sheet and add dialog', (tester) async {
      final state = await pumpApp(tester);
      await state.addCharacter('Bogumił');
      await state.addCharacter('');
      await tester.pumpAndSettle();
      expectNoWords();
      await tester.longPress(find.text('Bogumił'));
      await tester.pumpAndSettle();
      expectNoWords();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.addCharacterSemantic);
      expectNoWords();
    });

    testWidgets('sheet with every block filled', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await state.setEkwipunekSlot(id, 0, 'Szabla');
      await state.setBron(id, 0, kosc: KoscBroni.k8, palna: false);
      await state.addUsluga(id, 'Dorożka', 2, OkresUslugi.tydzien);
      await state.addRomans(id, 'Maria', Uczucie.zauroczenie);
      await state.toggleStan(id, Stan.zmeczenie);
      await state.setPochodzenie(id, PochodzenieId.lekarz, '');
      await state.setPostawy(id, <PostawaId>{PostawaId.dandys}, 'Ponury');
      await state.setPancerz(id, 1, 1);
      await tester.pumpAndSettle();
      expectNoWords();
    });

    testWidgets('pickers, slot dialog and text dialog', (tester) async {
      await pumpCharacterScreen(tester);
      await tapLabel(tester, pl.pochodzenie);
      expectNoWords();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.postawy);
      expectNoWords();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('slot-0')));
      await tester.pumpAndSettle();
      expectNoWords();
      await tapLabel(tester, pl.cancel);
      await tapLabel(tester, pl.sekcjaNotatki);
      expectNoWords();
    });

    testWidgets('services sheet, add dialog and Test WG', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[1, 1]),
      );
      final id = state.records.single.id;
      await state.addUsluga(id, 'Dorożka', 2, OkresUslugi.tydzien);
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.sekcjaUslugi);
      expectNoWords();
      await tapLabel(tester, pl.testWGSemantic);
      expectNoWords();
      await tapLabel(tester, pl.ok);
      await tapLabel(tester, pl.addUslugaSemantic);
      expectNoWords();
    });

    testWidgets('romance sheet, roll and Jasność Umysłu', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[5, 1]),
      );
      final id = state.records.single.id;
      await state.addRomans(id, 'Maria', Uczucie.zainteresowanie);
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.sekcjaRomanse);
      expectNoWords();
      await tapLabel(tester, pl.rollFeelingSemantic);
      expectNoWords();
      await tapLabel(tester, pl.ok);
      await tapLabel(tester, pl.rollFeelingSemantic);
      expectNoWords();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.addRomansSemantic);
      expectNoWords();
    });

    testWidgets('damage roll and history', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[3]),
      );
      final id = state.records.single.id;
      await state.setEkwipunekSlot(id, 0, 'Rewolwer');
      await state.setBron(id, 0, kosc: KoscBroni.k6, palna: true);
      await state.adjustInt(id, IntField.cialo, 1);
      await state.toggleStan(id, Stan.poruszenie);
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.rzutObrazenSemantic);
      expectNoWords();
      await tapLabel(tester, pl.ok);
      await tapLabel(tester, pl.historyTooltip);
      expectNoWords();
    });
  });
}
