import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/ui/character_screen.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Creates an [AppState] in a scratch directory removed after the test.
AppState freshState({Random? random, Clock? clock}) {
  final dir = Directory.systemTemp.createTempSync('epopeja_widget_');
  addTearDown(() => dir.deleteSync(recursive: true));
  return AppState(
    dir: dir,
    random: random,
    clock: clock ?? tickingClock(DateTime(2026, 8, 3, 12)),
  );
}

/// Pumps [EpopejaApp] pinned to Polish, backed by a fresh [AppState].
Future<AppState> pumpApp(
  WidgetTester tester, {
  Random? random,
  Clock? clock,
}) async {
  final state = freshState(random: random, clock: clock);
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
/// scrolled to before they can be tapped.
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

/// Brings [finder] onto the screen, scrolling the enclosing list when the
/// target has not been built yet. `scrollUntilVisible` only searches
/// forward, so the list is first dragged back to the top.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find.byType(Scrollable).last;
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

Finder _cell(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(StatCell));

Finder _cellPlus(String label) =>
    find.descendant(of: _cell(label), matching: find.byIcon(Icons.add));

Finder _cellMinus(String label) =>
    find.descendant(of: _cell(label), matching: find.byIcon(Icons.remove));

Finder _summary(String label) => find.widgetWithText(SummaryRow, label).first;

Future<void> _openSection(WidgetTester tester, String label) async {
  await tester.tap(_summary(label));
  await tester.pumpAndSettle();
}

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
    await tapVisible(tester, find.byType(DropdownButtonFormField<Uczucie>));
    await tapVisible(tester, find.text(uczucieLabel).last);
  }
  await tapVisible(tester, find.text('Zapisz'));
}

/// Edits equipment [slot] (0-based), optionally attaching a weapon die.
Future<void> _editSlot(
  WidgetTester tester, {
  required int slot,
  required String nazwa,
  String? kosc,
  bool palna = false,
}) async {
  await tapVisible(tester, find.byKey(ValueKey<String>('slot-$slot')));
  await enterTextVisible(tester, find.byType(TextField), nazwa);
  if (kosc != null) {
    await tapVisible(tester, find.byType(DropdownButtonFormField<KoscBroni?>));
    await tapVisible(tester, find.text(kosc).last);
    if (palna) {
      await tapVisible(tester, find.byType(SwitchListTile));
    }
  }
  await tapVisible(tester, find.text('Zapisz'));
}

