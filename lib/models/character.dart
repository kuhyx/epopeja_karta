import 'package:epopeja_karta/models/rulebook.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Numeric character fields adjustable with steppers.
///
/// The enum *names* are part of the save format — `Wersja.args` stores
/// them and history rendering resolves them with `values.byName`. Adding a
/// value is safe; renaming or removing one breaks every existing save.
enum IntField {
  /// Ciało (C).
  cialo,

  /// Rozum (R).
  rozum,

  /// Wola (W).
  wola,

  /// Fama.
  fama,

  /// Aktualna Ochrona przed obrażeniami.
  ochr,

  /// Maksymalna Ochrona przed obrażeniami.
  ochrMax,

  /// Aktualna Wiarygodność (0–12).
  wiarygodnosc,

  /// Aktualne Punkty Pasji (0–6).
  pp,
}

/// Free-text character fields. The names are part of the save format; see
/// [IntField].
enum StringField {
  /// Imię postaci.
  name,

  /// Pochodzenie wpisane ręcznie (poza tabelą startera).
  pochodzenie,

  /// Postawa wpisana ręcznie (poza tabelą startera).
  postawa,

  /// Ekwipunek poza czterema slotami.
  ekwipunekNotes,

  /// Wolne notatki.
  notatki,
}

/// Przejściowe stany nakładające Utrudnienie na Współczynnik. The names are
/// part of the save format; see [IntField].
enum Stan {
  /// Zmęczenie — Utrudnienie do testów Ciała.
  zmeczenie,

  /// Rozkojarzenie — Utrudnienie do testów Rozumu.
  rozkojarzenie,

  /// Poruszenie — Utrudnienie do testów Woli.
  poruszenie,
}

/// Kość obrażeń z Tabeli broni startera (s. 24).
enum KoscBroni {
  /// Pięść.
  k3(3),

  /// Broń improwizowana.
  k4(4),

  /// Broń krótka (nóż, pałka).
  k6(6),

  /// Broń bojowa (szabla, rapier, łuk) lub długa improwizowana.
  k8(8),

  /// Broń palna krótka (pistolet) lub bojowa długa (halabarda).
  k10(10),

  /// Broń palna długa (muszkiet, karabin).
  k12(12),

  /// Broń palna oblężnicza (falkonet).
  k20(20);

  const KoscBroni(this.scianki);

  /// Liczba ścianek kości obrażeń.
  final int scianki;
}

/// Okres rozliczeniowy usługi zajmującej punkty Wiarygodności. The names
/// are part of the save format; see [IntField].
enum OkresUslugi {
  /// Rozliczana co wachtę.
  wachta,

  /// Rozliczana co dzień.
  dzien,

  /// Rozliczana co tydzień.
  tydzien,

  /// Zajmuje punkty trwale, bez Testu Wiarygodności.
  stala,
}

/// Stopień uczucia BG wobec Obiektu Uczuć; każdy ma przypisaną kość.
enum Uczucie {
  /// Zainteresowanie (k10).
  zainteresowanie(10),

  /// Zauroczenie (k8).
  zauroczenie(8),

  /// Zakochanie (k6).
  zakochanie(6),

  /// Obsesja (k4).
  obsesja(4);

  const Uczucie(this.kosc);

  /// Liczba ścianek kości uczucia dla tego stopnia.
  final int kosc;
}

/// Stopień uczucia Obiektu wobec BG (zaczyna od Obojętności).
enum UczucieObiektu {
  /// Obojętny — stan wyjściowy.
  obojetny,

  /// Zainteresowanie.
  zainteresowanie,

  /// Zauroczenie.
  zauroczenie,

  /// Zakochanie.
  zakochanie,

  /// Obsesja.
  obsesja,
}

/// Looks an enum value up by [name] without throwing.
///
/// Every save-file field goes through this rather than `values.byName`:
/// `AppState.load` swallows exceptions by clearing the store, so a single
/// unknown name in a hand-edited or future-version file would silently
/// destroy every character and its history.
T? enumByName<T extends Enum>(List<T> values, Object? name) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return null;
}

/// Jeden z czterech slotów istotnych przedmiotów.
///
/// Zgodnie ze starterem (s. 19) broń zajmuje slot ekwipunku, więc kość
/// obrażeń jest atrybutem slotu, a nie osobną listą.
@immutable
class EkwipunekSlot {
  /// Creates a slot holding [nazwa], optionally a weapon dealing [kosc].
  const EkwipunekSlot({this.nazwa = '', this.kosc, this.palna = false});

