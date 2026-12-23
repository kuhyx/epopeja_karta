part of 'app_state.dart';

/// Character-sheet edits: numbers, text, equipment, origin, stances.
extension AppStateSheetEdits on AppState {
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
      case IntField.poziom:
        stare = c.poziom;
        nowe = _cl(stare + delta, 1, Character.maxPoziom);
        next = c.copyWith(poziom: nowe);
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
    await _commit(id, next, ChangeType.tekst, <String, String>{
      'pole': pole.name,
    });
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

  /// Sets how much damage the item in [slot] takes off a hit; 0 makes it an
  /// ordinary item again.
  Future<void> setPancerz(String id, int slot, int wartosc) async {
    final c = characterOf(id);
    final stary = c.ekwipunek[slot];
    final nowa = _cl(wartosc, 0, EkwipunekSlot.maxPancerz);
    if (stary.pancerz == nowa) return;
    final e = <EkwipunekSlot>[...c.ekwipunek]
      ..[slot] = stary.copyWith(pancerz: nowa);
    await _commit(id, c.copyWith(ekwipunek: e), ChangeType.pancerzUstawiony, {
      'slot': '${slot + 1}',
      'nazwa': stary.nazwa,
      'wartosc': '$nowa',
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

  /// Sets the Postawy: any number from the starter table plus the player's
  /// own [tekst] (empty = none).
  Future<void> setPostawy(String id, Set<PostawaId> wybor, String tekst) async {
    final c = characterOf(id);
    if (setEquals(c.postawyId, wybor) && c.postawa == tekst) return;
    final wybrane = Character.wKolejnosciTabeli(wybor);
    await _commit(
      id,
      c.copyWith(postawa: tekst, postawyId: wybrane),
      ChangeType.wyborZTabeli,
      <String, String>{
        'pole': StringField.postawa.name,
        'wybory': wybrane.map((p) => p.name).join(','),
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
}
