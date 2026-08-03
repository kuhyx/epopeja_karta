import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:epopeja_karta/models/character.dart';
import 'package:epopeja_karta/models/history.dart';
import 'package:epopeja_karta/models/rulebook.dart';
import 'package:flutter/foundation.dart';

/// Injectable clock so tests get deterministic timestamps.
typedef Clock = DateTime Function();

/// Wynik Testu Wiarygodności: rzuty k6 i utracone punkty.
class TestWiarygodnosciResult {
  /// Creates a result with the individual [rzuty] and total [straty].
  const TestWiarygodnosciResult({required this.rzuty, required this.straty});

  /// Poszczególne wyniki k6.
  final List<int> rzuty;

  /// Utracone punkty Wiarygodności (rzuty 1–2).
  final int straty;
}

/// Wynik rzutu na obrażenia bronią ze slotu ekwipunku.
class RzutObrazenResult {
  /// Creates a damage roll of [kosc] that came up [wynik].
  const RzutObrazenResult({
    required this.wynik,
    required this.kosc,
    required this.palna,
  });

  /// Wyrzucona wartość.
  final int wynik;

  /// Kość obrażeń broni.
  final KoscBroni kosc;

  /// Broń palna — wynik 1–3 (zależnie od stanu broni) nie zadaje obrażeń.
  final bool palna;
}

/// Efekt rzutu kością uczucia zgodnie ze starterem.
enum EfektRzutu {
  /// Bez efektu mechanicznego.
  brak,

  /// Uczucie BG pogłębia się o jeden stopień (wynik 1–2).
  poglebienie,

  /// Najwyższy wynik na kości: Jasność Umysłu.
  jasnoscUmyslu,

  /// Wynik 1 przy Obsesji: test w Tabeli Frenezji.
  frenezja,
}

/// Wynik rzutu kością uczucia.
class RzutUczuciaResult {
  /// Creates a result of rolling a [kosc]-sided die.
  const RzutUczuciaResult({
    required this.wynik,
    required this.kosc,
    required this.efekt,
  });

  /// Wyrzucona wartość.
  final int wynik;

  /// Liczba ścianek kości.
  final int kosc;

  /// Efekt mechaniczny rzutu.
  final EfektRzutu efekt;
}

/// Root application state: owns all character records, persists them as
/// a single JSON file and applies every mutation as a new [Wersja].
///
/// New edits truncate any redo tail (standard undo semantics); restoring
/// from history appends a fresh version instead of rewriting the log.
class AppState extends ChangeNotifier {
  /// Creates the state persisting into [_dir]; [random] and [clock] are
  /// injectable for deterministic tests.
  AppState({required this._dir, Random? random, Clock? clock})
    : _random = random ?? Random(),
      _clock = clock ?? DateTime.now;

  final Directory _dir;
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

  File get _file => File('${_dir.path}/characters.json');

