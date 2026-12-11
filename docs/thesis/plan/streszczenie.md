# Przewodnik: main.tex (streszczenia, bibliografia i elementy formalne)

Rola: strony formalne w [`../main.tex`](../main.tex) i [`../bibliography.bib`](../bibliography.bib): streszczenia PL i EN ze słowami kluczowymi, bibliografia, strona tytułowa, oświadczenia, zgoda, wykaz GSI, oddanie. Streszczenia piszesz na końcu, po `podsumowanie.md` (tydzień 6). Materiał: [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md) tematy 1–5, 7; tematy 6 i 8 to dodatki. Skróty aktów ([Z100], [Z93], [PO9], [RS], [RA], [WII]): [struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 1.
Budżet: dwa streszczenia po ≤ 1000 znaków (~5 zdań, ~130 słów), razem ~260 słów, poza słowami rozdziałów; reszta to dane i czynności.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

## Część 1: streszczenie po polsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść streszczenia PL (5 zdań, ~130 słów)
- Powiedz: problem jak we wstępie → cel główny skrócony: IaC + częściowa repatriacja; odtwarzalność od zera, prywatność, koszt ≤ 2 × subskrypcje → co powstało: warstwy, repo, GitOps, najwyżej 2–3 nazwy → weryfikacja z 1–2 liczbami (RTO, r z kosztów) → wniosek z `podsumowanie.md`.
- Fakty: wiersz 70 (dziś `TODO`); limit dla każdego streszczenia osobno ([Z100] zał. 2); liczby powstają w [odtwarzanie.md](odtwarzanie.md) i [koszty.md](koszty.md).
- Nie pisz: liczb przed pomiarem; zdań przepisanych ze wstępu albo wniosków.
- Decyzja: 1000 znaków ze spacjami czy bez (pytanie 3); do tego czasu licz ze spacjami (`wc -m`) [wniosek].

### Akapit 2: słowa kluczowe PL (lista, ≤ 6)
- Powiedz: hasła z tytułu, metody, wyniku; każde obecne w pracy.
- Fakty: wiersz 71; dziś 6 pozycji z szablonu, nie twój wybór.

## Część 2: summary po angielsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść summary EN (5 zdań, ~130 słów)
- Powiedz: ta sama treść i kolejność co PL.
- Fakty: wiersz 73 (summary), 74 (keywords, odpowiedniki PL); tytuły w wierszach 69 i 72 = kopia `\title` i `\Etitle` z wierszy 12–13.
- Nie pisz: tłumaczenia przez GSI bez oznaczenia ([PO9] §3); zmiany tytułu tylko w jednym miejscu.

## Część 3: bibliografia (0 słów, czynności)

- Fakty: wpisy BibTeX dla kluczy, które cytujesz, kopiujesz z [literatura.md](literatura.md), „Wpisy BibTeX”, z datą dostępu 2026.12.11; pięć martwych kluczy usuwasz według „Do usunięcia z bibliography.bib”; `mise` nie ma wpisu (luka 6); dziś `bibliography.bib` ma same kursy i dokumentację.
- Nie pisz: klucza, którego nie przeczytałeś; wpisu bez daty dostępu przy stronie WWW.
- Decyzja: brzmienie 3-2-1 i Gröber 2024 (luki 1 i 4 w `literatura.md`).

## Część 4: strona tytułowa i oświadczenia (0 słów, dane)

- Fakty: wiersz 16 album, 19 tytuł promotora w dopełniaczu, 20 jednostka; wiersze 9–10 włączają `\WZIMtrue`, a informatykę prowadzi WII; krój Latin Modern zamiast Times z [Z100]; `\statementpage` składa oba oświadczenia jak wzór [Z100]; `\beforelastpage` (wiersz 93) = zgoda od razu, `[rok]` = „po roku”.
- Sprawdź w PDF-ie: wstęp na stronie nieparzystej ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 9).
- Nie pisz: danych osobowych w plikach roboczych publicznego repo ([Z93] §3 ust. 2); zdania o GSI w oświadczeniu.
- Decyzja: WII czy WZIM, krój i rozmiar (pytanie 3); zgoda od razu czy „po roku” (pytanie 5).

## Część 5: GSI formalnie (0 słów, wykaz i oznaczenia)

- Fakty: opis użycia we wstępie ([wstep.md](wstep.md), część 1, akapit 4); wykaz: dostawca, narzędzie, wersja ([PO9] §6); wiersze 90–91 odkomentować po pierwszym `\citegsi`, `bibtex gsi` ręcznie ([`../README.md`](../README.md)); dane z transkrypcji Claude Code znikają po 30 dniach [wniosek], zapisz je teraz.
- Nie pisz: wersji narzędzi z pamięci.
- Decyzja: forma oznaczeń, także kodu z agentami AI ([implementacja.md](implementacja.md), pytanie 3) (pytanie 4).

## Część 6: oddanie (0 słów, czynności)

- Fakty: JSA: jeden plik ≤ 20 MB, promotor potwierdza raport ([RA] §4); [WII]: dwa egzemplarze, oprawa, płyta CD z PDF-em, wniosek, oświadczenie z eHMS; termin 31.01.2027, przedłużenie do 6 miesięcy ([RS] §34).
- Nie pisz: rozmiaru PDF-u jako pewnika przed pierwszym pełnym buildem.

## Pytania do autora

1. Jaki jest numer albumu, tytuł promotora w dopełniaczu i jednostka promotora (wiersze 16, 19, 20 w `main.tex`)?
2. Czy studia kończą się semestrem zimowym, czyli termin to 31.01.2027?
3. Do promotora: WII czy WZIM, Times czy Latin Modern, 10 czy 12 pt w streszczeniu, 1000 znaków ze spacjami czy bez?
4. Do promotora: jakie zasady i forma oznaczeń GSI (tekst i kod)? Od ciebie: narzędzia GSI przy pracy (dostawca, wersja, model, daty).
5. Zgoda na udostępnienie pracy: od razu czy „po roku”?
6. Decyzja „bez zmian w `main.tex`” z 2026-12-11: czytam ją jako zakaz nowych `\include` i zmian układu, a uzupełnienie `TODO`, streszczeń, flagi wydziału i wykazu GSI jako konieczne. Czy tak?