/// Widget tests exercising every screen, dialog and interactive branch.
void main() {
  group('character list', () {
    testWidgets('shows the empty state; Anuluj leaves it empty', (
      tester,
    ) async {
      final state = await pumpApp(tester);
      expect(find.text('Brak postaci. Dodaj pierwszą.'), findsOneWidget);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anuluj'));
      await tester.pumpAndSettle();
      expect(state.records, isEmpty);
    });

    testWidgets('adding with an empty name falls back to Bez imienia', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(find.text('Bez imienia'), findsWidgets);
    });

    testWidgets('adding a named character opens its sheet; back shows it '
        'in the list with stats', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Bogumił');
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(find.text('Współczynniki'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.textContaining('C 10'), findsOneWidget);
    });

    testWidgets('delete: Anuluj keeps it, Usuń removes it', (tester) async {
      final state = await pumpApp(tester);
      await state.addCharacter('Bogumił');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anuluj'));
      await tester.pumpAndSettle();
      expect(state.records, hasLength(1));
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usuń'));
      await tester.pumpAndSettle();
      expect(state.records, isEmpty);
    });
  });

  group('last used character', () {
    testWidgets('a fresh store opens on the list', (tester) async {
      await pumpApp(tester);
      expect(find.text('Epopeja — Karta Postaci'), findsOneWidget);
    });

    testWidgets('reopening lands on the sheet, and back reaches the list', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      expect(state.lastCharacterId, isNotNull);

      // Restart the app against the same store, as a cold launch would.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        EpopejaApp(state: state, locale: const Locale('pl')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Współczynniki'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Bogumił'), findsOneWidget);
      expect(find.text('Współczynniki'), findsNothing);
    });

    testWidgets('an unknown route still lands on the list', (tester) async {
      final state = await pumpApp(tester);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(navigator.pushNamed<void>('/nie-ma-takiej'));
      await tester.pumpAndSettle();
      expect(find.text('Brak postaci. Dodaj pierwszą.'), findsWidgets);
      expect(state.records, isEmpty);
    });

    testWidgets('a deleted last character falls back to the list', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      await state.deleteCharacter(state.records.single.id);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        EpopejaApp(state: state, locale: const Locale('pl')),
      );
      await tester.pumpAndSettle();
      expect(state.lastCharacterId, isNull);
      expect(find.text('Brak postaci. Dodaj pierwszą.'), findsOneWidget);
    });
  });

  group('character screen: nothing scrolls', () {
    testWidgets('a maximal character fits a small phone without scrolling', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = await pumpCharacterScreen(
        tester,
        name: 'Bogumił Konstanty Mercedes',
      );
      final id = state.records.single.id;
      for (var i = 0; i < Character.slotyEkwipunku; i++) {
        await state.setEkwipunekSlot(id, i, 'Bardzo długa nazwa przedmiotu');
        await state.setBron(id, i, kosc: KoscBroni.k20, palna: true);
      }
      for (var i = 0; i < 12; i++) {
        await state.addUsluga(id, 'Usługa $i', 1, OkresUslugi.tydzien);
      }
      for (var i = 0; i < 6; i++) {
        await state.addRomans(id, 'Obiekt $i', Uczucie.obsesja);
      }
      await state.setText(
        id,
        StringField.notatki,
        'Bardzo długie notatki ' * 20,
      );
      for (final s in Stan.values) {
        await state.toggleStan(id, s);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'layout overflowed');
      expect(
        find.descendant(
          of: find.byType(Scaffold),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
        reason: 'the sheet itself must never scroll',
      );
    });
  });

  group('character screen: Pochodzenie and Postawa', () {
    testWidgets('picking from the starter table stores the id', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(find.text('Pochodzenie'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Lekarz'));
      expect(
        state.records.single.current.pochodzenieId,
        PochodzenieId.lekarz,
      );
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

      await tester.tap(_cellPlus('Ciało'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 11);
      await tester.tap(_cellMinus('Ciało'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).cialo, 10);

      // Fama starts at 0 and cannot go below it.
      await tester.tap(_cellMinus('Fama'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).fama, 0);

      await tester.tap(_cellPlus('OCHR maks.'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochrMax, 2);
      await tester.tap(_cellPlus('OCHR'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochr, 2);
      await tester.tap(_cellPlus('PP'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).pp, 1);
      await tester.tap(_cellPlus('Wiarygodność'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).wiarygodnosc, 2);

      // Every resource comes back down again; OCHR is additionally capped
      // by OCHR maks., so lowering the maximum drags the current value.
      await tester.tap(_cellMinus('OCHR'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).ochr, 1);
      await tester.tap(_cellMinus('PP'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).pp, 0);
      await tester.tap(_cellMinus('Wiarygodność'));
      await tester.pumpAndSettle();
      expect(state.characterOf(id).wiarygodnosc, 1);
      await tester.tap(_cellMinus('OCHR maks.'));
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

      await _editSlot(
        tester,
        slot: 0,
        nazwa: 'Nóż carskiego',
        kosc: 'k6',
      );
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
      await _editSlot(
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
      await tester.tap(_summary('Poza slotami'));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'leki');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.records.single.current.ekwipunekNotes, 'leki');
    });

    testWidgets('notatki are editable from the summary row', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(_summary('Notatki'));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'boi się luster');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.records.single.current.notatki, 'boi się luster');
      expect(find.text('boi się luster'), findsOneWidget);
    });

    testWidgets('cancelling a text dialog changes nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await tester.tap(_summary('Notatki'));
      await tester.pumpAndSettle();
      await enterTextVisible(tester, find.byType(TextField), 'x');
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.records.single.current.notatki, isEmpty);
    });
  });

  group('character screen: Usługi', () {
    testWidgets('add (tydzień + stała), roll a test, remove', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[0, 5]),
      );
      final id = state.records.single.id;

      await _openSection(tester, 'Usługi');
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      await enterTextVisible(
        tester,
        find.widgetWithText(TextField, '').first,
        'Koń BENZ',
      );
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).uslugi.single.nazwa, 'Koń BENZ');
      expect(find.textContaining('Zajęte punkty: 1'), findsOneWidget);

      // A "stała" service occupies points permanently and gets no test
      // button, so only the weekly one can be rolled.
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      await enterTextVisible(
        tester,
        find.widgetWithText(TextField, '').first,
        'Dom',
      );
      await tapVisible(
        tester,
        find.byType(DropdownButtonFormField<OkresUslugi>),
      );
      await tapVisible(tester, find.text('stała').last);
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.characterOf(id).uslugi, hasLength(2));
      expect(find.byIcon(Icons.casino_outlined), findsOneWidget);

      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(find.text('Test Wiarygodności'), findsOneWidget);
      expect(find.textContaining('Utracona Wiarygodność: 1'), findsOneWidget);
      await tapVisible(tester, find.text('OK'));

      await tapVisible(tester, find.byIcon(Icons.delete_outline).first);
      expect(state.characterOf(id).uslugi, hasLength(1));
    });

    testWidgets('koszt above the maximum clamps to 12', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await _openSection(tester, 'Usługi');
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      await enterTextVisible(tester, find.byType(TextField).at(1), '99');
      await tapVisible(tester, find.text('Zapisz'));
      expect(state.records.single.current.uslugi.single.koszt, 12);
    });

    testWidgets('empty nazwa falls back; koszt below 1 clamps to 1', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      await _openSection(tester, 'Usługi');
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      await enterTextVisible(tester, find.byType(TextField).at(1), '0');
      await tapVisible(tester, find.text('Zapisz'));
      final u = state.records.single.current.uslugi.single;
      expect(u.koszt, 1);
      expect(u.nazwa, 'Nazwa');
    });

    testWidgets('Anuluj in the add dialog adds nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await _openSection(tester, 'Usługi');
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj usługę'));
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.records.single.current.uslugi, isEmpty);
    });
  });

  group('character screen: Romanse', () {
    testWidgets('Anuluj in the add dialog adds nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await _openSection(tester, 'Romanse');
      await tapVisible(tester, find.widgetWithText(ListTile, 'Dodaj romans'));
      await tapVisible(tester, find.text('Anuluj'));
      expect(state.records.single.current.romanse, isEmpty);
    });

    testWidgets('empty obiekt falls back to a default name', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, '');
      expect(
        state.records.single.current.romanse.single.obiekt,
        'Obiekt Uczuć',
      );
    });

    testWidgets('+/- move uczucieObiektu; wzajemność badge; remove', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, 'Mercedes');

      final card = _romansCard('Mercedes');
      await tapVisible(
        tester,
        find.descendant(of: card, matching: find.byIcon(Icons.add)),
      );
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.zainteresowanie,
      );
      expect(find.text('Wzajemność'), findsOneWidget);

      await tapVisible(
        tester,
        find.descendant(of: card, matching: find.byIcon(Icons.remove)),
      );
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.obojetny,
      );
      // Already at the bottom of the scale: another tap is a no-op.
      await tapVisible(
        tester,
        find.descendant(of: card, matching: find.byIcon(Icons.remove)),
      );
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.obojetny,
      );

      await tapVisible(
        tester,
        find.descendant(of: card, matching: find.byIcon(Icons.delete_outline)),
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
        random: SeqRandom(<int>[5]),
      );
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, 'Mercedes');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(find.text('Bez efektu'), findsOneWidget);
      await tapVisible(tester, find.text('OK'));
      expect(
        state.records.single.current.romanse.single.uczucieBG,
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
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, 'Mercedes');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(
        find.text('Uczucie pogłębia się o jeden stopień'),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('OK'));
      expect(
        state.records.single.current.romanse.single.uczucieBG,
        Uczucie.zauroczenie,
      );
    });

    testWidgets('Jasność Umysłu: Zachowaj keeps everything', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[9]),
      );
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, 'Mercedes');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(find.text('Jasność Umysłu!'), findsOneWidget);
      await tapVisible(tester, find.text('Zachowaj'));
      expect(state.records.single.current.pp, 0);
      expect(state.records.single.current.romanse, hasLength(1));
    });

    testWidgets('Jasność Umysłu: Osłab from Zainteresowanie ends it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[9]),
      );
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, 'Mercedes');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      await tapVisible(tester, find.text('Osłab (+1 PP)'));
      expect(state.records.single.current.romanse, isEmpty);
      expect(state.records.single.current.pp, 1);
    });

    testWidgets('Jasność Umysłu: dismissing the dialog keeps it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[7]),
      );
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, 'Mercedes', uczucieLabel: 'Zauroczenie (k8)');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(find.text('Jasność Umysłu!'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(state.records.single.current.romanse, hasLength(1));
      expect(state.records.single.current.pp, 0);
    });

    testWidgets('Obsesja: a roll of 1 triggers Frenezja', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[0]),
      );
      await _openSection(tester, 'Romanse');
      await _addRomans(tester, 'Mercedes', uczucieLabel: 'Obsesja (k4)');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(find.textContaining('Tabela Frenezji'), findsOneWidget);
      await tapVisible(tester, find.text('OK'));
      expect(
        state.records.single.current.romanse.single.uczucieBG,
        Uczucie.obsesja,
      );
    });
  });

  group('character screen: undo/redo/history', () {
    testWidgets('undo/redo enable and disable correctly', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.undo),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(_cellPlus('Ciało'));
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
      await tester.tap(_cellPlus('Ciało'));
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
    testWidgets('the print button hands a PDF to the platform', (
      tester,
    ) async {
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
