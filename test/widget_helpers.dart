import 'dart:io';
import 'dart:math';

import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:epopeja_karta/store/file_store.dart';
import 'package:epopeja_karta/ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'support.dart';

/// Creates an [AppState] in a scratch directory removed after the test.
AppState freshState({Random? random, Clock? clock}) {
  final dir = Directory.systemTemp.createTempSync('epopeja_widget_');
  addTearDown(() => dir.deleteSync(recursive: true));
  return AppState(
    store: FileStore(dir),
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
  await tester.pumpWidget(EpopejaApp(state: state, locale: const Locale('pl')));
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

/// The [StatCell] whose glyph is spoken as [label].
Finder statCell(String label) =>
    find.ancestor(of: byIconLabel(label), matching: find.byType(StatCell));

Finder statCellPlus(String label) =>
    find.descendant(of: statCell(label), matching: find.byIcon(Icons.add));

Finder statCellMinus(String label) =>
    find.descendant(of: statCell(label), matching: find.byIcon(Icons.remove));

/// The [SummaryRow] whose glyph is spoken as [label].
Finder summaryRow(String label) => find
    .ancestor(of: byIconLabel(label), matching: find.byType(SummaryRow))
    .first;

Future<void> openSection(WidgetTester tester, String label) async {
  await tester.tap(summaryRow(label));
  await tester.pumpAndSettle();
}

Finder romansCard(String obiekt) =>
    find.ancestor(of: find.text(obiekt), matching: find.byType(Card));

/// Adds a romance from the open Romanse sheet; [kosc] (`k8`) picks the
/// starting feeling by its die.
Future<void> addRomansViaUi(
  WidgetTester tester,
  String obiekt, {
  String? kosc,
}) async {
  await tapVisible(tester, byIconLabel(pl.addRomansSemantic).first);
  await enterTextVisible(tester, find.byType(TextField), obiekt);
  if (kosc != null) {
    await tapVisible(tester, find.byType(AppMenuField<Uczucie>));
    await tapVisible(tester, find.text(kosc).last);
  }
  await tapVisible(tester, byIconLabel(pl.save));
}

/// Edits equipment [slot] (0-based), optionally attaching a weapon die.
Future<void> editSlotViaUi(
  WidgetTester tester, {
  required int slot,
  required String nazwa,
  String? kosc,
  bool palna = false,
}) async {
  await tapVisible(tester, find.byKey(ValueKey<String>('slot-$slot')));
  await enterTextVisible(tester, find.byType(TextField), nazwa);
  if (kosc != null) {
    await tapVisible(tester, find.byType(AppMenuField<KoscBroni?>));
    await tapVisible(tester, find.text(kosc).last);
    if (palna) {
      await tapVisible(tester, find.byType(CheckboxListTile));
    }
  }
  await tapVisible(tester, byIconLabel(pl.save));
}
