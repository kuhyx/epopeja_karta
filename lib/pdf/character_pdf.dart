import 'dart:math';
import 'dart:typed_data';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/ui/labels.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

part 'character_pdf_blocks.dart';
part 'character_pdf_pismo.dart';
part 'character_pdf_tables.dart';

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

/// Maksymalna liczba wierszy usług i romansów na wydruku, licząc pusty.
///
/// Karta ma być **jedną** stroną A4, więc długość musi być ograniczona
/// w danych, a nie dopiero przez łamanie strony.
const int kMaxWierszy = 8;

const double _hairline = 0.8;
const double _pad = 4;
const double _odstep = 6;

/// Height of a line somebody is meant to write on (about 7 mm).
const double _linia = 20;

pw.TextStyle _s(PdfFonts f, {double size = 9, bool bold = false}) =>
    pw.TextStyle(
      font: bold ? f.bold : f.regular,
      fontSize: size,
      color: PdfColors.black,
    );

pw.BoxDecoration get _box =>
    pw.BoxDecoration(border: pw.Border.all(width: _hairline));

/// Renders [c] as a single-page, black-and-white A4 character sheet that is
/// finished with a pen or a pencil at the table.
///
/// So every printed value sits at the left of its field with blank room
/// after it, anything the character does not have is an empty ruled line
/// instead of a word, every table ends with a free row, and the notes take
/// all the paper that is left.
///
/// Everything is vector: strokes, text and circles, so it prints cleanly at
/// 300 dpi and above, and there are no greys — a toner-saving mono printer
/// reproduces it exactly.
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
            _postawy(c, l, fonts),
            pw.SizedBox(height: _odstep),
            _wspolczynniki(c, l, fonts),
            pw.SizedBox(height: 4),
            _zasoby(c, l, fonts),
            pw.SizedBox(height: _odstep),
            _stany(c, l, fonts),
            pw.SizedBox(height: _odstep),
            _ekwipunek(context, c, l, fonts),
            pw.SizedBox(height: _odstep),
            pw.Expanded(
              child: pw.LayoutBuilder(
                builder: (context, constraints) =>
                    _dol(context, constraints!.biggest, c, l, fonts),
              ),
            ),
          ],
        ),
      ),
    );
  return await doc.save();
}
