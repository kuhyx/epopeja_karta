part of 'character_pdf.dart';

/// Height of the small print above a table's columns.
const double _kolumnyWys = 10;

/// Room for the "+N" below a table that does not show all its rows.
const double _ogonWys = 11;

/// Rows no lower than this still take the 9-point text.
const double _minWiersz = 13.5;
const double _maxWiersz = 22;

/// A table with [kolumny] named above it. Rows shorter than the columns, and
/// the empty lists used for free rows, are filled up with blank cells.
class _Tabela {
  const _Tabela({
    required this.tytul,
    required this.kolumny,
    required this.flexy,
    required this.wiersze,
    required this.minWierszy,
  });

  final String tytul;
  final List<String> kolumny;
  final List<int> flexy;
  final List<List<String>> wiersze;

  /// Rows drawn even for a character with none of these.
  final int minWierszy;

  /// Rows on paper: one more than needed, so there is always one to write
  /// in, unless that would pass [limit].
  int ile(int limit) => max(minWierszy, min(wiersze.length + 1, limit));

  int ukryte(int limit) => max(0, wiersze.length - ile(limit));

  /// Height without the rows.
  double narzut(int limit) =>
      _tytulWys + _kolumnyWys + (ukryte(limit) > 0 ? _ogonWys : 0);

  /// The table with at most [limit] rows of height [wys].
  ///
  /// It states how many were dropped — silently truncating would make the
  /// printed sheet quietly wrong.
  pw.Widget rysuj(PdfFonts f, {required int limit, required double wys}) {
    final ogon = '+${ukryte(limit)}';
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        _tytul(tytul, f),
        pw.Row(
          children: <pw.Widget>[
            for (var i = 0; i < kolumny.length; i++)
              pw.Expanded(
                flex: flexy[i],
                child: pw.Padding(
                  padding: const pw.EdgeInsets.only(left: _pad),
                  child: _tekst(kolumny[i], _kolumnyWys, _s(f, size: 7)),
                ),
              ),
          ],
        ),
        for (var w = 0; w < ile(limit); w++)
          pw.Row(
            children: <pw.Widget>[
              for (var i = 0; i < kolumny.length; i++)
                pw.Expanded(
                  flex: flexy[i],
                  child: pw.Container(
                    height: wys,
                    padding: const pw.EdgeInsets.symmetric(horizontal: _pad),
                    decoration: _box,
                    child: _tekst(
                      w < wiersze.length ? wiersze[w][i] : '',
                      wys,
                      _s(f),
                    ),
                  ),
                ),
            ],
          ),
        if (ukryte(limit) > 0) _tekst(ogon, _ogonWys, _s(f, size: 8)),
      ],
    );
  }
}

/// The four slots with their damage die and armour, then what is carried
/// outside them and a blank line for more.
pw.Widget _ekwipunek(
  pw.Context context,
  Character c,
  AppLocalizations l,
  PdfFonts f,
) {
  const wys = 24.0;
  final poza = c.ekwipunekNotes.trim();
  final wersy = poza.isEmpty
      ? const <String>[]
      : _wersy(context, poza, 440, f, limit: 2);
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: <pw.Widget>[
      _Tabela(
        tytul: l.sekcjaEkwipunek,
        kolumny: <String>['', l.uslugaNazwa, l.koscObrazen, l.pancerz],
        flexy: const <int>[1, 18, 5, 4],
        wiersze: <List<String>>[
          for (var i = 0; i < Character.slotyEkwipunku; i++)
            <String>[
              '${i + 1}',
              c.ekwipunek[i].nazwa,
              if (c.ekwipunek[i].bron)
                koscLabel(l, c.ekwipunek[i].kosc!.scianki)
              else
                '',
              if (c.ekwipunek[i].pancerz > 0)
                pancerzLabel(c.ekwipunek[i].pancerz)
              else
                '',
            ],
        ],
        minWierszy: Character.slotyEkwipunku,
      ).rysuj(f, limit: Character.slotyEkwipunku, wys: wys),
      for (var i = 0; i < max(2, wersy.length + 1); i++)
        _linijka(
          i == 0 ? l.pozaSlotami : '',
          <String>[if (i < wersy.length) wersy[i] else ''],
          f,
          size: 9,
        ),
    ],
  );
}

_Tabela _uslugi(Character c, AppLocalizations l) => _Tabela(
  tytul:
      '${l.sekcjaUslugi} — '
      '${l.occupiedPoints('${c.zajetaWiarygodnosc}')}',
  kolumny: <String>[l.uslugaNazwa, l.uslugaKoszt, l.uslugaOkres],
  flexy: const <int>[7, 2, 3],
  wiersze: <List<String>>[
    for (final u in c.uslugi)
      <String>[u.nazwa, '${u.koszt}', okresLabel(l, u.okres)],
  ],
  minWierszy: 4,
);

_Tabela _romanse(Character c, AppLocalizations l) => _Tabela(
  tytul: l.sekcjaRomanse,
  kolumny: <String>[
    l.romansObiekt,
    l.kolUczucieBG,
    l.kolUczucieObiektu,
    l.wzajemnosc,
  ],
  flexy: const <int>[5, 5, 5, 3],
  wiersze: <List<String>>[
    for (final r in c.romanse)
      <String>[
        r.obiekt,
        uczucieLabel(l, r.uczucieBG),
        uczucieObiektuLabel(l, r.uczucieObiektu),
        if (r.wzajemnosc) l.wzajemnosc else '',
      ],
  ],
  minWierszy: 3,
);

/// Usługi, romanse and the notes share what is left of the page.
///
/// A roomy sheet gets tall rows; a crowded one first lowers them, then drops
/// rows (counted by the "+N"), and only then cuts the notes with a "…".
pw.Widget _dol(
  pw.Context context,
  PdfPoint miejsce,
  Character c,
  AppLocalizations l,
  PdfFonts f,
) {
  const minLimit = 4;
  final tabele = <_Tabela>[_uslugi(c, l), _romanse(c, l)];
  final notatki = c.notatki.trim().isEmpty
      ? const <String>[]
      : _wersy(context, c.notatki, miejsce.x, f, limit: 1000);
  final naNotatki = max(2 * _linia, notatki.length * _wersWys + _linia);

  double wolne(int limit) =>
      miejsce.y -
      _tytulWys -
      naNotatki -
      tabele.fold<double>(0, (s, t) => s + t.narzut(limit) + _odstep);
  int ile(int limit) => tabele.fold<int>(0, (s, t) => s + t.ile(limit));

  var limit = kMaxWierszy;
  while (limit > minLimit && wolne(limit) / ile(limit) < _minWiersz) {
    limit--;
  }
  final wys = (wolne(limit) / ile(limit)).clamp(_minWiersz, _maxWiersz);
  final zostaje = wolne(limit) + naNotatki - wys * ile(limit);
  final widoczne = _wersy(
    context,
    c.notatki,
    miejsce.x,
    f,
    limit: max(1, zostaje ~/ _wersWys),
  );
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: <pw.Widget>[
      for (final t in tabele) ...<pw.Widget>[
        t.rysuj(f, limit: limit, wys: wys),
        pw.SizedBox(height: _odstep),
      ],
      _tytul(l.sekcjaNotatki, f),
      if (notatki.isNotEmpty) ..._akapit(widoczne, f),
      pw.Expanded(child: _linie()),
    ],
  );
}
