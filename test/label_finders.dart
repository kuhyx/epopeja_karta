import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/ui/content_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Polish messages, the language the app pins; tests look controls up by
/// the spoken label they carry instead of by painted text.
final AppLocalizationsPl pl = AppLocalizationsPl();

/// The glyph whose spoken label is [label].
Finder byIconLabel(String label) => find.byWidgetPredicate(
  (w) => w is Icon && w.semanticLabel == label,
  description: 'Icon labelled "$label"',
);

/// Taps the control carrying the glyph labelled [label].
Future<void> tapLabel(WidgetTester tester, String label) async {
  await tester.tap(byIconLabel(label).last);
  await tester.pumpAndSettle();
}

/// Two or more letters in a row: a word. Die notation (`k6`), numbers,
/// arrows and dashes are not words.
final RegExp _word = RegExp(r'\p{L}{2,}', unicode: true);

/// One tooltip word: no whitespace or sentence punctuation, 20 chars max.
final RegExp _oneWord = RegExp(r'^[^\s.!?,;:]{1,20}$');

/// Every painted string on screen that holds a word and is not marked as
/// content ([ContentText]) or typed by the user ([EditableText]).
List<String> wordsOnScreen() {
  final out = <String>[];
  for (final e in find.byType(RichText).evaluate()) {
    final under = find.ancestor(
      of: find.byWidget(e.widget),
      matching: find.byWidgetPredicate(
        (w) => w is ContentText || w is EditableText,
      ),
    );
    if (under.evaluate().isNotEmpty) continue;
    final text = (e.widget as RichText).text.toPlainText();
    if (_word.hasMatch(text)) out.add(text);
  }
  // textgate's one-word tooltip exception: a single word naming a glyph
  // is allowed; anything longer still counts as painted text.
  for (final e in find.byType(Tooltip).evaluate()) {
    final message = (e.widget as Tooltip).message ?? '';
    if (_word.hasMatch(message) && !_oneWord.hasMatch(message)) {
      out.add('tooltip: $message');
    }
  }
  return out;
}

/// Fails when anything but content paints a word.
void expectNoWords() => expect(wordsOnScreen(), isEmpty);