  /// Loads the store from disk; a missing or corrupt file yields an
  /// empty store.
  ///
  /// File access is synchronous on purpose: the store is a single small
  /// JSON file, and real asynchronous I/O never completes inside
  /// `testWidgets`' fake-async zone, which would make the UI untestable.
  Future<void> load() async {
    try {
      final raw = _file.readAsStringSync();
      final data = jsonDecode(raw) as Map<String, Object?>;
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
    _file.writeAsStringSync(jsonEncode(data));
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
    await _commit(
      id,
      w.snapshot,
      ChangeType.przywrocono,
      <String, String>{'czas': w.czas.toIso8601String()},
    );
  }

  int _cl(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

  /// Adjusts numeric field [pole] by [delta], clamping to sheet limits.
  Future<void> adjustInt(String id, IntField pole, int delta) async {
    final c = characterOf(id);
    final int stare;
    final int nowe;
    final Character next;
    switch (pole) {
      case IntField.cialo:
        stare = c.cialo;
        nowe = _cl(stare + delta, 0, 20);
        next = c.copyWith(cialo: nowe);
      case IntField.rozum:
        stare = c.rozum;
        nowe = _cl(stare + delta, 0, 20);
        next = c.copyWith(rozum: nowe);
      case IntField.wola:
        stare = c.wola;
        nowe = _cl(stare + delta, 0, 20);
        next = c.copyWith(wola: nowe);
      case IntField.fama:
        stare = c.fama;
        nowe = _cl(stare + delta, 0, 99);
        next = c.copyWith(fama: nowe);
      case IntField.ochr:
        stare = c.ochr;
        nowe = _cl(stare + delta, 0, c.ochrMax);
        next = c.copyWith(ochr: nowe);
      case IntField.ochrMax:
        stare = c.ochrMax;
        nowe = _cl(stare + delta, 0, 99);
        next = c.copyWith(ochrMax: nowe, ochr: _cl(c.ochr, 0, nowe));
      case IntField.wiarygodnosc:
        stare = c.wiarygodnosc;
        nowe = _cl(stare + delta, 0, Character.maxWiarygodnosc);
        next = c.copyWith(wiarygodnosc: nowe);
      case IntField.pp:
        stare = c.pp;
        nowe = _cl(stare + delta, 0, Character.maxPP);
        next = c.copyWith(pp: nowe);
    }
    if (nowe == stare) return;
    await _commit(id, next, ChangeType.liczba, <String, String>{
      'pole': pole.name,
      'stare': '$stare',
      'nowe': '$nowe',
    });
  }

  /// Sets text field [pole] to [value] (no-op when unchanged).
  Future<void> setText(String id, StringField pole, String value) async {
    final c = characterOf(id);
    final String stare;
    final Character next;
    switch (pole) {
      case StringField.name:
        stare = c.name;
        next = c.copyWith(name: value);
      case StringField.pochodzenie:
        stare = c.pochodzenie;
        next = c.copyWith(pochodzenie: value);
      case StringField.postawa:
        stare = c.postawa;
        next = c.copyWith(postawa: value);
      case StringField.ekwipunekNotes:
        stare = c.ekwipunekNotes;
        next = c.copyWith(ekwipunekNotes: value);
      case StringField.notatki:
        stare = c.notatki;
        next = c.copyWith(notatki: value);
    }
    if (stare == value) return;
    await _commit(
      id,
      next,
      ChangeType.tekst,
      <String, String>{'pole': pole.name},
    );
  }

  /// Sets the name in equipment [slot] (0-based); no-op when unchanged.
  Future<void> setEkwipunekSlot(String id, int slot, String value) async {
    final c = characterOf(id);
    if (c.ekwipunek[slot].nazwa == value) return;
    final e = <EkwipunekSlot>[...c.ekwipunek]
      ..[slot] = c.ekwipunek[slot].copyWith(nazwa: value);
    await _commit(
      id,
      c.copyWith(ekwipunek: e),
      ChangeType.ekwipunekSlot,
      <String, String>{'slot': '${slot + 1}', 'nowe': value},
    );
  }

  /// Makes equipment [slot] a weapon dealing [kosc], or an ordinary item
  /// again when [kosc] is `null`. [palna] marks a firearm.
  Future<void> setBron(
    String id,
    int slot, {
    required KoscBroni? kosc,
    required bool palna,
  }) async {
    final c = characterOf(id);
    final stary = c.ekwipunek[slot];
    if (stary.kosc == kosc && stary.palna == palna) return;
    final e = <EkwipunekSlot>[...c.ekwipunek]
      ..[slot] = stary.copyWith(
        kosc: kosc,
        palna: palna,
        usunKosc: kosc == null,
      );
    await _commit(id, c.copyWith(ekwipunek: e), ChangeType.bronUstawiona, {
      'slot': '${slot + 1}',
      'nazwa': stary.nazwa,
      'kosc': kosc?.name ?? '',
    });
  }

  /// Rolls the damage die of the weapon in [slot].
  ///
  /// The roll is logged but nothing on the sheet changes: damage is applied
  /// to the *target*, and the starter models no targets.
  Future<RzutObrazenResult> rzutObrazen(String id, int slot) async {
    final c = characterOf(id);
    final s = c.ekwipunek[slot];
    final kosc = s.kosc!;
    final wynik = _random.nextInt(kosc.scianki) + 1;
    await _commit(id, c, ChangeType.rzutObrazen, <String, String>{
      'nazwa': s.nazwa,
      'kosc': 'k${kosc.scianki}',
      'wynik': '$wynik',
    });
    return RzutObrazenResult(wynik: wynik, kosc: kosc, palna: s.palna);
  }

  /// Sets Pochodzenie from the starter table, or to free text when [wybor]
  /// is `null` (the picker's custom-entry path).
  ///
  /// Stats are deliberately untouched: the table is *indexed by* WG and
  /// OCHR rather than granting them, so writing values back would fight
  /// both the rules and the undo history.
  Future<void> setPochodzenie(
    String id,
    PochodzenieId? wybor,
    String tekst,
  ) async {
    final c = characterOf(id);
    if (c.pochodzenieId == wybor && c.pochodzenie == tekst) return;
    await _commit(
      id,
      c.copyWith(
        pochodzenie: tekst,
        pochodzenieId: wybor,
        usunPochodzenieId: wybor == null,
      ),
      ChangeType.wyborZTabeli,
      <String, String>{
        'pole': StringField.pochodzenie.name,
        'wybor': wybor?.name ?? '',
        'tekst': tekst,
      },
    );
  }

  /// Sets Postawa from the starter table, or to free text when [wybor] is
  /// `null`.
  Future<void> setPostawa(String id, PostawaId? wybor, String tekst) async {
    final c = characterOf(id);
    if (c.postawaId == wybor && c.postawa == tekst) return;
    await _commit(
      id,
      c.copyWith(
        postawa: tekst,
        postawaId: wybor,
        usunPostawaId: wybor == null,
      ),
      ChangeType.wyborZTabeli,
      <String, String>{
        'pole': StringField.postawa.name,
        'wybor': wybor?.name ?? '',
        'tekst': tekst,
      },
    );
  }

  /// Toggles [stan] on the character.
  Future<void> toggleStan(String id, Stan stan) async {
    final c = characterOf(id);
    final s = <Stan>{...c.stany};
    final wlaczony = !s.contains(stan);
    if (wlaczony) {
      s.add(stan);
    } else {
      s.remove(stan);
    }
    await _commit(id, c.copyWith(stany: s), ChangeType.stan, <String, String>{
      'stan': stan.name,
      'wlaczony': '$wlaczony',
    });
  }

  /// Adds a service occupying [koszt] points of Wiarygodność.
  Future<void> addUsluga(
    String id,
    String nazwa,
    int koszt,
    OkresUslugi okres,
  ) async {
    final c = characterOf(id);
    final u = Usluga(id: _newId(), nazwa: nazwa, koszt: koszt, okres: okres);
    await _commit(
      id,
      c.copyWith(uslugi: <Usluga>[...c.uslugi, u]),
      ChangeType.uslugaDodana,
      <String, String>{'nazwa': nazwa, 'koszt': '$koszt'},
    );
  }

  /// Removes the service [uslugaId].
  Future<void> removeUsluga(String id, String uslugaId) async {
    final c = characterOf(id);
    final u = c.uslugi.firstWhere((x) => x.id == uslugaId);
    await _commit(
      id,
      c.copyWith(
        uslugi: c.uslugi.where((x) => x.id != uslugaId).toList(),
      ),
      ChangeType.uslugaUsunieta,
      <String, String>{'nazwa': u.nazwa},
    );
  }

  /// Rolls the Test Wiarygodności for service [uslugaId]: `koszt` × k6,
  /// each 1–2 costs one point of Wiarygodność.
  Future<TestWiarygodnosciResult> testWiarygodnosci(
    String id,
    String uslugaId,
  ) async {
    final c = characterOf(id);
    final u = c.uslugi.firstWhere((x) => x.id == uslugaId);
    final rzuty = <int>[
      for (var i = 0; i < u.koszt; i++) _random.nextInt(6) + 1,
    ];
    final straty = rzuty.where((r) => r <= 2).length;
    final nowe = _cl(c.wiarygodnosc - straty, 0, Character.maxWiarygodnosc);
    await _commit(
      id,
      c.copyWith(wiarygodnosc: nowe),
      ChangeType.testWiarygodnosci,
      <String, String>{
        'nazwa': u.nazwa,
        'rzuty': rzuty.join(' '),
        'straty': '$straty',
      },
    );
    return TestWiarygodnosciResult(rzuty: rzuty, straty: straty);
  }

  /// Adds a romance towards [obiekt] starting at [uczucie].
  Future<void> addRomans(String id, String obiekt, Uczucie uczucie) async {
    final c = characterOf(id);
    final r = Romans(id: _newId(), obiekt: obiekt, uczucieBG: uczucie);
    await _commit(
      id,
      c.copyWith(romanse: <Romans>[...c.romanse, r]),
      ChangeType.romansDodany,
      <String, String>{'obiekt': obiekt},
    );
  }

  /// Removes the romance [romansId] (bookkeeping escape hatch).
  Future<void> removeRomans(String id, String romansId) async {
    final c = characterOf(id);
    final r = c.romanse.firstWhere((x) => x.id == romansId);
    await _commit(
      id,
      c.copyWith(
        romanse: c.romanse.where((x) => x.id != romansId).toList(),
      ),
      ChangeType.romansUsuniety,
      <String, String>{'obiekt': r.obiekt},
    );
  }

  List<Romans> _replaceRomans(List<Romans> list, Romans updated) =>
      list.map((x) => x.id == updated.id ? updated : x).toList();

  /// Shifts the Obiekt's feeling by [delta] steps, clamped to the scale.
  Future<void> adjustUczucieObiektu(
    String id,
    String romansId,
    int delta,
  ) async {
    final c = characterOf(id);
    final r = c.romanse.firstWhere((x) => x.id == romansId);
    final maxIdx = UczucieObiektu.values.length - 1;
    final idx = _cl(r.uczucieObiektu.index + delta, 0, maxIdx);
    if (idx == r.uczucieObiektu.index) return;
    final nowe = UczucieObiektu.values[idx];
    await _commit(
      id,
      c.copyWith(
        romanse: _replaceRomans(c.romanse, r.copyWith(uczucieObiektu: nowe)),
      ),
      ChangeType.uczucieObiektu,
      <String, String>{'obiekt': r.obiekt, 'nowe': nowe.name},
    );
  }

  /// Rolls the feeling die for romance [romansId] and applies the
  /// starter rules: 1–2 deepens (Obsesja: 1 triggers Frenezja), the
  /// maximum result grants Jasność Umysłu.
  Future<RzutUczuciaResult> rollUczucie(String id, String romansId) async {
    final c = characterOf(id);
    final r = c.romanse.firstWhere((x) => x.id == romansId);
    final kosc = r.uczucieBG.kosc;
    final wynik = _random.nextInt(kosc) + 1;
    final EfektRzutu efekt;
    var next = c;
    if (wynik == kosc) {
      efekt = EfektRzutu.jasnoscUmyslu;
    } else if (wynik <= 2) {
      if (r.uczucieBG == Uczucie.obsesja) {
        efekt = wynik == 1 ? EfektRzutu.frenezja : EfektRzutu.brak;
      } else {
        efekt = EfektRzutu.poglebienie;
        final glebsze = Uczucie.values[r.uczucieBG.index + 1];
        next = c.copyWith(
          romanse: _replaceRomans(c.romanse, r.copyWith(uczucieBG: glebsze)),
        );
      }
    } else {
      efekt = EfektRzutu.brak;
    }
    await _commit(id, next, ChangeType.rzutUczucia, <String, String>{
      'obiekt': r.obiekt,
      'kosc': 'k$kosc',
      'wynik': '$wynik',
      'efekt': efekt.name,
    });
    return RzutUczuciaResult(wynik: wynik, kosc: kosc, efekt: efekt);
  }

  /// Applies the Jasność Umysłu choice. Keeping logs the decision;
  /// weakening grants +1 PP and, from Zainteresowanie, ends the romance
  /// (per the starter, the only legal way to end one).
  Future<void> applyJasnosc(
    String id,
    String romansId, {
    required bool oslabienie,
  }) async {
    final c = characterOf(id);
    final r = c.romanse.firstWhere((x) => x.id == romansId);
    if (!oslabienie) {
      await _commit(id, c, ChangeType.jasnoscUmyslu, <String, String>{
        'obiekt': r.obiekt,
        'wybor': 'zachowanie',
      });
      return;
    }
    final pp = _cl(c.pp + 1, 0, Character.maxPP);
    if (r.uczucieBG == Uczucie.zainteresowanie) {
      await _commit(
        id,
        c.copyWith(
          pp: pp,
          romanse: c.romanse.where((x) => x.id != romansId).toList(),
        ),
        ChangeType.jasnoscUmyslu,
        <String, String>{'obiekt': r.obiekt, 'wybor': 'zakonczenie'},
      );
      return;
    }
    final slabsze = Uczucie.values[r.uczucieBG.index - 1];
    await _commit(
      id,
      c.copyWith(
        pp: pp,
        romanse: _replaceRomans(c.romanse, r.copyWith(uczucieBG: slabsze)),
      ),
      ChangeType.jasnoscUmyslu,
      <String, String>{'obiekt': r.obiekt, 'wybor': 'oslabienie'},
    );
  }
}
