import 'package:epopeja_karta/models/character.dart';
import 'package:flutter_test/flutter_test.dart';
import 'label_finders.dart';
import 'support.dart';
import 'widget_helpers.dart';

void main() {
  group('character screen: rollUczucie effects', () {
    testWidgets('a middling roll shows no effect and the check dismisses it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[5]),
      );
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, 'Mercedes');
      await tapVisible(tester, byIconLabel(pl.rollFeeling));
      expect(byIconLabel(pl.efektBrak), findsOneWidget);
      await tapLabel(tester, pl.ok);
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
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, 'Mercedes');
      await tapVisible(tester, byIconLabel(pl.rollFeeling));
      expect(byIconLabel(pl.efektPoglebienie), findsOneWidget);
      await tapLabel(tester, pl.ok);
      expect(
        state.records.single.current.romanse.single.uczucieBG,
        Uczucie.zauroczenie,
      );
    });

    testWidgets('Jasność Umysłu: keep keeps everything', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[9]),
      );
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, 'Mercedes');
      await tapVisible(tester, byIconLabel(pl.rollFeeling));
      expect(byIconLabel(pl.efektJasnosc), findsOneWidget);
      await tapLabel(tester, pl.jasnoscKeep);
      expect(state.records.single.current.pp, 0);
      expect(state.records.single.current.romanse, hasLength(1));
    });

    testWidgets('Jasność Umysłu: weaken from Zainteresowanie ends it', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[9]),
      );
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, 'Mercedes');
      await tapVisible(tester, byIconLabel(pl.rollFeeling));
      await tapLabel(tester, pl.jasnoscWeaken);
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
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, 'Mercedes', kosc: 'k8');
      await tapVisible(tester, byIconLabel(pl.rollFeeling));
      expect(byIconLabel(pl.efektJasnosc), findsOneWidget);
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
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, 'Mercedes', kosc: 'k4');
      await tapVisible(tester, byIconLabel(pl.rollFeeling));
      expect(byIconLabel(pl.efektFrenezja), findsOneWidget);
      await tapLabel(tester, pl.ok);
      expect(
        state.records.single.current.romanse.single.uczucieBG,
        Uczucie.obsesja,
      );
    });
  });
}
