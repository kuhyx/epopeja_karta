# Epopeja — Karta Postaci

Karta postaci do polskiej gry fabularnej **Epopeja — Romantyczna gra
przygodowa** (Starter). Aplikacja na Androida: wiele postaci, pełna
historia zmian z cofaniem i przywracaniem, wszystko lokalnie.

## Co robi

- **Wiele postaci** — lista, dodawanie, usuwanie (razem z historią).
- **Współczynniki** — Ciało, Rozum, Wola, Fama.
- **Zasoby** — OCHR (aktualna / maksymalna), Punkty Pasji (0–6),
  Wiarygodność (0–12) wraz z licznikiem punktów zajętych przez usługi.
- **Stany** — Zmęczenie (Ciało), Rozkojarzenie (Rozum), Poruszenie (Wola).
- **Ekwipunek** — 4 sloty na istotne przedmioty + notatka „poza slotami”.
- **Usługi (Wiarygodność)** — nazwa, koszt w punktach, okres rozliczeniowy
  (wachta / dzień / tydzień / stała) oraz **Test Wiarygodności**.
- **Romanse** — Uczucie BG (Zainteresowanie k10 → Zauroczenie k8 →
  Zakochanie k6 → Obsesja k4), Uczucie Obiektu, znacznik Wzajemności
  i rzut kością uczucia z pełną obsługą Jasności Umysłu.
- **Notatki** — dowolny tekst.

## Zasady startera zaszyte w mechanice

| Zasada | Implementacja |
| --- | --- |
| Punkty Pasji: maks. 6 | `Character.maxPP`, wartość przycinana |
| Wiarygodność: 1–12 | `Character.maxWiarygodnosc`, wartość przycinana |
| Test Wiarygodności | rzut `koszt` × k6; każde **1–2** to −1 Wiarygodności |
| Usługa „stała” | zajmuje punkty na stałe, **bez** testu (brak przycisku) |
| Ekwipunek | dokładnie 4 sloty na przedmioty istotne |
| Rzut uczucia | k10 / k8 / k6 / k4 zależnie od stopnia uczucia |
| Wynik 1–2 | uczucie **pogłębia się** o jeden stopień |
| Maksymalny wynik | **Jasność Umysłu** — wybór gracza |
| Jasność: osłabienie | −1 stopień uczucia, **+1 PP** |
| Jasność ze Zainteresowania | **kończy romans** (jedyne legalne zakończenie), +1 PP |
| Obsesja, wynik 1 | **Tabela Frenezji** (rozstrzyga Wieszcz) |
| Obsesja, wynik 2 | brak efektu — głębiej już nie można |
| Wzajemność | Uczucie Obiektu na tym samym stopniu co Uczucie BG |

Przycisk usuwania romansu istnieje jako furtka księgowa (pomyłka przy
wpisywaniu). Zgodnie z zasadami jedynym „prawdziwym” zakończeniem romansu
jest osłabienie z poziomu Zainteresowania.

## Przykład: mapowanie Twojej notatki na pola

> Bogumił Mercedes — Ciało 6, Rozum 5, Wola 5, Fama 0, PP 3/6, OCHR 2/2,
> Wiarygodność 4/12, „Tydzień Koń BENZ”, Lekarz, Dandys, ekwipunek: różne
> leki uspokajające, nóż carskiego k6

| Fragment notatki | Pole w aplikacji |
| --- | --- |
| Bogumił Mercedes | Imię |
| Ciało 6 / Rozum 5 / Wola 5 / Fama 0 | Współczynniki |
| PP 3/6 | Punkty Pasji |
| OCHR 2/2 | OCHR + OCHR maks. |
| Wiarygodność 4/12 | Wiarygodność |
| „Tydzień Koń BENZ” | Usługa: nazwa `Koń BENZ`, koszt `1`, okres `tydzień` |
| Lekarz | Pochodzenie |
| Dandys | Postawa |
| nóż carskiego k6 | Ekwipunek, slot 1 |
| różne leki uspokajające | Ekwipunek → Poza slotami |

## Historia zmian

Każda postać to lista wersji plus kursor. Zaimplementowane są **oba**
tryby, o które prosiłeś:

- **Cofnij / Ponów** — przesuwają kursor po historii. Nowa edycja
  wykonana po cofnięciu **obcina** ogon „ponów” (standardowa semantyka
  undo).
- **Dziennik + Przywróć** — pełna, czytelna lista zmian. Przywrócenie
  starszej wersji **dopisuje nową wersję** na końcu zamiast przepisywać
  historię, więc nic nigdy nie ginie.

Każdy wpis zawiera znacznik czasu, opis zmiany i **pełny snapshot**
postaci — dzięki temu przywracanie jest dokładne i nie wymaga
odwracania operacji.

