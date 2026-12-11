# Ściąga: Streszczenia i elementy formalne (elementy 1–7 i 14–18 w [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2])

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [streszczenie.md](../streszczenie.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): strona tytułowa, oświadczenia, streszczenia PL i EN ze słowami kluczowymi, wykaz narzędzi GSI i oznaczenia, bibliografia od strony formalnej, dodatki, oddanie pracy (JSA, dziekanat, terminy).
- Granice z innymi częściami:
  - treść streszczenia to skrót całej pracy: problem i cel z [plan/02](02-cel-i-zakres.md), wyniki z [plan/07](07-weryfikacja.md) i [plan/08](08-koszty.md), wnioski z [plan/09](09-wnioski.md); tu tylko wymagania i lista tego, co ma objąć;
  - opis użycia GSI przy planie i analizie trafia do wstępu: [plan/01](01-wstep.md) temat 6; ślady GSI w kodzie repo i tabela wkładu: [plan/06](06-implementacja.md) temat 6;
  - dobór i liczba pozycji bibliografii, źródła niesprawdzone: [plan/03](03-przeglad-literatury.md);
  - harmonogram: [plan/README.md](../README.md) §4.
- Gdzie to jest w szablonie: strona tytułowa, oświadczenia, streszczenia i zgoda na udostępnienie są w [`main.tex`](../../main.tex), nie w [`chapters/`](../../chapters) [plik [`docs/thesis/README.md`](../../README.md)]; teksty stron daje klasa [`SGGW-thesis.cls`](../../SGGW-thesis.cls).
- Źródła sprawdzone 2026-12-08 w pełnym tekście: [Z100] z zał. 1–2, [Z93], [PO9], [RS] rozdz. XI–XII, [RA], strona [WII] i wzór pracy inżynierskiej WII w DOCX. Adresy w [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §1].
- Stan repo: `main` na [`cf37e429`](https://github.com/ThePhaseless/Interstellar/commit/cf37e429) (2026-12-08); numery wierszy `main.tex` i `SGGW-thesis.cls` z tego commitu.
- Oznaczenia: [plik] sprawdzone w repo; [wniosek] to rozumowanie; [nieznane] to coś, czego źródła nie mówią.

Ta ściąga nie zawiera streszczenia, słów kluczowych ani tytułów. Jest w niej tylko to, co te elementy mają spełniać.

## Temat 1 — hasła: streszczenie, summary, słowa kluczowe, limity

Punkty do napisania:

1. Miejsce: strona 5 pracy zawiera streszczenie, tytuł pracy i słowa kluczowe po polsku oraz streszczenie, tytuł i słowa kluczowe po angielsku; strona 6 zostaje pusta [Z100] zał. 1 pkt 1 ppkt 1 lit. a.
2. Limity i kroje z wzoru strony 5 [Z100] zał. 2 (ten sam tekst we wzorze DOCX [WII]):
   - po polsku: „Streszczenie” (12 bold), „Tytuł pracy” (12 bold), „Streszczenie pracy – do 1000 znaków (10)”, „Słowa kluczowe – do 6 (12)”;
   - po angielsku: „Summary” (12 bold), „Title” (12 bold), „Summary – 1000 characters max (10)”, „Keywords – 6 max (12)”;
   - limit dotyczy każdego streszczenia osobno, a słów kluczowych jest do 6 w każdym języku.
3. Czy 1000 znaków liczy się ze spacjami: ani [Z100] zał. 2, ani wzór DOCX [WII] tego nie mówią [nieznane]; rozstrzyga promotor. [wniosek] Liczenie ze spacjami spełnia limit w obu odczytaniach.
4. Język: praca jest po polsku. Pracę w języku obcym dopuszcza tylko zgoda prodziekana i wtedy trzeba dołączyć „obszerne streszczenie w języku polskim” [RS] §33 ust. 5.
5. Gdzie się wpisuje: `\abstractpage` w [`main.tex`](../../main.tex) wiersze 68–74 przyjmuje sześć argumentów w kolejności: tytuł PL, streszczenie PL, słowa kluczowe PL, tytuł EN, summary EN, keywords EN [plik [`SGGW-thesis.cls`](../../SGGW-thesis.cls), wiersze 446–477].
   - Wiersze 70 i 73 mają dziś `TODO`.
   - Wiersze 71 i 74 mają po 6 pozycji wpisanych przy zakładaniu szablonu; to nie decyzja, autor ustala je po napisaniu pracy.
   - Tytuły w wierszach 69 i 72 są kopią `\title` i `\Etitle` z wierszy 12–13 bez łamań `\\`; przy zmianie trzeba poprawić oba miejsca.
6. Rozmiar pisma: klasa ładuje `report` z opcją `12pt` (`SGGW-thesis.cls:194`), a `\abstractpage` nie zmienia rozmiaru dla treści streszczenia (wiersze 446–477). Tekst streszczenia wychodzi więc w 12 pt, a wzór [Z100] zał. 2 podaje 10 [wniosek z kodu klasy, PDF-u nie zbudowano]. Do ustalenia z promotorem razem z krojem pisma (Temat 2 punkt 4).
7. Co streszczenie ma objąć (pisać po wnioskach, [plan/README.md](../README.md) §3 krok 9):
   - problem i cel tymi samymi słowami co w części 02;
   - jaki system powstał i jakim podejściem (IaC, GitOps, częściowa repatriacja);
   - jak go zweryfikowano: które pomiary z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6];
   - główne wyniki liczbowe i odpowiedź na kryterium kosztu z części 08;
   - wersja EN mówi to samo co PL.
