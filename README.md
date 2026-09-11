# Epopeja — Karta Postaci

Karta postaci do polskiej gry fabularnej **Epopeja — Romantyczna gra
przygodowa** (Starter). Aplikacja na Androida: wiele postaci, pełna
historia zmian z cofaniem i przywracaniem, wszystko lokalnie.

## Co robi

- **Start na ostatniej postaci** — aplikacja otwiera się wprost na karcie,
  którą oglądałeś ostatnio; „wstecz” wraca do listy postaci.
- **Cała karta na jednym ekranie** — nic się nie przewija. Współczynniki
  i Zasoby to zwarte komórki po cztery w rzędzie, a sekcje o nieograniczonej
  długości (Usługi, Romanse, Notatki) mają na karcie jeden wiersz
  podsumowania i otwierają się w arkuszu. Dzięki temu wysokość karty jest
  stała niezależnie od tego, ile postać uzbiera.
- **Wiele postaci** — lista, dodawanie, usuwanie (razem z historią).
- **Współczynniki** — Ciało, Rozum, Wola, Fama.
- **Zasoby** — OCHR (aktualna / maksymalna), Punkty Pasji (0–6),
  Wiarygodność (0–12) wraz z licznikiem punktów zajętych przez usługi.
- **Pochodzenie i Postawa z tabel startera** — pełne 36 Pochodzeń
  (siatka WG × OCHR, z opisem i startowymi PP; pozycja pasująca do
  aktualnych WG/OCHR jest oznaczona) oraz 12 Postaw z k12 wraz z pytaniem,
  które każda stawia. Zawsze można też wpisać własne.
- **Ekwipunek i broń** — 4 sloty na istotne przedmioty; **każdy slot może
  być bronią** z kością obrażeń z Tabeli broni (1k3–1k20) i znacznikiem
  broni palnej, wraz z rzutem na obrażenia. Zgodnie ze starterem broń
  zajmuje slot, a nie osobną listę. Plus notatka „poza slotami”.
- **Usługi (Wiarygodność)** — nazwa, koszt w punktach, okres rozliczeniowy
  (wachta / dzień / tydzień / stała) oraz **Test Wiarygodności**.
- **Romanse** — Uczucie BG (Zainteresowanie k10 → Zauroczenie k8 →
  Zakochanie k6 → Obsesja k4), Uczucie Obiektu, znacznik Wzajemności
  i rzut kością uczucia z pełną obsługą Jasności Umysłu.
- **Notatki** — dowolny tekst.
- **Wydruk PDF** — jedna strona A4, czysta czerń na bieli (zob. niżej).

## Zasady startera zaszyte w mechanice

| Zasada | Implementacja |
| --- | --- |
| Punkty Pasji: maks. 6 | `Character.maxPP`, wartość przycinana |
| Wiarygodność: 1–12 | `Character.maxWiarygodnosc`, wartość przycinana |
| Test Wiarygodności | rzut `koszt` × k6; każde **1–2** to −1 Wiarygodności |
| Usługa „stała” | zajmuje punkty na stałe, **bez** testu (brak przycisku) |
| Ekwipunek | dokładnie 4 sloty na przedmioty istotne |
| Broń zajmuje slot | kość obrażeń jest atrybutem slotu, nie osobną listą (s. 19) |
| Tabela broni | 1k3 pięść … 1k20 broń oblężnicza (s. 24) |
| Broń palna | wynik 1–3 zależnie od stanu broni = brak obrażeń (przypis do tabeli) |
| Tabela pochodzenia | 36 pozycji indeksowanych WG × OCHR, ze startowymi PP (s. 13–15) |
| Tabela postaw | 12 pozycji na k12 (s. 16) |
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
| Lekarz | Pochodzenie (pozycja z tabeli: WG 6 / OCHR 2) |
| Dandys | Postawa (k12 = 10) |
| nóż carskiego k6 | Ekwipunek, slot 1 — nazwa `Nóż carskiego`, kość `1k6` |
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

