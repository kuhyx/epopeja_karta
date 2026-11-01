import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support.dart';
import 'widget_helpers.dart';

void main() {
  group('character screen: Pochodzenie and Postawa', () {
    testWidgets('picking from the starter table stores the id', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(find.text('Pochodzenie'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Lekarz'));
      expect(state.records.single.current.pochodzenieId, PochodzenieId.lekarz);
      expect(find.text('Lekarz'), findsOneWidget);
    });

    testWidgets('the table shows WG/OCHR and starting PP', (tester) async {
      await pumpCharacterScreen(tester);
      await tester.tap(find.text('Pochodzenie'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('startowe PP: 4'),
        findsOneWidget,
        reason: 'Suchotnik grants 4 PP',
      );
      expect(find.textContaining('WG 1 · OCHR 1'), findsOneWidget);
    });

    testWidgets('Własne… stores free text and clears the id', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await state.setPochodzenie(id, PochodzenieId.lekarz, '');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pochodzenie'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Własne…'));
      await enterTextVisible(tester, find.byType(TextField), 'Bimbrownik');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).pochodzenieId, isNull);
      expect(state.characterOf(id).pochodzenie, 'Bimbrownik');
      expect(find.text('Bimbrownik'), findsOneWidget);
    });

    testWidgets('cancelling the custom dialog leaves the picker open', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(find.text('Postawa'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Własne…'));
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.records.single.current.postawa, isEmpty);
    });

    testWidgets('Postawa picker stores the k12 entry', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(find.text('Postawa'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Dandys'));
      expect(state.records.single.current.postawaId, PostawaId.dandys);
    });

    testWidgets('dismissing a picker changes nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(find.text('Pochodzenie'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(state.records.single.current.pochodzenieId, isNull);
    });
  });

  group('character screen: Współczynniki, Zasoby, Stany', () {
    testWidgets('steppers mutate state and clamp; Stan toggles', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;

      await tester.tap(statCellPlus('Ciało'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 11);
      await tester.tap(statCellMinus('Ciało'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 10);

      // Fama starts at 0 and cannot go below it.
      await tester.tap(statCellMinus('Fama'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).fama, 0);

      await tester.tap(statCellPlus('OCHR maks.'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochrMax, 2);
      await tester.tap(statCellPlus('OCHR'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochr, 2);
      await tester.tap(statCellPlus('PP'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).pp, 1);
      await tester.tap(statCellPlus('Wiarygodność'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).wiarygodnosc, 2);

      // Every resource comes back down again; OCHR is additionally capped
      // by OCHR maks., so lowering the maximum drags the current value.
      await tester.tap(statCellMinus('OCHR'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochr, 1);
      await tester.tap(statCellMinus('PP'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).pp, 0);
      await tester.tap(statCellMinus('Wiarygodność'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).wiarygodnosc, 1);
      await tester.tap(statCellMinus('OCHR maks.'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochrMax, 1);
      expect(state.characterOf(id).ochr, 1);

      await tester.tap(find.widgetWithText(FilterChip, 'Zmęczenie (Ciało)'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).stany, contains(Stan.zmeczenie));
      await tester.tap(find.widgetWithText(FilterChip, 'Zmęczenie (Ciało)'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).stany, isEmpty);
    });
  });

  group('character screen: Ekwipunek', () {
    testWidgets('edit a slot, attach a die, roll it, then clear it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[3]),
      );
      final id = state.records.single.id;

      await editSlotViaUi(tester, slot: 0, nazwa: 'Nóż carskiego', kosc: 'k6');
      expect(state.characterOf(id).ekwipunek[0].nazwa, 'Nóż carskiego');
      expect(state.characterOf(id).ekwipunek[0].kosc, KoscBroni.k6);
      expect(find.text('k6'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.casino_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Obrażenia k6: 4'), findsOneWidget);
      expect(find.text('Rzut na obrażenia'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tapVisible(tester, find.byKey(const ValueKey<String>('slot-0')));
      await tapVisible(
        tester,
        find.byType(DropdownButtonFormField<KoscBroni?>),
      );
      await tapVisible(tester, find.text('Nie broń').last);
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).ekwipunek[0].kosc, isNull);
    });

    testWidgets('a firearm roll adds the condition caveat', (tester) async {
      await pumpCharacterScreen(tester, random: SeqRandom(<int>[0]));
      await editSlotViaUi(
        tester,
        slot: 1,
        nazwa: 'Pistolet',
        kosc: 'k10',
        palna: true,
      );
      await tester.tap(find.byIcon(Icons.casino_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Broń palna:'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    });

    testWidgets('cancelling the slot dialog changes nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tapVisible(tester, find.byKey(const ValueKey<String>('slot-0')));
      await enterTextVisible(tester, find.byType(TextField), 'Lina');
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.records.single.current.ekwipunek[0].pusty, isTrue);
      expect(find.text('— puste —'), findsNWidgets(4));
    });

    testWidgets('poza-slotami notes are editable', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(summaryRow('Poza slotami'));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'leki');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.records.single.current.ekwipunekNotes, 'leki');
    });

    testWidgets('notatki are editable from the summary row', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(summaryRow('Notatki'));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'boi się luster');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.records.single.current.notatki, 'boi się luster');
      expect(find.text('boi się luster'), findsOneWidget);
    });

    testWidgets('cancelling a text dialog changes nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(summaryRow('Notatki'));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'x');
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.records.single.current.notatki, isEmpty);
    });
  });
}