8. Słowa kluczowe: [wniosek] każde powinno wynikać z treści pracy (tytuł, metoda, wynik); [Z100] zał. 2 i wzór [WII] nie mówią nic o doborze ani o powtarzaniu słów z tytułu.

Pułapki:
- streszczenie ponad limit albo więcej niż 6 słów kluczowych [Z100] zał. 2;
- streszczenie opisuje tylko projekt, bez wyników i wniosku;
- tytuł w `\abstractpage` inny niż na stronie tytułowej.

Checklista:
- [ ] Oba streszczenia ≤ 1000 znaków, zasada liczenia uzgodniona z promotorem.
- [ ] ≤ 6 słów kluczowych w każdym języku, wybrane przez autora.
- [ ] `TODO` z wierszy 70 i 73 usunięte; tytuły zgodne z wierszami 12–13.

## Temat 2 — hasła: strona tytułowa, dane w main.tex, układ stron

Punkty do napisania:

1. Dane strony tytułowej w [`main.tex`](../../main.tex):
   - wiersz 4 `\INZYNIERSKAtrue`;
   - wiersze 9–10 to flagi wydziału: `%\WIItrue` zakomentowane, `\WZIMtrue` włączone; WZIM już nie istnieje, kierunek prowadzi WII [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §1];
   - wiersze 12–13 to tytuł PL i EN (temat zatwierdzony, nie zmieni się [plan/02](02-cel-i-zakres.md));
   - wiersz 14 autor, wiersz 15 `\date{2027}`;
   - wiersz 16 `\album{000000}` z `TODO`;
   - wiersz 18 `\course{Informatyka}`;
   - wiersz 19 `\promotor{Artura Krupy}` z `TODO`: tytuł naukowy w dopełniaczu;
   - wiersz 20 `\pworkplace{Instytut Informatyki Technicznej\\Katedra Sztucznej Inteligencji}`; zgodność z jednostką promotora: [nieznane].
