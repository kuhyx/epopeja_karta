import 'dart:io';
import 'dart:math';

import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Pumps [EpopejaApp] pinned to Polish, backed by a fresh [AppState] in a
/// scratch directory that is deleted after the test.
Future<AppState> pumpApp(
  WidgetTester tester, {
  Random? random,
  Clock? clock,
}) async {
  final dir = Directory.systemTemp.createTempSync('epopeja_widget_');
  addTearDown(() => dir.deleteSync(recursive: true));
  final state = AppState(
    dir: dir,
    random: random,
    clock: clock ?? tickingClock(DateTime(2026, 8, 3, 12)),
  );
  await state.load();
  await tester.pumpWidget(
    EpopejaApp(state: state, locale: const Locale('pl')),
  );
  await tester.pumpAndSettle();
  return state;
}

/// Pumps the app with one character named [name] already added and opens
/// its sheet, leaving the tester on the character screen.
Future<AppState> pumpCharacterScreen(
  WidgetTester tester, {
  String name = 'Bogumił',
  Random? random,
  Clock? clock,
}) async {
  final state = await pumpApp(tester, random: random, clock: clock);
  await state.addCharacter(name);
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
  return state;
}

/// Scrolls [finder] into view and taps it. Children of a long [ListView]
/// that are still off-screen are not built at all, so they must be
/// scrolled to before they can be found.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view (if needed) and enters [text] into it.
Future<void> enterTextVisible(
  WidgetTester tester,
  Finder finder,
  String text,
) async {
  await scrollTo(tester, finder);
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}

/// Brings [finder] into the element tree and onto the screen, scrolling
/// the enclosing list first when the target has not been built yet.
/// `scrollUntilVisible` only searches forward, so the list is first
/// dragged back to the top to also reach targets above the current
/// scroll position.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, 5000));
    await tester.pumpAndSettle();
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 120, scrollable: scrollable);
      await tester.pumpAndSettle();
    }
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Finder _stepperPlus(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(ListTile)),
  matching: find.byIcon(Icons.add_circle_outline),
);

Finder _stepperMinus(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(ListTile)),
  matching: find.byIcon(Icons.remove_circle_outline),
);

Finder _romansCard(String obiekt) =>
    find.ancestor(of: find.text(obiekt), matching: find.byType(Card));

Future<void> _addRomans(
  WidgetTester tester,
  String obiekt, {
  String? uczucieLabel,
}) async {
  await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj romans'));
  await enterTextVisible(tester, find.byType(TextField), obiekt);
  if (uczucieLabel != null) {
    await tapVisible(
      tester,
      find.byType(DropdownButtonFormField<Uczucie>),
    );
    await tapVisible(tester, find.text(uczucieLabel).last);
  }
  await tapVisible(tester, find.text('Zapisz'));
}

