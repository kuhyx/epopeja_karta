/// Fails the build when the UI is not fully localised.
///
/// This exists because a *mixed-language* UI is invisible to the usual
/// checks. The bug that prompted it: every message in `app_pl.arb` had an
/// English twin and was rendered correctly — but `lib/models/labels.dart`
/// hardcoded the game vocabulary in Polish, so on an `en` system the sheet
/// showed Polish terms next to "Occupied points". Key parity passes on that
/// tree. Rule 2 is the one that catches it.
///
/// Run: `dart run tool/check_l10n.dart`
library;

import 'dart:convert';
import 'dart:io';

/// Keys whose two translations are legitimately identical.
///
/// Rulebook proper nouns dominate: several Pochodzenia are Latin or French
/// loans that an English edition would keep verbatim. Inventing a different
/// English word purely to satisfy rule 3 would make the sheet worse.
const Set<String> kSameInBothLocales = <String>{
  // Abbreviations and pure punctuation layouts, with no words to translate.
  'ok',
  'polePP',
  'histNumber',
  'histWybor',
  'uslugaOpis',
  'romansePodsumowanie',
  // Rulebook proper nouns: Latin or French loans an English edition of the
  // starter would keep verbatim.
  'pochNazwaInfamis',
  'pochNazwaAmant',
  'pochNazwaPlenipotent',
  'pochNazwaStudent',
  'postawaNazwaMedium',
};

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
final RegExp _stringLiteral = RegExp(r"'((?:[^'\\\n]|\\.)*)'");

/// One rule violation, reported with the file and line that caused it.
class Violation {
  /// Creates a violation of [rule] at [file]:[line].
  const Violation({
    required this.rule,
    required this.file,
    required this.line,
    required this.detail,
  });

  /// Which of the four rules failed.
  final String rule;

  /// Offending file, or the ARB pair for key-level rules.
  final String file;

  /// 1-based line number, or 0 when the rule is not line-scoped.
  final int line;

  /// What exactly was wrong.
  final String detail;

  @override
  String toString() => '$file${line > 0 ? ':$line' : ''}  [$rule]\n    $detail';
}

/// Reads an ARB file, returning only its messages — `@@locale` and the
/// `@key` placeholder metadata are dropped. Metadata legitimately lives in
/// the template locale alone, so comparing it would flag a non-problem;
/// what actually matters is checked by [checkPlaceholderParity].
Map<String, String> readArb(String path) {
  final raw = jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
  return <String, String>{
    for (final e in raw.entries)
      if (!e.key.startsWith('@') && e.value is String)
        e.key: e.value! as String,
  };
}

/// Rule 1: both locales declare exactly the same messages.
List<Violation> checkKeyParity(Map<String, String> pl, Map<String, String> en) {
  final onlyPl = pl.keys.toSet().difference(en.keys.toSet());
  final onlyEn = en.keys.toSet().difference(pl.keys.toSet());
  return <Violation>[
    for (final k in onlyPl.toList()..sort())
      Violation(
        rule: 'key-parity',
        file: 'lib/l10n/app_en.arb',
        line: 0,
        detail: 'missing message "$k" (present in app_pl.arb)',
      ),
    for (final k in onlyEn.toList()..sort())
      Violation(
        rule: 'key-parity',
        file: 'lib/l10n/app_pl.arb',
        line: 0,
        detail: 'missing message "$k" (present in app_en.arb)',
      ),
  ];
}

/// Rule 1b: a translation may reorder placeholders but never drop or
/// invent one — that silently loses a value on screen.
List<Violation> checkPlaceholderParity(
  Map<String, String> pl,
  Map<String, String> en,
) {
  final braced = RegExp(r'\{([a-zA-Z0-9_]+)\}');
  Set<String> names(String s) =>
      braced.allMatches(s).map((m) => m.group(1)!).toSet();
  return <Violation>[
    for (final k in pl.keys)
      if (en.containsKey(k) &&
              names(pl[k]!).difference(names(en[k]!)).isNotEmpty ||
          en.containsKey(k) &&
              names(en[k]!).difference(names(pl[k]!)).isNotEmpty)
        Violation(
          rule: 'placeholder-parity',
          file: 'lib/l10n/app_en.arb',
          line: 0,
          detail:
              '"$k" uses ${names(pl[k]!).toList()..sort()} in pl but '
              '${names(en[k]!).toList()..sort()} in en',
        ),
  ];
}

/// Rule 3: no key is left with the same text in both locales.
List<Violation> checkActuallyTranslated(
  Map<String, String> pl,
  Map<String, String> en,
) => <Violation>[
  for (final k in pl.keys)
    if (!kSameInBothLocales.contains(k) && pl[k] == en[k])
      Violation(
        rule: 'untranslated',
        file: 'lib/l10n/app_en.arb',
        line: 0,
        detail:
            '"$k" is identical in both locales ("${pl[k]}") — translate it '
            'or add it to kSameInBothLocales with a reason',
      ),
];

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
List<Violation> checkNoHardcodedStrings(Directory lib) {
  final out = <Violation>[];
  final files =
      lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.contains('/l10n/generated/'))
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

/// Rule 4: the coverage test renders every message.
///
/// `test/l10n_test.dart` calls each getter by hand — the only way to reach
/// 100% coverage of the generated locale classes. Comparing its entry count
/// with the ARB key count makes it impossible to add a message without
/// covering it in both locales.
List<Violation> checkEveryMessageIsTested(Map<String, String> pl) {
  const path = 'test/l10n_test.dart';
  final source = File(path).readAsStringSync();
  final start = source.indexOf('<String>[');
  final end = source.indexOf('];', start);
  final body = source.substring(start, end);
  final tested = RegExp(r'\bl\.[a-zA-Z0-9_]+').allMatches(body).length;
  final expected = pl.length;
  if (tested == expected) return const <Violation>[];
  return <Violation>[
    Violation(
      rule: 'untested-message',
      file: path,
      line: 0,
      detail:
          '_allMessages renders $tested messages but app_pl.arb declares '
          '$expected — every message must be exercised in both locales',
    ),
  ];
}

void main() {
  final pl = readArb('lib/l10n/app_pl.arb');
  final en = readArb('lib/l10n/app_en.arb');
  final violations = <Violation>[
    ...checkKeyParity(pl, en),
    ...checkPlaceholderParity(pl, en),
    ...checkNoHardcodedStrings(Directory('lib')),
    ...checkActuallyTranslated(pl, en),
    ...checkEveryMessageIsTested(pl),
  ];
  if (violations.isEmpty) {
    stdout.writeln(
      'l10n OK — ${pl.length} messages, pl + en, nothing hardcoded.',
    );
    return;
  }
  stderr.writeln('${violations.length} localisation problem(s):\n');
  violations.forEach(stderr.writeln);
  exit(1);
}
