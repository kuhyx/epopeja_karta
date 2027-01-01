import 'package:epopeja_karta/app.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'widget_helpers.dart';

/// The character sheet is open: its print button is on screen.
Finder get _sheet => byIconLabel(pl.printSemantic);

void main() {
  group('character list', () {
    testWidgets('shows the empty state; cancel leaves it empty', (
      tester,
    ) async {
      final state = await pumpApp(tester);
      expect(byIconLabel(pl.charactersEmptySemantic), findsOneWidget);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.cancel);
      expect(state.records, isEmpty);
    });

    testWidgets('adding with an empty name shows the unnamed glyph', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.save);
      expect(byIconLabel(pl.unnamed), findsWidgets);
    });

    testWidgets('adding a named character opens its sheet; back shows it '
        'in the list with stats', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Bogumił');
      await tapLabel(tester, pl.save);
      expect(_sheet, findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(byIconLabel(pl.poleCialo), findsOneWidget);
      expect(find.text('10'), findsNWidgets(3));
    });

    testWidgets('delete: cancel keeps it, the bin removes it', (tester) async {
      final state = await pumpApp(tester);
      await state.addCharacter('Bogumił');
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Bogumił'));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.delete);
      await tapLabel(tester, pl.cancel);
      expect(state.records, hasLength(1));
      await tester.longPress(find.text('Bogumił'));
      await tester.pumpAndSettle();
      await tapLabel(tester, pl.delete);
      await tapLabel(tester, pl.delete);
      expect(state.records, isEmpty);
    });
  });

  group('last used character', () {
    testWidgets('a fresh store opens on the list', (tester) async {
      await pumpApp(tester);
      expect(find.byType(FloatingActionButton), findsOneWidget);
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
      expect(_sheet, findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Bogumił'), findsOneWidget);
      expect(_sheet, findsNothing);
    });

    testWidgets('an unknown route still lands on the list', (tester) async {
      final state = await pumpApp(tester);
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed<void>('/nie-ma-takiej');
      await tester.pumpAndSettle();
      expect(byIconLabel(pl.charactersEmptySemantic), findsWidgets);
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
      expect(byIconLabel(pl.charactersEmptySemantic), findsOneWidget);
    });
  });

  testWidgets(
    'the floating back button of a window covers no state chip',
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
    (tester) async {
      await pumpCharacterScreen(tester);
      final back = tester.getRect(find.byType(BackButton));
      for (final chip in find.byType(FilterChip).evaluate()) {
        final rect = tester.getRect(find.byWidget(chip.widget));
        expect(rect.overlaps(back), isFalse);
      }
    },
  );

  group('character screen: nothing scrolls', () {
    // 44 px targets (WCAG 2.5.5) do not fit a 320 px wide screen at once, so
    // there the sheet scrolls; from a common phone up it still does not.
    for (final (size, fits) in const <(Size, bool)>[
      (Size(360, 740), true),
      (Size(320, 568), false),
    ]) {
      testWidgets('a maximal character on $size, fits: $fits', (tester) async {
        tester.view.physicalSize = size;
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
        final scroll = tester.state<ScrollableState>(
          find
              .descendant(
                of: find.byType(Scaffold),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(scroll.position.maxScrollExtent, fits ? 0 : greaterThan(0));
      });
    }
  });
}