/// Widget tests exercising every screen, dialog and interactive branch.
void main() {
  group('character list', () {
    testWidgets('shows the empty state; Anuluj leaves it empty', (
      tester,
    ) async {
      await pumpApp(tester);
      expect(find.text('Brak postaci. Dodaj pierwszą.'), findsOneWidget);

      await tapVisible(tester, find.byType(FloatingActionButton));
      expect(find.text('Dodaj postać'), findsOneWidget);
      await tapVisible(tester, find.text('Anuluj'));
      expect(find.text('Brak postaci. Dodaj pierwszą.'), findsOneWidget);
    });

    testWidgets('adding with an empty name falls back to Bez imienia', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapVisible(tester, find.byType(FloatingActionButton));
      await tapVisible(tester, find.text('Zapisz'));
      expect(find.text('Bez imienia'), findsWidgets);
    });

    testWidgets('adding a named character opens its sheet; back shows it '
        'in the list with stats', (tester) async {
      await pumpApp(tester);
      await tapVisible(tester, find.byType(FloatingActionButton));
      await enterTextVisible(tester, find.byType(TextField), 'Bogumił');
      await tapVisible(tester, find.text('Zapisz'));
      expect(find.text('Bogumił'), findsWidgets);

      await tapVisible(tester, find.byType(BackButton));
      expect(find.text('C 10 · R 10 · W 10 · PP 0'), findsOneWidget);
    });

    testWidgets('delete: Anuluj keeps it, Usuń removes it', (tester) async {
      final state = await pumpApp(tester);
      await state.addCharacter('Ala');
      await tester.pumpAndSettle();

      await tapVisible(tester, find.byIcon(Icons.delete_outline));
      expect(find.text('Usunąć postać?'), findsOneWidget);
      await tapVisible(tester, find.text('Anuluj'));
      expect(find.text('Ala'), findsOneWidget);

      await tapVisible(tester, find.byIcon(Icons.delete_outline));
      await tapVisible(tester, find.text('Usuń'));
      expect(find.text('Brak postaci. Dodaj pierwszą.'), findsOneWidget);
    });
  });

  group('character screen: identity', () {
    testWidgets('edit dialogs: Anuluj cancels, Zapisz saves', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;

      await tapVisible(tester, find.widgetWithText(ListTile, 'Imię'));
      expect(find.text('Imię'), findsWidgets);
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.characterOf(id).name, 'Bogumił');

      await tapVisible(tester, find.widgetWithText(ListTile, 'Pochodzenie'));
      await enterTextVisible(tester, find.byType(TextField), 'Lekarz');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).pochodzenie, 'Lekarz');
      expect(find.text('Lekarz'), findsOneWidget);

      await tapVisible(tester, find.widgetWithText(ListTile, 'Postawa'));
      await enterTextVisible(tester, find.byType(TextField), 'Dandys');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).postawa, 'Dandys');

      await tapVisible(tester, find.widgetWithText(ListTile, 'Notatki'));
      await enterTextVisible(tester, find.byType(TextField), 'notatka');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).notatki, 'notatka');

      await tapVisible(tester, find.widgetWithText(ListTile, 'Imię'));
      await enterTextVisible(tester, find.byType(TextField), 'Zmieniony');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).name, 'Zmieniony');
      expect(find.widgetWithText(AppBar, 'Zmieniony'), findsOneWidget);
    });
  });

  group('character screen: Współczynniki, Zasoby, Stany', () {
    testWidgets('steppers mutate state and clamp; Stan toggles', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;

      await tapVisible(tester, _stepperPlus('Ciało'));
      expect(state.characterOf(id).cialo, 11);
      await tapVisible(tester, _stepperMinus('Ciało'));
      expect(state.characterOf(id).cialo, 10);

      await tapVisible(tester, _stepperPlus('OCHR maks.'));
      expect(state.characterOf(id).ochrMax, 2);
      await tapVisible(tester, _stepperPlus('OCHR'));
      expect(state.characterOf(id).ochr, 2);
      await tapVisible(tester, _stepperMinus('OCHR'));
      expect(state.characterOf(id).ochr, 1);
      await tapVisible(tester, _stepperMinus('OCHR maks.'));
      expect(state.characterOf(id).ochrMax, 1);

      await tapVisible(tester, _stepperPlus('PP'));
      expect(state.characterOf(id).pp, 1);
      await tapVisible(tester, _stepperMinus('PP'));
      expect(state.characterOf(id).pp, 0);

      await tapVisible(tester, _stepperPlus('Wiarygodność'));
      expect(state.characterOf(id).wiarygodnosc, 2);
      await tapVisible(tester, _stepperMinus('Wiarygodność'));
      expect(state.characterOf(id).wiarygodnosc, 1);
      expect(find.textContaining('Zajęte punkty'), findsOneWidget);

      await tapVisible(tester, find.text('Zmęczenie (Ciało)'));
      expect(state.characterOf(id).stany, {Stan.zmeczenie});
      await tapVisible(tester, find.text('Zmęczenie (Ciało)'));
      expect(state.characterOf(id).stany, isEmpty);
    });
  });

  group('character screen: Ekwipunek', () {
    testWidgets('edit a slot and the poza-slotami notes', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;

      await tapVisible(tester, find.widgetWithText(ListTile, 'Ekwipunek 1'));
      await enterTextVisible(
        tester,
        find.byType(TextField),
        'Nóż carskiego k6',
      );
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).ekwipunek[0], 'Nóż carskiego k6');
      expect(find.text('Nóż carskiego k6'), findsOneWidget);

      await tapVisible(tester, find.widgetWithText(ListTile, 'Poza slotami'));
      await enterTextVisible(tester, find.byType(TextField), 'różne leki');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).ekwipunekNotes, 'różne leki');
    });
  });

  group('character screen: Usługi', () {
    testWidgets('add (tydzień + stała), roll a test, remove', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[0, 1, 5]),
      );
      final id = state.records.single.id;

      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      final fields = find.byType(TextField);
      await enterTextVisible(tester, fields.at(0), 'Koń');
      await enterTextVisible(tester, fields.at(1), '3');
      await tapVisible(tester, find.text('Zapisz'));
      final kon = state.characterOf(id).uslugi.single;
      expect(kon.nazwa, 'Koń');
      expect(kon.koszt, 3);
      expect(kon.okres, OkresUslugi.tydzien);

      await state.adjustInt(id, IntField.wiarygodnosc, 2);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.descendant(
          of: find.widgetWithText(ListTile, 'Koń'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
      );
      expect(
        find.text('Rzuty: 1, 2, 6. Utracona Wiarygodność: 2.'),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('OK'));
      expect(state.characterOf(id).wiarygodnosc, 1);

      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      final fields2 = find.byType(TextField);
      await enterTextVisible(tester, fields2.at(0), 'Lokum');
      await enterTextVisible(tester, fields2.at(1), '1');
      await tapVisible(
        tester,
        find.byType(DropdownButtonFormField<OkresUslugi>),
      );
      await tapVisible(tester, find.text('stała').last);
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).uslugi.last.okres, OkresUslugi.stala);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Lokum'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
        findsNothing,
      );

      await tapVisible(
        tester,
        find.descendant(
          of: find.widgetWithText(ListTile, 'Koń'),
          matching: find.byIcon(Icons.delete_outline),
        ),
      );
      expect(
        state.characterOf(id).uslugi.any((u) => u.nazwa == 'Koń'),
        isFalse,
      );
    });

    testWidgets('koszt above the maximum clamps to 12', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      final fields = find.byType(TextField);
      await enterTextVisible(tester, fields.at(0), 'Drogi Pomocnik');
      await enterTextVisible(tester, fields.at(1), '99');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).uslugi.single.koszt, 12);
    });

    testWidgets('empty nazwa falls back; koszt below 1 clamps to 1', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      final fields = find.byType(TextField);
      await enterTextVisible(tester, fields.at(1), '0');
      await tapVisible(tester, find.text('Zapisz'));
      final u = state.characterOf(id).uslugi.single;
      expect(u.nazwa, 'Nazwa');
      expect(u.koszt, 1);
    });

    testWidgets('Anuluj in the add dialog adds nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      await enterTextVisible(tester, find.byType(TextField).at(0), 'Koń');
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.characterOf(id).uslugi, isEmpty);
    });
  });

  group('character screen: Romanse', () {
    testWidgets('Anuluj in the add dialog adds nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj romans'));
      await enterTextVisible(tester, find.byType(TextField), 'Anna');
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.characterOf(id).romanse, isEmpty);
    });

    testWidgets('empty obiekt falls back to a default name', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj romans'));
      await tapVisible(tester, find.text('Zapisz'));
      final r = state.characterOf(id).romanse.single;
      expect(r.obiekt, 'Obiekt Uczuć');
      expect(r.uczucieBG, Uczucie.zainteresowanie);
    });

    testWidgets('+/- move uczucieObiektu; wzajemność badge; remove', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await _addRomans(tester, 'Anna');

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Anna'),
          matching: find.byIcon(Icons.add),
        ),
      );
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.zainteresowanie,
      );
      expect(find.widgetWithText(Chip, 'Wzajemność'), findsOneWidget);

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Anna'),
          matching: find.byIcon(Icons.remove),
        ),
      );
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.obojetny,
      );
      expect(find.widgetWithText(Chip, 'Wzajemność'), findsNothing);

      await tapVisible(
        tester,
        find.descendant(
          of: find.widgetWithText(ListTile, 'Anna'),
          matching: find.byIcon(Icons.delete_outline),
        ),
      );
      expect(state.characterOf(id).romanse, isEmpty);
    });
  });

  group('character screen: rollUczucie effects', () {
    testWidgets('a middling roll shows brak and OK dismisses it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[2]),
      );
      final id = state.records.single.id;
      await _addRomans(tester, 'Ewa');

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Ewa'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
      );
      expect(find.text('Rzut k10: 3'), findsOneWidget);
      await tapVisible(tester, find.text('OK'));
      expect(
        state.characterOf(id).romanse.single.uczucieBG,
        Uczucie.zainteresowanie,
      );
    });

    testWidgets('a roll of 1-2 deepens the feeling (poglebienie)', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[0]),
      );
      final id = state.records.single.id;
      await _addRomans(tester, 'Ewa');

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Ewa'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
      );
      expect(find.text('Uczucie pogłębia się o jeden stopień'), findsOneWidget);
      await tapVisible(tester, find.text('OK'));
      expect(
        state.characterOf(id).romanse.single.uczucieBG,
        Uczucie.zauroczenie,
      );
    });

    testWidgets('Jasność Umysłu: Zachowaj keeps everything', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[9]),
      );
      final id = state.records.single.id;
      await _addRomans(tester, 'Ewa');

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Ewa'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
      );
      expect(find.text('Jasność Umysłu!'), findsOneWidget);
      await tapVisible(tester, find.text('Zachowaj'));
      expect(
        state.characterOf(id).romanse.single.uczucieBG,
        Uczucie.zainteresowanie,
      );
      expect(state.characterOf(id).pp, 0);
    });

    testWidgets('Jasność Umysłu: Osłab from Zainteresowanie ends it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[9]),
      );
      final id = state.records.single.id;
      await _addRomans(tester, 'Ewa');

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Ewa'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
      );
      await tapVisible(tester, find.text('Osłab (+1 PP)'));
      expect(state.characterOf(id).romanse, isEmpty);
      expect(state.characterOf(id).pp, 1);
    });

    testWidgets('Jasność Umysłu: dismissing the dialog keeps it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[9]),
      );
      final id = state.records.single.id;
      await _addRomans(tester, 'Ewa');

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Ewa'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(
        state.characterOf(id).romanse.single.uczucieBG,
        Uczucie.zainteresowanie,
      );
      expect(state.characterOf(id).pp, 0);
    });

    testWidgets('Obsesja: a roll of 1 triggers Frenezja', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[0]),
      );
      final id = state.records.single.id;
      await _addRomans(tester, 'Ewa', uczucieLabel: 'Obsesja (k4)');

      await tapVisible(
        tester,
        find.descendant(
          of: _romansCard('Ewa'),
          matching: find.byIcon(Icons.casino_outlined),
        ),
      );
      expect(
        find.text('Wynik 1 przy Obsesji — Tabela Frenezji (Wieszcz)!'),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('OK'));
      expect(state.characterOf(id).romanse.single.uczucieBG, Uczucie.obsesja);
    });
  });

  group('character screen: undo/redo/history', () {
    testWidgets('undo/redo enable and disable correctly', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;

      IconButton btn(IconData icon) =>
          tester.widget<IconButton>(find.widgetWithIcon(IconButton, icon));

      expect(btn(Icons.undo).onPressed, isNull);
      expect(btn(Icons.redo).onPressed, isNull);

      await tapVisible(tester, _stepperPlus('Ciało'));
      expect(btn(Icons.undo).onPressed, isNotNull);
      expect(btn(Icons.redo).onPressed, isNull);

      await tapVisible(tester, find.byIcon(Icons.undo));
      expect(state.characterOf(id).cialo, 10);
      expect(btn(Icons.undo).onPressed, isNull);
      expect(btn(Icons.redo).onPressed, isNotNull);

      await tapVisible(tester, find.byIcon(Icons.redo));
      expect(state.characterOf(id).cialo, 11);
    });

    testWidgets('history sheet lists entries; Przywróć restores', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await tapVisible(tester, _stepperPlus('Ciało'));
      await tapVisible(tester, _stepperPlus('Ciało'));
      expect(state.characterOf(id).cialo, 12);

      await tapVisible(tester, find.byIcon(Icons.history));
      expect(find.text('Historia zmian'), findsOneWidget);
      expect(find.text('Utworzono postać'), findsOneWidget);
      expect(find.textContaining('Ciało: 10 → 11'), findsOneWidget);
      expect(find.textContaining('Ciało: 11 → 12'), findsOneWidget);

      await tapVisible(tester, find.text('Przywróć').last);
      expect(state.characterOf(id).cialo, 10);
      expect(state.recordOf(id).wersje.last.typ, ChangeType.przywrocono);
    });
  });

  testWidgets('renders in English when locale is en', (tester) async {
    final dir = Directory.systemTemp.createTempSync('epopeja_widget_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final state = AppState(
      dir: dir,
      clock: tickingClock(DateTime(2026, 8, 3, 12)),
    );
    await state.load();
    await tester.pumpWidget(
      EpopejaApp(state: state, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No characters yet. Add the first one.'), findsOneWidget);
  });
}
