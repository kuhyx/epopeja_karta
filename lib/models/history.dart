import 'package:epopeja_karta/models/character.dart';

/// Rodzaj zmiany zapisanej w historii; steruje etykietą w dzienniku.
enum ChangeType {
  /// Utworzenie postaci.
  utworzono,

  /// Zmiana pola liczbowego.
  liczba,

  /// Zmiana pola tekstowego.
  tekst,

  /// Zmiana slotu ekwipunku.
  ekwipunekSlot,

  /// Ustawienie lub zdjęcie kości obrażeń w slocie ekwipunku.
  bronUstawiona,

  /// Ustawienie wartości Pancerza w slocie ekwipunku.
  pancerzUstawiony,

  /// Rzut na obrażenia bronią ze slotu.
  rzutObrazen,

  /// Wybór Pochodzenia lub Postawy z tabeli startera.
  wyborZTabeli,

  /// Włączenie lub zdjęcie Stanu.
  stan,

  /// Dodanie usługi.
  uslugaDodana,

  /// Usunięcie usługi.
  uslugaUsunieta,

  /// Test Wiarygodności dla usługi.
  testWiarygodnosci,

  /// Dodanie romansu.
  romansDodany,

  /// Usunięcie romansu.
  romansUsuniety,

  /// Zmiana uczucia Obiektu.
  uczucieObiektu,

  /// Rzut kością uczucia.
  rzutUczucia,

  /// Wybór po Jasności Umysłu.
  jasnoscUmyslu,

  /// Przywrócenie starszej wersji.
  przywrocono,

  /// Wpis zapisany przez nowszą wersję aplikacji, której ta nie zna.
  ///
  /// Istnieje wyłącznie po to, żeby instalacja starszej wersji nie
  /// wywracała odczytu pliku — `AppState.load` zamienia każdy wyjątek na
  /// pusty magazyn, więc nieznana nazwa oznaczałaby utratę wszystkich
  /// postaci.
  nieznana,
}

/// Pojedynczy wpis dziennika: opis zmiany plus pełny wynikowy snapshot.
class Wersja {
  /// Creates a log entry recorded at [czas].
  const Wersja({
    required this.czas,
    required this.typ,
    required this.args,
    required this.snapshot,
  });

  /// Restores a log entry from its JSON map, tolerating fields written by
  /// a newer version of the app (see [ChangeType.nieznana]).
  factory Wersja.fromJson(Map<String, Object?> json) => Wersja(
    czas:
        DateTime.tryParse(json['czas'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    typ: enumByName(ChangeType.values, json['typ']) ?? ChangeType.nieznana,
    args: <String, String>{
      for (final e
          in ((json['args'] as Map<String, Object?>?) ??
                  const <String, Object?>{})
              .entries)
        e.key: '${e.value}',
    },
    snapshot: Character.fromJson(
      (json['snapshot'] as Map<String, Object?>?) ?? const <String, Object?>{},
    ),
  );

  /// Moment zapisania zmiany.
  final DateTime czas;

  /// Rodzaj zmiany.
  final ChangeType typ;

  /// Parametry zmiany (np. pole, stara i nowa wartość).
  final Map<String, String> args;

  /// Stan postaci po tej zmianie.
  final Character snapshot;

  /// Serialises this entry to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'czas': czas.toIso8601String(),
    'typ': typ.name,
    'args': args,
    'snapshot': snapshot.toJson(),
  };
}

/// Postać wraz z pełną historią edycji i kursorem undo/redo.
class CharacterRecord {
  /// Creates a record; [kursor] indexes the current version in [wersje].
  const CharacterRecord({required this.wersje, required this.kursor});

  /// Restores a record from its JSON map.
  ///
  /// A record always ends up with at least one version and an in-range
  /// cursor, so a truncated file degrades to a blank character instead of
  /// throwing — which `AppState.load` would turn into an empty store.
  factory CharacterRecord.fromJson(Map<String, Object?> json) {
    final wersje = <Wersja>[
      for (final e in (json['wersje'] as List<Object?>?) ?? const <Object?>[])
        if (e is Map<String, Object?>) Wersja.fromJson(e),
    ];
    if (wersje.isEmpty) {
      wersje.add(
        Wersja(
          czas: DateTime.fromMillisecondsSinceEpoch(0),
          typ: ChangeType.nieznana,
          args: const <String, String>{},
          snapshot: Character.fromJson(const <String, Object?>{}),
        ),
      );
    }
    final kursor = json['kursor'] as int? ?? wersje.length - 1;
    return CharacterRecord(
      wersje: wersje,
      kursor: kursor.clamp(0, wersje.length - 1),
    );
  }

  /// Wszystkie wersje w kolejności chronologicznej.
  final List<Wersja> wersje;

  /// Indeks aktualnej wersji.
  final int kursor;

  /// Aktualny stan postaci.
  Character get current => wersje[kursor].snapshot;

  /// Identyfikator postaci.
  String get id => current.id;

  /// Czy można cofnąć zmianę.
  bool get canUndo => kursor > 0;

  /// Czy można ponowić cofniętą zmianę.
  bool get canRedo => kursor < wersje.length - 1;

  /// Serialises this record to a JSON map.
  Map<String, Object?> toJson() => <String, Object?>{
    'wersje': wersje.map((w) => w.toJson()).toList(),
    'kursor': kursor,
  };
}
