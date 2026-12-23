# Mechanika startera i przykład mapowania notatki

Szczegóły zasad zaszytych w aplikacji. Podsumowanie: [README.md](README.md).

## Zasady startera zaszyte w mechanice

| Zasada | Implementacja |
| --- | --- |
| Punkty Pasji: maks. 6 | `Character.maxPP`, wartość przycinana |
| Wiarygodność: 1–12 | `Character.maxWiarygodnosc`, wartość przycinana |
| Test Wiarygodności | rzut `koszt` × k6; każde **1–2** to −1 Wiarygodności |
| Usługa „stała” | zajmuje punkty na stałe, **bez** testu (brak przycisku) |
| Ekwipunek | dokładnie 4 sloty na przedmioty istotne |
| Broń zajmuje slot | kość obrażeń jest atrybutem slotu, nie osobną listą (s. 19) |
| Pancerz | 1–6 w slocie, niezależnie od kości; o tyle mniejszy rzut na obrażenia (s. 22) |
| Tabela broni | 1k3 pięść … 1k20 broń oblężnicza (s. 24) |
| Broń palna | wynik 1–3 zależnie od stanu broni = brak obrażeń (przypis do tabeli) |
| Tabela pochodzenia | 36 pozycji indeksowanych WG × OCHR, ze startowymi PP (s. 13–15) |
| Tabela postaw | 12 pozycji na k12 (s. 16) |
| Kilka postaw | awans może dać dodatkową Postawę z listy lub uzgodnioną z Wieszczem (s. 25) |
| Poziom | 1–20, `Character.maxPoziom`; karta go tylko zapisuje, awansu nie liczy |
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

