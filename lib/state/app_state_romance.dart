part of 'app_state.dart';

/// Services (Wiarygodność tests) and romances.
extension AppStateRomance on AppState {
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
      c.copyWith(uslugi: c.uslugi.where((x) => x.id != uslugaId).toList()),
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
      c.copyWith(romanse: c.romanse.where((x) => x.id != romansId).toList()),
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
