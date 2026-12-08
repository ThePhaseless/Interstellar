# Ściąga: Streszczenie i elementy formalne (elementy 1–7 i 14–18 w struktura-pracy.md §2)

- Rola tej części (hasła): wymagania do streszczeń PL i EN; strony z szablonu; wykaz GSI; dodatki; sprawy do ustalenia z promotorem lub dziekanatem.
- Wymagania: [Z100] zał. 1–2 (wzory stron, streszczenia), [Z93] i [PO9] (GSI), [RS] (terminy), [RA] (plik do JSA), [WII] (forma oddania), [DOD] (dodatki opcjonalne).
- Orientacyjna objętość: patrz plan/README.md §2
- Forma: streszczenia na stronie z szablonu (`\abstractpage`); dodatki bez limitu, ale rysunki i listingi to najwyżej 25% pracy [U13].

Ta ściąga nie zawiera streszczenia ani słów kluczowych, tylko to, co mają objąć.

## Tematy, w kolejności

### Temat 1 — hasła: streszczenie, słowa kluczowe, PL, EN
Wymagania:
- każde do 1000 znaków, do 6 słów kluczowych w każdym języku [Z100] zał. 1 (struktura-pracy.md §2 poz. 5)
- czy limit liczy spacje: struktura-pracy.md tego nie mówi; sprawdzić w [Z100] zał. 1
- treść i słowa kluczowe wpisuje się w `main.tex` (`\abstractpage`), nie w `chapters/` [plik `docs/thesis/README.md`]
- `main.tex:70` i `main.tex:73` mają `TODO`; `main.tex:71` i `main.tex:74` mają już po 6 słów kluczowych, do przejrzenia przez autora po napisaniu pracy [plik `docs/thesis/main.tex`]

Pytania, na które streszczenie ma odpowiedzieć (pisać po wnioskach):
- Jaki problem i jaki cel (te same co w plan/02)?
- Jaki system powstał: jakie warstwy, jakim podejściem (IaC, GitOps)?
- Jak go zweryfikowano (które pomiary z struktura-pracy.md §6)?
- Jakie są główne wyniki liczbowe (np. czas odtworzenia, koszt roczny) i jaki wniosek?
- Czy wersja EN mówi to samo co PL (nie tłumaczenie skrócone inaczej)?
- Czy słowa kluczowe pokrywają tytuł, metodę i wynik, bez powtarzania słów z tytułu, jeśli nic nie wnoszą?

### Temat 2 — hasła: strona tytułowa, oświadczenia, szablon
Uwaga: elementy z szablonu.
Fakty z repo:
- tytuł PL i EN w `main.tex:12-13` [plik `docs/thesis/main.tex`]
- stopka wydziału: `main.tex:10` ma `\WZIMtrue`, a WZIM już nie istnieje; upstream przeszedł na `\WIItrue` [KB struktura-pracy.md §1, §8 pkt 2]
- numer albumu `000000` z `TODO` (`main.tex:16`), tytuł naukowy promotora z `TODO` (`main.tex:19`), rok `\date{2027}` (`main.tex:15`) [plik `docs/thesis/main.tex`]
- oświadczenia promotora i autora wstawia `\statementpage`; tekst w `SGGW-thesis.cls:396-431`; forma „Świadom/a” do wyboru (`SGGW-thesis.cls:420`) [plik `docs/thesis/SGGW-thesis.cls`]
- zgoda na udostępnienie w Bibliotece SGGW i APD: `\beforelastpage`, przedostatnia nieparzysta strona [KB struktura-pracy.md §2 poz. 17]

Pytania:
- Czy tekst oświadczeń w klasie zgadza się z aktualnym wzorem [Z100] zał. 2 i wzorem [WII]?
- Czy oświadczenia mają mówić coś o GSI? Klasa nie ma takiego zdania (sprawdzone w `SGGW-thesis.cls`); do sprawdzenia we wzorze [WII] i u promotora

