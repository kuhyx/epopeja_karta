# Ta aplikacja trzyma kartę postaci do gry Epopeja

Ta aplikacja trzyma kartę postaci do polskiej gry `Epopeja`.
Gra ma pełny tytuł `Epopeja — Romantyczna gra przygodowa`.
Polska książka `Starter` uczy tej gry.
Telefon z `Android` włącza tę aplikację.
Aplikacja mieści wiele postaci i pełną listę zmian.
Aplikacja umie cofnąć każdą zmianę i ją przywrócić.
Aplikacja trzyma wszystkie dane tylko na twoim telefonie.

## Ta lista mówi, co robi aplikacja

- Aplikacja otwiera kartę postaci, którą miałeś przed sobą ostatnio.
- Przycisk wstecz pokazuje listę postaci.
- Jeden ekran mieści całą kartę, więc karta stoi w miejscu.
- Cechy i zasoby mają małe pola, po cztery w rzędzie.
- Usługi, romanse i notatki mogą mieć dowolną długość.
- Każda z tych części ma więc jeden wiersz na karcie.
- Ten wiersz otwiera nowy ekran z całą treścią.
- Dzięki temu karta ma stały kształt, choć postać zbiera coraz więcej.
- Lista pozwala dodać albo usunąć postać razem z jej historią.
- Postać ma cztery cechy: `Ciało`, `Rozum`, `Wola` i `Fama`.
- Postać ma trzy zasoby: `OCHR`, `PP` (od 0 do 6) i wiarygodność (od 0 do 12).
- Karta pokazuje dwie liczby dla `OCHR`: obecną i największą.
- Postać ma też poziom, od 1 do 20.
- Karta liczy też punkty, które zajmują usługi.
- Karta ma 36 pochodzeń i 12 postaw z tabel `Starter`.
- Tabela pochodzeń ma dwa wymiary: `WG × OCHR`.
- Każde pochodzenie ma opis i `PP` na start.
- Karta znaczy pochodzenie, które pasuje do obecnych `WG` i `OCHR`.
- Gracz rzuca kością `k12` na tabelę postaw.
- Każda postawa stawia jedno pytanie, a karta je pokazuje.
- Postać może mieć kilka postaw naraz.
- Gracz może też wpisać swoje pochodzenie albo swoją postawę.
- Karta ma 4 miejsca na ważne rzeczy, a każda rzecz może być bronią.
- Broń bierze kość ran z tabeli broni, od `1k3` do `1k20`.
- Broń ma też znak, czy strzela.
- Każda rzecz może też być pancerzem.
- Pancerz ma liczbę od 1 do 6 i tyle zdejmuje z rzutu na rany.
- Przycisk rzuca kością ran.
- Według `Starter` broń zajmuje miejsce na rzecz, a nie osobną listę.
- Osobna notatka trzyma rzeczy poza tymi czterema miejscami.
- Usługa ma nazwę, koszt w punktach, okres i test wiarygodności.
- Okres usługi ma cztery wartości: `wachta`, `dzień`, `tydzień` i `stała`.
- Romans ma uczucie postaci, uczucie drugiej osoby i znak, czy są wspólne.
- Uczucie postaci ma cztery stopnie, a każdy stopień ma swoją kość.
- Uczucie ma stopnie `Zainteresowanie k10`, `Zauroczenie k8`, `Zakochanie k6` i `Obsesja k4`.
- Przycisk rzuca kością uczucia.
- Karta stosuje przy tym rzucie pełne zasady `Jasność Umysłu`.
- Notatki mieszczą każdy tekst.
- Jeden przycisk daje kartę na jednej stronie `A4`.
- Ta strona ma czarny tekst na białym tle.

## Osobny plik zbiera zasady gry

Plik [DOCS-mechanika.md](DOCS-mechanika.md) ma tabelę zasad z kodu karty.
Tabela zawiera limity, testy, rzuty uczuć i `Jasność Umysłu`.
Ten plik ma też przykład, jak notatka trafia na pola karty.

## Karta pamięta każdą zmianę

Każda postać ma listę wersji i znak przy wersji, którą widać teraz.
Aplikacja daje obie drogi, które chciałeś.

- `Cofnij` i `Ponów` niosą znak w górę i w dół listy.
- Nowa zmiana po cofnięciu usuwa wersje, które `Ponów` mógł przywrócić.
- Polecenie `undo` w innych programach robi to samo.
- Dziennik pokazuje pełną listę zmian.
- `Przywróć` stawia starą wersję jako nową wersję na końcu listy.
- Aplikacja nie pisze więc historii od nowa.
- Tak aplikacja nie traci żadnej wersji.