2. Strona [WII] (2026-12-08) linkuje szablon [lchmiel/SGGW-Thesis-LaTeX](https://github.com/lchmiel/SGGW-Thesis-LaTeX) jako „Wzorzec pracy dyplomowej w systemie LaTeX”, ten sam, z którego pochodzi klasa w repo [plik [`docs/thesis/README.md`](../../README.md)].
3. Układ stron [Z100] zał. 1 pkt 1 ppkt 1:
   - strony 1–5 drukuje się jednostronnie, bez numeracji: s. 1 tytułowa, s. 3 oświadczenia, s. 5 streszczenia; strony 2 (przy pracy jednego autora), 4 i 6 oraz ostatnia zostają puste;
   - od s. 7 (spis treści) druk dwustronny, numeracja ciągła;
   - wzór [WII]: jeśli spis treści zajmuje tylko s. 7, s. 8 zostaje pusta; wstęp zaczyna się na stronie nieparzystej, „Pierwsza strona wstępu powinna być stroną nieparzystą (dziewiątą)”;
   - [`main.tex`](../../main.tex) nie wywołuje `\startchapterfromoddpage` (`SGGW-thesis.cls:234`) po spisie treści [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §9].
4. Edycja [Z100] zał. 1 pkt 1 ppkt 2–6:
   - marginesy: górny i dolny 2,5 cm, lustrzane boczne, wewnętrzny 3,5 cm, zewnętrzny 2,5 cm;
   - Times New Roman 12 pt (poza stronami 1–5, gdzie rozmiary daje zał. 2);
   - interlinia 1,5, tekst wyjustowany, odstęp przed i po akapicie 0 pkt;
   - przypis dolny 10 pt, interlinia pojedyncza;
   - oprawa trwała, okładka według Księgi Identyfikacji Wizualnej (Zarządzenie nr 16 Rektora SGGW z 5.02.2021).

   Klasa składa tekst krojem Latin Modern: `lmodern` z `SGGW-thesis.cls:199` nadpisuje `mathptmx` z wiersza 198 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 3]. Formalnej zgody nie znaleziono.

Checklista:
- [ ] Flaga wydziału ustalona z promotorem; `TODO` z wierszy 16 i 19 usunięte.
- [ ] Wstęp na stronie nieparzystej w zbudowanym PDF-ie.
- [ ] Krój i rozmiar pisma uzgodnione.

## Temat 3 — hasła: oświadczenia, zgoda na udostępnienie

Punkty do napisania:

1. Treść oświadczeń: wzór strony 3 w [Z100] zał. 2; wzór DOCX [WII] ma ten sam tekst (porównane 2026-12-08):
   - oświadczenie promotora: praca „została przygotowana pod moim kierunkiem i stwierdzam, że spełnia […] warunki do przedstawienia tej pracy w postępowaniu o nadanie tytułu zawodowego”, data i podpis;
   - oświadczenie autora, cztery zdania: samodzielność i brak treści uzyskanych niezgodnie z prawem, „w szczególności ustawą z dnia 4 lutego 1994 r. o prawie autorskim i prawach pokrewnych (Dz.U. 2019 poz. 1231 z późn. zm.)”; praca nie była podstawą innej procedury dyplomowej; „niniejsza wersja pracy jest identyczna z załączoną wersją elektroniczną”; „Przyjmuję do wiadomości, że praca dyplomowa poddana zostanie procedurze antyplagiatowej”; data i podpis.
2. W szablonie: `\statementpage` (`main.tex:67`) składa oba oświadczenia z tymi samymi zdaniami [plik [`SGGW-thesis.cls`](../../SGGW-thesis.cls), wiersze 396–445]. Różnica tylko w szyku: klasa pisze „spełnia ona”, wzór „spełnia”. „Świadom/a” stoi w klasie (wiersz 420) tak samo jak we wzorze [Z100], który przy tym słowie nie ma gwiazdki „wybrać adekwatne”.
3. GSI w oświadczeniach: ani wzór [Z100] zał. 2, ani wzór DOCX [WII], ani klasa nie mają zdania o GSI (sprawdzone 2026-12-08). Ujawnienie GSI idzie przez oznaczenia, wstęp i wykaz (Temat 4).
4. Zgoda na udostępnienie: wzór strony przedostatniej w [Z100] zał. 2 ma dwa warianty: zgoda na udostępnienie w czytelniach Biblioteki SGGW, w tym w Archiwum Prac Dyplomowych, albo to samo „po roku …”; drugi wariant przypis ogranicza do pracy przygotowanej z udziałem interesariuszy zewnętrznych, którzy chcą klauzuli tajności. Pod spodem czytelny podpis autora.
   - W szablonie `\beforelastpage` (`main.tex:93`) daje wariant pierwszy; `\beforelastpage[rok]` daje wariant „po roku” [plik [`SGGW-thesis.cls`](../../SGGW-thesis.cls), wiersze 478–498].
   - Klasa sama ustawia tę stronę na nieparzystej i dokłada pustą ostatnią.
5. Podpisy: oświadczenia i zgodę podpisuje się ręcznie na wydruku; wzór [Z100] zał. 2 ma pola „Data” i „Podpis” (oświadczenia) oraz miejsce na czytelny podpis autora (zgoda, punkt 4).

