import 'package:epopeja_karta/ui/character_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_helpers.dart';

/// Pixel 6a: 1080x2400 physical px at 2.625 dpr, with the real status bar
/// (132 px) and gesture bar (63 px) insets.
void _pixel6a(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2400)
    ..devicePixelRatio = 2.625
    ..padding = const FakeViewPadding(top: 132, bottom: 63)
    ..viewPadding = const FakeViewPadding(top: 132, bottom: 63);
  addTearDown(tester.view.reset);
}

/// Largest `maxScrollExtent` among the vertical scrollables on screen.
double _verticalExtent(WidgetTester tester) {
  var worst = 0.0;
  for (final e in find.byType(Scrollable).evaluate()) {
    final s = tester.state<ScrollableState>(find.byWidget(e.widget));
    if (s.position.axis == Axis.vertical) {
      worst = worst > s.position.maxScrollExtent
          ? worst
          : s.position.maxScrollExtent;
    }
  }
  return worst;
}

void main() {
  group('character list fits one screen (Pixel 6a)', () {
    testWidgets('40 characters: no vertical scrolling, paged by swipe', (
      tester,
    ) async {
      _pixel6a(tester);
      final state = await pumpApp(tester);
      for (var i = 0; i < 40; i++) {
        await state.addCharacter('Postać ${i.toString().padLeft(2, '0')}');
      }
      await tester.pumpAndSettle();

      expect(find.byType(CharacterListScreen), findsOneWidget);
      expect(_verticalExtent(tester), 0);
      expect(find.text('Postać 00'), findsOneWidget);
      expect(find.text('Postać 39'), findsNothing);

      // The add button stays tappable above the gesture bar.
      final fab = tester.getRect(find.byType(FloatingActionButton));
      expect(fab.bottom, lessThanOrEqualTo(2400 / 2.625 - 63 / 2.625));

      await tester.drag(find.byType(PageView), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(_verticalExtent(tester), 0);
      expect(find.text('Postać 00'), findsNothing);
    });

    testWidgets('a tile opens its sheet; long-press offers delete', (
      tester,
    ) async {
      _pixel6a(tester);
      final state = await pumpApp(tester);
      await state.addCharacter('Bogumił');
      await tester.pumpAndSettle();
      expect(_verticalExtent(tester), 0);

      await tester.longPress(find.text('Bogumił'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usuń'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usuń').last);
      await tester.pumpAndSettle();
      expect(state.records, isEmpty);

      await state.addCharacter('Ewa');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ewa'));
      await tester.pumpAndSettle();
      expect(find.text('Współczynniki'), findsOneWidget);
    });
  });
}
