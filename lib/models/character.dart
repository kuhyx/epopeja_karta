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
