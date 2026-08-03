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

  /// Restores a log entry from its JSON map.
  factory Wersja.fromJson(Map<String, Object?> json) => Wersja(
    czas: DateTime.parse(json['czas']! as String),
    typ: ChangeType.values.byName(json['typ']! as String),
    args: (json['args']! as Map<String, Object?>).cast<String, String>(),
    snapshot: Character.fromJson(json['snapshot']! as Map<String, Object?>),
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
  factory CharacterRecord.fromJson(Map<String, Object?> json) =>
      CharacterRecord(
        wersje: (json['wersje']! as List<Object?>)
            .map((e) => Wersja.fromJson(e! as Map<String, Object?>))
            .toList(),
        kursor: json['kursor']! as int,
      );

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
