import 'package:design_system/design_system.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/ui/dialogs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'label_finders.dart';
import 'support.dart';
import 'widget_helpers.dart';

void main() {
  group('character screen: Usługi', () {
    testWidgets('add (tydzień + stała), roll a test, remove', (tester) async {
      final state = await pumpCharacterScreen(
        tester,
        random: SeqRandom(<int>[0, 5]),
      );
      final id = state.records.single.id;

      await openSection(tester, pl.sekcjaUslugi);
      await tapVisible(tester, byIconLabel(pl.addUslugaSemantic).first);
      await enterTextVisible(tester, find.byType(TextField).first, 'Koń BENZ');
      await tapVisible(tester, byIconLabel(pl.save));
      expect(state.characterOf(id).uslugi.single.nazwa, 'Koń BENZ');
      expect(
        find.descendant(
          of: find.byType(UslugiSheet),
          matching: find.text('1/12'),
        ),
        findsOneWidget,
      );

      // A "stała" service occupies points permanently and gets no test
      // button, so only the weekly one can be rolled.
      await tapVisible(tester, byIconLabel(pl.addUslugaSemantic).first);
      await enterTextVisible(tester, find.byType(TextField).first, 'Dom');
      await tapVisible(tester, find.byType(AppMenuField<OkresUslugi>));
      await tapVisible(tester, byIconLabel(pl.okresStala).last);
      await tapVisible(tester, byIconLabel(pl.save));
      expect(state.characterOf(id).uslugi, hasLength(2));
      expect(byIconLabel(pl.testWGSemantic), findsOneWidget);

      await tapVisible(tester, byIconLabel(pl.testWGSemantic));
      expect(byIconLabel(pl.testWGSemantic), findsNWidgets(2));
      expect(find.text('−1'), findsOneWidget);
      await tapLabel(tester, pl.ok);

      await tapVisible(tester, find.byIcon(Icons.delete_outline).first);
      expect(state.characterOf(id).uslugi, hasLength(1));
    });

    testWidgets('koszt above the maximum clamps to 12', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await openSection(tester, pl.sekcjaUslugi);
      await tapVisible(tester, byIconLabel(pl.addUslugaSemantic).first);
      await enterTextVisible(tester, find.byType(TextField).at(1), '99');
      await tapVisible(tester, byIconLabel(pl.save));
      expect(state.records.single.current.uslugi.single.koszt, 12);
    });

    testWidgets('empty nazwa stays empty; koszt below 1 clamps to 1', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      await openSection(tester, pl.sekcjaUslugi);
      await tapVisible(tester, byIconLabel(pl.addUslugaSemantic).first);
      await enterTextVisible(tester, find.byType(TextField).at(1), '0');
      await tapVisible(tester, byIconLabel(pl.save));
      final u = state.records.single.current.uslugi.single;
      expect(u.koszt, 1);
      expect(u.nazwa, isEmpty);
    });

    testWidgets('cancel in the add dialog adds nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await openSection(tester, pl.sekcjaUslugi);
      await tapVisible(tester, byIconLabel(pl.addUslugaSemantic).first);
      await tapVisible(tester, byIconLabel(pl.cancel));
      expect(state.records.single.current.uslugi, isEmpty);
    });
  });

  group('character screen: Romanse', () {
    testWidgets('cancel in the add dialog adds nothing', (tester) async {
      final state = await pumpCharacterScreen(tester);
      await openSection(tester, pl.sekcjaRomanse);
      await tapVisible(tester, byIconLabel(pl.addRomansSemantic).first);
      await tapVisible(tester, byIconLabel(pl.cancel));
      expect(state.records.single.current.romanse, isEmpty);
    });

    testWidgets('empty obiekt is stored empty and shown as a dash', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, '');
      expect(state.records.single.current.romanse.single.obiekt, isEmpty);
      expect(find.text('—'), findsWidgets);
    });

    testWidgets('+/- move uczucieObiektu; wzajemność badge; remove', (
      tester,
    ) async {
      final state = await pumpCharacterScreen(tester);
      final id = state.records.single.id;
      await openSection(tester, pl.sekcjaRomanse);
      await addRomansViaUi(tester, 'Mercedes');

      final card = romansCard('Mercedes');
      await tapVisible(
        tester,
        find.descendant(of: card, matching: find.byIcon(Icons.add)),
      );
      expect(
        state.characterOf(id).romanse.single.uczucieObiektu,
        UczucieObiektu.zainteresowanie,
      );
      expect(byIconLabel(pl.wzajemnosc), findsOneWidget);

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
}
