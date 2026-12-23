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

  /// Poziom postaci (Rozwój postaci, s. 25).
  poziom,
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
