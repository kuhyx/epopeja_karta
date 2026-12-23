/// Miejsce, w którym aplikacja trzyma postacie: jeden tekst JSON.
///
/// Odczyt i zapis są synchroniczne celowo — patrz `AppState.load`.
abstract interface class CharacterStore {
  /// Zapisany tekst; `null`, gdy nic jeszcze nie zapisano.
  String? read();

  /// Zastępuje zapisany tekst przez [text].
  void write(String text);
}
