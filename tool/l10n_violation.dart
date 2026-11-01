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
