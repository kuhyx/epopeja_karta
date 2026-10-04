import 'dart:typed_data';

import 'package:epopeja_karta/l10n/generated/app_localizations.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/pdf/character_pdf.dart';
import 'package:printing/printing.dart';

/// Hands finished PDF [bytes] to the platform, under the document name
/// [nazwa]. Injected so widget tests never touch the print plugin.
typedef PdfPrinter = Future<bool> Function(Uint8List bytes, String nazwa);

/// Opens the system print dialog with [bytes].
Future<bool> defaultPdfPrinter(Uint8List bytes, String nazwa) =>
    Printing.layoutPdf(onLayout: (_) => bytes, name: nazwa);

/// Builds the one-page sheet for [c] and sends it to [printer].
///
/// Returns `false` when the platform refuses to print — on Linux that means
/// no CUPS backend, on Android a cancelled dialog — so the caller can say so
/// instead of leaving the button looking dead.
Future<bool> printSheet(
  AppLocalizations l,
  Character c, {
  PdfPrinter printer = defaultPdfPrinter,
  Future<PdfFonts> Function() loadFonts = PdfFonts.load,
}) async {
  final bytes = await buildCharacterPdf(
    c: c,
    l: l,
    fonts: await loadFonts(),
  );
  return await printer(bytes, c.name.isEmpty ? l.unnamed : c.name);
}