### Temat 3 — hasła: GSI, wykaz, oznaczenia
Wymagania:
- osobny wykaz „Narzędzia generatywnej sztucznej inteligencji” na końcu pracy, tylko gdy użyto GSI ([PO9] §6)
- forma i zakres użycia oraz oznaczenie fragmentów i obiektów (tabele, wykresy) z GSI ([Z93] §4 ust. 4)
- treść przejęta bez zmian: cudzysłów i przypis z producentem, nazwą i wersją narzędzia, modelem i datą ([PO9] §2); treść przetworzona: odnośnik „Fragment powstał przy wykorzystaniu…” ([PO9] §3)
- źródła wskazane przez GSI trzeba sprawdzić ([PO9] §4)
- opis użycia przy planie lub analizie idzie do wstępu ([PO9] §5), zob. plan/01 temat 4

Fakty z repo:
- w szablonie lista GSI jest zakomentowana (`main.tex:88-91`); odkomentować po pierwszym `\citegsi`, pozycje GSI trzymać w `bibliography.bib` [plik `docs/thesis/main.tex`]
- `mise run thesis` nie uruchamia `bibtex gsi`, więc lista GSI się dziś nie zbuduje [plik `docs/thesis/README.md`]
- baza wiedzy i ściągi powstały z pomocą GSI (agenci Claude) [KB struktura-pracy.md §7]

Pytania:
- Które narzędzia, modele, wersje i daty trzeba wpisać? (zapisywać na bieżąco)
- Które tabele i rysunki powstały z pomocą GSI i jak je oznaczyć?
- Czy promotor sprawdzi pracę detektorem GSI w JSA ([Z93] §4 ust. 5)?

### Temat 4 — hasła: bibliografia, liczba pozycji, BibTeX
- osobny element, w spisie treści bez numeru [KB struktura-pracy.md §2 poz. 14]
- około 20 pozycji, nie mniej niż 15, w tym książki [DOD]; lista sprawdzonych źródeł: [KB struktura-pracy.md §5]
- `bibliography.bib` ma dziś 5 wpisów, same kursy i dokumentacja [plik `docs/thesis/bibliography.bib`]
- nie zweryfikowano treści książki Morrisa, norm ISO ani pełnego tekstu Walkera [KB struktura-pracy.md §5]

### Temat 5 — hasła: spisy, dodatki, załączniki
Uwaga: opcjonalne, „jeżeli jest to uzasadnione zawartością pracy” [DOD].
Kandydaci:
- instrukcja odtworzenia: istniejące runbooki `SETUP.md`, „Emergency Recovery” w `Kubernetes/AGENTS.md`, Key Gotchas [KB odtwarzanie-i-koszty.md B.7]
- pełne raporty z testów: zapis sesji (`script -T` / asciinema), czasy faz, wyniki `terraform plan`, `borg list` [KB struktura-pracy.md §6 pkt 1–4], [KB odtwarzanie-i-koszty.md B.8]
- pełne tabele kosztów i wrażliwości [KB odtwarzanie-i-koszty.md C.4]
- opis załącznika z kodem: repo, commit, struktura katalogów (tabela warstw z `CLAUDE.md` / [KB odtwarzanie-i-koszty.md B.2]); kod w całości poza treścią główną [U1], [U15]
- słownik pojęć (Talos, ArgoCD, LB-IPAM, RPO/RTO itd.)
- spis rysunków i tabel

Pytania:
- Czy załącznik z kodem to płyta z PDF, link do repo z commitem, czy archiwum? (forma oddania, sekcja 6)
- Czy repo jako cytowane źródło ma najpierw poprawione znane rozbieżności (README: sprzęt, węzły, `nfs-csi`; `Terraform/AGENTS.md`: backend `apps`)? [KB README.md §Znane rozbieżności], [KB pytania-do-autora.md §IaC i CI: „Czy rozbieżność w `Terraform/AGENTS.md`…”]
- Czy w dodatkach nie ma danych wrażliwych (IP domowe, tokeny, dane osobowe)? [KB pytania-do-autora.md, wstęp pliku]

