/// Formats a timestamp as `yyyy-MM-dd HH:mm`, locale-invariant.
///
/// Deliberately not `intl`'s `DateFormat`: the history log is a technical
/// audit trail, and a stable, sortable shape reads the same in both
/// languages.
String formatCzas(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} '
      '${two(t.hour)}:${two(t.minute)}';
}
