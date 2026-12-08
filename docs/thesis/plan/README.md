# Plan pracy i ściągi

Ten katalog zbiera plan pisania i ściągi: o czym pisać w każdej części pracy, w jakiej kolejności, gdzie są fakty i co trzeba jeszcze zmierzyć. Ściągi zawierają hasła, pytania i odnośniki. Nie ma w nich tekstu pracy, gotowych tytułów rozdziałów ani sformułowań celu. Pracę piszesz w `../chapters/*.md`.

Na czym opiera się plan:

- [`../knowledge-base/struktura-pracy.md`](../knowledge-base/struktura-pracy.md): wymagania SGGW, kolejność elementów, literatura i lista pomiarów;
- reszta [`../knowledge-base/`](../knowledge-base/README.md): historia projektu, technologie, odtwarzanie i koszty;
- [`../knowledge-base/pytania-do-autora.md`](../knowledge-base/pytania-do-autora.md): pytania, na które odpowiedź znasz tylko ty.

## 1. Zanim zaczniesz pisać

Te sprawy zmieniają układ pracy albo harmonogram. Uzgodnij je z promotorem (szczegóły w `struktura-pracy.md` §8):

1. **Termin złożenia:** wynika z semestru, w którym kończysz studia: 31 stycznia albo 30 czerwca ([RS] §34 ust. 1). Przesunąć go może tylko prodziekan ([RS] §34 ust. 2). Od tego zależy harmonogram w sekcji 4.
2. **Układ rozdziałów:** układ z [Z100] §7, w którym przegląd literatury wchodzi do wstępu, czy wzór WII z osobnym przeglądem i „materiałem i metodyką”. Ściągi idą za kolejnością z [DOD] (cel i zakres przed przeglądem literatury), z osobnymi częściami jak we wzorze WII, bo łatwiej połączyć dwie części niż podzielić jedną. We wzorze WII przegląd literatury stoi przed celem i zakresem.
3. **Stopka wydziału** (WII czy WZIM) i **krój pisma** (Times z [Z100] czy Latin Modern z klasy).
4. **Czy kod IaC spełnia wymóg**, że oprogramowanie ma być „głównym elementem pracy” ([DOD]).
5. **Zasady korzystania z GSI** ([Z93] §4 ust. 3).

## 2. Części pracy i ściągi

Kolejność jak w pracy. Objętości to szacunek; razem dają 36–48 stron. [DOD] podaje około 30 stron, inne uczelnie od 25 do 60 (`struktura-pracy.md` §4). Przy krótszej pracy skracaj najpierw przegląd literatury i implementację. Ta tabela jest jedynym miejscem z objętościami; ściągi do niej odsyłają.

| # | Część | Ściąga | Plik w `chapters/` | Strony |
| --- | --- | --- | --- | --- |
| 1 | Wstęp | [01-wstep.md](01-wstep.md) | `wstep.md` | 2–3 |
| 2 | Cel i zakres | [02-cel-i-zakres.md](02-cel-i-zakres.md) | brak (patrz niżej) | 1–2 |
| 3 | Przegląd literatury i istniejących rozwiązań | [03-przeglad-literatury.md](03-przeglad-literatury.md) | brak (patrz niżej) | 6–8 |
| 4 | Założenia metodyczne: wymagania, technologie, metoda weryfikacji | [04-zalozenia-wymagania-technologie.md](04-zalozenia-wymagania-technologie.md) | `technologie.md` | 5–6 |
| 5 | Projekt | [05-projekt.md](05-projekt.md) | `projekt.md` | 6–8 |
| 6 | Implementacja | [06-implementacja.md](06-implementacja.md) | `implementacja.md` | 6–8 |
| 7 | Weryfikacja: odtwarzalność, awarie, kopie, bezpieczeństwo | [07-weryfikacja.md](07-weryfikacja.md) | `odtwarzanie.md` | 5–7 |
| 8 | Weryfikacja: koszty | [08-koszty.md](08-koszty.md) | `koszty.md` | 3–4 |
| 9 | Wnioski | [09-wnioski.md](09-wnioski.md) | `podsumowanie.md` | 2 |
| — | Streszczenia, oświadczenia, wykaz GSI, dodatki, sprawy formalne | [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md) | `main.tex` | — |

Pliki w `chapters/` pochodzą ze starego szkieletu i nie mają miejsca na cel i zakres ani na przegląd literatury. Możesz dodać `chapters/<nazwa>.md` z linią `\include{chapters/<nazwa>}` w `main.tex` (opis w `../README.md`) albo włączyć te części do wstępu, jak w [Z100]. Nazwy plików nie trafiają do PDF-a.

## 3. W jakiej kolejności pisać