Checklista:
- [ ] Oświadczenia w PDF-ie zgodne z wzorem [Z100] zał. 2.
- [ ] Wariant zgody wybrany; podpisy na obu egzemplarzach.

## Temat 4 — hasła: GSI, oznaczenia, wykaz

Punkty do napisania (wymagania):

1. Definicja [Z93] §1 pkt 4: narzędzia GSI to narzędzia „pozwalające na generowanie treści, takiej jak: tekst, obrazy, wideo, dźwięk, wykresy, kod komputerowy itp.” Kod też się liczy. Data zarządzenia w jego tekście i w [PO9]: 30 września 2024 r.
2. Obowiązki autora [Z93]:
   - §3 ust. 1: krytycyzm i „gruntowna weryfikacja” wiarygodności wyników GSI;
   - §3 ust. 2: do powszechnie dostępnych narzędzi GSI nie wolno przekazywać danych osobowych, tajemnic prawnie chronionych, cudzych utworów ani rezultatów twórczych w rozumieniu przepisów SGGW o komercjalizacji;
   - §4 ust. 3: zasady użycia GSI w pracy dyplomowej ustala promotor w porozumieniu ze studentem;
   - §4 ust. 4: trzeba jawnie wskazać formę i zakres użycia oraz oznaczyć wygenerowane fragmenty tekstu i obiekty (tabele, wykresy, ilustracje, obrazy i inne);
   - §4 ust. 5: przed przyjęciem pracy promotor może ją sprawdzić narzędziem wykrywania GSI w JSA;
   - §5 ust. 1: treści bez oznaczenia „nie są uznawane za treści stworzone przez osobę przygotowującą tę pracę”; §5 ust. 2: tryb postępowania opisuje regulamin antyplagiatowy; §5 ust. 4: odpowiedzialność dyscyplinarna.
3. Sposób oznaczania [PO9]:
   - §1: dotyczy koncepcji i planu pracy, analiz, konstruowania tekstu oraz fragmentów i obiektów;
   - §2, wynik GSI bez zmian: tekst w cudzysłowie albo wyodrębniony w sposób ustalony z opiekunem (kursywa, wcięcie, inna wielkość pisma) i przypis dolny; tabele, wykresy, obrazy podpisane z identyfikacją narzędzia;
   - §2 pkt 3, postać przypisu: producent lub dostawca, nazwa i oznaczenie wersji, nazwa modelu niestandardowego, jeśli go użyto (przykłady z pisma: Code Tutor, Universal Primer, NotebookLM), data dzienna wygenerowania; przykład z pisma: „OpenAI, ChatGPT-4, Universal Primer, 2024-10-09.”;
   - §3, treść przetworzona przez autora albo autorska przetworzona przez GSI: odnośnik na końcu akapitu albo w podpisie obiektu, z elementami z §2 pkt 3 i słowami „Fragment powstał przy wykorzystaniu…”;
   - §4: źródła wskazane przez GSI trzeba zweryfikować i dopiero wtedy dopisać ich opis do przypisu;
   - §5: użycie GSI do formułowania zagadnień, planu pracy, wnioskowania albo analizy opisuje się we wstępie ([plan/01](01-wstep.md) temat 6);
   - §6: na końcu pracy wykaz „Narzędzia generatywnej sztucznej inteligencji” jako odrębna część zestawienia literatury; każda pozycja to producent lub dostawca, nazwa narzędzia i jego wersja, np. „OpenAI, ChatGPT-4o.”;
   - §7: o szczegółowej formie opisu decyduje opiekun pracy.
4. Szablon:
   - [`main.tex`](../../main.tex) wiersze 22–23: `multibib` i `\newcites{gsi}{Narzędzia generatywnej sztucznej inteligencji}`; nazwa listy zgadza się z [PO9] §6;
   - wiersze 88–91: `\bibliographystylegsi` i `\bibliographygsi` zakomentowane, odkomentować po pierwszym `\citegsi{…}`, pozycje GSI trzymać w [`bibliography.bib`](../../bibliography.bib);
   - `mise run thesis` uruchamia tylko `bibtex main`, i to tylko gdy `\citation` jest w `main.aux` albo `chapters/*.aux` [plik [`docs/.mise.toml`](../../../.mise.toml)], więc `bibtex gsi` trzeba dopisać do zadania albo uruchomić ręcznie, inaczej wykaz będzie pusty [plik [`docs/thesis/README.md`](../../README.md)].
