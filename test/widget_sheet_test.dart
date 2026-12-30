import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/glyphs.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'support.dart';
import 'widget_helpers.dart';

/// A [GlyphValue] spoken as [label] showing [value].
Finder glyphValue(String label, String value) => find.byWidgetPredicate(
  (w) => w is GlyphValue && w.semanticLabel == label && w.value == value,
);

/// [finder] restricted to the open dialog.
Finder inDialog(Finder finder) =>
    find.descendant(of: find.byType(AlertDialog), matching: finder);

void main() {
  group('character screen: Pochodzenie and Postawa', () {
    testWidgets('picking from the starter table stores the id', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tapLabel(tester, pl.pochodzenie);
      await tapVisible(tester, find.text('Lekarz'));
      expect(state.records.single.current.pochodzenieId, PochodzenieId.lekarz);
      expect(find.text('Lekarz'), findsOneWidget);
    });

    testWidgets('the table shows WG/OCHR and starting PP', (tester) async {
      await pumpCharacterScreen(tester);
      await tapLabel(tester, pl.pochodzenie);
      expect(
        glyphValue(pl.polePP, '4'),
        findsOneWidget,
        reason: 'only Suchotnik grants starting PP (4)',
      );
      expect(glyphValue(pl.poleWiarygodnosc, '1'), findsWidgets);
      expect(glyphValue(pl.poleOchr, '1'), findsWidgets);
    });

    testWidgets('the custom entry stores free text and clears the id', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await state.setPochodzenie(id, PochodzenieId.lekarz, '');
      await tester.pumpAndSettle();

      await tapLabel(tester, pl.pochodzenie);
      await tapVisible(tester, byIconLabel(pl.wlasne));
      await enterTextVisible(tester, find.byType(TextField), 'Bimbrownik');
      await tapVisible(tester, byIconLabel(pl.save));
      expect(state.characterOf(id).pochodzenieId, isNull);
      expect(state.characterOf(id).pochodzenie, 'Bimbrownik');
      expect(find.text('Bimbrownik'), findsOneWidget);
    });

    testWidgets('cancelling the custom dialog leaves the picker open', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      await tapLabel(tester, pl.postawy);
      await tapVisible(tester, byIconLabel(pl.wlasne));
      await tapVisible(tester, byIconLabel(pl.cancel));
      expect(state.records.single.current.postawa, isEmpty);
    });

    testWidgets('Postawa picker stores the k12 entry', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tapLabel(tester, pl.postawy);
      await tapVisible(tester, find.text('Dandys'));
      expect(state.records.single.current.postawyId, {PostawaId.dandys});
    });

    testWidgets('several Postawy can be ticked, with an own one too', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapLabel(tester, pl.postawy);
      await tapVisible(tester, find.text('Medium'));
      await tapVisible(tester, find.text('Dandys'));
      await tapVisible(tester, byIconLabel(pl.wlasne));
      await enterTextVisible(tester, find.byType(TextField), 'Ponury');
      await tapVisible(tester, byIconLabel(pl.save));
      final ticked = <PostawaId>{PostawaId.dandys, PostawaId.medium};
      expect(state.characterOf(id).postawyId, ticked);
      expect(state.characterOf(id).postawa, 'Ponury');

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      final nazwy = postawyNazwy(pl, state.characterOf(id).postawyId, 'Ponury');
      expect(find.text(nazwy.join(', ')), findsOneWidget);

      // A second tap takes one away and leaves the rest.
      await tapLabel(tester, pl.postawy);
      await tapVisible(tester, find.text('Medium'));
      expect(state.characterOf(id).postawyId, {PostawaId.dandys});
      expect(state.characterOf(id).postawa, 'Ponury');
    });

    testWidgets('Poziom goes up with its stepper', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(statCellPlus(pl.polePoziom));
      await tester.pumpAndSettle();
      expect(state.records.single.current.poziom, 2);
    });

    testWidgets('dismissing a picker changes nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tapLabel(tester, pl.pochodzenie);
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

      await tester.tap(statCellPlus(pl.poleCialo));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 11);
      await tester.tap(statCellMinus(pl.poleCialo));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 10);

      // Fama starts at 0 and cannot go below it.
      await tester.tap(statCellMinus(pl.poleFama));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).fama, 0);

      await tester.tap(statCellPlus(pl.poleOchrMaxSemantic));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochrMax, 2);
      await tester.tap(statCellPlus(pl.poleOchr));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochr, 2);
      await tester.tap(statCellPlus(pl.polePP));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).pp, 1);
      await tester.tap(statCellPlus(pl.poleWiarygodnosc));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).wiarygodnosc, 2);

      // Every resource comes back down again; OCHR is additionally capped
      // by OCHR maks., so lowering the maximum drags the current value.
      await tester.tap(statCellMinus(pl.poleOchr));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochr, 1);
      await tester.tap(statCellMinus(pl.polePP));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).pp, 0);
      await tester.tap(statCellMinus(pl.poleWiarygodnosc));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).wiarygodnosc, 1);
      await tester.tap(statCellMinus(pl.poleOchrMaxSemantic));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochrMax, 1);
      expect(state.characterOf(id).ochr, 1);

      await tester.tap(byIconLabel(pl.stanZmeczenie));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).stany, contains(Stan.zmeczenie));
      await tester.tap(byIconLabel(pl.stanZmeczenie));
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

      await tapLabel(tester, pl.rzutObrazenSemantic);
      expect(inDialog(find.text('k6')), findsOneWidget);
      expect(inDialog(find.text('4')), findsOneWidget);
      expect(inDialog(byIconLabel(pl.rzutObrazenSemantic)), findsOneWidget);
      await tapLabel(tester, pl.ok);

      await tapVisible(tester, find.byKey(const ValueKey<String>('slot-0')));
      await tapVisible(tester, find.byType(AppMenuField<KoscBroni?>));
      await tapVisible(tester, byIconLabel(pl.nieBronSemantic).last);
      await tapVisible(tester, byIconLabel(pl.save));
      expect(state.characterOf(id).ekwipunek[0].kosc, isNull);
    });

    testWidgets('an item can be armour that takes 1 off the damage', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapVisible(tester, find.byKey(const ValueKey<String>('slot-1')));
      await enterTextVisible(tester, find.byType(TextField), 'Pancerz');
      await tapVisible(tester, find.byType(AppMenuField<int>));
      await tapVisible(tester, find.text(pancerzLabel(1)).last);
      await tapVisible(tester, byIconLabel(pl.save));
      expect(
        state.characterOf(id).ekwipunek[1],
        const EkwipunekSlot(nazwa: 'Pancerz', pancerz: 1),
      );
      expect(find.text(pancerzLabel(1)), findsOneWidget);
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
      await tapLabel(tester, pl.rzutObrazenSemantic);
      expect(inDialog(byIconLabel(pl.bronPalnaSemantic)), findsOneWidget);
      await tapLabel(tester, pl.ok);
    });

    testWidgets('cancelling the slot dialog changes nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tapVisible(tester, find.byKey(const ValueKey<String>('slot-0')));
      await enterTextVisible(tester, find.byType(TextField), 'Lina');
      await tapVisible(tester, byIconLabel(pl.cancel));
      expect(state.records.single.current.ekwipunek[0].pusty, isTrue);
      expect(find.text('—'), findsAtLeastNWidgets(4));
    });

    testWidgets('poza-slotami notes are editable', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(summaryRow(pl.pozaSlotami));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'leki');
      await tapVisible(tester, byIconLabel(pl.save));
      expect(state.records.single.current.ekwipunekNotes, 'leki');
    });

    testWidgets('notatki are editable from the summary row', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(summaryRow(pl.sekcjaNotatki));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'boi się luster');
      await tapVisible(tester, byIconLabel(pl.save));
      expect(state.records.single.current.notatki, 'boi się luster');
      expect(find.text('boi się luster'), findsOneWidget);
    });

    testWidgets('cancelling a text dialog changes nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(summaryRow(pl.sekcjaNotatki));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'x');
      await tapVisible(tester, byIconLabel(pl.cancel));
      expect(state.records.single.current.notatki, isEmpty);
    });
  });
}