  /// Restores a slot from JSON.
  ///
  /// Accepts the pre-weapons shape, where each slot was a bare string, so
  /// existing saves (including every history snapshot) keep loading.
  factory EkwipunekSlot.fromJson(Object? json) {
    if (json is String) return EkwipunekSlot(nazwa: json);
    if (json is! Map<String, Object?>) return const EkwipunekSlot();
    return EkwipunekSlot(
      nazwa: json['nazwa'] as String? ?? '',
      kosc: enumByName(KoscBroni.values, json['kosc']),
      palna: json['palna'] as bool? ?? false,
    );
  }

  /// Nazwa przedmiotu; puste = wolny slot.
  final String nazwa;

  /// Kość obrażeń, gdy przedmiot jest bronią.
  final KoscBroni? kosc;

  /// Broń palna — przy niskim wyniku nie zadaje obrażeń (stan broni).
  final bool palna;

  /// Czy slot jest pusty.
  bool get pusty => nazwa.isEmpty;

  /// Czy slot zawiera broń z kością obrażeń.
  bool get bron => kosc != null;

  /// Returns a copy with the given fields replaced; [kosc] is cleared when
  /// [usunKosc] is set, since `null` alone cannot express "remove".
  EkwipunekSlot copyWith({
    String? nazwa,
    KoscBroni? kosc,
    bool? palna,
    bool usunKosc = false,
  }) => EkwipunekSlot(
    nazwa: nazwa ?? this.nazwa,
    kosc: usunKosc ? null : (kosc ?? this.kosc),
    palna: palna ?? this.palna,
  );

  /// Serialises this slot to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'nazwa': nazwa,
    'kosc': kosc?.name,
    'palna': palna,
  };

  /// Slots compare by value: the sheet rebuilds them constantly and the
  /// "did anything change?" guards would otherwise always fire.
  @override
  bool operator ==(Object other) =>
      other is EkwipunekSlot &&
      other.nazwa == nazwa &&
      other.kosc == kosc &&
      other.palna == palna;

  @override
  int get hashCode => Object.hash(nazwa, kosc, palna);
}

/// Usługa, przedmiot lub Pomocnik zajmujący punkty Wiarygodności.
class Usluga {
  /// Creates a service occupying [koszt] points of Wiarygodność.
  const Usluga({
    required this.id,
    required this.nazwa,
    required this.koszt,
    required this.okres,
  });

  /// Restores a service from its JSON map.
  factory Usluga.fromJson(Map<String, Object?> json) => Usluga(
    id: json['id'] as String? ?? '',
    nazwa: json['nazwa'] as String? ?? '',
    koszt: json['koszt'] as int? ?? 1,
    okres: enumByName(OkresUslugi.values, json['okres']) ?? OkresUslugi.tydzien,
  );

  /// Stable identifier.
  final String id;

  /// Nazwa usługi, np. „Koń”.
  final String nazwa;

  /// Zajmowane punkty Wiarygodności.
  final int koszt;

  /// Okres, po którym wykonuje się Test Wiarygodności.
  final OkresUslugi okres;

  /// Serialises this service to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nazwa': nazwa,
    'koszt': koszt,
    'okres': okres.name,
  };
}

/// Relacja romantyczna między BG a Obiektem Uczuć.
class Romans {
  /// Creates a romance towards [obiekt].
  const Romans({
    required this.id,
    required this.obiekt,
    required this.uczucieBG,
    this.uczucieObiektu = UczucieObiektu.obojetny,
  });

  /// Restores a romance from its JSON map.
  factory Romans.fromJson(Map<String, Object?> json) => Romans(
    id: json['id'] as String? ?? '',
    obiekt: json['obiekt'] as String? ?? '',
    uczucieBG:
        enumByName(Uczucie.values, json['uczucieBG']) ??
        Uczucie.zainteresowanie,
    uczucieObiektu:
        enumByName(UczucieObiektu.values, json['uczucieObiektu']) ??
        UczucieObiektu.obojetny,
  );

  /// Stable identifier.
  final String id;

  /// Imię lub opis Obiektu Uczuć.
  final String obiekt;

  /// Stopień uczucia BG.
  final Uczucie uczucieBG;

  /// Stopień uczucia Obiektu.
  final UczucieObiektu uczucieObiektu;

  /// Wzajemność: oba uczucia na tym samym stopniu.
  bool get wzajemnosc => uczucieObiektu.index == uczucieBG.index + 1;

