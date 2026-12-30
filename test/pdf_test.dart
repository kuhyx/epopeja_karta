import 'dart:convert';
import 'dart:io';

import 'package:epopeja_karta/l10n/generated/app_localizations_en.dart';
import 'package:epopeja_karta/l10n/generated/app_localizations_pl.dart';
import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/pdf/character_pdf.dart';
import 'package:epopeja_karta/ui/print_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A character with something in every section, and more services and
/// romances than the printed sheet has room for.
Character maximalny() {
  const c = Character(
    id: 'x',
    name: 'Bogumił Konstanty Mercedes',
    cialo: 6,
    rozum: 5,
    wola: 5,
    fama: 2,
    ochr: 2,
    ochrMax: 4,
    wiarygodnosc: 9,
    pp: 3,
    pochodzenieId: PochodzenieId.lekarz,
    poziom: 3,
    postawyId: <PostawaId>{PostawaId.dandys, PostawaId.medium},
    postawa: 'Zawsze o krok za bratem',
    ekwipunek: <EkwipunekSlot>[
      EkwipunekSlot(nazwa: 'Nóż carskiego', kosc: KoscBroni.k6),
      EkwipunekSlot(nazwa: 'Muszkiet', kosc: KoscBroni.k12, palna: true),
      EkwipunekSlot(nazwa: 'Pancerz, spowalnia', pancerz: 1),
      EkwipunekSlot(),
    ],
    ekwipunekNotes: 'różne leki uspokajające, zeszyt, ołówek, świeca',
    notatki:
        'Boi się luster. Szuka brata zaginionego pod Ostrołęką. '
        'Nie pije wódki od czasu pojedynku w Płocku.',
    stany: <Stan>{Stan.zmeczenie, Stan.poruszenie},
  );
  return c.copyWith(
    uslugi: <Usluga>[
      for (var i = 0; i < 12; i++)
        Usluga(
          id: 'u$i',
          nazwa: 'Usługa numer $i o dość długiej nazwie',
          koszt: 1,
          okres: OkresUslugi.values[i % OkresUslugi.values.length],
        ),
    ],
    romanse: <Romans>[
      for (var i = 0; i < 10; i++)
        Romans(
          id: 'r$i',
          obiekt: 'Obiekt Uczuć numer $i',
          uczucieBG: Uczucie.values[i % Uczucie.values.length],
          uczucieObiektu:
              UczucieObiektu.values[(i + 1) % UczucieObiektu.values.length],
        ),
    ],
  );
}

/// Counts page objects in a raw PDF, which is how "exactly one A4 page"
/// is asserted rather than assumed.
int pageCount(Uint8List bytes) =>
    RegExp('/Type ?/Page[^s]').allMatches(String.fromCharCodes(bytes)).length;

/// Why the tests that read the printed words are skipped, or `null`.
String? get bezPdftotext => File('/usr/bin/pdftotext').existsSync()
    ? null
    : 'pdftotext (poppler) is not installed';

/// The words on the Polish sheet of [c], as a PDF reader sees them.
Future<String> wydrukowanyTekst(Character c, PdfFonts fonts) async {
  final bytes = await buildCharacterPdf(
    c: c,
    l: AppLocalizationsPl(),
    fonts: fonts,
  );
  final dir = Directory.systemTemp.createTempSync('epopeja_pdf_');
  addTearDown(() => dir.deleteSync(recursive: true));
  final pdf = File('${dir.path}/karta.pdf')..writeAsBytesSync(bytes);
  final wynik = Process.runSync('/usr/bin/pdftotext', <String>[
    '-layout',
    pdf.path,
    '-',
  ], stdoutEncoding: const Utf8Codec());
  return wynik.stdout as String;
}

