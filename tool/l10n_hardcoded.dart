import 'dart:io';

import 'l10n_violation.dart';

/// Argument names that put a string on screen.
const List<String> kUiArguments = <String>[
  'tooltip',
  'labelText',
  'hintText',
  'helperText',
  'semanticLabel',
];

/// Constructors that put their positional string on screen. `pw.Text` is
/// the PDF renderer's — without it a hardcoded English label in the print
/// layout would slip past rule 2's diacritic test.
const List<String> kUiConstructors = <String>['Text(', 'pw.Text('];

final RegExp _polishLetter = RegExp('[ąćęłńóśźżĄĆĘŁŃÓŚŹŻ]');
final RegExp _polishContent = RegExp(r'lib/content/\w+_pl\.dart$');
final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _interpolation = RegExp(r'\$\{[^}]*\}|\$[A-Za-z_]\w*');
final RegExp _stringLiteral = RegExp(r"'((?:[^'\\\n]|\\.)*)'");

/// Strips comments so Polish prose in documentation never trips rule 2.
///
/// Deliberately simple: this is a lint, not a parser. It handles `//`,
/// `///` and block comments, and leaves string contents alone.
String stripComments(String line, {required bool inBlock}) {
  if (inBlock) return '';
  final slashes = line.indexOf('//');
  if (slashes < 0) return line;
  // Only a `//` outside a string literal starts a comment.
  var quote = false;
  for (var i = 0; i < line.length - 1; i++) {
    final ch = line[i];
    if (ch == r'\') {
      i++;
      continue;
    }
    if (ch == "'" || ch == '"') quote = !quote;
    if (!quote && ch == '/' && line[i + 1] == '/') return line.substring(0, i);
  }
  return line;
}

/// Rule 2: no user-visible string literal outside the ARB files.
///
/// The Polish rule book texts in `lib/content/*_pl.dart` are skipped: each has
/// an `_en.dart` twin, and `test/content_test.dart` fails when either language
/// misses an entry. The twins stay checked, so Polish cannot slip into them.
List<Violation> checkNoHardcodedStrings(Directory lib) {
  final out = <Violation>[];
  final files =
      lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.contains('/l10n/generated/'))
          .where((f) => !_polishContent.hasMatch(f.path))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    var inBlock = false;
    final lines = f.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i];
      if (raw.trimLeft().startsWith('/*')) inBlock = true;
      final code = stripComments(raw, inBlock: inBlock);
      if (raw.contains('*/')) inBlock = false;
      for (final m in _stringLiteral.allMatches(code)) {
        final value = m.group(1)!;
        if (value.isEmpty) continue;
        final before = code.substring(0, m.start);
        final isUiArg = kUiArguments.any(
          (a) => before.trimRight().endsWith('$a:'),
        );
        final isUiCtor = kUiConstructors.any(before.trimRight().endsWith);
        // Numbers, signs and interpolated values carry no words to
        // translate: `'${i + 1}'`, `'+1 '`, `'$value'`.
        final words = value.replaceAll(_interpolation, '');
        if (!_letter.hasMatch(words)) continue;
        if (_polishLetter.hasMatch(value)) {
          out.add(
            Violation(
              rule: 'hardcoded-string',
              file: f.path,
              line: i + 1,
              detail: 'Polish text "$value" belongs in lib/l10n/*.arb',
            ),
          );
        } else if (isUiArg || isUiCtor) {
          out.add(
            Violation(
              rule: 'hardcoded-string',
              file: f.path,
              line: i + 1,
              detail: 'on-screen text "$value" belongs in lib/l10n/*.arb',
            ),
          );
        }
      }
    }
  }
  return out;
}
