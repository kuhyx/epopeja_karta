/// Numeric character fields adjustable with steppers.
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

/// Free-text character fields.
enum StringField {
  /// Imię postaci.
  name,

  /// Pochodzenie.
  pochodzenie,

  /// Postawa.
  postawa,

  /// Ekwipunek poza czterema slotami.
  ekwipunekNotes,

  /// Wolne notatki.
  notatki,
}

/// Przejściowe stany nakładające Utrudnienie na Współczynnik.
enum Stan {
  /// Zmęczenie — Utrudnienie do testów Ciała.
  zmeczenie,

  /// Rozkojarzenie — Utrudnienie do testów Rozumu.
  rozkojarzenie,

  /// Poruszenie — Utrudnienie do testów Woli.
  poruszenie,
}

/// Okres rozliczeniowy usługi zajmującej punkty Wiarygodności.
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
    id: json['id']! as String,
    nazwa: json['nazwa']! as String,
    koszt: json['koszt']! as int,
    okres: OkresUslugi.values.byName(json['okres']! as String),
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
    id: json['id']! as String,
    obiekt: json['obiekt']! as String,
    uczucieBG: Uczucie.values.byName(json['uczucieBG']! as String),
    uczucieObiektu: UczucieObiektu.values.byName(
      json['uczucieObiektu']! as String,
    ),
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
    this.postawa = '',
    this.ekwipunek = const <String>['', '', '', ''],
    this.ekwipunekNotes = '',
    this.notatki = '',
    this.stany = const <Stan>{},
    this.uslugi = const <Usluga>[],
    this.romanse = const <Romans>[],
  });

  /// Restores a character from its JSON map.
  factory Character.fromJson(Map<String, Object?> json) => Character(
    id: json['id']! as String,
    name: json['name']! as String,
    cialo: json['cialo']! as int,
    rozum: json['rozum']! as int,
    wola: json['wola']! as int,
    fama: json['fama']! as int,
    ochr: json['ochr']! as int,
    ochrMax: json['ochrMax']! as int,
    wiarygodnosc: json['wiarygodnosc']! as int,
    pp: json['pp']! as int,
    pochodzenie: json['pochodzenie']! as String,
    postawa: json['postawa']! as String,
    ekwipunek: (json['ekwipunek']! as List<Object?>).cast<String>(),
    ekwipunekNotes: json['ekwipunekNotes']! as String,
    notatki: json['notatki']! as String,
    stany: (json['stany']! as List<Object?>)
        .cast<String>()
        .map(Stan.values.byName)
        .toSet(),
    uslugi: (json['uslugi']! as List<Object?>)
        .map((e) => Usluga.fromJson(e! as Map<String, Object?>))
        .toList(),
    romanse: (json['romanse']! as List<Object?>)
        .map((e) => Romans.fromJson(e! as Map<String, Object?>))
        .toList(),
  );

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

  /// Pochodzenie.
  final String pochodzenie;

  /// Postawa.
  final String postawa;

  /// Cztery sloty istotnych przedmiotów ('' = pusty slot).
  final List<String> ekwipunek;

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
    String? postawa,
    List<String>? ekwipunek,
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
    postawa: postawa ?? this.postawa,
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
    'postawa': postawa,
    'ekwipunek': ekwipunek,
    'ekwipunekNotes': ekwipunekNotes,
    'notatki': notatki,
    'stany': stany.map((s) => s.name).toList(),
    'uslugi': uslugi.map((u) => u.toJson()).toList(),
    'romanse': romanse.map((r) => r.toJson()).toList(),
  };
}