## Wydruk

Przycisk drukarki na karcie generuje **jednostronicową kartę A4** i oddaje
ją systemowemu oknu druku (`printing`). Wydruk jest pomyślany pod tanią
drukarkę mono:

- czysta czerń na bieli, **bez szarości i bez wypełnień**, włoski 0,8 pt;
- wszystko wektorowe — nic nie jest rastrem, więc 300 dpi i wyżej wychodzi
  ostro z definicji;
- PP (0–6) i Wiarygodność (0–12) drukują się jako kółka do zamalowania,
  a Stany jako kratki — kartę da się prowadzić ołówkiem przy stole;
- **dokładnie jedna strona**: pojedyncze `pw.Page` (nie `MultiPage`), a
  tabele Usług i Romansów są przycięte do `kMaxWierszy` z dopiskiem `+N`,
  żeby nadmiar był widoczny, a nie po cichu ucięty.

Krój to Noto Sans (OFL) w `assets/fonts/`, okrojony do łaciny i Latin
Extended-A (~48 kB na odmianę). Wbudowana w `pdf` Helvetica używa
WinAnsi i **nie potrafi narysować ł/ą/ę/ś/ż/ź/ć/ń** — na polskiej karcie to
nie jest kosmetyka. Polecenie do ponownego wygenerowania jest w
`pubspec.yaml`.

## Języki

Interfejs **zawsze startuje po polsku**, niezależnie od języka systemu
(`EpopejaApp.domyslnyJezyk`). To karta do polskiego podręcznika, prowadzona
przy stole razem z nim, więc podążanie za `LANG` byłoby tu tylko źródłem
niespodzianek. Tłumaczenie `en` jest kompletne i utrzymywane (przełącza je
`EpopejaApp(locale: …)`), ale nie włącza się samo.

Lokalizacja jest pełna — **łącznie ze słownictwem gry**. Wcześniej terminy
z podręcznika były zaszyte po polsku w `lib/models/labels.dart`, a reszta
interfejsu szła przez `.arb` — na systemie z `LANG=en` dawało to kartę po
polsku z pojedynczymi angielskimi wtrętami („Occupied points”). Ta decyzja
została odwrócona: nie ma już żadnego tekstu na ekranie poza plikami `.arb`.

Odpowiedniki terminów w `en`: OCHR → PROT, Wiarygodność → Credibility,
Współczynniki → Attributes, Jasność Umysłu → Clarity of Mind, kość `k6` →
`d6`. Nazwy własne, których angielskie wydanie i tak by nie tłumaczyło
(Infamis, Amant, Plenipotent, Student, Medium), zostają bez zmian —
są wypisane w `kSameInBothLocales` w `tool/check_l10n.dart`.

Pilnuje tego `dart run tool/check_l10n.dart`, który przerywa build, gdy:

1. zestawy kluczy w `app_pl.arb` i `app_en.arb` się różnią;
2. któryś klucz gubi lub dorabia `{placeholder}` względem drugiego języka;
3. w `lib/**` (poza `l10n/generated/`) pojawi się **widoczny dla użytkownika
   literał** — tekst z polskim znakiem diakrytycznym poza komentarzem albo
   niepusty literał podany do `Text(`, `pw.Text(`, `tooltip:`, `labelText:`
   itd.;
4. oba języki mają identyczną treść klucza spoza listy wyjątków;
5. `test/l10n_test.dart` renderuje inną liczbę komunikatów niż deklaruje
   `app_pl.arb` — czyli nie da się dodać komunikatu bez pokrycia go testem.

Reguła 3 jest tą, która faktycznie łapie pierwotny błąd: `occupiedPoints`
istniał w obu plikach i nie był literałem, więc sama zgodność kluczy
przechodziła na czysto.

## Dane