Każdy wpis ma czas, opis zmiany i pełną kopię postaci.
Ta kopia daje aplikacji powrót do starej wersji bez błędów.
Powrót nie musi cofać zmian jedna po drugiej.

## Wydruk daje jedną stronę A4

Przycisk z drukarką na karcie robi kartę na jednej stronie `A4`.
Aplikacja daje tę stronę do okna druku z systemu (`printing`).
Wydruk pasuje do taniej drukarki, która drukuje tylko na czarno.

- Strona ma czysty czarny tekst na białym tle.
- Strona ma tylko dwa kolory: czarny i biały.
- Bardzo drobne linie mają grubość `0,8 pt`.
- Strona ma same linie i kształty, bez obrazów z punktów.
- Druk w `300 dpi` i wyżej daje więc zawsze ostry obraz.
- `PP` (od 0 do 6) i wiarygodność (od 0 do 12) mają puste kółka.
- Obok kółek stoi liczba z chwili druku.
- Gracz wypełnia te kółka przy grze.
- Kółka są puste, bo gumka nie zmaże druku.
- Stany mają małe puste pola, a obecny stan ma w polu kropkę.
- Każda liczba stoi po lewej stronie pola, a obok jest miejsce na nową.
- Puste miejsce na rzecz jest na wydruku pustą linią, bez słowa.
- Tabele usług i romansów mają na końcu wolny wiersz, gdy starcza miejsca.
- Notatki mają linie do końca strony.
- Gracz może więc pisać na karcie ołówkiem przy stole.
- Wydruk ma zawsze dokładnie jedną stronę.
- Kod używa jednej strony `pw.Page` zamiast `MultiPage`.
- Tabele usług i romansów mają najwyżej `kMaxWierszy` wierszy.
- Tabela pokazuje wtedy resztę wierszy jako `+N`.
- Dzięki temu gracz widzi, że postać ma więcej wierszy.
- Kod nie ukrywa reszty po cichu.
- Zbyt długie notatki kończą się znakiem `…`.

Aplikacja drukuje kartę z pomocą liter `Noto Sans` (`OFL`) z `assets/fonts/`.
Te pliki mają tylko znaki z `Latin` i `Latin Extended-A`.
Każdy styl liter ma plik o rozmiarze około `48 kB`.
Pakiet `pdf` ma w sobie litery `Helvetica` z kodem `WinAnsi`.
Litery `Helvetica` nie mają znaków `ł/ą/ę/ś/ż/ź/ć/ń`.
Polska karta musi mieć te znaki, więc to nie drobna sprawa.
Plik `pubspec.yaml` trzyma polecenie, które robi te pliki od nowa.

## Aplikacja zna język polski i język angielski

Aplikacja zawsze wybiera polski na start, bez względu na język systemu.
Pole `EpopejaApp.domyslnyJezyk` ustala ten wybór.
Gracz trzyma kartę przy stole obok polskiej książki tej gry.
Język z `LANG` mógłby tu więc tylko zaskoczyć gracza.
Aplikacja ma też pełne tłumaczenie `en`, a autor o nie dba.
Kod `EpopejaApp(locale: …)` włącza to tłumaczenie.
Aplikacja nie włącza go sama.

Tłumaczenie ma każdy tekst, razem ze słowami z gry.
Dawniej plik `lib/models/labels.dart` trzymał słowa z książki tylko po polsku.
Każdy inny tekst miał swój wpis w plikach `.arb`.
System z `LANG=en` dawał więc polską kartę z kilkoma słowami po angielsku.
Karta miała na przykład napis `Occupied points`.
Autor zmienił tamtą decyzję.
Teraz pliki `.arb` trzymają cały tekst z ekranu.

Wersja `en` używa takich słów:

- Wersja angielska ma słowo `PROT` zamiast `OCHR`.
- Wersja angielska ma słowo `Credibility` zamiast `Wiarygodność`.
- Wersja angielska ma słowo `Attributes` zamiast `Współczynniki`.
- Wersja angielska ma słowo `Clarity of Mind` zamiast `Jasność Umysłu`.
- Wersja angielska ma słowo `d6` zamiast `k6`.

Kilka nazw z gry ma ten sam kształt w obu językach.
Ta grupa ma nazwy `Infamis`, `Amant`, `Plenipotent`, `Student` i `Medium`.
Angielska książka i tak zostawi te nazwy bez zmian.
Lista `kSameInBothLocales` w `tool/check_l10n.dart` trzyma te nazwy.

Polecenie `dart run tool/check_l10n.dart` sprawdza te zasady.
To polecenie daje błąd i kończy budowę aplikacji w pięciu przypadkach:

