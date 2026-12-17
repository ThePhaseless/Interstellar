# Struktura pracy: co ma się w niej znaleźć i w jakiej kolejności

Ten plik zbiera wymagania SGGW, typowy układ pracy inżynierskiej typu „projekt i implementacja” oraz to, co trzeba pokazać przy tym temacie. Opisuje wymagania i źródła. Nie zawiera tekstu pracy, tytułów rozdziałów do przepisania ani gotowych sformułowań.

Stan na 2026-12-08. Wszystkie źródła sprawdzono tego dnia.

## 1. Akty, które obowiązują

| Oznaczenie | Dokument | Do czego |
| --- | --- | --- |
| [Z100] | Zarządzenie nr 100 Rektora SGGW z 22.09.2021, „Wytyczne dotyczące przygotowywania prac dyplomowych”, z zał. 1–2. Regulamin studiów (§33 ust. 8) odsyła do niego. [źródło](https://www.sggw.edu.pl/wp-content/uploads/2021/11/Zarzadzenie-Nr-100-Rektora-SGGW-z-dnia-22-wrzesnia-2021-r.-w-sprawie-wprowadzenia-Wytycznych-dotyczacych-przygotowywania-prac-dyplomowych-w-Szkole-Glownej-Gospodarstwa-Wiejskiego-w-Warszawie1.pdf) | układ pracy, wzory stron, wymogi edytorskie |
| [Z93] | Zarządzenie nr 93 Rektora SGGW z 2024 r. o narzędziach generatywnej sztucznej inteligencji (GSI). [źródło](https://www.sggw.edu.pl/wp-content/uploads/2024/11/Zarzadzenie-Nr-93-Rektora-Szkoly-Glownej-Gospodarstwa-Wiejskiego-w-Warszawie-z-dnia-26-wrzesnia-2024-r.-5.pdf) | co wolno z GSI, co trzeba zgłosić |
| [PO9] | Pismo okólne nr 9 Rektora SGGW z 7.12.2024. [źródło](https://www.sggw.edu.pl/wp-content/uploads/2025/04/Pismo-okolne-Nr-9-Rektora-SGGW-w-Warszawie-z-dnia-7-grudnia-2024-r.pdf) | jak oznaczać treści z GSI |
| [RS] | Regulamin studiów od 1.10.2026, rozdz. XI–XII. [źródło](https://www.sggw.edu.pl/wp-content/uploads/2026/05/Zalacznik-do-Uchwaly-nr-76-2025_2026-w-sprawie-zmian-w-Regulaminie-Studiow.pdf) | terminy, język, egzamin |
| [RA] | Regulamin antyplagiatowy (JSA), zał. do Zarządzenia nr 3/2022. [źródło](https://www.sggw.edu.pl/wp-content/uploads/2024/10/Zalacznik-do-Zarzadzenia-Nr-3-Rektora-SGGW-z-dnia-19-stycznia-2022-r.-1.pdf) | plik do JSA (jeden plik, do 20 MB) |
| [WII] | Strona wydziału „Praca i egzamin dyplomowy” oraz wzór pracy inżynierskiej w DOCX. [strona](https://wii.sggw.edu.pl/strefa-studenta/praca-i-egzamin-dyplomowy/), [wzór](https://wii.sggw.edu.pl/wp-content/uploads/sites/15/2026/11/Wzor-Praca-inzynierska-szablon-WII.docx) | wymagania wydziału, oddanie pracy |
| [DOD] | Dodatek A wzorca [lchmiel/SGGW-Thesis-LaTeX](https://github.com/lchmiel/SGGW-Thesis-LaTeX), plik `Dodatek/dodatek.tex`, commit `7c04710` | poradnik autora szablonu; nie jest aktem uczelni |

**WZIM już nie istnieje.** Wydział Informatyki i Inżynierii (WII) powstał „z połączenia: Instytutu Inżynierii Mechanicznej, Instytutu Informatyki Technicznej, Wydziału Inżynierii Produkcji i Wydziału Zastosowań Informatyki i Matematyki” ([historia wydziału](https://wii.sggw.edu.pl/historia-wydzialu/)). Informatykę inżynierską prowadzi teraz WII ([kierunki](https://wii.sggw.edu.pl/kandydat/kierunki-studiow/)). `main.tex:9` ma `\WIItrue`, więc strona tytułowa dostaje stopkę `stopka_WII.png` z napisem „Wydział Informatyki i Inżynierii”.

## 2. Kolejność elementów pracy

Elementy 1–7 i 17–18 określają wzory stron w [Z100] zał. 1–2. Kolejność treści głównej (8–13) to [Z100] §7 ust. 1 pkt 1, uzupełniony o [DOD] i wzór [WII]. Kolumna „W szablonie” mówi, co wstawia klasa `SGGW-thesis.cls`.

| # | Element | Obowiązkowy? | W szablonie |
| --- | --- | --- | --- |
| 1 | Strona tytułowa z tytułem polskim i angielskim | tak [Z100] | `\maketitle` |
| 2 | Pusta strona | tak [Z100] | `\maketitle` |
| 3 | Oświadczenie promotora i oświadczenie autora | tak [Z100] | `\statementpage` |
| 4 | Pusta strona | tak [Z100] | `\statementpage` |
| 5 | Streszczenie PL i EN, każde do 1000 znaków, oraz do 6 słów kluczowych w każdym języku | tak [Z100] zał. 1 | `\abstractpage`, treść w `main.tex` |
| 6 | Pusta strona | tak [Z100] | `\abstractpage` |
| 7 | Spis treści od s. 7. Jeśli zajmuje tylko s. 7, s. 8 zostaje pusta | tak [Z100], [WII] | `\tableofcontents` |
| 8 | Wstęp na stronie nieparzystej. Jeśli GSI pomagało w planie, wnioskowaniu albo analizie, opis tego trafia tutaj ([PO9] §5) | tak | [`chapters/wstep.md`](../chapters/wstep.md) |
| 9 | Cel i zakres pracy | tak [Z100] §7 | brak osobnego pliku |
| 10 | Przegląd literatury i istniejących rozwiązań. W [Z100] wchodzi w wstęp („wstęp z elementami przeglądu literatury”); wzór [WII] i [DOD] wydzielają go jako osobną część | tak, [DOD] nazywa go „wymaganym” | brak osobnego pliku |
| 11 | Założenia metodyczne: wymagania, przyjęte założenia, technologie i metody, ze wszystkimi wyborami uzasadnionymi | tak [Z100] §7; [DOD]: założenia przed rozwiązaniem „nie są częścią opcjonalną” | częściowo [`chapters/technologie.md`](../chapters/technologie.md) |
| 12 | Omówienie wyników. Przy pracy projektowej to projekt, implementacja i weryfikacja | tak [Z100] §7 | `projekt.md`, `implementacja.md`, `weryfikacja.md`, `koszty.md` |
| 13 | Wnioski, wprost odniesione do celu | tak [Z100] §7, [DOD] | [`chapters/podsumowanie.md`](../chapters/podsumowanie.md) |
| 14 | Bibliografia (w spisie treści bez numeru) | tak [Z100]; wpis do spisu treści to zwyczaj | `\bibliography{bibliography}` |
| 15 | Osobny wykaz „Narzędzia generatywnej sztucznej inteligencji” | tylko gdy użyto GSI ([PO9] §6) | zakomentowane `\bibliographygsi` |
| 16 | Spisy rysunków i tabel, słownik pojęć, dodatki | opcjonalnie, „jeżeli jest to uzasadnione zawartością pracy” [DOD] | brak |
| 17 | Zgoda na udostępnienie pracy w Bibliotece SGGW i APD, na przedostatniej, nieparzystej stronie | tak [Z100] | `\beforelastpage` |
| 18 | Pusta ostatnia strona | tak [Z100] | `\beforelastpage` |

Lista w [Z100] §7 to elementy pracy, nie dosłowne tytuły rozdziałów. Trzy źródła różnią się w szczegółach:

| [Z100] §7 ust. 1 pkt 1 (praca inżynierska, wiążący) | wzór [WII] dla pracy inżynierskiej | [DOD] |
| --- | --- | --- |
| wstęp z przeglądem literatury | wstęp | wstęp |
| cel i zakres | przegląd literatury | cel i zakres |
| założenia metodyczne | cel i zakres pracy | przegląd piśmiennictwa |
| omówienie wyników | materiał i metodyka badań | materiał i metodyka (technologie, metody) |
| wnioski | omówienie i dyskusja wyników | omówienie i dyskusja wyników |
| spis literatury | wnioski, spis literatury | podsumowanie i wnioski, spis piśmiennictwa |

Wzór [WII] dla pracy inżynierskiej powtarza układ magisterski z [Z100] §7 ust. 1 pkt 2. Który układ przyjąć, ustala promotor (sekcja 8).

## 3. Co musi pokazać praca inżynierska

Wymagania [Z100] §1 ust. 2 pkt 2 dla pracy inżynierskiej:

- „ma zdefiniowany problem badawczy oraz może zawierać hipotezę badawczą”;
- „wykorzystuje aktualną literaturę naukową krajową i/lub zagraniczną”;
- „prezentuje zagadnienie o charakterze inżynierskim”;
- prowadzi do konkretnych rozwiązań lub zaleceń.

Jedną z dopuszczalnych form jest „zaprojektowany i wykonany program lub system komputerowy”.

Teza nie jest wymagana. Hipoteza jest obowiązkowa tylko w pracy magisterskiej ([Z100] §1 ust. 3 pkt 2).

[DOD] dodaje cztery wymagania:

- na kierunku Informatyka oprogramowanie „powinno być głównym elementem pracy”, a praca rozwiązuje problem postawiony we wstępie;
- przegląd literatury jest krytyczny i odnosi się do podobnych rozwiązań;
- elementów nie miesza się ani nie powtarza;
- rozdział nie może mieć tylko jednego podrozdziału, a czwartego poziomu nagłówków (`####` w Markdownie, `\subsubsection`) lepiej unikać.

## 4. Co zawiera każda część

Kolumna „Typowa zawartość” zbiera wytyczne innych uczelni technicznych (lista źródeł w ostatniej sekcji pliku). Uzupełniają one SGGW, ale jej nie zastępują.

| Część | Typowa zawartość | Na co uważać | Materiał w bazie wiedzy |
| --- | --- | --- | --- |
| Wstęp | Tło i motywacja: skąd potrzeba, dlaczego temat jest ważny. Wkład własny. Krótki opis układu pracy | 1–3 strony [U17] | `os-czasu.md`, `historia/01-02`, `technologie/05-aplikacje-i-repatriacja.md` |
| Cel i zakres | Cel to zadanie inżynierskie wynikające z potrzeby, wyróżnione w tekście, na kilka wierszy [U1, U15]. Zakres to oczekiwane rezultaty, granice zadania i czego praca nie obejmuje [U1, U2] | Tu stawia się problem badawczy wymagany przez [Z100] | brak; granice zakresu zależą od pytań w sekcji „Najpierw” i „Aplikacje i repatriacja” w `pytania-do-autora.md` |
| Przegląd literatury i istniejących rozwiązań | Tylko to, co jest potrzebne dalej. Cel pracy na tle istniejących rozwiązań, z wnioskami odniesionymi do celu [U7] | Około 20 pozycji, nie mniej niż 15, w tym książki [DOD]. Przegląd nie powinien być dłuższy od projektu i testów [U15] | **brak**: baza ma historię projektu, ale żadnej literatury (sekcja 5) |
| Założenia metodyczne: wymagania i technologie | Wymagania funkcjonalne i niefunkcjonalne oraz ograniczenia. Wybór technologii z uzasadnieniem i porównaniem z alternatywami. Metoda weryfikacji | Bez opisu narzędzi „jak w dokumentacji”: opis powszechnych narzędzi uznaje się za zbędny [U2] i za sztuczne zwiększanie objętości [U1] | `technologie/01-05` (alternatywy są opisane, motywy wyborów nie); wymagania rozproszone w `technologie/03` i `odtwarzanie-i-koszty.md` B.1 |
| Projekt | Architektura, przepływ danych, granice zaufania, decyzje. Ma pozwolić sprawdzić zgodność z wymaganiami [U1, U6] | Diagramy (PNG/PDF w [`images/`](../images)) | `historia/05` (opis stanu obecnego), `technologie/03`, `odtwarzanie-i-koszty.md` A i B.2 |
| Implementacja | Tylko fragmenty kluczowe i własne rozwiązania. Kod w całości trafia do załącznika [U1, U15] | Rysunki i listingi to najwyżej 25% pracy [U13]. Trzeba jasno oddzielić pracę autora od cudzych narzędzi [U12, U13] | `historia/03-05`, `technologie/02-iac-gitops-ci.md` (przepływ zmiany) |
| Weryfikacja (omówienie wyników) | Metoda z uzasadnieniem, scenariusze, wyniki, interpretacja. Każdy test powiązany z wymaganiem [U1]. Porównanie z innymi rozwiązaniami [U2]. Opis, z którego ktoś spoza projektu odtworzy system i wyniki [U12] | Wyniki bez interpretacji i brak weryfikacji to typowe zarzuty recenzentów [U12] | `odtwarzanie-i-koszty.md` B (plan testu w B.8) i C (metoda kosztów w C.4); z pomiarów jest tylko pobór mocy (C.1), reszty **brak** (sekcja 6) |
| Wnioski | Stopień realizacji celu, ograniczenia, dalsze prace, krytyczna ocena [U1, U2] | Odnoszą się wprost do celu [DOD] | ograniczenia są rozproszone: B.1 (jeden host), `technologie/04` (monitoring pada razem z klastrem) |
| Dodatki | Instrukcja odtworzenia, pełne raporty z testów, opis załącznika z kodem [U1, U12] | — | `odtwarzanie-i-koszty.md` B.7 (istniejące runbooki) |

Objętość: przepisy SGGW jej nie określają. [DOD] podaje około 30 stron. Wytyczne innych uczelni podają od 25 stron tekstu [U13] przez 40–50 [U5, U9] do 45–60 stron [U14].

## 5. Temat: co trzeba omówić i czym to podeprzeć

Baza wiedzy nie zawiera dziś literatury teoretycznej, a `bibliography.bib` ma 5 wpisów, same kursy i dokumentacja narzędzi. Poniższe źródła mają sprawdzone DOI albo adresy (kod 200). „Brak dostępu” oznacza, że strona blokuje automatyczne pobieranie i adresu nie dało się sprawdzić.

| Obszar | Co praca powinna pokazać | Źródła |
| --- | --- | --- |
| Repatriacja: definicja i rodzaje | Co to jest. Repatriacja pełna a częściowa, czyli wybranych obciążeń. Co w tym projekcie wróciło do domu, a co świadomie zostało w chmurze | IDC: Saroff, „Storm clouds ahead”, 2024 ([link](https://idc.com/resource-center/blog/storm-clouds-ahead-missed-expectations-in-cloud-computing)): tylko 8–9% firm planuje pełną repatriację. Roslan i in., IJACSA 2026, [doi:10.14569/ijacsa.2026.0170737](https://doi.org/10.14569/ijacsa.2026.0170737) (przegląd systematyczny). Tablan, Olariu, INISTA 2025, [doi:10.1109/inista68122.2025.11249515](https://doi.org/10.1109/inista68122.2025.11249515) |
| Motywy repatriacji | Koszt, kontrola, prywatność i suwerenność danych, uzależnienie od dostawcy. Dane rynkowe dotyczą firm, nie gospodarstw domowych; trzeba to zaznaczyć | Wang, Casado, „The Cost of Cloud, a Trillion Dollar Paradox”, a16z 2021 ([link](https://a16z.com/the-cost-of-cloud-a-trillion-dollar-paradox/)); autorzy sami nazywają swoje liczby szacunkami. 37signals „Cloud exit” ([link](https://basecamp.com/cloud-exit)), blog firmowy. Flexera 2026 State of the Cloud ([link](https://info.flexera.com/CM-REPORT-State-of-the-Cloud)). Opara-Martins i in., J. Cloud Computing 2016, [doi:10.1186/s13677-016-0054-z](https://doi.org/10.1186/s13677-016-0054-z) (vendor lock-in). Rozporządzenie (UE) 2023/2854, Data Act ([eur-lex](https://eur-lex.europa.eu/eli/reg/2023/2854/oj)). Wyrok TSUE C-311/18, Schrems II ([curia](https://curia.europa.eu/juris/liste.jsf?num=C-311/18)). Barclays CIO Survey 2024 (83%) ma tylko źródła wtórne, więc go nie cytować |
| Infrastructure as Code | Definicja. Podejście deklaratywne a imperatywne, idempotencja, dryf konfiguracji, powtarzalność. Gdzie w tej taksonomii są Terraform, Ansible i Kustomize | Morris, *Infrastructure as Code*, O'Reilly: wyd. 3 z 2025, ISBN 9781098150358 ([Thoughtworks](https://www.thoughtworks.com/insights/books/infrastructure-as-code-3rd-ed)); wyd. 2 z 2021, ISBN 9781098114671. Rahman, Mahdavi-Hezaveh, Williams, *Inf. Softw. Technol.* 108 (2019) 65–77, [doi:10.1016/j.infsof.2018.12.004](https://doi.org/10.1016/j.infsof.2018.12.004). Humble, Farley, *Continuous Delivery*, 2010, ISBN 9780321601919. Fowler, „SnowflakeServer” ([link](https://martinfowler.com/bliki/SnowflakeServer.html)). Morris, „ImmutableServer” ([link](https://martinfowler.com/bliki/ImmutableServer.html)) |
| GitOps | Cztery zasady i to, jak ArgoCD w układzie app-of-apps je spełnia. Gdzie projekt od nich odstępuje: Terraform w CI działający w modelu push, który instaluje też Cilium i ArgoCD, więc ich podbicia nie idą przez pull ArgoCD | OpenGitOps Principles v1.0.0 ([opengitops.dev](https://opengitops.dev/)). Beetz, Harrer, *IEEE Software* 39(4) 2022, [doi:10.1109/MS.2021.3119106](https://doi.org/10.1109/MS.2021.3119106) |
| Odtwarzanie po awarii | Definicje RTO i RPO. Wartości docelowe dla klas danych i wartości zmierzone | NIST SP 800-34 Rev. 1, §3.2.1, s. 17 ([doi:10.6028/NIST.SP.800-34r1](https://doi.org/10.6028/NIST.SP.800-34r1)). Google SRE Book, rozdz. 17 „Testing for Reliability” i 26 „Data Integrity” ([sre.google](https://sre.google/sre-book/data-integrity/)). ISO/IEC 27031:2025 (płatna, brak dostępu) |
| Kopie zapasowe | Ocena strategii według reguły 3-2-1: czego brakuje i dlaczego | Ruggiero, Heckathorn, „Data Backup Options”, US-CERT 2012 ([pdf](https://www.cisa.gov/sites/default/files/publications/data_backup_options.pdf)). Jako źródło reguły podają Krogha, *The DAM Book*, wyd. 2, 2009, s. 207 |
| Bezpieczeństwo | Model dostępu oparty na tożsamości (Authentik, polityki sieciowe) zestawiony z zasadami zero trust. Sprawdzony testem, nie samym opisem | NIST SP 800-207, §2.1, s. 6–7 ([doi:10.6028/NIST.SP.800-207](https://doi.org/10.6028/NIST.SP.800-207)). CISA Zero Trust Maturity Model v2.0, 2023 ([pdf](https://www.cisa.gov/sites/default/files/2023-04/zero_trust_maturity_model_v2_508.pdf)) |
| Koszty (TCO) | Energia, amortyzacja sprzętu i usługi zewnętrzne zestawione z abonamentami. Analiza wrażliwości, próg opłacalności, koszty pominięte (np. czas autora) | Walker, „The Real Cost of a CPU Hour”, *IEEE Computer* 42(4) 2009, [doi:10.1109/MC.2009.135](https://doi.org/10.1109/MC.2009.135). Często podawane `10.1109/MC.2009.364` to inny artykuł. Kashef, Altmann, „A Cost Model for Hybrid Clouds”, GECON 2011, LNCS 2012, [doi:10.1007/978-3-642-28675-9_4](https://doi.org/10.1007/978-3-642-28675-9_4). Ustawa o PIT, tekst jednolity Dz.U. 2026 poz. 592, zał. 1, KŚT 487 „Zespoły komputerowe”, stawka 30% ([pdf](https://api.sejm.gov.pl/eli/acts/DU/2026/592/text/O/D20260592.pdf)). Taryfa Enea G11 od 1.01.2026: 0,4980 zł/kWh netto, sama energia, bez dystrybucji i VAT ([pdf](https://www.enea.pl/media/6583/taryfa-energii-elektrycznej-dla-odbiorcow-w-grupie-taryfowej-g-od-01012026-r.pdf)) |
| Dostępność | SLI i SLO oraz zmierzona dostępność wybranych usług (pomiar obowiązkowy od decyzji autora 2026-12-08, sekcja 6 pkt 8) | Google SRE Book, rozdz. 4 „Service Level Objectives” ([sre.google](https://sre.google/sre-book/service-level-objectives/)) |
| Podobne rozwiązania | Krytyczne porównanie z otwartymi homelabami GitOps | Nie znaleziono prac dyplomowych ani artykułów o homelabie z IaC. Przykład praktyczny: [khuedoan/homelab](https://github.com/khuedoan/homelab) |

Nie sprawdzono: treści książki Morrisa (numery rozdziałów i stron), norm ISO ani pełnego tekstu artykułu Walkera. Przed cytowaniem trzeba je przeczytać.

## 6. Pomiary i testy (stan 2026-12-08: zrobiony tylko pomiar 5)

Weryfikacja to część, którą recenzenci sprawdzają najdokładniej, a w bazie wiedzy brakuje do niej danych; jest tylko pomiar poboru mocy (pkt 5). Każdy pomiar wiąże się z wymaganiem z części „założenia metodyczne”.

1. **Odbudowa klastra z gita.** Wariant S2 (cały klaster, zdrowy host) albo S1 (jeden węzeł), według planu z `odtwarzanie-i-koszty.md` B.8. Przed testem: `borg create`, `borg check`, wstrzymanie CI, `terraform plan`. Od 2026-12-11 budowa od zera nie wymaga `-var talos_upgrade_gates=false`, a sekrety ręczne Terraform tylko czyta; czy flaga jest potrzebna w S1 i S2, pokaże ten plan (`odtwarzanie-i-koszty.md` B.4 i B.8). Mierzyć czas każdej fazy (`terraform apply` razem z instalacją Ciliuma i ArgoCD, ArgoCD do Synced i Deploymenty potrzebne `Terraform/apps` do Available, [`Terraform/apps`](../../../Terraform/apps), `app-of-apps` do Healthy, odtworzenie danych) i liczbę kroków ręcznych. Sesję zapisać przez `script -T` albo asciinema.
2. **Odtworzenie danych z Borga.** Co najmniej jedna aplikacja z bazą danych, np. Immich albo Authentik przez `pg_restore`. Od PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) `SETUP.md` nie ma poleceń przywracania, bo dotychczasowe nie działały; zostały przygotowanie, lista archiwów i rodziny archiwów (`odtwarzanie-i-koszty.md` B.5). Procedurę trzeba więc najpierw napisać, a sam test ją sprawdzi. Zmierzyć czas i przepustowość. Porównać wartości kontrolne przed i po, np. liczbę zdjęć albo użytkowników.
3. **RPO każdej rodziny archiwów.** `borg list --last 1 --format '{time}'` w chwili testu oraz lista danych, które nie mają kopii.
4. **Dryf.** `terraform plan -detailed-exitcode` na czystym `main` dla [`Terraform/`](../../../Terraform) i [`Terraform/apps/`](../../../Terraform/apps). Plan referencyjny `Terraform/apps` z 2026-12-11, zrobiony przed zmianami PR porządków (plik roboczy, nie w repo), nie był czysty: kończył się błędem providera Authentika na tokenie `pelican-sync` (`no value given for required property date_joined`) i pokazywał stałą zmianę `adguard_config.main` (`dns.allowed_clients`/`disallowed_clients` `[] -> null` i blok `tls`). Ostatni commit PR-a przypina w [`Terraform/apps/.terraform.lock.hcl`](../../../Terraform/apps/.terraform.lock.hcl) provider Authentika 2026.11.0 zamiast 2026.8.2, w tej samej wersji co serwer, który Renovate podbił do 2026.11.0 w [PR #818](https://github.com/ThePhaseless/Interstellar/pull/818); według opisu tego commita błąd `date_joined` pochodził właśnie z tej niezgodności. Planu po tej zmianie nikt nie zapisał, więc nie wiadomo, czy błąd zniknął [nieznane]. Stałej zmiany `adguard_config.main` PR nie naprawia. Wynik pomiaru trzeba opisać razem z tymi znanymi przyczynami albo zmierzyć po ich naprawie. Liczba aplikacji ArgoCD w stanie Synced/Healthy. Udział warstw z B.2 odtwarzanych automatycznie, półautomatycznie i ręcznie.
5. **Pobór mocy (zrobiony).** Eksport z Home Assistanta za 31 dni, 2026-11-07 → 2026-12-08: `sensor.gabinet_serwer_power` i licznik `sensor.gabinet_serwer_summation_delivered`, 84,85 kWh, 113,9 W z licznika, ok. 998 kWh/rok (`odtwarzanie-i-koszty.md` C.1, dane w [`dane/`](dane)). Otwarte: kontrola 24 h równolegle z osobnym watomierzem i spis urządzeń podłączonych do tej samej wtyczki.
6. **Tabele kosztów.** Faktura za prąd (stawka brutto ze wszystkimi opłatami zmiennymi), ceny i daty zakupu części, faktura lub budżet OCI, koszt domeny, abonamenty sprzed repatriacji z datami rezygnacji. Potem wyliczenie według `odtwarzanie-i-koszty.md` C.4: wrażliwość dla 3 wartości mocy i 2 cen prądu oraz próg opłacalności.
7. **Bezpieczeństwo.** Zewnętrzny skan portów z `compute`. Żądanie bez logowania do każdego hosta `*.nerine.dev`, bez nagłówków przeglądarki i z `Sec-Fetch-Mode: navigate`. Hosty za forward-auth Authentika odpowiadają 401 z `WWW-Authenticate: Basic` w pierwszym wariancie (od 2026-12-06) i 302 do `auth.nerine.dev` w drugim. Jellyfin i Immich mają własne OIDC; ich odpowiedź trzeba ustalić w teście. Świadome wyjątki (np. strona logowania) wymienia [`plan/07-weryfikacja.md`](../plan/zrodla/07-weryfikacja.md). Próba obejścia NetworkPolicy z poda w innej przestrzeni nazw. Wyniki w tabeli zestawionej z zasadami NIST SP 800-207.
8. **Dostępność (obowiązkowa, z Grafany i Mimira).** Repo nie ma sondy spoza klastra (ani blackbox-exportera, ani Uptime Kuma). Metryki `up` w Mimirze nie ma: lista dozwolonych metryk w [`alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy) (`keep_dashboard_and_alert_metrics`) jej nie przepuszcza; przepuszcza `traefik_service_requests_total` i `traefik_entrypoint_requests_total`. Autor wskazał dostępność jako cechę do odtworzenia (2026-12-08, plan/02 „Ustalenia autora”), więc ten pomiar przestaje być opcjonalny. Autor wybrał pomiar z Grafany i Mimira zamiast osobnej sondy (2026-12-08); sondy spoza klastra nie będzie. Fakty z repo: Mimir trzyma metryki 90 dni (`compactor_blocks_retention_period: 90d` w [`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml)), Loki 720 h. Ograniczenia tej metody: Mimir działa w tym samym klastrze, więc przy awarii klastra nie ma próbek (luki trzeba liczyć jako niedostępność albo opisać osobno); metryki Traefika nie widzą awarii przed Traefikiem (łącze, router, DNS); dane starsze niż 90 dni znikają, więc okres pomiaru trzeba wyeksportować przed oddaniem; okna testów odbudowy wyłączyć z wyniku.

Odpowiedzi autora potrzebne do tych pomiarów są w `pytania-do-autora.md`, głównie w sekcjach „Najpierw”, „Sprzęt i koszty” i „Dane i kopie”.

## 7. Generatywna sztuczna inteligencja (GSI)

- Zasady korzystania z GSI uzgadnia się z promotorem ([Z93] §4 ust. 3).
- Trzeba podać formę i zakres użycia oraz oznaczyć fragmenty tekstu i obiekty (tabele, wykresy), które powstały z pomocą GSI ([Z93] §4 ust. 4). Treści bez oznaczenia nie są uznawane za treści stworzone przez autora pracy (§5 ust. 1), a ich przypisanie sobie grozi odpowiedzialnością dyscyplinarną (§5 ust. 4).
- Do publicznych narzędzi nie wolno przekazywać danych osobowych, tajemnic ani cudzych utworów ([Z93] §3 ust. 2).
- Treść przejęta bez zmian: cudzysłów lub inne wyróżnienie oraz przypis z producentem, nazwą i wersją narzędzia, modelem i datą ([PO9] §2). Treść przetworzona: odnośnik „Fragment powstał przy wykorzystaniu…” ([PO9] §3). Źródła wskazane przez GSI trzeba sprawdzić ([PO9] §4).
- Jeśli GSI pomagało w planie pracy, wnioskowaniu lub analizie, opis trafia do wstępu ([PO9] §5). Osobny wykaz „Narzędzia generatywnej sztucznej inteligencji” idzie na koniec pracy ([PO9] §6), w szablonie po bibliografii głównej (`\citegsi`, `\bibliographygsi`).
- Promotor może sprawdzić pracę detektorem GSI w JSA ([Z93] §4 ust. 5).
- Ta baza wiedzy i ten plik powstały z pomocą GSI (agenci Claude) i opisują projekt. Jeśli coś z nich wpływa na plan pracy albo analizę, dotyczy tego punkt o wstępie.

## 8. Do ustalenia z promotorem albo dziekanatem

Żadne źródło nie rozstrzyga tych spraw:

1. **Układ rozdziałów:** [Z100] §7 (przegląd literatury w ramach wstępu) czy wzór [WII] (osobny przegląd, a potem „materiał i metodyka”).
2. **Stopka wydziału na stronie tytułowej:** WII czy WZIM. Szablon upstream przeszedł na `\WIItrue`. Lokalny `main.tex:10` ma `\WZIMtrue`.
3. **Krój pisma:** [Z100] wymaga Times New Roman 12 pt. Klasa składa tekst krojem Latin Modern: `lmodern` z `SGGW-thesis.cls:199` nadpisuje `mathptmx` z wiersza 198. [DOD] twierdzi, że drukarnia „raczej” nie odrzuca prac z LaTeX-a. Formalnej zgody nie znaleziono.
4. **Czy kod IaC spełnia wymóg [DOD]**, że oprogramowanie ma być „głównym elementem pracy”.
5. **Dodatkowe wymagania dziekana WII** ([Z100] §7 ust. 2) i formularz recenzji: nie znaleziono ich w sieci. Sprawdzono stronę WII, archiwum WZIM i wzory Centralnego Dziekanatu.
6. **Forma oddania pracy i termin:** [WII] podaje jeden PDF do 20 MB na płycie CD i dwa wydruki dwustronne. Archiwalna lista WZIM wymagała jeszcze wersji DOC/DOCX. Termin złożenia wynika z semestru, w którym kończą się studia: 31 stycznia albo 30 czerwca ([RS] §34 ust. 1). Przedłużyć go może prodziekan, najwyżej o 6 miesięcy, na wniosek studenta zaopiniowany przez promotora ([RS] §34 ust. 2).

## 9. Rozbieżności obecnych plików z wymaganiami

- [`chapters/`](../chapters) ma 7 plików odziedziczonych po starym szkielecie: wstep, technologie, projekt, implementacja, weryfikacja, koszty, podsumowanie. Nie ma osobnego miejsca na cel i zakres ani na przegląd literatury i istniejących rozwiązań, które [Z100] i [DOD] wymieniają jako osobne elementy. Nowy rozdział to nowy plik `chapters/<nazwa>.md` i linia `\include{chapters/<nazwa>}` w `main.tex` (opis w [`docs/thesis/README.md`](../README.md)).
- `main.tex` nie wywołuje `\startchapterfromoddpage` (`SGGW-thesis.cls:234`) po spisie treści, a upstream `main.tex` je wywołuje. Wzór [WII] wymaga, żeby wstęp zaczynał się na stronie nieparzystej.

## Źródła o strukturze prac z innych uczelni

Oznaczenia [U…] z sekcji 4. To wytyczne uczelni technicznych, pomocnicze wobec aktów SGGW.

- [U1] Chrząszcz, „Jak napisać i obronić pracę dyplomową”, Instytut Informatyki PW, 2009–2023 ([pdf](https://ii.pw.edu.pl/content/download/228/1342/file/JNiOPD_230130.pdf))
- [U2] Kraśniewski, „Jak pisać pracę dyplomową?”, WEiTI PW 2020 ([pdf](https://ii.pw.edu.pl/content/download/229/1346/version/1/file/TP-praca_dypl.pdf))
- [U5] Zarządzenie Rektora PG 22/2018 ([pdf](https://pg.edu.pl/files/ftims/2021-03/ZR%2022-2018.pdf))
- [U6] WETI PG, „Wymagania minimalne…”, praca inżynierska ([link](https://eti.pg.edu.pl/documents/176158/461b0722-8dce-421b-99ee-44e100a636a3))
- [U7] WETI PG, to samo dla pracy magisterskiej, z porównaniem „produkt” a „teza” ([link](https://eti.pg.edu.pl/documents/176158/3a5f045f-18e4-4590-a925-689f74c64823))
- [U9] PK WIiT, Uchwała 74/2023, Informatyka, kopia z Wayback ([pdf](https://web.archive.org/web/2025id_/https://it.pk.edu.pl/wp-content/uploads/sites/65/2024/06/Wytyczne_prace_dyplomowe_Informatyka.pdf))
- [U12] UMK WFAiIS, Informatyka Stosowana, 2026 ([pdf](https://www.fizyka.umk.pl/panel/wp-content/uploads/Wytyczne-odnosnie-prac-inz-mgr-na-IS-08042026.pdf))
- [U13] UMK WMiI, prace inżynierskie z informatyki, 2022 ([pdf](https://www.mat.umk.pl/panel/wp-content/uploads/informatyka-zalecenia-prace_inzynierskie.pdf))
- [U14] UZ WIEA, wymagania jednego promotora, 2021 ([pdf](https://staff.uz.zgora.pl/bsulikow/materialy/dyplomy/uwagi2021.pdf))
- [U15] PP, Elektrotechnika, 2022 ([pdf](https://fee.put.poznan.pl/sites/default/files/2022-02/Wytyczne%20na%20temat%20pisania%20prac%20dyplomowych.pdf))
- [U17] UR, Instytut Informatyki, 2025 ([pdf](https://www.ur.edu.pl/files/ur/import/private/113/Informatyka%20i%20ekonometria%20-%20Prace%20dyplomowe/Zasady%20realizacji%20prac%20dylomowych%202025.pdf))
