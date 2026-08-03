/// Tabele startera „Epopeja — Romantyczna gra przygodowa": Pochodzenia
/// (s. 13–15) i Postawy (s. 16).
///
/// Tabele są **danymi**, nie kodem: nazwy i opisy żyją w plikach `.arb`
/// i są rozwiązywane przez `pochodzenieNazwa` / `postawaNazwa`, a tutaj
/// zostaje tylko to, co mechaniczne — indeks WG × OCHR i startowe PP.
library;

// `pochodzenieNazwa` / `postawaNazwa` above are named in prose rather than
// linked: they live in the UI layer, which this file must not import.

/// Identyfikator Pochodzenia z tabeli startera (36 pozycji, WG × OCHR).
///
/// Nazwa wartości jest częścią formatu zapisu — patrz `IntField`.
enum PochodzenieId {
  /// WG 1, OCHR 1.
  suchotnik,

  /// WG 1, OCHR 2.
  utracjusz,

  /// WG 1, OCHR 3.
  plebejusz,

  /// WG 1, OCHR 4.
  wloczega,

  /// WG 1, OCHR 5.
  infamis,

  /// WG 1, OCHR 6.
  zeslaniec,

  /// WG 2, OCHR 1.
  poeta,

  /// WG 2, OCHR 2.
  student,

  /// WG 2, OCHR 3.
  buchalter,

  /// WG 2, OCHR 4.
  ogrodnik,

  /// WG 2, OCHR 5.
  robotnik,

  /// WG 2, OCHR 6.
  dysydent,

  /// WG 3, OCHR 1.
  bajarz,

  /// WG 3, OCHR 2.
  dziennikarz,

  /// WG 3, OCHR 3.
  pocztylion,

  /// WG 3, OCHR 4.
  etnograf,

  /// WG 3, OCHR 5.
  pracownikFabryczny,

  /// WG 3, OCHR 6.
  komiwojazer,

  /// WG 4, OCHR 1.
  urzednik,

  /// WG 4, OCHR 2.
  guwerner,

  /// WG 4, OCHR 3.
  lowczy,

  /// WG 4, OCHR 4.
  kupiecKorzenny,

  /// WG 4, OCHR 5.
  szarak,

  /// WG 4, OCHR 6.
  zolnierz,

  /// WG 5, OCHR 1.
  duchowny,

  /// WG 5, OCHR 2.
  prawnik,

  /// WG 5, OCHR 3.
  amant,

  /// WG 5, OCHR 4.
  przemyslowiec,

  /// WG 5, OCHR 5.
  plenipotent,

  /// WG 5, OCHR 6.
  szlachcic,

  /// WG 6, OCHR 1.
  uczony,

  /// WG 6, OCHR 2.
  lekarz,

  /// WG 6, OCHR 3.
  dziedzic,

  /// WG 6, OCHR 4.
  polityk,

  /// WG 6, OCHR 5.
  oficer,

  /// WG 6, OCHR 6.
  fuksiarz,
}

/// Identyfikator Postawy z tabeli k12 startera.
///
/// Nazwa wartości jest częścią formatu zapisu — patrz `IntField`.
enum PostawaId {
  /// k12 = 1.
  nieszczesliwieZakochany,

  /// k12 = 2.
  spragnionyCzynu,

  /// k12 = 3.
  ufnyOpatrznosci,

  /// k12 = 4.
  zdystansowanyTworca,

  /// k12 = 5.
  odkrywcaNieznanego,

  /// k12 = 6.
  zbiegZPrzeszlosci,

  /// k12 = 7.
  odkrywcaTradycji,

  /// k12 = 8.
  ezoteryk,

  /// k12 = 9.
  badaczNatury,

  /// k12 = 10.
  dandys,

  /// k12 = 11.
  medium,

  /// k12 = 12.
  zatrwozonyObserwator,
}

/// Wiersz Tabeli pochodzenia: gdzie w siatce WG × OCHR leży dana pozycja
/// i ile Punktów Pasji daje na starcie.
class PochodzenieWpis {
  /// Creates the row for [id] at [wg] × [ochr].
  const PochodzenieWpis({
    required this.id,
    required this.wg,
    required this.ochr,
    this.startowePP,
  });

  /// Identyfikator Pochodzenia.
  final PochodzenieId id;

  /// Wynik Wiarygodności (1–6), po którym trafia się do tego wiersza.
  final int wg;