Kolejność pisania różni się od kolejności w pracy. Najpierw idą części, do których masz już materiał, a wstęp i streszczenie na końcu, bo opisują całość.

1. **Decyzje z sekcji 1** oraz odpowiedzi na pytania z sekcji „Najpierw” w `pytania-do-autora.md`.
2. **Uruchom pomiary, które wymagają czasu** (`07-weryfikacja.md`, `08-koszty.md`):
   - pomiar mocy przez co najmniej 30 dni;
   - sonda dostępności spoza klastra, kilka tygodni, jeśli robisz pomiar dostępności;
   - zbieranie faktur i cen.
3. **Cel i zakres** (`02`), w wersji roboczej. Wyznacza, co mierzysz i co opisujesz.
4. **Założenia: wymagania i technologie** (`04`). Każde wymaganie dostaje test w `07` albo `08`.
5. **Projekt i implementacja** (`05`, `06`). Baza wiedzy ma do nich najwięcej materiału.
6. **Testy odtworzenia i bezpieczeństwa** (`07`), a potem ich opis.
7. **Przegląd literatury** (`03`). Lektury można czytać równolegle z krokami 3–6.
8. **Koszty** (`08`), kiedy pomiar mocy się skończy.
9. **Wnioski** (`09`), potem **wstęp** (`01`), na końcu **streszczenia** (`10`).
10. **Sprawy formalne** (`10`): GSI, dodatki, JSA, druk.

## 4. Harmonogram

Dwa warianty, zależnie od terminu z sekcji 1. Każdy wariant kończy się zapasem na uwagi promotora i badanie w JSA, które prowadzi promotor ([RA] §4).

### Termin 31.01.2027 (około 7 tygodni)

Plan jest napięty: wymaga pisania kilku części równolegle i ma tylko tydzień zapasu.

| Tydzień | Daty | Co zrobić |
| --- | --- | --- |
| 1 | 08–14.12 | Decyzje z sekcji 1. Odpowiedzi na pytania „Najpierw”. **Start pomiaru mocy** (kończy się około 8.01). Test dryfu na obecnym klastrze, przed odbudową (`07`). Cel i zakres w wersji roboczej |
| 2 | 15–21.12 | Wymagania i technologie (`04`). Test odbudowy z gita, a na odbudowanym klastrze test odtworzenia z Borga (`07`). Faktury i ceny |
| 3 | 22–28.12 | Projekt (`05`) z diagramami. Testy bezpieczeństwa (`07`) |
| 4 | 29.12–04.01 | Implementacja (`06`). Lektury do przeglądu |
| 5 | 05–11.01 | Weryfikacja (`07`). Przegląd literatury (`03`). Koniec pomiaru mocy. Z średniej wyłącz okna testów odbudowy, bo zaniżają albo zawyżają pobór |
| 6 | 12–18.01 | Koszty (`08`). Wnioski, wstęp, streszczenia. **Cała wersja do promotora** |
| 7 | 19–25.01 | Poprawki. JSA. Druk i płyta |
| — | do 31.01 | Złożenie w dziekanacie |

### Termin 30.06.2027 (około 29 tygodni)

| Okres | Co zrobić |
| --- | --- |
| grudzień | Decyzje z sekcji 1. Odpowiedzi na pytania. Start pomiaru mocy i sondy dostępności |
| styczeń | Cel i zakres, wymagania i technologie (`02`, `04`). Lektury |
| luty | Projekt i implementacja (`05`, `06`). Część pracy do promotora do pierwszej oceny |
| marzec | Test dryfu przed odbudową, potem test odbudowy z gita, na odbudowanym klastrze odtworzenie z Borga, na końcu testy bezpieczeństwa. Weryfikacja (`07`) |
| kwiecień | Przegląd literatury (`03`). Koszty (`08`) |
| maj | Wnioski, wstęp, streszczenia. **Cała wersja do promotora** do połowy maja |
| czerwiec | Poprawki do około 15.06. JSA. Druk. Złożenie do 30.06 |

## 5. Zasady wspólne dla wszystkich części

- Każdy wybór technologii ma uzasadnienie i porównanie z alternatywami. Powszechnych narzędzi nie opisuje się jak w dokumentacji.
- Każde wymaganie ma test, a każdy wynik ma interpretację.
- W pracy musi być jasne, co zrobiłeś sam, a co jest cudzym narzędziem albo kodem.
- Rysunki i listingi to najwyżej około 25% pracy. Pełny kod trafia do załącznika.
- Rozdział nie ma tylko jednego podrozdziału. Czwartego poziomu nagłówków (`####`) lepiej unikać.
- Treści, które powstały z pomocą GSI, oznacza się według [PO9] (`struktura-pracy.md` §7).
