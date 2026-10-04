import 'dart:typed_data';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// The two typefaces the printed sheet uses.
///
/// The `pdf` package's built-in Helvetica is WinAnsi-encoded and simply
/// cannot render ł, ą, ę, ś, ż, ź, ć or ń — on a Polish sheet that is not a
/// cosmetic problem. Noto Sans ships subset to Latin + Latin Extended-A in
/// `assets/fonts/`.
class PdfFonts {
  /// Creates the pair used by [buildCharacterPdf].
  const PdfFonts({required this.regular, required this.bold});

  /// Loads the fonts bundled with the app.
  static Future<PdfFonts> load() async => PdfFonts(
    regular: pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
    ),
    bold: pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf')),
  );

  /// Krój podstawowy.
  final pw.Font regular;

  /// Krój półgruby, używany w nagłówkach i wartościach.
  final pw.Font bold;
}

/// Maksymalna liczba wierszy usług i romansów na wydruku.
///
/// Karta ma być **jedną** stroną A4, więc długość musi być ograniczona
/// w danych, a nie dopiero przez łamanie strony.
const int kMaxWierszy = 8;

const double _hairline = 0.8;
const double _pad = 4;
const double _wierszWys = 15;

pw.TextStyle _s(PdfFonts f, {double size = 9, bool bold = false}) =>
    pw.TextStyle(
      font: bold ? f.bold : f.regular,
      fontSize: size,
      color: PdfColors.black,
    );

pw.BoxDecoration get _box => pw.BoxDecoration(
  border: pw.Border.all(width: _hairline),
);

/// Renders [c] as a single-page, black-and-white A4 character sheet.
///
/// Everything is vector: strokes, text and the pip circles. There is no
/// raster content at all, so the result is resolution-independent and prints
/// cleanly at 300 dpi and above. No greys and no fills are used either —
/// a toner-saving mono printer reproduces it exactly.
Future<Uint8List> buildCharacterPdf({
  required Character c,
  required AppLocalizations l,
  required PdfFonts fonts,
}) async {
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.copyWith(
          marginLeft: 1.2 * PdfPageFormat.cm,
          marginTop: 1.2 * PdfPageFormat.cm,
          marginRight: 1.2 * PdfPageFormat.cm,
          marginBottom: 1.2 * PdfPageFormat.cm,
        ),
        theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
        build: (context) => pw.Column(
          // Only the outer Column may stretch: it is the one child laid
          // out against the page's bounded box. A pw.Row nested in a
          // Column gets an *unbounded* height, so stretching there
          // resolves to infinity and silently drops everything below it.
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: <pw.Widget>[
            _naglowek(c, l, fonts),
            pw.SizedBox(height: 8),
            _wspolczynniki(c, l, fonts),
            pw.SizedBox(height: 6),
            _zasoby(c, l, fonts),
            pw.SizedBox(height: 6),
            _stany(c, l, fonts),
            pw.SizedBox(height: 6),
            _ekwipunek(c, l, fonts),
            pw.SizedBox(height: 6),
            _uslugi(c, l, fonts),
            pw.SizedBox(height: 6),
            _romanse(c, l, fonts),
            pw.SizedBox(height: 6),
            pw.Expanded(child: _notatki(c, l, fonts)),
          ],
        ),
      ),
    );
  return await doc.save();
}

pw.Widget _naglowek(Character c, AppLocalizations l, PdfFonts f) {
  final imie = c.name.isEmpty ? l.unnamed : c.name;
  final rodowod = '${l.pochodzenie}: ${pochodzenieTekst(l, c)}';
  final postawa = '${l.postawa}: ${postawaTekst(l, c)}';
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: <pw.Widget>[
      pw.Text(imie, style: _s(f, size: 20, bold: true)),
      pw.SizedBox(height: 2),
      pw.Row(
        children: <pw.Widget>[
          pw.Expanded(child: pw.Text(rodowod, style: _s(f))),
          pw.Expanded(child: pw.Text(postawa, style: _s(f))),
        ],
      ),
      pw.SizedBox(height: 4),
      pw.Divider(height: 1, thickness: _hairline),
    ],
  );
}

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
    _liczba(
      intFieldLabel(l, IntField.ochr),
      '${c.ochr}/${c.ochrMax}',
      f,
    ),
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

pw.Widget _wiersz(List<pw.Widget> komorki) => pw.Row(
  children: komorki,
);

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