Plik ma wersję `2`; starsze pliki (`ekwipunek` jako lista napisów, brak
`pochodzenieId`/`postawaId`/`lastCharacterId`) wczytują się bez zmian i są
migrowane przy pierwszym zapisie. Jest to pilnowane, bo `AppState.load()`
zamienia **każdy** wyjątek na pusty magazyn: jedno pole odczytane przez `!`
zamiast `as T? ?? domyślne` skasowałoby wszystkie postacie razem z historią.
Każda `Wersja` niesie pełny snapshot, więc stary plik zawiera stary kształt
danych *w każdym wpisie dziennika*, nie tylko w bieżącym stanie — dlatego
`test/legacy_load_test.dart` używa fikstury wielowersyjnej. Z tego samego
powodu nazwy wartości `ChangeType`, `IntField`, `StringField` i `Stan` są
częścią formatu zapisu: **dodawać wolno, zmieniać nazwy nie**.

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

Ikona pochodzi ze wspólnej rodziny ikon (`~/src/testsAndMisc/python_pkg/app_icons`)
— nie edytować `assets/icon/` ani mipmapów ręcznie:

```bash
PYTHONPATH=~/src/testsAndMisc python3 -m python_pkg.app_icons \
  generate --app epopeja_karta --android
```

## Jakość

```bash
dart format lib test tool
flutter analyze --fatal-infos
dart run tool/check_l10n.dart
flutter test --coverage
dart run tool/check_coverage.dart
```

- **Lint:** `very_good_analysis` 10.3.0 + `strict-casts`,
  `strict-inference`, `strict-raw-types`. Analiza przechodzi czysto
  z `--fatal-infos` (czyli nawet podpowiedzi są traktowane jak błędy),
  łącznie z `public_member_api_docs` — każdy publiczny element ma
  dokumentację.
- **Testy:** 175 testów — modele, `AppState` (każda mutacja, przycinanie
  wartości, brak zapisu przy braku zmiany), wczytywanie starych i
  uszkodzonych plików zapisu, dziennik zmian w obu językach, pełne tabele
  startera, generowanie PDF-a oraz testy widgetów przechodzące przez każdy
  ekran, dialog i gałąź interfejsu. Osobny test pompuje kartę na ekranie
  320×568 z maksymalnie wypełnioną postacią i sprawdza, że **nic się nie
  przepełnia i że w karcie nie ma `Scrollable`** — inaczej „wszystko na
  jednym ekranie” byłoby tylko deklaracją.
- **Pokrycie:** **100% linii**, wymuszane przez `tool/check_coverage.dart`
  (skrypt kończy się błędem i wypisuje niepokryte linie, jeśli spadnie
  poniżej 100%).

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
aktualność wygenerowanych tłumaczeń, kompletność lokalizacji
(`tool/check_l10n.dart`), formatowanie, analizę `--fatal-infos`, testy oraz
próg 100% pokrycia.

## Struktura

```
lib/
  main.dart                 punkt wejścia
  app.dart                  MaterialApp, motyw, lokalizacje
  models/
    character.dart          Character, EkwipunekSlot, Usluga, Romans, enumy
    history.dart            Wersja, CharacterRecord, ChangeType
    rulebook.dart           tabele startera: 36 Pochodzeń, 12 Postaw
    format.dart             formatCzas
  state/
    app_state.dart          cała logika + zapis + historia
  pdf/
    character_pdf.dart      jednostronicowa karta A4 (czerń na bieli)
  ui/
    character_list_screen.dart
    character_screen.dart   karta na jednym ekranie
    dialogs.dart            arkusze Usług i Romansów, wybieraki, slot broni
    labels.dart             enum → zlokalizowana etykieta (w tym tabele)
    describe_change.dart    wpis historii → tekst
    print_sheet.dart        PdfPrinter (wstrzykiwany) + oddanie do druku
    widgets.dart            StatCell, SummaryRow, SectionHeader, dialog
tool/
  check_coverage.dart       próg 100% pokrycia
  check_l10n.dart           kompletność i spójność tłumaczeń
```
