import 'dart:typed_data';

import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_en.dart';
import 'package:epopeja_karta/ui/character_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'widget_helpers.dart';

void main() {
  group('character screen: undo/redo/history', () {
    testWidgets('undo/redo enable and disable correctly', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      expect(
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.undo))
            .onPressed,
        isNull,
      );

      await tester.tap(statCellPlus(pl.poleCialo));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.undoTooltip);
      expect(state.characterOf(id).cialo, 10);
      await tapLabel(tester, pl.redoTooltip);
      expect(state.characterOf(id).cialo, 11);
    });

    testWidgets('history sheet lists entries; restore restores', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tester.tap(statCellPlus(pl.poleCialo));
      await tester.pumpAndSettle();

      await tapLabel(tester, pl.historyTooltip);
      expect(byIconLabel(pl.historySemantic), findsOneWidget);
      expect(find.byIcon(Icons.person_add_alt), findsOneWidget);
      expect(find.text('10 → 11'), findsOneWidget);
      await tapVisible(tester, byIconLabel(pl.restore).last);
      expect(state.characterOf(id).cialo, 10);
    });

    testWidgets('the box of an older version restores it', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tester.tap(statCellPlus(pl.poleCialo));
      await tester.pumpAndSettle();

      await tapLabel(tester, pl.historyTooltip);
      await tapVisible(tester, find.byType(Checkbox).last);
      expect(state.characterOf(id).cialo, 10);
    });
  });

  group('character screen: printing', () {
    testWidgets('the print button hands a PDF to the platform', (tester) async {
      Uint8List? wydruk;
      final state = freshState();
      await state.load();
      final c = await state.addCharacter('Bogumił');
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: EpopejaApp.delegaty,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CharacterScreen(
            state: state,
            id: c.id,
            printer: (bytes, nazwa) async {
              wydruk = bytes;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.printSemantic);
      expect(wydruk, isNotNull);
      expect(String.fromCharCodes(wydruk!.take(5)), '%PDF-');
    });

    testWidgets('a refused print shows a message instead of failing quietly', (
      tester,
    ) async {
      final state = freshState();
      await state.load();
      final c = await state.addCharacter('Bogumił');
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: EpopejaApp.delegaty,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CharacterScreen(
            state: state,
            id: c.id,
            printer: (bytes, nazwa) async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.printSemantic);
      expect(byIconLabel(pl.printFailedSemantic), findsOneWidget);
    });
  });

  testWidgets('is Polish by default, whatever the system locale says', (
    tester,
  ) async {
    final state = freshState();
    await state.load();
    await state.addCharacter('Bogumił');
    // An English platform locale must not change the UI: the sheet is a
    // companion to the Polish rulebook.
    tester.platformDispatcher.localesTestValue = const <Locale>[Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(EpopejaApp(state: state));
    await tester.pumpAndSettle();
    expect(EpopejaApp.domyslnyJezyk, const Locale('pl'));
    await tester.tap(find.text('Bogumił'));
    await tester.pumpAndSettle();
    expect(byIconLabel(pl.poleCialo), findsOneWidget);
  });

  testWidgets('renders in English when locale is en', (tester) async {
    final state = freshState();
    await state.load();
    await state.addCharacter('Bogumił');
    await tester.pumpWidget(
      EpopejaApp(state: state, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bogumił'));
    await tester.pumpAndSettle();
    expect(byIconLabel(AppLocalizationsEn().poleCialo), findsOneWidget);
    expect(byIconLabel(pl.poleCialo), findsNothing);
  });
}