1. Pliki `app_pl.arb` i `app_en.arb` mają różne zbiory kluczy.
2. Klucz ma `{placeholder}` w jednym języku, a w drugim go nie ma.
3. Plik w `lib/**` (poza `l10n/generated/`) ma stały tekst dla użytkownika.
   - Taki tekst ma na przykład polską literę poza uwagą w kodzie.
   - Albo kod daje taki tekst do `Text(`, `pw.Text(`, `tooltip:`, `labelText:` i tak dalej.
4. Oba języki mają tę samą treść klucza, a klucz nie leży na liście wyjątków.
5. Plik `test/l10n_messages.dart` pokazuje inną liczbę komunikatów niż `app_pl.arb`.
   - Nikt więc nie doda komunikatu bez testu.

Zasada 3 łapie ten błąd, od którego wszystko się zaczęło.
Klucz `occupiedPoints` miał wpis w obu plikach.
Kod nie miał go też jako stałego tekstu.
Sama zgodność kluczy dawała więc czysty wynik.

## Aplikacja trzyma dane w jednym pliku

Plik z danymi ma wersję `2`.
Aplikacja czyta też starsze pliki bez zmian.
W starszych plikach pole `ekwipunek` trzyma listę napisów.
Najstarsze pliki nie mają też pól `pochodzenieId`, `postawaId` i `lastCharacterId`.
Pole `postawyId` trzyma listę postaw.
Pliki sprzed tej listy mają jedną postawę w polu `postawaId`.
Te pliki nie mają też pól `poziom` i `pancerz`.
Pierwszy zapis daje takiemu plikowi nowy kształt.

Testy sprawdzają to, bo `AppState.load()` zmienia każdy wyjątek w pusty magazyn.
Kod mógłby czytać jedno pole przez `!` zamiast `as T? ?? domyślne`.
Taki błąd usunąłby wszystkie postacie razem z ich historią.
Każda `Wersja` niesie pełną kopię postaci.
Stary plik trzyma więc stary kształt danych w każdym wpisie dziennika.
Ten kształt ma nie tylko obecny stan postaci.
Dlatego `test/legacy_load_test.dart` czyta plik z wieloma wersjami.
Z tego samego powodu plik trzyma nazwy wartości `ChangeType`, `IntField`, `StringField` i `Stan`.
Ty możesz dodać nowe wartości.
Ty nie możesz zmienić ich nazw.

Aplikacja zapisuje wszystkie dane w jednym pliku `characters.json`.
Aplikacja trzyma ten plik w swoim katalogu `support`.
Na `Android` ten katalog ma prywatny katalog aplikacji.
Na `Linux` aplikacja trzyma plik w `~/.local/share/com.kuhy.epopeja_karta/`.
Aplikacja nie używa sieci i nie ma kont.
Aplikacja nie zbiera też danych o tym, jak jej używasz.

Aplikacja celowo bierze katalog `support`, a nie `documents`.
Plik trzyma prywatny stan aplikacji.
Ty nie otwierasz tego pliku sam.
Katalog `documents` na `Linux` wymaga też, by system miał pakiet `xdg-user-dirs`.
Bez niego start aplikacji kończy się błędem `MissingPlatformDirectoryException`.

Aplikacja celowo pisze i czyta plik od razu, bez `async`.
Plik ma mały rozmiar.
Prawdziwe `async` `I/O` nie kończy pracy w strefie `fake-async` w `testWidgets`.
Wtedy testy nie mogłyby sprawdzić ekranów aplikacji.

## Ta lista poleceń buduje i włącza aplikację

