// WCAG 2.2 level AAA on every screen, sheet and dialog of the app.
import 'package:design_system/testing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'widget_helpers.dart';

Future<void> _tap(WidgetTester tester, String label) =>
    tapVisible(tester, byIconLabel(label).last);

Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the empty list and the name dialog', (tester) async {
    await pumpApp(tester);
    await expectWcagAaa(tester);
    await _tap(tester, pl.addCharacterSemantic);
    await expectWcagAaa(tester);
  });

  testWidgets('the list, its actions and the delete dialog', (tester) async {
    final state = await pumpApp(tester);
    await state.addCharacter('Bogumił');
    await state.addCharacter('');
    await tester.pumpAndSettle();
    await expectWcagAaa(tester);
    await tester.longPress(find.text('Bogumił'));
    await tester.pumpAndSettle();
    await expectWcagAaa(tester);
    await _tap(tester, pl.delete);
    await expectWcagAaa(tester);
  });

  testWidgets('the keyboard reaches delete', (tester) async {
    final state = await pumpApp(tester);
    await state.addCharacter('Bogumił');
    await tester.pumpAndSettle();
    final sheet = find.byIcon(Icons.delete_outline);
    for (var i = 0; i < 10 && sheet.evaluate().isEmpty; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
    }
    expect(sheet, findsOneWidget);
  });

  testWidgets('the sheet, empty, and its history', (tester) async {
    await pumpCharacterScreen(tester);
    await expectWcagAaa(tester);
    await _tap(tester, pl.historyTooltip);
    await expectWcagAaa(tester);
  });

  testWidgets('the pickers and the notes', (tester) async {
    await pumpCharacterScreen(tester);
    await _tap(tester, pl.pochodzenie);
    await expectWcagAaa(tester);
    await _tap(tester, pl.wlasne);
    await expectWcagAaa(tester);
    await _back(tester);
    await _back(tester);
    await _tap(tester, pl.postawy);
    await expectWcagAaa(tester);
    await _back(tester);
    await openSection(tester, pl.sekcjaNotatki);
    await expectWcagAaa(tester);
  });

  testWidgets('equipment and its damage roll', (tester) async {
    await pumpCharacterScreen(tester);
    await tapVisible(tester, find.byKey(const ValueKey<String>('slot-0')));
    await expectWcagAaa(tester);
    await _back(tester);
    await editSlotViaUi(tester, slot: 0, nazwa: 'Pistolet', kosc: 'k6', palna: true);
    await expectWcagAaa(tester);
    await _tap(tester, pl.rzutObrazenSemantic);
    await expectWcagAaa(tester);
  });

  testWidgets('services: empty, add, filled and tested', (tester) async {
    await pumpCharacterScreen(tester);
    await openSection(tester, pl.sekcjaUslugi);
    await expectWcagAaa(tester);
    await _tap(tester, pl.addUslugaSemantic);
    await expectWcagAaa(tester);
    await enterTextVisible(tester, find.byType(TextField).first, 'Kucharz');
    await _tap(tester, pl.save);
    await expectWcagAaa(tester);
    await _tap(tester, pl.testWGSemantic);
    await expectWcagAaa(tester);
  });

  testWidgets('romances: empty, add, filled and rolled', (tester) async {
    await pumpCharacterScreen(tester);
    await openSection(tester, pl.sekcjaRomanse);
    await expectWcagAaa(tester);
    await _tap(tester, pl.addRomansSemantic);
    await expectWcagAaa(tester);
    await _back(tester);
    await addRomansViaUi(tester, 'Maryla', kosc: 'k8');
    await expectWcagAaa(tester);
    await _tap(tester, pl.rollFeelingSemantic);
    await expectWcagAaa(tester);
  });
}
