import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'widget_helpers.dart';

/// Long-presses the glyph labelled [label] and returns the tooltip it shows.
Future<String?> _tipOf(WidgetTester tester, String label) async {
  final glyph = byIconLabel(label).last;
  await tester.ensureVisible(glyph);
  await tester.pumpAndSettle();
  final tip = find.ancestor(of: glyph, matching: find.byType(Tooltip));
  if (tip.evaluate().isEmpty) return null;
  return tester.widget<Tooltip>(tip.first).message;
}

/// textgate's one-word tooltip exception: icons whose meaning is not
/// obvious name themselves on long-press, in one word.
void main() {
  group('one-word tooltips', () {
    testWidgets('history glyph shows its word on long-press', (tester) async {
      await pumpCharacterScreen(tester);
      await tester.longPress(byIconLabel(pl.historyTooltip));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(pl.tooltip_history), findsOneWidget);
    });

    testWidgets('sheet glyphs carry their tooltip word', (tester) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await state.setBron(id, 0, kosc: KoscBroni.k8, palna: true);
      await tester.pumpAndSettle();
      expect(await _tipOf(tester, pl.bronPalnaSemantic), pl.tooltip_firearm);
      expect(await _tipOf(tester, pl.rzutObrazenSemantic), pl.tooltip_roll);
    });

    testWidgets('every tooltip is one word', (tester) async {
      await pumpCharacterScreen(tester);
      final messages = <String>[
        for (final e in find.byType(Tooltip).evaluate())
          (e.widget as Tooltip).message ?? '',
      ];
      expect(messages, isNotEmpty);
      for (final m in messages) {
        expect(m, matches(RegExp(r'^[^\s.!?,;:]{1,20}$')));
      }
    });
  });
}
