part of 'character_pdf.dart';

/// [tekst] in one line of height [wys], shrunk when it is too long: a clipped
/// name would make the sheet quietly wrong. Empty text stays blank paper.
pw.Widget _tekst(String tekst, double wys, pw.TextStyle styl) => pw.SizedBox(
  height: wys,
  child: tekst.isEmpty
      ? null
      : pw.FittedBox(
          fit: pw.BoxFit.scaleDown,
          alignment: pw.Alignment.centerLeft,
          child: pw.Text(tekst, style: styl),
        ),
);

/// A ruled line to write on: a small [label], then whatever is known already.
pw.Widget _linijka(
  String label,
  List<String> wartosci,
  PdfFonts f, {
  double wys = _linia,
  double size = 10,
  bool bold = false,
}) => pw.Container(
  height: wys,
  decoration: const pw.BoxDecoration(
    border: pw.Border(bottom: pw.BorderSide(width: _hairline)),
  ),
  child: pw.Row(
    children: <pw.Widget>[
      pw.SizedBox(width: 58, child: pw.Text(label, style: _s(f, size: 8))),
      for (final w in wartosci)
        pw.Expanded(
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(right: _pad),
            child: _tekst(w, wys, _s(f, size: size, bold: bold)),
          ),
        ),
    ],
  ),
);

/// Blank ruled lines from the top of the free space down to its end.
pw.Widget _linie() => pw.CustomPaint(
  painter: (canvas, size) {
    canvas
      ..setStrokeColor(PdfColors.black)
      ..setLineWidth(_hairline / 2);
    // The epsilon keeps the last line when the space is a whole number of
    // lines and rounding left it a hair short.
    for (var y = size.y - _linia; y > -0.01; y -= _linia) {
      canvas
        ..drawLine(0, max(y, 0), size.x, max(y, 0))
        ..strokePath();
    }
  },
);

/// Height of one printed line of wrapped text.
const double _wersWys = 12.5;

/// Breaks [tekst] into lines of at most [szer] points.
///
/// The `pdf` package can wrap by itself, but it cannot tell how many lines
/// came out, and both the ruled lines below a text and the "…" of a cut one
/// depend on that.
List<String> _wersy(
  pw.Context context,
  String tekst,
  double szer,
  PdfFonts f, {
  required int limit,
}) {
  final font = f.regular.getFont(context);
  bool miesci(String s) => font.stringMetrics(s).advanceWidth * 9 <= szer;
  final wersy = <String>[];
  for (final akapit in tekst.trim().split('\n')) {
    var wers = '';
    for (final slowo in akapit.split(' ')) {
      final dluzszy = wers.isEmpty ? slowo : '$wers $slowo';
      if (wers.isEmpty || miesci(dluzszy)) {
        wers = dluzszy;
      } else {
        wersy.add(wers);
        wers = slowo;
      }
    }
    wersy.add(wers);
  }
  if (wersy.length <= limit) return wersy;
  return <String>[...wersy.take(limit - 1), '${wersy[limit - 1]} …'];
}

/// Lines made by [_wersy], each exactly [_wersWys] high.
List<pw.Widget> _akapit(List<String> wersy, PdfFonts f) => <pw.Widget>[
  for (final w in wersy) _tekst(w, _wersWys, _s(f)),
];
