import 'package:epopeja_karta/models/character.dart';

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
