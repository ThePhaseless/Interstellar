# Przewodnik: main.tex (streszczenia i elementy formalne)

Rola: nie rozdział, tylko strony formalne w [`../main.tex`](../main.tex): streszczenie PL i EN ze słowami kluczowymi, dane strony tytułowej, oświadczenia, zgoda na udostępnienie, wykaz narzędzi GSI, oddanie (JSA, dziekanat). Piszesz na końcu, po `podsumowanie.md` ([minimum.md](minimum.md), ostatnia sekcja; [README.md](README.md), sekcja 0, tydzień 6).
Budżet: dwa streszczenia po najwyżej 1000 znaków (około 5 zdań, ~130 słów każde), razem ~260 słów, poza ~7900 słowami rozdziałów (budżety po decyzjach autora z 2026-12-11, [README.md](README.md), sekcja 0: wstęp 1450, technologie 1400, projekt 1000, implementacja 1400, odtwarzanie 1500, koszty 600, podsumowanie 550; [minimum.md](minimum.md) podaje jeszcze ~6900); reszta to dane i czynności, 0 słów tekstu.
Zastępuje w wersji minimum: [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md) tematy 1–4 i 7 (w skrócie); tematy 5–6 (bibliografia od strony formalnej, dodatki) i 8 zostają tam jako dodatki.