5. Co jest już wiadome o użyciu GSI:
   - w kodzie projektu: commity z trailerami `Co-Authored-By: Claude` (27), `Claude-Session` (67) i `Co-authored-by: Copilot` (3) [plan/06](06-implementacja.md) temat 6 pkt 4;
   - baza wiedzy i ściągi powstały z pomocą GSI (agenci Claude) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §7]; ta wersja ściągi powstała 2026-12-08 w Claude Code (Anthropic), model `claude-opus-5-5` [wniosek: identyfikator modelu sesji, która ją przebudowała]; modele i daty wcześniejszych sesji: [nieznane];
   - [Z93] §1 pkt 4 obejmuje kod, więc czy listingi z repo z udziałem agentów wymagają oznaczenia w pracy, rozstrzyga promotor ([Z93] §4 ust. 3, [PO9] §7);
   - [`pytania-do-autora.md`](../../knowledge-base/pytania-do-autora.md) jest publiczny; odpowiedzi nie mogą zawierać danych osobowych ([Z93] §3 ust. 2 dotyczy też tego, co trafia do agentów).

Co zapisywać od teraz, przy każdym użyciu GSI w pracy pisemnej: producent, narzędzie i wersja, model niestandardowy (jeśli był), data dzienna, fragment albo obiekt, którego dotyczy, i czy wynik wszedł bez zmian ([PO9] §2), czy po przetworzeniu ([PO9] §3).

Pułapki:
- brak oznaczeń przy fragmentach i obiektach ([Z93] §4 ust. 4, §5 ust. 1 i 4);
- wykaz odkomentowany, a `bibtex gsi` nieuruchomiony: PDF bez wykazu;
- źródło podsunięte przez GSI wpisane bez weryfikacji ([PO9] §4).

Checklista:
- [ ] Zasady GSI uzgodnione z promotorem i zapisane ([Z93] §4 ust. 3).
- [ ] Każdy fragment i obiekt z GSI oznaczony według [PO9] §2 albo §3.
- [ ] Opis użycia GSI we wstępie, jeśli GSI pomagało w planie lub analizie ([PO9] §5).
- [ ] Wykaz GSI zbudowany w PDF-ie.

## Temat 5 — hasła: bibliografia (strona formalna)

Punkty do napisania:

1. „Spis literatury” to osobny element układu [Z100] §7 ust. 1 pkt 1 lit. g; w szablonie `\bibliographystyle{SGGW-thesis}` i `\bibliography{bibliography}` w [`main.tex`](../../main.tex) wiersze 85–86, wykaz GSI po nim (wiersze 88–91) ([PO9] §6: odrębna część zestawienia literatury).
2. [`bibliography.bib`](../../bibliography.bib) ma dziś 5 wpisów `@misc` (kursy DevOps Directive, dokumentacja Kubernetesa, GitHub Actions, Ansible).
3. Bez żadnego `\citation` zadanie `mise run thesis` pomija BibTeX [plik [`docs/.mise.toml`](../../../.mise.toml)]. Cytuje się przez `\cite{…}`; składnia Pandoca `[@klucz]` drukuje się dosłownie [plik [`docs/thesis/README.md`](../../README.md)].
4. Liczba pozycji (ok. 20, min. 15, w tym książki [DOD]) i lista źródeł do przeczytania: [plan/03](03-przeglad-literatury.md).

## Temat 6 — hasła: dodatki, załącznik z kodem

Wymaganie: dodatki są opcjonalne, „jeżeli jest to uzasadnione zawartością pracy” [DOD]; pełny kod idzie poza treść główną [U1], [U15]; rysunki i listingi to najwyżej ok. 25% pracy [U13] [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2, §4].

Punkty do napisania (kandydaci z repo):

