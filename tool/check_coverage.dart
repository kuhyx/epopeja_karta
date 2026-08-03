import 'dart:io';

/// Parses `coverage/lcov.info`, prints the line-coverage percentage and exits
/// non-zero (listing every uncovered line) unless coverage is exactly 100%.
///
/// Nothing is excluded — `lib/l10n/generated/**` is counted like any other
/// source, and `test/l10n_test.dart` covers it. Generated code is still code
/// that ships, and a path exclusion here (or `// coverage:ignore` comments in
/// files that `flutter gen-l10n` overwrites) would hide it.
void main() {
  final file = File('coverage/lcov.info');
  if (!file.existsSync()) {
    stderr.writeln(
      'coverage/lcov.info not found — run `flutter test --coverage` first.',
    );
    exit(1);
  }
  var covered = 0;
  var total = 0;
  String? currentFile;
  final uncovered = <String>[];
  for (final rawLine in file.readAsLinesSync()) {
    if (rawLine.startsWith('SF:')) {
      currentFile = rawLine.substring(3);
      continue;
    }
    if (!rawLine.startsWith('DA:') || currentFile == null) continue;
    final parts = rawLine.substring(3).split(',');
    final hits = int.parse(parts[1]);
    total++;
    if (hits > 0) {
      covered++;
    } else {
      uncovered.add('$currentFile:${parts[0]}');
    }
  }
  if (total == 0) {
    stderr.writeln('No coverage data found.');
    exit(1);
  }
  final pct = covered * 100 / total;
  stdout.writeln(
    'Line coverage: $covered/$total (${pct.toStringAsFixed(2)}%)',
  );
  if (uncovered.isNotEmpty) {
    stdout.writeln('Uncovered lines:');
    for (final u in uncovered) {
      stdout.writeln('  $u');
    }
    exit(1);
  }
  stdout.writeln('100% line coverage across every source file.');
}
