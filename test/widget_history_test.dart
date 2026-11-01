import 'dart:typed_data';

import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/ui/character_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

      await tester.tap(statCellPlus('Ciało'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cofnij'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 10);
      await tester.tap(find.byTooltip('Ponów'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 11);
    });

    testWidgets('history sheet lists entries; Przywróć restores', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tester.tap(statCellPlus('Ciało'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Historia'));
      await tester.pumpAndSettle();
      expect(find.text('Historia zmian'), findsOneWidget);
      expect(find.text('Utworzono postać'), findsOneWidget);
      await tapVisible(tester, find.text('Przywróć').last);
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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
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
      await tester.tap(find.byTooltip('Drukuj kartę'));
      await tester.pumpAndSettle();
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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CharacterScreen(
            state: state,
            id: c.id,
            printer: (bytes, nazwa) async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Drukuj kartę'));
      await tester.pumpAndSettle();
      expect(find.text('Nie udało się otworzyć wydruku.'), findsOneWidget);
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
    expect(find.text('Epopeja — Karta Postaci'), findsOneWidget);
    await tester.tap(find.text('Bogumił'));
    await tester.pumpAndSettle();
    expect(find.text('Współczynniki'), findsOneWidget);
    expect(find.text('Attributes'), findsNothing);
  });

  testWidgets('renders in English when locale is en', (tester) async {
    final state = freshState();
    await state.load();
    await state.addCharacter('Bogumił');
    await tester.pumpWidget(
      EpopejaApp(state: state, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Epopeja — Character Sheet'), findsOneWidget);
    await tester.tap(find.text('Bogumił'));
    await tester.pumpAndSettle();
    expect(find.text('Attributes'), findsOneWidget);
    expect(find.text('Credibility'), findsOneWidget);
    expect(find.text('States'), findsOneWidget);
  });
}