  /// Wynik OCHR (1–6) w obrębie wiersza.
  final int ochr;

  /// Startowe Punkty Pasji; `null` = brak („–" w tabeli).
  final int? startowePP;
}

/// Tabela pochodzenia w kolejności z podręcznika: WG 1–6, w każdym OCHR 1–6.
const List<PochodzenieWpis> kPochodzenia = <PochodzenieWpis>[
  PochodzenieWpis(id: PochodzenieId.suchotnik, wg: 1, ochr: 1, startowePP: 4),
  PochodzenieWpis(id: PochodzenieId.utracjusz, wg: 1, ochr: 2, startowePP: 3),
  PochodzenieWpis(id: PochodzenieId.plebejusz, wg: 1, ochr: 3, startowePP: 2),
  PochodzenieWpis(id: PochodzenieId.wloczega, wg: 1, ochr: 4, startowePP: 1),
  PochodzenieWpis(id: PochodzenieId.infamis, wg: 1, ochr: 5),
  PochodzenieWpis(id: PochodzenieId.zeslaniec, wg: 1, ochr: 6),
  PochodzenieWpis(id: PochodzenieId.poeta, wg: 2, ochr: 1, startowePP: 3),
  PochodzenieWpis(id: PochodzenieId.student, wg: 2, ochr: 2, startowePP: 2),
  PochodzenieWpis(id: PochodzenieId.buchalter, wg: 2, ochr: 3, startowePP: 1),
  PochodzenieWpis(id: PochodzenieId.ogrodnik, wg: 2, ochr: 4),
  PochodzenieWpis(id: PochodzenieId.robotnik, wg: 2, ochr: 5),
  PochodzenieWpis(id: PochodzenieId.dysydent, wg: 2, ochr: 6),
  PochodzenieWpis(id: PochodzenieId.bajarz, wg: 3, ochr: 1, startowePP: 2),
  PochodzenieWpis(
    id: PochodzenieId.dziennikarz,
    wg: 3,
    ochr: 2,
    startowePP: 1,
  ),
  PochodzenieWpis(id: PochodzenieId.pocztylion, wg: 3, ochr: 3),
  PochodzenieWpis(id: PochodzenieId.etnograf, wg: 3, ochr: 4),
  PochodzenieWpis(id: PochodzenieId.pracownikFabryczny, wg: 3, ochr: 5),
  PochodzenieWpis(id: PochodzenieId.komiwojazer, wg: 3, ochr: 6),
  PochodzenieWpis(id: PochodzenieId.urzednik, wg: 4, ochr: 1, startowePP: 1),
  PochodzenieWpis(id: PochodzenieId.guwerner, wg: 4, ochr: 2),
  PochodzenieWpis(id: PochodzenieId.lowczy, wg: 4, ochr: 3),
  PochodzenieWpis(id: PochodzenieId.kupiecKorzenny, wg: 4, ochr: 4),
  PochodzenieWpis(id: PochodzenieId.szarak, wg: 4, ochr: 5),
  PochodzenieWpis(id: PochodzenieId.zolnierz, wg: 4, ochr: 6),
  PochodzenieWpis(id: PochodzenieId.duchowny, wg: 5, ochr: 1),
  PochodzenieWpis(id: PochodzenieId.prawnik, wg: 5, ochr: 2),
  PochodzenieWpis(id: PochodzenieId.amant, wg: 5, ochr: 3),
  PochodzenieWpis(id: PochodzenieId.przemyslowiec, wg: 5, ochr: 4),
  PochodzenieWpis(id: PochodzenieId.plenipotent, wg: 5, ochr: 5),
  PochodzenieWpis(id: PochodzenieId.szlachcic, wg: 5, ochr: 6),
  PochodzenieWpis(id: PochodzenieId.uczony, wg: 6, ochr: 1),
  PochodzenieWpis(id: PochodzenieId.lekarz, wg: 6, ochr: 2),
  PochodzenieWpis(id: PochodzenieId.dziedzic, wg: 6, ochr: 3),
  PochodzenieWpis(id: PochodzenieId.polityk, wg: 6, ochr: 4),
  PochodzenieWpis(id: PochodzenieId.oficer, wg: 6, ochr: 5),
  PochodzenieWpis(id: PochodzenieId.fuksiarz, wg: 6, ochr: 6),
];

/// Tabela postaw w kolejności k12 (indeks 0 = wynik 1).
const List<PostawaId> kPostawy = PostawaId.values;