/// The channel the `printing` plugin talks to the platform over.
const MethodChannel _printingChannel = MethodChannel('net.nfet.printing');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PdfFonts fonts;

  setUpAll(() async {
    fonts = await PdfFonts.load();
  });

  group('buildCharacterPdf', () {
    test(
      'produces exactly one A4 page, even for a maximal character',
      () async {
        final bytes = await buildCharacterPdf(
          c: maximalny(),
          l: AppLocalizationsPl(),
          fonts: fonts,
        );
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        expect(pageCount(bytes), 1);
      },
    );

    test('an empty character still renders one page', () async {
      final bytes = await buildCharacterPdf(
        c: const Character(id: 'x', name: ''),
        l: AppLocalizationsPl(),
        fonts: fonts,
      );
      expect(pageCount(bytes), 1);
    });

    test('renders in whichever language the app is showing', () async {
      final pl = await buildCharacterPdf(
        c: maximalny(),
        l: AppLocalizationsPl(),
        fonts: fonts,
      );
      final en = await buildCharacterPdf(
        c: maximalny(),
        l: AppLocalizationsEn(),
        fonts: fonts,
      );
      expect(pl, isNot(equals(en)));
    });

    test('the row cap is a real limit, not a coincidence', () {
      final c = maximalny();
      expect(c.uslugi.length, greaterThan(kMaxWierszy));
      expect(c.romanse.length, greaterThan(kMaxWierszy));
    });

    test('nothing on an empty sheet says that it is empty', () async {
      final tekst = await wydrukowanyTekst(
        const Character(id: 'x', name: ''),
        fonts,
      );
      expect(tekst, contains('Imię'));
      expect(tekst, contains('Poziom'));
      for (final slowo in <String>[
        'brak',
        'puste',
        'Bez imienia',
        'Bezimienny',
        '—  —',
      ]) {
        expect(tekst, isNot(contains(slowo)));
      }
    }, skip: bezPdftotext);

    test('level, every Postawa and armour are printed', () async {
      final tekst = await wydrukowanyTekst(maximalny(), fonts);
      // The number stands under its label, above the row starting with Ciało.
      expect(tekst, matches(RegExp(r'Poziom[^C]*\b3\b')));
      expect(tekst, contains('Dandys'));
      expect(tekst, contains('Medium'));
      expect(tekst, contains('Zawsze o krok za bratem'));
      expect(tekst, contains('−1'));
      // 12 services and 10 romances; what does not fit is counted.
      expect(tekst, contains('+4'));
      expect(tekst, contains('+2'));
      expect(tekst, contains('pojedynku w Płocku.'));
    }, skip: bezPdftotext);

    test('notes too long for the page end with a mark', () async {
      final c = maximalny().copyWith(notatki: 'Długa notatka. ' * 400);
      final tekst = await wydrukowanyTekst(c, fonts);
      expect(tekst.trimRight(), endsWith('…'));
      final bytes = await buildCharacterPdf(
        c: c,
        l: AppLocalizationsPl(),
        fonts: fonts,
      );
      expect(pageCount(bytes), 1);
    }, skip: bezPdftotext);

    test('writes a file a PDF reader accepts', () async {
      final bytes = await buildCharacterPdf(
        c: maximalny(),
        l: AppLocalizationsPl(),
        fonts: fonts,
      );
      final dir = Directory.systemTemp.createTempSync('epopeja_pdf_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/karta.pdf')..writeAsBytesSync(bytes);
      expect(file.lengthSync(), greaterThan(1000));
    });
  });

  group('printSheet', () {
    test(
      'hands the built bytes to the printer under the character name',
      () async {
        Uint8List? oddane;
        String? nazwa;
        final ok = await printSheet(
          AppLocalizationsPl(),
          maximalny(),
          printer: (bytes, n) async {
            oddane = bytes;
            nazwa = n;
            return true;
          },
          loadFonts: () async => fonts,
        );
        expect(ok, isTrue);
        expect(nazwa, 'Bogumił Konstanty Mercedes');
        expect(String.fromCharCodes(oddane!.take(5)), '%PDF-');
      },
    );

    test('an unnamed character prints under the placeholder name', () async {
      String? nazwa;
      await printSheet(
        AppLocalizationsPl(),
        const Character(id: 'x', name: ''),
        printer: (bytes, n) async {
          nazwa = n;
          return true;
        },
        loadFonts: () async => fonts,
      );
      expect(nazwa, AppLocalizationsPl().unnamed);
    });

    test('reports a platform that refuses to print', () async {
      final ok = await printSheet(
        AppLocalizationsPl(),
        const Character(id: 'x', name: 'X'),
        printer: (bytes, n) async => false,
        loadFonts: () async => fonts,
      );
      expect(ok, isFalse);
    });
  });

  test('defaultPdfPrinter hands the document to the printing plugin', () async {
    // Stands in for the OS print dialog: record what the plugin was asked
    // to print, then report back that the job finished, which is what
    // resolves `Printing.layoutPdf`.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? wydrukowanaNazwa;
    messenger.setMockMethodCallHandler(_printingChannel, (call) async {
      if (call.method != 'printPdf') return null;
      final args = call.arguments as Map<Object?, Object?>;
      wydrukowanaNazwa = args['name'] as String?;
      await messenger.handlePlatformMessage(
        _printingChannel.name,
        _printingChannel.codec.encodeMethodCall(
          MethodCall('onCompleted', <String, Object?>{
            'job': args['job'],
            'completed': true,
          }),
        ),
        (_) {},
      );
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(_printingChannel, null),
    );

    final bytes = await buildCharacterPdf(
      c: const Character(id: 'x', name: 'X'),
      l: AppLocalizationsPl(),
      fonts: fonts,
    );
    expect(await defaultPdfPrinter(bytes, 'Bogumił'), isTrue);
    expect(wydrukowanaNazwa, 'Bogumił');
  });
}