1. Kod:
   - repo [ThePhaseless/Interstellar](https://github.com/ThePhaseless/Interstellar) jest publiczne (`gh repo view`, 2026-12-08);
   - w pracy trzeba podać commit, który praca opisuje; 2026-12-08 był to `cf37e429`, a po merge PR porządków z 2026-12-11 będzie nowszy (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a));
   - archiwum `git archive --format=tar.gz HEAD` ma 827 242 bajty i 393 śledzone pliki [wniosek: pomiar 2026-12-08, przed PR porządków, który usuwa śledzone pliki; zmierzyć ponownie na commicie pracy], więc zmieści się na płycie obok PDF-u;
   - tabela katalog → narzędzie → co opisuje: [plan/06](06-implementacja.md) temat 1.
2. Instrukcja odtworzenia: [`SETUP.md`](../../../../SETUP.md), „Emergency Recovery” w [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md), Key Gotchas w [`CLAUDE.md`](../../../../CLAUDE.md) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.7]; od PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) `SETUP.md` nie ma poleceń odtworzenia aplikacji ani baz z Borga (błędne, z `sonarr-0` i `immich-postgres-0`, usunięto), więc procedurę z testu trzeba dołączyć osobno: [plan/07](07-weryfikacja.md) temat 4.
3. Pełne raporty z testów: zapisy sesji (`script -T` albo asciinema), czasy faz, wynik `terraform plan`, `borg list`, TSV z `scripts/netpol-matrix.sh` [plan/07](07-weryfikacja.md), [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6].
4. Surowe dane mocy: [`dane/moc-serwera-ha-godzinowo.csv`](../../knowledge-base/dane/moc-serwera-ha-godzinowo.csv) (2159 wierszy godzinowych dwóch encji, bez nagłówka) i [`dane/energia-serwera-ha-godzinowo.csv`](../../knowledge-base/dane/energia-serwera-ha-godzinowo.csv) (763 wiersze godzinowe licznika, bez nagłówka) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1].
5. Pełne tabele kosztów i wrażliwości: [plan/08](08-koszty.md).
6. Słownik pojęć (Talos, ArgoCD, LB-IPAM, RTO/RPO itd.), spis rysunków i tabel: [`main.tex`](../../main.tex) dziś ich nie wstawia (brak `\listoffigures`, `\listoftables`).
7. Dane wrażliwe: pliki publiczne nie mogą zawierać haseł, tokenów, danych osobowych ani domowego adresu IP [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md), wstęp]; logi z testów trzeba przejrzeć przed dołączeniem.
8. Rozbieżności dokumentacji repo, które wejdą do załącznika z kodem: [KB [README.md](../../knowledge-base/README.md) „Znane rozbieżności”] (README: sprzęt i węzły, nadal i5-12600K, 32 GB i 3 × 8 vCPU [plik [`README.md`](../../../../README.md)]), [plan/06](06-implementacja.md) temat 1, pułapki (`apply-kubernetes.sh` bez diffu). Rozbieżność [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md) (backend `kubernetes` dla `apps`) zamknięta 2026-12-11: plik podaje stan `apps` w OCI, klucz `interstellar/servarr.tfstate`.

Pułapki:
- kod w treści głównej zamiast w załączniku;
- załącznik bez commitu: repo zmienia się po oddaniu;
- logi z adresem publicznym albo tokenem.

## Temat 7 — hasła: oddanie, JSA, dziekanat, terminy

Punkty do napisania:

1. Termin [RS] §34:
   - ust. 1: do 31 stycznia przy studiach kończących się semestrem zimowym, do 30 czerwca przy letnim;
   - ust. 2: prodziekan może przedłużyć termin do 6 miesięcy na wniosek studenta zaopiniowany przez promotora;
   - ust. 5: praca pisemna przed egzaminem przechodzi przez JSA.
2. Egzamin [RS] §35:
   - ust. 1: warunek dopuszczenia to zaliczenie modułów i pozytywna ocena pracy;
   - ust. 5: egzamin odbywa się w ciągu dwóch miesięcy od złożenia pracy, termin wyznacza prodziekan.
3. Wybór tematu: [RS] §33 ust. 4, najpóźniej semestr przed planowym ukończeniem; temat jest zatwierdzony [plan/02](02-cel-i-zakres.md).
4. JSA [RA] §4:
   - ust. 1: student przekazuje pracę promotorowi, który prowadzi badanie; nośnik uzgadniają obaj;
   - ust. 2: wersja elektroniczna to jeden plik w formacie DOC/DOCX, RTF, PDF, TXT albo ODT, do 20 MB; promotor pisemnie potwierdza przyjęcie;
   - ust. 3: wynik do 24 h od uruchomienia badania;
   - ust. 6–8: promotor akceptuje raport, drukuje i podpisuje „Raport ogólny” i przekazuje go z wersją elektroniczną dziekanowi.