```bash
flutter pub get
flutter gen-l10n          # ten krok ma sens po zmianie plików `lib/l10n/*.arb`
flutter run
flutter build apk --release
```

Folder `lib/l10n/generated/` nie leży w `git`.
Polecenie `flutter pub get` pisze ten folder na nowo.

Aplikacja ma telefon jako główny cel.
Repo ma też cel `linux/`.
Ten cel ma tylko jedną rolę.
Ty możesz wtedy klikać aplikację na komputerze w czasie pracy nad nią:

```bash
flutter build linux --debug && ./build/linux/x64/debug/bundle/epopeja_karta
```

Wspólna rodzina ikon w `~/src/testsAndMisc/python_pkg/app_icons` daje tę ikonę.
Zasada zabrania ręcznych zmian w `assets/icon/` i w plikach `mipmap`.
To polecenie robi ikony od nowa:

```bash
PYTHONPATH=~/src/testsAndMisc python3 -m python_pkg.app_icons \
  generate --app epopeja_karta --android
```

## Pięć poleceń sprawdza jakość kodu

```bash
dart format lib test tool
flutter analyze --fatal-infos
dart run tool/check_l10n.dart
flutter test --coverage
dart run tool/check_coverage.dart
```

Analiza kodu ma zasady z `very_good_analysis` w wersji 10.3.0.
Analiza ma też flagi `strict-casts`, `strict-inference` i `strict-raw-types`.
Analiza z `--fatal-infos` nie daje żadnych uwag.
Ta flaga liczy nawet każdą wskazówkę jako błąd.
Analiza sprawdza też regułę `public_member_api_docs`.
Każdy publiczny element kodu ma więc swój opis.

Repo ma 175 testów.

- Testy sprawdzają modele i `AppState`.
- Testy `AppState` sprawdzają każdą zmianę stanu i cięcie wartości do granic.
- Te testy sprawdzają też, że brak zmiany nie daje zapisu.
- Testy czytają stare i złe pliki zapisu.
- Testy sprawdzają dziennik zmian w obu językach i pełne tabele `Starter`.
- Testy sprawdzają też tworzenie pliku `PDF`.
- Testy `widget` sprawdzają każdy ekran, okno i każdą drogę w kodzie ekranów.
- Osobny test pokazuje kartę na ekranie `320×568`.
- Ten test daje postaci wszystkie pola pełne.
- Ten test sprawdza, że nic nie wychodzi poza ekran.
- Ten test sprawdza też, że karta nie ma `Scrollable`.
- Bez niego nikt nie wie, czy jeden ekran mieści całą kartę.

Testy pokrywają 100% linii kodu.
Skrypt `tool/check_coverage.dart` sprawdza ten próg.
Gdy pokrycie spada poniżej 100%, skrypt zwraca błąd.
Skrypt pokazuje też linie bez testów.

Pokrycie liczy cały kod, bez wyjątków.
Pokrycie liczy też kod w `lib/l10n/generated/**`, tak jak resztę.
Plik `test/l10n_test.dart` pokrywa ten kod.
Ten test sprawdza każdy komunikat w obu językach.
Ten test sprawdza też kod `delegate` i `lookupAppLocalizations`.
Ten test sprawdza też wyjątek dla języka, którego aplikacja nie zna.
Wydanie aplikacji ma w sobie też kod z `flutter gen-l10n`.
Skrypt mógłby ukryć ścieżkę tego kodu przed pokryciem.
Pliki mogłyby też mieć komentarz `// coverage:ignore`.
Ale `flutter gen-l10n` i tak pisze te pliki od nowa.
Obie drogi tylko by ukryły brak testów.

Kod daje do `AppState` źródło losu dla kości i źródło czasu.
Testy rzutów i czasu dają więc zawsze ten sam wynik.

## CI sprawdza każdą zmianę

Plik `.github/workflows/ci.yml` sprawdza każdy `push` i `pull request`.

- `CI` sprawdza, czy pliki tłumaczeń mają nowe zmiany.
- `CI` sprawdza pełne tłumaczenie przez `tool/check_l10n.dart`.
- `CI` sprawdza format kodu.
- `CI` sprawdza analizę z `--fatal-infos`.
- `CI` puszcza testy i sprawdza próg 100% pokrycia.

## Ta mapa pokazuje pliki w repo

```
lib/
  main.dart                 punkt wejścia
  app.dart                  MaterialApp, motyw, lokalizacje
  models/
    character.dart          Character (+ character_enums/_items: enumy, sloty, Usluga, Romans)
    history.dart            Wersja, CharacterRecord, ChangeType
    rulebook.dart           tabele startera: 36 Pochodzeń, 12 Postaw
    format.dart             formatCzas
  state/
    app_state.dart          zapis + historia; app_state_edits/_romance: mutacje
    app_state_results.dart  wyniki rzutów
  pdf/
    character_pdf.dart      jednostronicowa karta A4 (+ _blocks, _tables, _pismo)
  ui/
    character_list_screen.dart  siatka postaci (FitGrid, bez przewijania)
    character_tile.dart
    character_screen.dart   karta na jednym ekranie (+ _fields, _actions)
    dialogs.dart            wybieraki, slot broni; dialogs_postawy/_uslugi/_romanse: arkusze
    labels.dart             enum → zlokalizowana etykieta (w tym tabele)
    describe_change.dart    wpis historii → tekst
    print_sheet.dart        PdfPrinter (wstrzykiwany) + oddanie do druku
    widgets.dart            StatCell, SummaryRow, SectionHeader, dialog
tool/
  check_coverage.dart       próg 100% pokrycia
  check_l10n.dart           kompletność i spójność tłumaczeń
```
