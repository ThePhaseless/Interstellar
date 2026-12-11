# Przewodnik: main.tex (streszczenia i elementy formalne)

Rola: strony formalne w [`../main.tex`](../main.tex): streszczenie PL i EN ze słowami kluczowymi, strona tytułowa, oświadczenia, zgoda na udostępnienie, wykaz GSI, oddanie. Piszesz na końcu, po `podsumowanie.md` ([README.md](README.md), sekcja 0, tydzień 6).
Budżet: dwa streszczenia po ≤ 1000 znaków (~5 zdań, ~130 słów), razem ~260 słów, poza słowami rozdziałów; reszta to dane i czynności, 0 słów.
Zastępuje w minimum: [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md) tematy 1–4 i 7; tematy 5, 6 i 8 zostają tam jako dodatki.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [wniosek] to rozumowanie, nie fakt; [nieznane] — źródła milczą. Skróty aktów ([Z100], [Z93], [PO9], [RS], [RA], [WII]): [struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 1.

## Część 1: streszczenie po polsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść streszczenia PL (5 zdań, ~130 słów)
- Powiedz: problem (jak we wstępie) → cel główny skrócony: IaC + częściowa repatriacja; hasła: odtwarzalność od zera, prywatność, koszt ≤ 2 × subskrypcje ([wstep.md](wstep.md), pytania 5–7) → co powstało: warstwy, repo, GitOps, najwyżej 2–3 nazwy → weryfikacja + 1–2 liczby (RTO, koszt wobec koszyka) → wniosek z [podsumowanie.md](podsumowanie.md), czy kryterium kosztu spełnione.
- Fakty: wpisujesz w [`../main.tex`](../main.tex) wiersz 70 (dziś `TODO`); limit liczy każde streszczenie osobno ([Z100] zał. 2); liczby dziś [nieznane] — powstają w [odtwarzanie.md](odtwarzanie.md) i [koszty.md](koszty.md).
- Nie pisz: liczby RTO ani obietnicy „od zera”, jeśli test odbudowy się nie odbył ([README.md](README.md), sekcja 0); zdań przepisanych ze wstępu albo wniosków.
- Decyzja: czy 1000 znaków ze spacjami [nieznane]; [wniosek] licz ze spacjami na czystym tekście (`wc -m`) — pytanie 3.

### Akapit 2: słowa kluczowe PL (lista, ≤ 6)
- Powiedz: hasła z tytułu, metody, wyniku; każde obecne w pracy.
- Fakty: wiersz 71; dziś 6 pozycji z szablonu, nie twój wybór.

## Część 2: summary po angielsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść summary EN (5 zdań, ~130 słów)
- Powiedz: ta sama treść i kolejność co PL.
- Fakty: wiersz 73 (summary), 74 (keywords, odpowiedniki PL).
- Nie pisz: tłumaczenia przez GSI bez odnośnika „Fragment powstał przy wykorzystaniu…” ([PO9] §3).
- Decyzja: piszesz sam czy z narzędziem (wtedy oznaczenie i pozycja w wykazie GSI).

### Akapit 2: tytuły i rozmiar pisma (0 zdań, kontrola)
- Fakty: wiersze 69 i 72 = kopia `\title`/`\Etitle` z wierszy 12–13; klasa daje 12 pt, wzór [Z100] 10 pt [wniosek z kodu klasy].
- Nie pisz: zmiany tytułu tylko w jednym miejscu.
- Decyzja: 12 czy 10 pt — pytanie 3.

## Część 3: strona tytułowa (0 słów, dane)
- Fakty: [`../main.tex`](../main.tex) wiersz 16 album, 19 tytuł promotora w dopełniaczu, 20 jednostka (zgodność [nieznane]); wiersze 9–10 włączają `\WZIMtrue`, a informatykę prowadzi WII; krój Latin Modern zamiast Times 12 pt z [Z100].
- Sprawdź w PDF-ie: wstęp na stronie nieparzystej ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 9).
- Nie pisz: danych osobowych w plikach roboczych publicznego repo ([Z93] §3 ust. 2).
- Decyzja: WII czy WZIM; Times czy Latin Modern — pytanie 3.

## Część 4: oświadczenia i zgoda (0 słów, podpisy)
- Fakty: `\statementpage` składa oba oświadczenia jak wzór [Z100]; osobnego oświadczenia o GSI nie ma ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), sekcja 2.1); `\beforelastpage` (wiersz 93) = zgoda od razu, `[rok]` = „po roku”.
- Nie pisz: zdania o GSI w oświadczeniu.
- Decyzja: od razu czy „po roku” — pytanie 5.

## Część 5: GSI formalnie (0 słów, wykaz i oznaczenia)
- Fakty: opis użycia we wstępie obowiązkowy ([PO9] §5; [wstep.md](wstep.md), część 1, akapit 4); wykaz: dostawca, narzędzie, wersja ([PO9] §6); wiersze 90–91 odkomentować po pierwszym `\citegsi`, `bibtex gsi` ręcznie ([`../README.md`](../README.md)); dane z transkrypcji Claude Code, znikają po 30 dniach [wniosek].
- Nie pisz: wersji narzędzi z pamięci.
- Decyzja: forma oznaczeń, listingi kodu z agentami — promotor ([Z93] §4 ust. 3, [PO9] §7), pytanie 4.

## Część 6: oddanie (0 słów, czynności)
- Fakty: JSA — jeden plik ≤ 20 MB, promotor potwierdza i podpisuje raport ([RA] §4); [WII]: dwa egzemplarze, oprawa, płyta CD z PDF-em, wniosek, oświadczenie z eHMS; termin 31.01, przedłużenie do 6 miesięcy ([RS] §34).
- Nie pisz: rozmiaru PDF-u jako pewnika [nieznane] do pierwszego pełnego buildu.

## Kolejność przed oddaniem
1. Z promotorem: GSI, flaga wydziału, krój i rozmiar, liczenie znaków.
2. `main.tex` wiersze 9–10, 16, 19, 20 bez `TODO`.
3. Rozdziały, wnioski, akapit GSI we wstępie.
4. Streszczenie PL (70), summary EN (73), słowa (71, 74); policz znaki.
5. Oznaczenia i wykaz GSI (wiersze 90–91, `bibtex gsi`).
6. Build: strona nieparzysta, wykazy, ≤ 20 MB; JSA.
7. Zgoda, wydruk, podpisy, płyty, dziekanat do 31.01.2027.

## Pytania do autora
1. Numer albumu, tytuł promotora w dopełniaczu, jednostka promotora (wiersze 16, 19, 20)?
2. Studia kończą się semestrem zimowym (termin 31.01.2027)?
3. Do promotora: WII czy WZIM; Times czy Latin Modern; 10 czy 12 pt; 1000 znaków ze spacjami?
4. Do promotora: zasady i forma oznaczeń GSI, listingi kodu. Do ciebie: narzędzia GSI przy pracy (dostawca, wersja, model, daty).
5. Zgoda na udostępnienie: od razu czy „po roku”?
6. [README.md](README.md), sekcja 0 mówi „bez zmian w `main.tex`”; [wniosek] chodzi o nowe `\include`, a `TODO`, streszczenia i wykaz GSI to zmiany konieczne — potwierdź.