5. Co złożyć w dziekanacie [WII] (strona sprawdzona 2026-12-08):
   - dwa egzemplarze drukowane dwustronnie według [Z100], na szablonie WII, w nowym wzorze okładek;
   - oprawa trwała, czyli kartki klejone albo w metalowej listwie zaciskowej; bindowanie i plastikowe wsuwki odpadają; okładka co najmniej 300 g/m²;
   - do każdego egzemplarza płyta CD; egzemplarz do akt także jako jeden plik PDF, który „nie może przekraczać 20 MB”;
   - płyty podpisane (imię, nazwisko, nr albumu, wydział, rodzaj pracy, temat, promotor), w papierowym opakowaniu doklejonym na końcu pracy, na wewnętrznej stronie okładki;
   - raport z badania antyplagiatowego podpisany przez promotora;
   - wniosek o dopuszczenie do egzaminu dyplomowego;
   - oświadczenie o przetwarzaniu danych osobowych, wydrukowane z eHMS (Moje dane – Przetwarzanie danych osobowych) i podpisane.
6. Dokument „Dokumenty przed egzaminem” ze strony [WII] wymienia dodatkowo kartę osiągnięć indywidualnych, oświadczenie o poprawności danych w e-HMS i opcjonalny wniosek o dyplom po angielsku. Jako koordynatora podaje osobę od egzaminów licencjackich; czy dotyczy też prac inżynierskich: [nieznane]. Na tej samej stronie jest formularz „Wybór recenzenta pracy inżynierskiej”; kto i kiedy go składa: [nieznane].
7. Archiwalna lista WZIM wymagała też wersji DOC/DOCX [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 6]; obecna strona [WII] mówi tylko o PDF-ie.
8. Rozmiar PDF-u: `main.pdf` nie jest dziś zbudowany, a [`images/`](../../images) jest pusty, więc rozmiaru nie da się sprawdzić [nieznane]; sprawdzić po pierwszym pełnym buildzie z rysunkami.
9. Dodatkowe wymagania dziekana WII ([Z100] §7 ust. 2) i formularza recenzji nie znaleziono [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 5].

## Temat 8 — hasła: kolejność elementów w main.tex

Kolejność według [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2] i stan [`main.tex`](../../main.tex):

1. `\maketitle` (wiersz 66): strona tytułowa i pusta.
2. `\statementpage` (wiersz 67): oświadczenia i pusta.
3. `\abstractpage` (wiersze 68–74): streszczenia i pusta.
4. `\tableofcontents` (wiersz 75), od s. 7; po nim brak `\startchapterfromoddpage` (Temat 2 punkt 3).
5. `\include{chapters/…}` (wiersze 77–83): siedem plików starego szkieletu; cel i zakres oraz przegląd literatury nie mają własnych plików [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §9].
6. Bibliografia (wiersze 85–86), potem wykaz GSI (wiersze 88–91, zakomentowane).
7. Spisy i dodatki, jeśli będą: dziś brak.
8. `\beforelastpage` (wiersz 93): zgoda na przedostatniej nieparzystej stronie, ostatnia pusta.

## Checklista oddania (całość)

Strony i szablon:
- [ ] Flaga wydziału, krój i rozmiar pisma (także streszczenia) uzgodnione z promotorem; `\WIItrue` albo `\WZIMtrue` ustawione.
- [ ] Numer albumu, tytuł promotora i jednostka w `main.tex` poprawne; brak `TODO`.
- [ ] Wstęp na stronie nieparzystej; kolejność stron jak w Temacie 8.

Treść formalna:
- [ ] Streszczenia ≤ 1000 znaków i ≤ 6 słów kluczowych w każdym języku, zgodne z ostatecznym celem i wnioskami.
- [ ] Oświadczenia zgodne z [Z100] zał. 2; wariant zgody wybrany.
- [ ] Oznaczenia GSI, opis we wstępie i wykaz GSI w PDF-ie.
- [ ] Bibliografia zbudowana, każde `\cite` rozwiązane.
- [ ] Dodatki bez sekretów i danych osobowych; commit kodu podany.

