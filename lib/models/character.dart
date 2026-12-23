import 'package:epopeja_karta/models/character_enums.dart';
import 'package:epopeja_karta/models/character_items.dart';
import 'package:epopeja_karta/models/rulebook.dart';

export 'character_enums.dart';
export 'character_items.dart';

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
    this.poziom = 1,
    this.pochodzenie = '',
    this.pochodzenieId,
    this.postawa = '',
    this.postawyId = const <PostawaId>{},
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
    poziom: json['poziom'] as int? ?? 1,
    pochodzenie: json['pochodzenie'] as String? ?? '',
    pochodzenieId: enumByName(PochodzenieId.values, json['pochodzenieId']),
    postawa: _postawaFromJson(json),
    postawyId: _postawyFromJson(json),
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

  /// Reads the table stances, accepting the older shape with a single
  /// `postawaId`.
  static Set<PostawaId> _postawyFromJson(Map<String, Object?> json) {
    final raw = json['postawyId'];
    return wKolejnosciTabeli(<PostawaId>{
      for (final p in raw is List<Object?> ? raw : <Object?>[json['postawaId']])
        ?enumByName(PostawaId.values, p),
    });
  }

  /// Reads the hand-written stance.
  ///
  /// Before `postawyId` existed this text was hidden whenever a table entry
  /// was chosen, so in such a save it is a leftover and stays out.
  static String _postawaFromJson(Map<String, Object?> json) {
    final ukryta =
        json['postawyId'] == null &&
        enumByName(PostawaId.values, json['postawaId']) != null;
    return ukryta ? '' : json['postawa'] as String? ?? '';
  }

  /// [wybor] in the order of the k12 table, whatever order it was picked in.
  static Set<PostawaId> wKolejnosciTabeli(Set<PostawaId> wybor) => <PostawaId>{
    for (final p in kPostawy)
      if (wybor.contains(p)) p,
  };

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

  /// Najwyższy Poziom, jaki da się ustawić.
  static const int maxPoziom = 20;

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

  /// Poziom postaci.
  final int poziom;

  /// Pochodzenie wpisane ręcznie; używane tylko gdy [pochodzenieId] jest
  /// puste.
  final String pochodzenie;

  /// Pochodzenie wybrane z tabeli startera.
  ///
  /// Trzymamy identyfikator, a nie gotowy tekst, żeby nazwa i opis podążały
  /// za językiem interfejsu także po zmianie języka.
  final PochodzenieId? pochodzenieId;

  /// Postawa wpisana ręcznie (uzgodniona z Wieszczem), obok [postawyId].
  final String postawa;

  /// Postawy wybrane z tabeli startera, w kolejności tabeli.
  ///
  /// Awans może dać dodatkową Postawę (s. 25), więc bywa ich kilka.
  final Set<PostawaId> postawyId;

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
  /// [usunPochodzenieId] clears the rulebook selection, which a `null`
  /// argument cannot express — the picker uses it when the player switches
  /// to custom text.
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
    int? poziom,
    String? pochodzenie,
    PochodzenieId? pochodzenieId,
    bool usunPochodzenieId = false,
    String? postawa,
    Set<PostawaId>? postawyId,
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
    poziom: poziom ?? this.poziom,
    pochodzenie: pochodzenie ?? this.pochodzenie,
    pochodzenieId: usunPochodzenieId
        ? null
        : (pochodzenieId ?? this.pochodzenieId),
    postawa: postawa ?? this.postawa,
    postawyId: postawyId ?? this.postawyId,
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
    'poziom': poziom,
    'pochodzenie': pochodzenie,
    'pochodzenieId': pochodzenieId?.name,
    'postawa': postawa,
    'postawyId': postawyId.map((p) => p.name).toList(),
    'ekwipunek': ekwipunek.map((e) => e.toJson()).toList(),
    'ekwipunekNotes': ekwipunekNotes,
    'notatki': notatki,
    'stany': stany.map((s) => s.name).toList(),
    'uslugi': uslugi.map((u) => u.toJson()).toList(),
    'romanse': romanse.map((r) => r.toJson()).toList(),
  };
}
