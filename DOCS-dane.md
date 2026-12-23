# Aplikacja trzyma dane w jednym pliku

Plik z danymi ma wersję `2`.
Aplikacja czyta też starsze pliki bez zmian.
W starszych plikach pole `ekwipunek` trzyma listę napisów.
Pierwsze pliki nie mają też pól `pochodzenieId`, `postawaId` i `lastCharacterId`.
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
W przeglądarce aplikacja trzyma ten sam tekst w `localStorage`.

Aplikacja celowo bierze katalog `support`, a nie `documents`.
Plik trzyma prywatny stan aplikacji.
Ty nie otwierasz tego pliku sam.
Katalog `documents` na `Linux` wymaga też, by system miał pakiet `xdg-user-dirs`.
Bez niego start aplikacji kończy się błędem `MissingPlatformDirectoryException`.

Aplikacja celowo pisze i czyta plik od razu, bez `async`.
Plik ma mały rozmiar.
Prawdziwe `async` `I/O` nie kończy pracy w strefie `fake-async` w `testWidgets`.
Wtedy testy nie mogłyby sprawdzić ekranów aplikacji.