Oznaczenia: [wniosek] to rozumowanie bazy wiedzy albo ściągi, nie fakt; [nieznane] znaczy, że źródła tego nie mówią. Skróty aktów ([Z100], [Z93], [PO9], [RS], [RA], [WII]) z adresami: [struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 1. Numery wierszy `main.tex` i `SGGW-thesis.cls` sprawdzone 2026-12-11 na [`816203b`](https://github.com/ThePhaseless/Interstellar/commit/816203b).

## Część 1: streszczenie po polsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść streszczenia PL

- Długość: 5 zdań, ~130 słów (limit to znaki, nie słowa)
- Co powiedzieć, zdanie po zdaniu:
  1. problem: konfiguracja domowego serwera nie do odtworzenia + usługi w chmurze; te same hasła co problem we wstępie, część 2, akapit 1 ([wstep.md](wstep.md))
  2. cel: cel główny z wstępu, skrócony, bez nowych słów; oba człony tematu: IaC i częściowa repatriacja; z celów szczegółowych najwyżej hasła: odtwarzalność od zera, prywatność, koszt ≤ 2 × subskrypcje (decyzje autora 2026-12-11, [wstep.md](wstep.md), pytania 5–7)
  3. co powstało i jak: warstwy od hosta do aplikacji, opis w repo, wdrażanie z gita (GitOps); bez listy narzędzi, najwyżej 2–3 nazwy
  4. jak sprawdzono + wynik liczbowy: test odbudowy (wariant S1/S2, RTO zmierzone, kroki ręczne; [07-weryfikacja.md](07-weryfikacja.md), temat 3), inwentarz przepływu danych (tamże, temat 1), dryf (`terraform plan`, Argo CD `Synced`), dostępność z Mimira, awarie z historii, koszt wobec kryterium; jedna–dwie liczby (np. RTO, koszt miesięczny wobec koszyka) z [`../chapters/odtwarzanie.md`](../chapters/odtwarzanie.md) ([odtwarzanie.md](odtwarzanie.md)) i [`../chapters/koszty.md`](../chapters/koszty.md) ([koszty.md](koszty.md))
  5. wniosek: odpowiedź na cel z [`../chapters/podsumowanie.md`](../chapters/podsumowanie.md), część 1, akapit 1 ([podsumowanie.md](podsumowanie.md)), w tym czy kryterium kosztu spełnione
- Fakty:
  - miejsce: strona 5 pracy, streszczenie + tytuł + słowa kluczowe PL i EN; strona 6 pusta ([Z100] zał. 1 pkt 1 ppkt 1 lit. a, za [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 1 pkt 1)
  - limit: „Streszczenie pracy – do 1000 znaków”, każde streszczenie osobno ([Z100] zał. 2, tamże pkt 2)
  - wpisujesz w drugi argument `\abstractpage`: [`../main.tex`](../main.tex) wiersz 70, dziś `TODO: streszczenie po polsku.`
  - `\abstractpage` przyjmuje 6 argumentów: tytuł PL, streszczenie PL, słowa PL, tytuł EN, summary EN, keywords EN ([`../SGGW-thesis.cls`](../SGGW-thesis.cls), wiersze 446–477)
  - wyniki liczbowe: dziś [nieznane], powstają w `odtwarzanie.md` i `koszty.md` (pomiary z [struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 6; stan 2026-12-08: zrobiony tylko pomiar mocy); RTO dopiero po teście odbudowy, wariant i okno przestoju wybiera autor ([07-weryfikacja.md](07-weryfikacja.md), „Od ciebie”, pytanie 2); kryterium zaliczenia inwentarza prywatności [nieznane] ([wstep.md](wstep.md), pytanie 6); koszyk subskrypcji z cenami [nieznane] (tamże, pytanie 1)
- Nie pisz: przed rozdziałami wyników i wniosków; samego opisu projektu bez wyniku i wniosku; liczby RTO przed testem odbudowy ani obietnicy odtwarzalności „od zera”, jeśli test się nie odbył albo nie doszedł do końca ([README.md](README.md), sekcja 0); niczego, czego nie ma w pracy; zdań przepisanych ze wstępu albo wniosków słowo w słowo (ta sama treść, inne zdania); wersji narzędzi; poleceń LaTeX-a i `~` wliczonych w znaki bez sprawdzenia
- Decyzja: czy 1000 znaków ze spacjami — [nieznane] w [Z100] i wzorze [WII]; [wniosek] liczenie ze spacjami spełnia limit w obu odczytaniach (tamże, temat 1 pkt 3); policz na czystym tekście (np. `wc -m`)

### Akapit 2: słowa kluczowe PL

- Długość: lista, najwyżej 6 pozycji
- Co powiedzieć: hasła z tytułu, metody, wyniku; każde występuje w treści pracy
- Fakty:
  - limit „Słowa kluczowe – do 6” ([Z100] zał. 2, za [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 1 pkt 2)
  - [`../main.tex`](../main.tex) wiersz 71: dziś 6 pozycji wpisanych przy zakładaniu szablonu, nie twój wybór (tamże, temat 1 pkt 5)
  - [Z100] i wzór [WII] nic nie mówią o doborze ani powtarzaniu słów z tytułu (tamże, pkt 8)
- Nie pisz: więcej niż 6; haseł, których praca nie omawia

## Część 2: summary po angielsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść summary EN

- Długość: 5 zdań, ~130 słów
- Co powiedzieć: ta sama treść i kolejność co streszczenie PL (problem → cel → co powstało → weryfikacja i liczby → wniosek); nic więcej, nic mniej
- Fakty:
  - limit „Summary – 1000 characters max”, „Keywords – 6 max” ([Z100] zał. 2, za [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 1 pkt 2)
  - wpisujesz w [`../main.tex`](../main.tex) wiersz 73, dziś `TODO: abstract in English.`; słowa EN w wierszu 74
  - klasa włącza angielskie dzielenie wyrazów dla summary i keywords (`\selecthyphenation{english}`, [`../SGGW-thesis.cls`](../SGGW-thesis.cls), wiersze 467 i 469)
- Nie pisz: tłumaczenia przez narzędzie GSI bez oznaczenia — tekst autora przetworzony przez GSI dostaje odnośnik „Fragment powstał przy wykorzystaniu…” ([PO9] §3; [ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), sekcja 3, wiersz „Korekta językowa tekstu autora”); słów kluczowych EN innych niż odpowiedniki PL
- Decyzja: czy summary piszesz sam, czy z pomocą narzędzia (wtedy oznaczenie i pozycja w wykazie GSI, część 5)

### Akapit 2: tytuły na stronie streszczeń

- Długość: 0 zdań (kontrola)
- Co powiedzieć: tytuł PL i EN na stronie 5 = tytuł ze strony tytułowej
- Fakty: wiersze 69 i 72 to kopia `\title` i `\Etitle` z wierszy 12–13 bez łamań `\\` ([`../main.tex`](../main.tex)); temat zatwierdzony, nie zmienia się ([02-cel-i-zakres.md](02-cel-i-zakres.md), za [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 2 pkt 1)
- Nie pisz: zmian tytułu tylko w jednym z dwóch miejsc

### Akapit 3: rozmiar pisma streszczeń

- Długość: 0 zdań (decyzja promotora)
- Fakty: klasa ładuje `report` z `12pt` ([`../SGGW-thesis.cls`](../SGGW-thesis.cls), wiersz 194), `\abstractpage` nie zmienia rozmiaru (wiersze 446–477), wzór [Z100] zał. 2 podaje 10 pt dla treści streszczenia [wniosek z kodu klasy, PDF-u nie zbudowano] ([10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 1 pkt 6)
- Decyzja: 12 pt z klasy czy 10 pt ze wzoru — pytanie 3 niżej

## Część 3: strona tytułowa (0 słów, dane)

### Element 1: dane w main.tex

- Co powiedzieć: uzupełnić `TODO`, sprawdzić jednostkę
- Fakty ([`../main.tex`](../main.tex)):
  - wiersz 4 `\INZYNIERSKAtrue`
  - wiersze 9–10: `%\WIItrue` zakomentowane, `\WZIMtrue` włączone; WZIM nie istnieje, informatykę prowadzi WII ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 1)
  - wiersz 16 `\album{000000}` z `TODO`
  - wiersz 19 `\promotor{Artura Krupy}` z `TODO`: tytuł naukowy w dopełniaczu
  - wiersz 20 `\pworkplace{Instytut Informatyki Technicznej\\Katedra Sztucznej Inteligencji}`; zgodność z jednostką promotora [nieznane]
  - krój: `lmodern` (wiersz 199 klasy) nadpisuje `mathptmx` (wiersz 198), a [Z100] chce Times New Roman 12 pt ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 8 pkt 3)
- Nie pisz: danych osobowych w plikach roboczych publicznego repo poza tym, co już jest w `main.tex` ([Z93] §3 ust. 2; [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 4 pkt 5)
- Decyzja: `\WIItrue` czy `\WZIMtrue`; Times czy Latin Modern — promotor (pytanie 3)

### Element 2: układ stron i wstęp na stronie nieparzystej

- Fakty: strony 1–6: tytułowa, pusta, oświadczenia, pusta, streszczenia, pusta; spis treści od s. 7; wstęp na stronie nieparzystej (wzór [WII]); `main.tex` nie wywołuje `\startchapterfromoddpage` (`SGGW-thesis.cls`, wiersz 234) po spisie treści ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcje 2 i 9)
- Nie pisz: oceny „na oko” — sprawdzić w zbudowanym PDF-ie

## Część 4: oświadczenia i zgoda na udostępnienie (0 słów, kontrola i podpisy)

### Element 1: oświadczenia promotora i autora

- Fakty: `\statementpage` ([`../main.tex`](../main.tex) wiersz 67) składa oba oświadczenia tymi samymi zdaniami co wzór [Z100] zał. 2 ([`../SGGW-thesis.cls`](../SGGW-thesis.cls), wiersze 396–445; porównanie w [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 3 pkt 2); oświadczenie autora obejmuje identyczność wydruku z wersją elektroniczną; osobnego oświadczenia o GSI w aktach SGGW i wzorze [WII] nie znaleziono ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), sekcja 2.1, „Oświadczenie”)
- Nie pisz: własnego zdania o GSI w oświadczeniu — ujawnienie idzie przez wstęp, oznaczenia i wykaz (część 5)

### Element 2: zgoda na udostępnienie

- Fakty: `\beforelastpage` (wiersz 93) = zgoda od razu; `\beforelastpage[rok]` = wariant „po roku” ([`../SGGW-thesis.cls`](../SGGW-thesis.cls), wiersze 478–498); wariant „po roku” wzór [Z100] wiąże z klauzulą tajności interesariuszy zewnętrznych ([10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 3 pkt 4)
- Decyzja: od razu czy „po roku” (pytanie 5)

## Część 5: GSI od strony formalnej (0 słów tekstu, wykaz i oznaczenia)

### Element 1: opis użycia we wstępie

- Fakty: obowiązkowy, jeśli GSI pomagało w planie, wnioskowaniu albo analizie ([PO9] §5); treść tego akapitu: [wstep.md](wstep.md), część 1, akapit 4
- Nie pisz: tutaj — tylko sprawdzić, że akapit jest

### Element 2: wykaz „Narzędzia generatywnej sztucznej inteligencji”

- Co powiedzieć: osobna część zestawienia literatury, po bibliografii; pozycja = producent lub dostawca, nazwa narzędzia, wersja ([PO9] §6)
- Fakty:
  - [`../main.tex`](../main.tex) wiersze 22–23: `multibib` + `\newcites{gsi}{Narzędzia generatywnej sztucznej inteligencji}`, nazwa zgodna z [PO9] §6
  - wiersze 88–91: `\bibliographystylegsi` i `\bibliographygsi` zakomentowane; odkomentować po pierwszym `\citegsi{…}`; pozycje GSI w [`../bibliography.bib`](../bibliography.bib)
  - `mise run thesis` uruchamia tylko `bibtex main` ([`../../.mise.toml`](../../.mise.toml), wiersz 20); bez ręcznego `bibtex gsi` wykaz pusty ([`../README.md`](../README.md), wiersz 43)
  - dane do pozycji (dostawca, produkt, model, daty): lokalne transkrypcje Claude Code ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), akapit pod macierzą w sekcji 3) [wniosek]; transkrypcje znikają po 30 dniach domyślnie (tamże, sekcja 4) — zapisać przed oddaniem
- Nie pisz: wersji z pamięci — tylko z transkrypcji albo od autora [pytanie do autora, pytanie 4]

### Element 3: oznaczenia fragmentów i obiektów

- Fakty: fragment bez zmian → cudzysłów/wyróżnienie + przypis (dostawca, narzędzie, wersja, model niestandardowy, data dzienna) ([PO9] §2); fragment przetworzony → odnośnik na końcu akapitu „Fragment powstał przy wykorzystaniu…” ([PO9] §3); obiekty (tabele, rysunki) → podpis z narzędziem ([Z93] §4 ust. 4); bez oznaczenia treść nie jest uznana za treść autora ([Z93] §5 ust. 1)
- Decyzja: zasady i forma oznaczeń, czy listingi kodu współtworzonego z agentami wymagają oznaczenia — promotor ([Z93] §4 ust. 3, [PO9] §7) (pytanie 4)

## Część 6: oddanie (0 słów, czynności)

### Element 1: JSA

- Fakty: student przekazuje pracę promotorowi; wersja elektroniczna = jeden plik DOC/DOCX, RTF, PDF, TXT albo ODT, do 20 MB; promotor pisemnie potwierdza przyjęcie; wynik do 24 h; promotor drukuje i podpisuje „Raport ogólny” ([RA] §4 ust. 1–3 i 6–8, za [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 7 pkt 4); promotor może użyć detektora GSI w JSA ([Z93] §4 ust. 5)
- Nie pisz: rozmiaru PDF-u jako pewnika — `main.pdf` jeszcze nie zbudowany z rysunkami [nieznane]; sprawdzić po pierwszym pełnym buildzie

### Element 2: dziekanat i termin

- Fakty:
  - termin 31 stycznia przy studiach kończących się semestrem zimowym; przedłużenie do 6 miesięcy przez prodziekana na wniosek zaopiniowany przez promotora ([RS] §34 ust. 1–2)
  - [WII] (strona sprawdzona 2026-12-08): dwa egzemplarze drukowane dwustronnie, oprawa trwała (klejone albo listwa zaciskowa, okładka ≥ 300 g/m²); przy każdym płyta CD z PDF-em ≤ 20 MB, opisana, w papierowym opakowaniu na wewnętrznej stronie okładki; raport JSA podpisany przez promotora; wniosek o dopuszczenie do egzaminu; oświadczenie o przetwarzaniu danych z eHMS ([10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 7 pkt 5)
  - „Dokumenty przed egzaminem” i formularz wyboru recenzenta: czy dotyczą pracy inżynierskiej [nieznane] (tamże, pkt 6)

## Kolejność kroków przed oddaniem

1. Uzgodnić z promotorem: zasady GSI i formę oznaczeń, flagę wydziału, krój i rozmiar streszczeń, liczenie 1000 znaków (pytania 3–4).
2. Uzupełnić `main.tex` wiersze 9–10 (flaga), 16, 19, 20; brak `TODO`.
3. Skończyć rozdziały, w tym `podsumowanie.md` i akapit GSI we wstępie.
4. Napisać streszczenie PL (wiersz 70), policzyć znaki; potem summary EN (wiersz 73); słowa kluczowe (wiersze 71, 74).
5. Oznaczenia GSI w tekście; pozycje GSI w `bibliography.bib`; odkomentować wiersze 90–91; `bibtex gsi` ręcznie.
6. Zbudować PDF: wstęp na stronie nieparzystej, wykaz GSI i bibliografia obecne, rozmiar ≤ 20 MB.
7. Jeden plik do promotora do JSA; pisemne potwierdzenie przyjęcia; raport podpisany.
8. Wybrać wariant zgody na udostępnienie; wydruk dwóch egzemplarzy, podpisy pod oświadczeniami i zgodą.
9. Płyty CD z tym samym PDF-em co wydruk, opisane; wniosek o dopuszczenie, oświadczenie z eHMS.
10. Złożyć w dziekanacie do 31.01.2027 albo wniosek o przedłużenie ([RS] §34 ust. 2).

## Pytania do autora

1. Numer albumu i tytuł naukowy promotora w dopełniaczu (`main.tex` wiersze 16 i 19); czy „Instytut Informatyki Technicznej, Katedra Sztucznej Inteligencji” to jednostka promotora (wiersz 20)?
2. Czy studia kończą się semestrem zimowym (termin 31.01.2027, [RS] §34 ust. 1)?
3. Do promotora: stopka WII czy WZIM; Times New Roman czy Latin Modern; streszczenie 10 pt jak we wzorze czy 12 pt z klasy; czy 1000 znaków ze spacjami?
4. Do promotora: zasady GSI i forma oznaczeń ([Z93] §4 ust. 3, [PO9] §7); czy listingi kodu współtworzonego z agentami oznaczać. Do ciebie: których narzędzi GSI użyłeś przy pracy pisemnej (dostawca, narzędzie, wersja, model, daty) — do wykazu.
5. Zgoda na udostępnienie: od razu czy „po roku”?
6. Uwaga do [README.md](README.md), sekcja 0 („bez zmian w `main.tex`”): [wniosek] dotyczy nowych `\include`; uzupełnienie `TODO`, streszczeń i odkomentowanie wykazu GSI to zmiany w `main.tex`, które minimum i tak wymaga — potwierdź.
