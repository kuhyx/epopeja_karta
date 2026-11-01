import 'package:epopeja_karta/models/character.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support.dart';
import 'widget_helpers.dart';

void main() {
  group('character screen: rollUczucie effects', () {
    testWidgets('a middling roll shows brak and OK dismisses it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[5]),
      );
      await openSection(tester, 'Romanse');
      await addRomansViaUi(tester, 'Mercedes');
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
      await openSection(tester, 'Romanse');
      await addRomansViaUi(tester, 'Mercedes');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(find.text('Uczucie pogłębia się o jeden stopień'), findsOneWidget);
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
      await openSection(tester, 'Romanse');
      await addRomansViaUi(tester, 'Mercedes');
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
      await openSection(tester, 'Romanse');
      await addRomansViaUi(tester, 'Mercedes');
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
      await openSection(tester, 'Romanse');
      await addRomansViaUi(
        tester,
        'Mercedes',
        uczucieLabel: 'Zauroczenie (k8)',
      );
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
      await openSection(tester, 'Romanse');
      await addRomansViaUi(tester, 'Mercedes', uczucieLabel: 'Obsesja (k4)');
      await tapVisible(tester, find.byIcon(Icons.casino_outlined));
      expect(find.textContaining('Tabela Frenezji'), findsOneWidget);
      await tapVisible(tester, find.text('OK'));
      expect(
        state.records.single.current.romanse.single.uczucieBG,
        Uczucie.obsesja,
      );
    });
  });
}
