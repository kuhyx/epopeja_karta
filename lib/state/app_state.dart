import 'dart:convert';
import 'dart:math';

import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:epopeja_karta/state/app_state_results.dart';
import 'package:epopeja_karta/store/character_store.dart';
import 'package:flutter/foundation.dart';

export 'app_state_results.dart';

part 'app_state_edits.dart';
part 'app_state_romance.dart';

/// Injectable clock so tests get deterministic timestamps.
typedef Clock = DateTime Function();

/// Root application state: owns all character records, persists them as
/// a single JSON text and applies every mutation as a new [Wersja].
///
/// New edits truncate any redo tail (standard undo semantics); restoring
/// from history appends a fresh version instead of rewriting the log.
class AppState extends ChangeNotifier {
  /// Creates the state persisting into [_store]; [random] and [clock] are
  /// injectable for deterministic tests.
  AppState({required this._store, Random? random, Clock? clock})
    : _random = random ?? Random(),
      _clock = clock ?? DateTime.now;

  final CharacterStore _store;
  final Random _random;
  final Clock _clock;
  final List<CharacterRecord> _records = <CharacterRecord>[];
  int _idCounter = 0;
  String? _lastCharacterId;

  /// All character records, read-only.
  List<CharacterRecord> get records => List.unmodifiable(_records);

  /// Identyfikator ostatnio otwartej postaci, o ile nadal istnieje.
  ///
  /// Aplikacja startuje wprost na niej; `null` oznacza start od listy.
  String? get lastCharacterId =>
      _records.any((r) => r.id == _lastCharacterId) ? _lastCharacterId : null;

  /// Loads the store from disk; a missing or corrupt file yields an
  /// empty store.
  ///
  /// File access is synchronous on purpose: the store is a single small
  /// JSON file, and real asynchronous I/O never completes inside
  /// `testWidgets`' fake-async zone, which would make the UI untestable.
  Future<void> load() async {
    try {
      final raw = _store.read();
      final data = raw == null
          ? const <String, Object?>{}
          : jsonDecode(raw) as Map<String, Object?>;
      final list = <CharacterRecord>[
        for (final e
            in (data['characters'] as List<Object?>?) ?? const <Object?>[])
          if (e is Map<String, Object?>) CharacterRecord.fromJson(e),
      ];
      _records
        ..clear()
        ..addAll(list);
      _lastCharacterId = data['lastCharacterId'] as String?;
    } on Exception {
      _records.clear();
      _lastCharacterId = null;
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final data = <String, Object?>{
      'version': 2,
      'lastCharacterId': _lastCharacterId,
      'characters': _records.map((r) => r.toJson()).toList(),
    };
    _store.write(jsonEncode(data));
  }

  /// Records [id] as the character to open on the next start.
  ///
  /// Deliberately not a [Wersja]: which sheet was last on screen is app
  /// state, not a change to the character, and logging it would flood the
  /// history and break undo.
  Future<void> setLastCharacter(String id) async {
    if (_lastCharacterId == id) return;
    _lastCharacterId = id;
    await _save();
  }

  int _index(String id) => _records.indexWhere((r) => r.id == id);

  /// The full record (history included) of character [id].
  CharacterRecord recordOf(String id) => _records[_index(id)];

  /// The current snapshot of character [id].
  Character characterOf(String id) => recordOf(id).current;

  String _newId() => '${_clock().microsecondsSinceEpoch}-${_idCounter++}';

  Future<void> _commit(
    String id,
    Character next,
    ChangeType typ,
    Map<String, String> args,
  ) async {
    final i = _index(id);
    final r = _records[i];
    final wersje = r.wersje.sublist(0, r.kursor + 1)
      ..add(Wersja(czas: _clock(), typ: typ, args: args, snapshot: next));
    _records[i] = CharacterRecord(wersje: wersje, kursor: wersje.length - 1);
    await _save();
    notifyListeners();
  }

  /// Creates a new character named [name] and returns it.
  Future<Character> addCharacter(String name) async {
    final c = Character(id: _newId(), name: name);
    final w = Wersja(
      czas: _clock(),
      typ: ChangeType.utworzono,
      args: const <String, String>{},
      snapshot: c,
    );
    _records.add(CharacterRecord(wersje: <Wersja>[w], kursor: 0));
    await _save();
    notifyListeners();
    return c;
  }

  /// Deletes character [id] together with its history.
  Future<void> deleteCharacter(String id) async {
    _records.removeAt(_index(id));
    await _save();
    notifyListeners();
  }

  /// Moves the cursor one version back, if possible.
  Future<void> undo(String id) async {
    final i = _index(id);
    final r = _records[i];
    if (!r.canUndo) return;
    _records[i] = CharacterRecord(wersje: r.wersje, kursor: r.kursor - 1);
    await _save();
    notifyListeners();
  }

  /// Moves the cursor one version forward, if possible.
  Future<void> redo(String id) async {
    final i = _index(id);
    final r = _records[i];
    if (!r.canRedo) return;
    _records[i] = CharacterRecord(wersje: r.wersje, kursor: r.kursor + 1);
    await _save();
    notifyListeners();
  }

  /// Appends a new version equal to the snapshot at [wersjaIndex].
  Future<void> restore(String id, int wersjaIndex) async {
    final w = recordOf(id).wersje[wersjaIndex];
    await _commit(id, w.snapshot, ChangeType.przywrocono, <String, String>{
      'czas': w.czas.toIso8601String(),
    });
  }

  int _cl(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);
}