### Temat 6 — hasła: sprawy formalne, promotor, decyzje
Źródło: struktura-pracy.md §8.
- [ ] układ rozdziałów: [Z100] §7 czy wzór [WII] (§8 pkt 1)
- [ ] stopka wydziału WII czy WZIM; dziś `\WZIMtrue` w `main.tex:10` (§8 pkt 2)
- [ ] krój pisma: [Z100] wymaga Times New Roman 12 pt, klasa składa Latin Modern (`SGGW-thesis.cls:199` nadpisuje 198); formalnej zgody brak (§8 pkt 3)
- [ ] czy kod IaC spełnia wymóg [DOD] o oprogramowaniu jako głównym elemencie (§8 pkt 4)
- [ ] dodatkowe wymagania dziekana WII ([Z100] §7 ust. 2) i formularz recenzji: nie znalezione w sieci (§8 pkt 5)
- [ ] forma oddania: według [WII] jeden PDF do 20 MB na CD i dwa wydruki dwustronne; archiwalna lista WZIM chciała też DOC/DOCX (§8 pkt 6)
- [ ] termin złożenia według [RS] §34: 31 stycznia albo 30 czerwca (§8 pkt 6)
- [ ] plik do JSA: jeden plik, do 20 MB [RA]
- [ ] zasady GSI uzgodnione z promotorem ([Z93] §4 ust. 3)

### Temat 7 — hasła: kolejność stron, szablon, main.tex
Źródło: struktura-pracy.md §2, §9.
- [ ] strona tytułowa, pusta, oświadczenia, pusta, streszczenia, pusta (szablon: `\maketitle`, `\statementpage`, `\abstractpage`)
- [ ] spis treści od s. 7; jeśli zajmuje tylko s. 7, s. 8 pusta [Z100], [WII]
- [ ] `\startchapterfromoddpage` po spisie treści, żeby wstęp zaczął się na stronie nieparzystej; `main.tex` go dziś nie wywołuje (struktura-pracy.md §9)
- [ ] osobne pliki w `chapters/` dla celu i zakresu oraz przeglądu literatury, jeśli są osobnymi częściami (struktura-pracy.md §9)
- [ ] bibliografia, potem wykaz GSI (jeśli użyto), potem spisy i dodatki
- [ ] zgoda na udostępnienie na przedostatniej nieparzystej stronie, ostatnia strona pusta

## Rysunki i tabele do przygotowania
- brak w streszczeniach
- w dodatkach: tabele wyników testów i kosztów w pełnej wersji

## Czego brakuje (pomiary, odpowiedzi autora)
- wyniki z struktura-pracy.md §6 (streszczenie pisze się na końcu)
- numer albumu, tytuł naukowy promotora (`main.tex:16`, `main.tex:19`)
- decyzje z sekcji 6
- spis użytych narzędzi GSI z wersjami i datami

## Pułapki
- streszczenie ponad 1000 znaków albo więcej niż 6 słów kluczowych [Z100] zał. 1
- streszczenie opisuje tylko projekt, bez wyników i wniosku
- brak oznaczeń GSI przy fragmentach i obiektach ([Z93] §4 ust. 4, §5 ust. 1 i 4)
- stopka WZIM na stronie tytułowej [KB struktura-pracy.md §1]
- lista GSI odkomentowana, a `bibtex gsi` nieuruchomiony: PDF bez wykazu [plik `docs/thesis/README.md`]
- dodatki zawierające sekrety lub domowy adres IP

## Checklista przed oddaniem tej części
- [ ] oba streszczenia ≤ 1000 znaków (zasada liczenia sprawdzona w [Z100] zał. 1), ≤ 6 słów kluczowych
- [ ] streszczenia zgodne z ostatecznym celem i wnioskami
- [ ] wszystkie `TODO` w `main.tex` usunięte
- [ ] stopka wydziału i krój pisma ustalone z promotorem
- [ ] wykaz GSI zbudowany i opis użycia GSI we wstępie
- [ ] wstęp na stronie nieparzystej, kolejność stron zgodna z §2
- [ ] PDF ≤ 20 MB, wydruki i nośnik zgodne z [WII]
- [ ] termin [RS] §34 dotrzymany