  /// Returns a copy with the given fields replaced.
  Romans copyWith({Uczucie? uczucieBG, UczucieObiektu? uczucieObiektu}) =>
      Romans(
        id: id,
        obiekt: obiekt,
        uczucieBG: uczucieBG ?? this.uczucieBG,
        uczucieObiektu: uczucieObiektu ?? this.uczucieObiektu,
      );

  /// Serialises this romance to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'obiekt': obiekt,
    'uczucieBG': uczucieBG.name,
    'uczucieObiektu': uczucieObiektu.name,
  };
}

/// Pełny, niemutowalny stan pojedynczej postaci (BG).
class Character {
  /// Creates a character; unspecified fields get sensible sheet defaults.
  const Character({
    required this.id,
    required this.name,
    this.cialo = 10,
    this.rozum = 10,
    this.wola = 10,
    this.fama = 0,
    this.ochr = 1,
    this.ochrMax = 1,
    this.wiarygodnosc = 1,
    this.pp = 0,
    this.pochodzenie = '',
    this.pochodzenieId,
    this.postawa = '',
    this.postawaId,
    this.ekwipunek = const <EkwipunekSlot>[
      EkwipunekSlot(),
      EkwipunekSlot(),
      EkwipunekSlot(),
      EkwipunekSlot(),
    ],
    this.ekwipunekNotes = '',
    this.notatki = '',
    this.stany = const <Stan>{},
    this.uslugi = const <Usluga>[],
    this.romanse = const <Romans>[],
  });

  /// Restores a character from its JSON map.
  ///
  /// Every field is read defensively — a missing or unrecognised value
  /// falls back to the sheet default instead of throwing, because
  /// `AppState.load` turns any exception into an empty store.
  factory Character.fromJson(Map<String, Object?> json) => Character(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    cialo: json['cialo'] as int? ?? 10,
    rozum: json['rozum'] as int? ?? 10,
    wola: json['wola'] as int? ?? 10,
    fama: json['fama'] as int? ?? 0,
    ochr: json['ochr'] as int? ?? 1,
    ochrMax: json['ochrMax'] as int? ?? 1,
    wiarygodnosc: json['wiarygodnosc'] as int? ?? 1,
    pp: json['pp'] as int? ?? 0,
    pochodzenie: json['pochodzenie'] as String? ?? '',
    pochodzenieId: enumByName(PochodzenieId.values, json['pochodzenieId']),
    postawa: json['postawa'] as String? ?? '',
    postawaId: enumByName(PostawaId.values, json['postawaId']),
    ekwipunek: _ekwipunekFromJson(json['ekwipunek']),
    ekwipunekNotes: json['ekwipunekNotes'] as String? ?? '',
    notatki: json['notatki'] as String? ?? '',
    stany: <Stan>{
      for (final s in (json['stany'] as List<Object?>?) ?? const <Object?>[])
        ?enumByName(Stan.values, s),
    },
    uslugi: <Usluga>[
      for (final u in (json['uslugi'] as List<Object?>?) ?? const <Object?>[])
        if (u is Map<String, Object?>) Usluga.fromJson(u),
    ],
    romanse: <Romans>[
      for (final r in (json['romanse'] as List<Object?>?) ?? const <Object?>[])
        if (r is Map<String, Object?>) Romans.fromJson(r),
    ],
  );

  /// Reads the four equipment slots, padding or trimming to [slotyEkwipunku]
  /// so a truncated or over-long save can never break the sheet layout.
  static List<EkwipunekSlot> _ekwipunekFromJson(Object? json) {
    final raw = (json as List<Object?>?) ?? const <Object?>[];
    return <EkwipunekSlot>[
      for (var i = 0; i < slotyEkwipunku; i++)
        if (i < raw.length)
          EkwipunekSlot.fromJson(raw[i])
        else
          const EkwipunekSlot(),
    ];
  }

  /// Maksimum Punktów Pasji zgodnie z zasadami startera.
  static const int maxPP = 6;

  /// Maksimum Wiarygodności zgodnie z zasadami startera.
  static const int maxWiarygodnosc = 12;

  /// Liczba slotów istotnych przedmiotów w ekwipunku.
  static const int slotyEkwipunku = 4;

  /// Stable identifier.
  final String id;

  /// Imię postaci.
  final String name;

  /// Współczynnik Ciało.
  final int cialo;

  /// Współczynnik Rozum.
  final int rozum;

