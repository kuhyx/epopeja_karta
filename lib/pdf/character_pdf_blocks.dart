part of 'character_pdf.dart';

/// A labelled box with one large number — the four Współczynniki and the
/// OCHR pair, which are what a player reads mid-roll.
pw.Widget _liczba(String label, String value, PdfFonts f) => pw.Expanded(
  child: pw.Container(
    margin: const pw.EdgeInsets.only(right: 4),
    padding: const pw.EdgeInsets.all(_pad),
    decoration: _box,
    child: pw.Column(
      children: <pw.Widget>[
        pw.Text(label, style: _s(f, size: 8)),
        pw.SizedBox(height: 2),
        pw.Text(value, style: _s(f, size: 18, bold: true)),
      ],
    ),
  ),
);

pw.Widget _wspolczynniki(Character c, AppLocalizations l, PdfFonts f) => pw.Row(
  children: <pw.Widget>[
    _liczba(intFieldLabel(l, IntField.cialo), '${c.cialo}', f),
    _liczba(intFieldLabel(l, IntField.rozum), '${c.rozum}', f),
    _liczba(intFieldLabel(l, IntField.wola), '${c.wola}', f),
    _liczba(intFieldLabel(l, IntField.fama), '${c.fama}', f),
  ],
);

/// A row of circles, [wypelnione] of [ile] inked in — a resource track the
/// player can pencil in at the table without redrawing the sheet.
pw.Widget _pipsy(int wypelnione, int ile) => pw.Row(
  children: <pw.Widget>[
    for (var i = 0; i < ile; i++)
      pw.Container(
        width: 8,
        height: 8,
        margin: const pw.EdgeInsets.only(right: 3),
        decoration: pw.BoxDecoration(
          shape: pw.BoxShape.circle,
          border: pw.Border.all(width: _hairline),
          color: i < wypelnione ? PdfColors.black : PdfColors.white,
        ),
      ),
  ],
);

pw.Widget _tor(String label, int wartosc, int max, PdfFonts f) {
  final naglowek = '$label  $wartosc/$max';
  return pw.Expanded(
    child: pw.Container(
      margin: const pw.EdgeInsets.only(right: 4),
      padding: const pw.EdgeInsets.all(_pad),
      decoration: _box,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Text(naglowek, style: _s(f, size: 8)),
          pw.SizedBox(height: 3),
          _pipsy(wartosc, max),
        ],
      ),
    ),
  );
}

pw.Widget _zasoby(Character c, AppLocalizations l, PdfFonts f) => pw.Row(
  children: <pw.Widget>[
    _liczba(intFieldLabel(l, IntField.ochr), '${c.ochr}/${c.ochrMax}', f),
    _tor(intFieldLabel(l, IntField.pp), c.pp, Character.maxPP, f),
    _tor(
      intFieldLabel(l, IntField.wiarygodnosc),
      c.wiarygodnosc,
      Character.maxWiarygodnosc,
      f,
    ),
  ],
);

/// A tick box, inked when [zaznaczone]; drawn rather than typed so it does
/// not depend on a symbol glyph surviving the font subset.
pw.Widget _checkbox({required bool zaznaczone}) => pw.Container(
  width: 8,
  height: 8,
  margin: const pw.EdgeInsets.only(right: 4),
  decoration: pw.BoxDecoration(
    border: pw.Border.all(width: _hairline),
    color: zaznaczone ? PdfColors.black : PdfColors.white,
  ),
);

pw.Widget _sekcja(String tytul, pw.Widget child, PdfFonts f) => pw.Column(
  crossAxisAlignment: pw.CrossAxisAlignment.start,
  children: <pw.Widget>[
    pw.Text(tytul.toUpperCase(), style: _s(f, size: 8, bold: true)),
    pw.SizedBox(height: 2),
    child,
  ],
);

pw.Widget _stany(Character c, AppLocalizations l, PdfFonts f) => _sekcja(
  l.sekcjaStany,
  pw.Row(
    children: <pw.Widget>[
      for (final s in Stan.values)
        pw.Padding(
          padding: const pw.EdgeInsets.only(right: 12),
          child: pw.Row(
            children: <pw.Widget>[
              _checkbox(zaznaczone: c.stany.contains(s)),
              pw.Text(stanLabel(l, s), style: _s(f)),
            ],
          ),
        ),
    ],
  ),
  f,
);

pw.Widget _wiersz(List<pw.Widget> komorki) => pw.Row(children: komorki);

pw.Widget _komorka(
  String tekst,
  PdfFonts f, {
  int flex = 1,
  bool bold = false,
}) => pw.Expanded(
  flex: flex,
  child: pw.Container(
    // A fixed content height, so an empty cell keeps the row's height
    // instead of collapsing its border into a doubled hairline.
    height: _wierszWys,
    alignment: pw.Alignment.centerLeft,
    padding: const pw.EdgeInsets.symmetric(horizontal: _pad),
    decoration: _box,
    child: pw.Text(
      tekst,
      maxLines: 1,
      overflow: pw.TextOverflow.clip,
      style: _s(f, bold: bold),
    ),
  ),
);