Oddanie:
- [ ] Jeden plik do JSA ≤ 20 MB, przekazany promotorowi; pisemne potwierdzenie przyjęcia.
- [ ] Raport JSA podpisany przez promotora.
- [ ] Dwa wydruki dwustronne w oprawie trwałej, nowe okładki (≥ 300 g/m²).
- [ ] Płyta CD z PDF-em (≤ 20 MB) przy każdym egzemplarzu, opisana, w papierowym opakowaniu; PDF identyczny z wydrukiem (oświadczenie autora).
- [ ] Oświadczenia i zgoda podpisane w obu egzemplarzach.
- [ ] Wniosek o dopuszczenie do egzaminu, oświadczenie RODO z eHMS; dokumenty z „Dokumenty przed egzaminem”, jeśli dotyczą.
- [ ] Termin z [RS] §34 ust. 1 dotrzymany albo przedłużenie z ust. 2.

## Od ciebie

Tylko pytania, na które odpowiedź znasz ty, promotor albo dziekanat. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) albo [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8], jeśli pytanie tam jest.

1. Numer albumu i tytuł naukowy promotora w dopełniaczu (`main.tex:16`, `main.tex:19`); czy „Instytut Informatyki Technicznej, Katedra Sztucznej Inteligencji” to jednostka promotora (`main.tex:20`)? *Brak w obu plikach.*
2. W którym semestrze kończysz studia: termin 31.01.2027 czy 30.06.2027? *[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 6; [plan/README.md](../README.md) §1 pkt 1.*
3. Do promotora: stopka WII czy WZIM; Times New Roman czy Latin Modern; czy streszczenie ma być w 10 pt jak we wzorze. *[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 2–3; rozmiar streszczenia brak.*
4. Do promotora: czy 1000 znaków liczy się ze spacjami? *Brak w obu plikach.*
5. Do promotora: zasady użycia GSI w pracy ([Z93] §4 ust. 3), forma oznaczeń ([PO9] §2 pkt 1, §7), czy listingi z kodu współtworzonego z agentami trzeba oznaczać i czy promotor użyje detektora GSI w JSA. *[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §7, §8; [plan/README.md](../README.md) §1 pkt 5.*
6. Których narzędzi GSI użyłeś przy pracy pisemnej i przy projekcie (producent, narzędzie, wersja, model, daty)? *Sekcja „Narzędzia” (pytanie o asystentów AI od 2026-02).*
7. Zgoda na udostępnienie: od razu czy „po roku”? (Wariant „po roku” wzór wiąże z klauzulą tajności interesariuszy zewnętrznych.) *Brak w obu plikach.*
8. Forma załącznika z kodem: płyta z PDF-em i archiwum, link do repo z commitem, czy oba? *Brak w obu plikach.*
9. Czy poprawić pozostałe rozbieżności w dokumentacji repo (sekcje sprzętu i węzłów w README; w `SETUP.md` lista „otwarte” z [plan/06](06-implementacja.md) temat 2 pkt 15: `generic-device-plugin` poza fazami, `tag:proxmox` na świeżym tailnecie, kolejność Ansible i Terraforma, brak sprawdzonej procedury odtworzenia) przed oddaniem, skoro repo będzie załącznikiem? PR porządków z 2026-12-11 poprawił już [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md) (backend `apps`) i w `SETUP.md` kroki bootstrapu A, C, D, F, G i H, sekrety ręczne i polecenia odtwarzania (lista „zamknięte” w tym samym punkcie). *Sekcja „IaC i CI” (pytanie o [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md), zamknięte 2026-12-11); [plan/06](06-implementacja.md) „Od ciebie” pkt 4.*
10. Do dziekanatu: czy „Dokumenty przed egzaminem” dotyczą prac inżynierskich; kto składa „Wybór recenzenta pracy inżynierskiej”; czy są dodatkowe wymagania dziekana WII ([Z100] §7 ust. 2). *[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 5.*
11. Do promotora: czy kod IaC spełnia wymóg [DOD], że oprogramowanie ma być „głównym elementem pracy”. *[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 4.*