  /// Współczynnik Wola.
  final int wola;

  /// Fama.
  final int fama;

  /// Aktualna Ochrona przed obrażeniami.
  final int ochr;

  /// Maksymalna Ochrona przed obrażeniami.
  final int ochrMax;

  /// Aktualna Wiarygodność.
  final int wiarygodnosc;

  /// Aktualne Punkty Pasji.
  final int pp;

  /// Pochodzenie wpisane ręcznie; używane tylko gdy [pochodzenieId] jest
  /// puste.
  final String pochodzenie;

  /// Pochodzenie wybrane z tabeli startera.
  ///
  /// Trzymamy identyfikator, a nie gotowy tekst, żeby nazwa i opis podążały
  /// za językiem interfejsu także po zmianie języka.
  final PochodzenieId? pochodzenieId;

  /// Postawa wpisana ręcznie; używana tylko gdy [postawaId] jest puste.
  final String postawa;

  /// Postawa wybrana z tabeli startera.
  final PostawaId? postawaId;

  /// Cztery sloty istotnych przedmiotów.
  final List<EkwipunekSlot> ekwipunek;

  /// Ekwipunek poza slotami (drobiazgi).
  final String ekwipunekNotes;

  /// Wolne notatki.
  final String notatki;

  /// Aktywne Stany.
  final Set<Stan> stany;

  /// Usługi zajmujące punkty Wiarygodności.
  final List<Usluga> uslugi;

  /// Aktywne romanse.
  final List<Romans> romanse;

  /// Suma punktów Wiarygodności zajętych przez usługi.
  int get zajetaWiarygodnosc => uslugi.fold(0, (sum, u) => sum + u.koszt);

  /// Returns a copy with the given fields replaced.
  ///
  /// [usunPochodzenieId] / [usunPostawaId] clear the rulebook selection,
  /// which a `null` argument cannot express — the pickers use them when the
  /// player switches to custom text.
  Character copyWith({
    String? name,
    int? cialo,
    int? rozum,
    int? wola,
    int? fama,
    int? ochr,
    int? ochrMax,
    int? wiarygodnosc,
    int? pp,
    String? pochodzenie,
    PochodzenieId? pochodzenieId,
    bool usunPochodzenieId = false,
    String? postawa,
    PostawaId? postawaId,
    bool usunPostawaId = false,
    List<EkwipunekSlot>? ekwipunek,
    String? ekwipunekNotes,
    String? notatki,
    Set<Stan>? stany,
    List<Usluga>? uslugi,
    List<Romans>? romanse,
  }) => Character(
    id: id,
    name: name ?? this.name,
    cialo: cialo ?? this.cialo,
    rozum: rozum ?? this.rozum,
    wola: wola ?? this.wola,
    fama: fama ?? this.fama,
    ochr: ochr ?? this.ochr,
    ochrMax: ochrMax ?? this.ochrMax,
    wiarygodnosc: wiarygodnosc ?? this.wiarygodnosc,
    pp: pp ?? this.pp,
    pochodzenie: pochodzenie ?? this.pochodzenie,
    pochodzenieId: usunPochodzenieId
        ? null
        : (pochodzenieId ?? this.pochodzenieId),
    postawa: postawa ?? this.postawa,
    postawaId: usunPostawaId ? null : (postawaId ?? this.postawaId),
    ekwipunek: ekwipunek ?? this.ekwipunek,
    ekwipunekNotes: ekwipunekNotes ?? this.ekwipunekNotes,
    notatki: notatki ?? this.notatki,
    stany: stany ?? this.stany,
    uslugi: uslugi ?? this.uslugi,
    romanse: romanse ?? this.romanse,
  );

  /// Serialises this character to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'cialo': cialo,
    'rozum': rozum,
    'wola': wola,
    'fama': fama,
    'ochr': ochr,
    'ochrMax': ochrMax,
    'wiarygodnosc': wiarygodnosc,
    'pp': pp,
    'pochodzenie': pochodzenie,
    'pochodzenieId': pochodzenieId?.name,
    'postawa': postawa,
    'postawaId': postawaId?.name,
    'ekwipunek': ekwipunek.map((e) => e.toJson()).toList(),
    'ekwipunekNotes': ekwipunekNotes,
    'notatki': notatki,
    'stany': stany.map((s) => s.name).toList(),
    'uslugi': uslugi.map((u) => u.toJson()).toList(),
    'romanse': romanse.map((r) => r.toJson()).toList(),
  };
}
