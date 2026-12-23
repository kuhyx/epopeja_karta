part of 'character_pdf.dart';

/// Height of the boxes with a number, and of the two resource tracks.
const double _polWys = 46;

/// Name and Pochodzenie as ruled lines, with Poziom boxed at their right.
pw.Widget _naglowek(Character c, AppLocalizations l, PdfFonts f) => pw.Row(
  children: <pw.Widget>[
    pw.Expanded(
      child: pw.Column(
        children: <pw.Widget>[
          _linijka(l.imie, <String>[c.name], f, wys: 28, size: 18, bold: true),
          _linijka(l.pochodzenie, <String>[pochodzenieTekst(l, c)], f),
        ],
      ),
    ),
    pw.SizedBox(width: 8),
    pw.SizedBox(
      width: 100,
      child: _liczba(intFieldLabel(l, IntField.poziom), '${c.poziom}', f),
    ),
  ],
);

/// Every Postawa, three to a line, the player's own one on a line of its
/// own, and always a blank line: awans gives further ones.
pw.Widget _postawy(Character c, AppLocalizations l, PdfFonts f) {
  const naLinii = 3;
  final nazwy = postawyNazwy(l, c.postawyId, '');
  final linie = <List<String>>[
    for (var i = 0; i < nazwy.length; i += naLinii)
      <String>[
        for (var j = i; j < i + naLinii; j++)
          if (j < nazwy.length) nazwy[j] else '',
      ],
    if (c.postawa.isNotEmpty) <String>[c.postawa],
    const <String>[''],
  ];
  return pw.Column(
    children: <pw.Widget>[
      for (var i = 0; i < linie.length; i++)
        _linijka(i == 0 ? l.postawy : '', linie[i], f, wys: 18),
    ],
  );
}

/// A box with [label] above [value], the value at the left so that the new
/// one fits next to it once the old one is struck out.
pw.Widget _liczba(String label, String value, PdfFonts f) => pw.Container(
  height: _polWys,
  padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
  decoration: _box,
  child: pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: <pw.Widget>[
      pw.Text(label, style: _s(f, size: 8)),
      pw.Spacer(),
      pw.Text(value, style: _s(f, size: 18, bold: true)),
    ],
  ),
);

/// Boxes side by side, each [pola] entry with its share of the width.
pw.Widget _rzad(List<(int, pw.Widget)> pola) => pw.Row(
  children: <pw.Widget>[
    for (var i = 0; i < pola.length; i++) ...<pw.Widget>[
      if (i > 0) pw.SizedBox(width: 4),
      pw.Expanded(flex: pola[i].$1, child: pola[i].$2),
    ],
  ],
);

pw.Widget _wspolczynniki(Character c, AppLocalizations l, PdfFonts f) =>
    _rzad(<(int, pw.Widget)>[
      for (final (pole, wartosc) in <(IntField, int)>[
        (IntField.cialo, c.cialo),
        (IntField.rozum, c.rozum),
        (IntField.wola, c.wola),
        (IntField.fama, c.fama),
      ])
        (1, _liczba(intFieldLabel(l, pole), '$wartosc', f)),
    ]);

/// A resource track: the printed state as a number, and [max] circles to
/// fill in. They are all empty, because a printed dot cannot be rubbed out
/// when the resource goes down.
pw.Widget _tor(String label, int wartosc, int max, PdfFonts f) {
  final stan = '$wartosc/$max';
  return pw.Container(
    height: _polWys,
    padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: _box,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Row(
          children: <pw.Widget>[
            pw.Text(label, style: _s(f, size: 8)),
            pw.SizedBox(width: 6),
            pw.Text(stan, style: _s(f, size: 11, bold: true)),
          ],
        ),
        pw.Spacer(),
        pw.Row(
          children: <pw.Widget>[
            for (var i = 0; i < max; i++)
              pw.Container(
                width: 13,
                height: 13,
                margin: const pw.EdgeInsets.only(right: 4),
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  border: pw.Border.all(width: _hairline),
                ),
              ),
          ],
        ),
        pw.SizedBox(height: 3),
      ],
    ),
  );
}

pw.Widget _zasoby(Character c, AppLocalizations l, PdfFonts f) =>
    _rzad(<(int, pw.Widget)>[
      (
        5,
        _liczba(intFieldLabel(l, IntField.ochr), '${c.ochr}/${c.ochrMax}', f),
      ),
      (5, _tor(intFieldLabel(l, IntField.pp), c.pp, Character.maxPP, f)),
      (
        9,
        _tor(
          intFieldLabel(l, IntField.wiarygodnosc),
          c.wiarygodnosc,
          Character.maxWiarygodnosc,
          f,
        ),
      ),
    ]);

/// A box to tick. One already [zaznaczone] gets a small dot, which leaves
/// room to strike it out; it is drawn rather than typed so that it does not
/// depend on a symbol glyph surviving the font subset.
pw.Widget _checkbox({required bool zaznaczone}) => pw.Container(
  width: 12,
  height: 12,
  margin: const pw.EdgeInsets.only(right: 5),
  alignment: pw.Alignment.center,
  decoration: _box,
  child: zaznaczone
      ? pw.Container(
          width: 5,
          height: 5,
          decoration: const pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            color: PdfColors.black,
          ),
        )
      : null,
);

/// Height of a section title, the space under it included.
const double _tytulWys = 13;

pw.Widget _tytul(String tytul, PdfFonts f) => pw.SizedBox(
  height: _tytulWys,
  child: pw.Text(tytul.toUpperCase(), style: _s(f, size: 8, bold: true)),
);

pw.Widget _stany(Character c, AppLocalizations l, PdfFonts f) => pw.Column(
  crossAxisAlignment: pw.CrossAxisAlignment.start,
  children: <pw.Widget>[
    _tytul(l.sekcjaStany, f),
    pw.Row(
      children: <pw.Widget>[
        for (final s in Stan.values)
          pw.Expanded(
            child: pw.Row(
              children: <pw.Widget>[
                _checkbox(zaznaczone: c.stany.contains(s)),
                pw.Text(
                  stanLabel(l, s),
                  style: _s(f, bold: c.stany.contains(s)),
                ),
              ],
            ),
          ),
      ],
    ),
  ],
);
