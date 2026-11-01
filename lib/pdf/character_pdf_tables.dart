part of 'character_pdf.dart';

pw.Widget _ekwipunek(Character c, AppLocalizations l, PdfFonts f) {
  final poza = c.ekwipunekNotes.isEmpty ? l.brak : c.ekwipunekNotes;
  final pozaLabel = '${l.pozaSlotami}: ';
  return _sekcja(
    l.sekcjaEkwipunek,
    pw.Column(
      children: <pw.Widget>[
        for (var i = 0; i < Character.slotyEkwipunku; i++)
          _wiersz(<pw.Widget>[
            _komorka('${i + 1}', f, flex: 0),
            _komorka(
              c.ekwipunek[i].pusty ? l.pustySlot : c.ekwipunek[i].nazwa,
              f,
              flex: 8,
            ),
            _komorka(
              c.ekwipunek[i].bron
                  ? koscLabel(l, c.ekwipunek[i].kosc!.scianki)
                  : '',
              f,
              flex: 2,
              bold: true,
            ),
          ]),
        pw.SizedBox(height: 3),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            pw.Text(pozaLabel, style: _s(f, size: 8, bold: true)),
            pw.Expanded(
              child: pw.Text(
                poza,
                maxLines: 2,
                overflow: pw.TextOverflow.clip,
                style: _s(f),
              ),
            ),
          ],
        ),
      ],
    ),
    f,
  );
}

/// Renders at most [kMaxWierszy] rows and states how many were dropped —
/// silently truncating would make the printed sheet quietly wrong.
pw.Widget _tabela(
  String tytul,
  List<List<int>> flexy,
  List<List<String>> wiersze,
  AppLocalizations l,
  PdfFonts f,
) {
  final widoczne = wiersze.take(kMaxWierszy).toList();
  final ukryte = wiersze.length - widoczne.length;
  final ogon = '+$ukryte';
  return _sekcja(
    tytul,
    pw.Column(
      children: <pw.Widget>[
        if (wiersze.isEmpty)
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text(l.brak, style: _s(f)),
          ),
        for (final w in widoczne)
          _wiersz(<pw.Widget>[
            for (var i = 0; i < w.length; i++)
              _komorka(w[i], f, flex: flexy.first[i]),
          ]),
        if (ukryte > 0)
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text(ogon, style: _s(f, size: 8)),
          ),
      ],
    ),
    f,
  );
}

pw.Widget _uslugi(Character c, AppLocalizations l, PdfFonts f) {
  final naglowek =
      '${l.sekcjaUslugi} — '
      '${l.occupiedPoints('${c.zajetaWiarygodnosc}')}';
  return _tabela(
    naglowek,
    <List<int>>[
      <int>[6, 2, 3],
    ],
    <List<String>>[
      for (final u in c.uslugi)
        <String>[u.nazwa, '${u.koszt}', okresLabel(l, u.okres)],
    ],
    l,
    f,
  );
}

pw.Widget _romanse(Character c, AppLocalizations l, PdfFonts f) => _tabela(
  l.sekcjaRomanse,
  <List<int>>[
    <int>[5, 4, 4, 2],
  ],
  <List<String>>[
    for (final r in c.romanse)
      <String>[
        r.obiekt,
        uczucieLabel(l, r.uczucieBG),
        uczucieObiektuLabel(l, r.uczucieObiektu),
        if (r.wzajemnosc) l.wzajemnosc else '',
      ],
  ],
  l,
  f,
);

pw.Widget _notatki(Character c, AppLocalizations l, PdfFonts f) => _sekcja(
  l.sekcjaNotatki,
  pw.Container(
    width: double.infinity,
    height: 90,
    padding: const pw.EdgeInsets.all(_pad),
    decoration: _box,
    child: pw.Text(
      c.notatki,
      maxLines: 8,
      overflow: pw.TextOverflow.clip,
      style: _s(f),
    ),
  ),
  f,
);