## Języki

Interfejs jest zlokalizowany (`pl`, `en`) i podąża za językiem systemu.
**Słownictwo gry celowo pozostaje po polsku w obu językach** —
„Wiarygodność”, „Jasność Umysłu”, „Zauroczenie” to terminy z podręcznika
i ich tłumaczenie utrudniłoby granie przy stole. Lokalizowany jest tylko
interfejs (przyciski, dialogi, komunikaty). Terminy gry żyją
w `lib/models/labels.dart`.

## Dane

Wszystko zapisuje się lokalnie do jednego pliku `characters.json`
w katalogu *support* aplikacji (Android: prywatny katalog aplikacji;
Linux: `~/.local/share/com.kuhy.epopeja_karta/`). Brak sieci, brak kont,
brak telemetrii.

Celowo *support*, a nie *documents*: to prywatny stan aplikacji, a nie
plik, który otwiera się samodzielnie. Na Linuksie `documents` dodatkowo
wymaga zainstalowanego `xdg-user-dirs` — bez niego start kończy się
`MissingPlatformDirectoryException`.

Zapis i odczyt pliku są **synchroniczne** — celowo. Plik jest mały,
a prawdziwe asynchroniczne I/O nigdy się nie kończy wewnątrz strefy
`fake-async` w `testWidgets`, co uniemożliwiłoby testowanie interfejsu.

## Uruchamianie

```bash
flutter pub get
flutter gen-l10n          # po zmianach w lib/l10n/*.arb
flutter run
flutter build apk --release
```

Telefon jest platformą docelową, ale jest też cel `linux/` — wyłącznie po
to, żeby dało się klikać aplikację na komputerze podczas pracy nad nią:

```bash
flutter build linux --debug && ./build/linux/x64/debug/bundle/epopeja_karta
```

Ikona pochodzi ze wspólnej rodziny ikon (`~/testsAndMisc/python_pkg/app_icons`)
— nie edytować `assets/icon/` ani mipmapów ręcznie:

```bash
PYTHONPATH=~/testsAndMisc python3 -m python_pkg.app_icons \
  generate --app epopeja_karta --android
```

## Jakość

```bash
dart format lib test tool
flutter analyze --fatal-infos
flutter test --coverage
dart run tool/check_coverage.dart
```

- **Lint:** `very_good_analysis` 10.3.0 + `strict-casts`,
  `strict-inference`, `strict-raw-types`. Analiza przechodzi czysto
  z `--fatal-infos` (czyli nawet podpowiedzi są traktowane jak błędy),
  łącznie z `public_member_api_docs` — każdy publiczny element ma
  dokumentację.
- **Testy:** 118 testów — modele, `AppState` (każda mutacja, przycinanie
  wartości, brak zapisu przy braku zmiany), dziennik zmian w obu
  językach, wygenerowane tłumaczenia oraz testy widgetów przechodzące
  przez każdy ekran, dialog i gałąź interfejsu.
- **Pokrycie:** **100% linii** (983/983), wymuszane przez
  `tool/check_coverage.dart` (skrypt kończy się błędem i wypisuje
  niepokryte linie, jeśli spadnie poniżej 100%).

Nic nie jest wyłączone z pokrycia — `lib/l10n/generated/**` liczy się tak
samo jak reszta i pokrywa je `test/l10n_test.dart` (każdy komunikat w obu
językach, delegat oraz `lookupAppLocalizations` łącznie z wyjątkiem dla
nieobsługiwanego języka). Kod generowany też trafia do wydania, a
wyłączenie ścieżki w skrypcie — albo komentarze `// coverage:ignore`
w plikach, które `flutter gen-l10n` i tak nadpisuje — tylko by to ukryło.

Losowość (kości) i czas są wstrzykiwane do `AppState`, więc testy rzutów
i znaczników czasu są w pełni deterministyczne.

## CI

`.github/workflows/ci.yml` na każdy push i pull request sprawdza:
aktualność wygenerowanych tłumaczeń, formatowanie, analizę
`--fatal-infos`, testy oraz próg 100% pokrycia.

## Struktura

```
lib/
  main.dart                 punkt wejścia
  app.dart                  MaterialApp, motyw, lokalizacje
  models/
    character.dart          Character, Usluga, Romans, enumy
    history.dart            Wersja, CharacterRecord, ChangeType
    labels.dart             polskie terminy gry (wspólne dla obu locale)
  state/
    app_state.dart          cała logika + zapis + historia
  ui/
    character_list_screen.dart
    character_screen.dart   karta postaci i dialogi
    describe_change.dart    wpis historii → tekst
    widgets.dart            StepperRow, SectionHeader, dialog tekstowy
tool/
  check_coverage.dart       próg 100% pokrycia
```
