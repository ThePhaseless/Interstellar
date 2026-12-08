# Ściąga: Przegląd literatury i istniejących rozwiązań

- Rola tej części (hasła): tło literaturowe i podobne rozwiązania; definicje, normy i metody używane dalej; tylko to, co potrzebne w dalszych częściach.
- Wymagania:
  - [Z100] §1 ust. 2 pkt 2: „aktualna literatura naukowa krajowa i/lub zagraniczna” [KB struktura-pracy §3]
  - [Z100] §7: przegląd jako element wstępu; wzór [WII] i [DOD] wydzielają go jako osobną część [KB struktura-pracy §2]
  - [DOD]: przegląd „wymagany”, krytyczny, odniesiony do podobnych rozwiązań; ok. 20 pozycji, min. 15, w tym książki [KB struktura-pracy §3, §4]
  - [U7]: tylko to, co jest potrzebne dalej; wnioski odniesione do celu [KB struktura-pracy §4]
  - [U15]: przegląd nie dłuższy od projektu i testów [KB struktura-pracy §4]
- Orientacyjna objętość: patrz plan/README.md §2
- Uwaga do objętości: z [U15] wynika górna granica: przegląd krótszy niż projekt + weryfikacja.

## Tematy, w kolejności

Kolejność od ogółu do szczegółu. Przy każdym temacie: pytania dla tekstu, źródła (pełny opis raz, dalej skrót autor-rok), co z tego idzie dalej, ostrzeżenia.

### Temat 1 — hasła: chmura, koszty, tło
- Pytania: czym jest model chmurowy z punktu widzenia odbiorcy usług? Skąd biorą się koszty chmury i dlaczego firmy je kwestionują?
- Źródła: brak źródła definicyjnego w §5 (luka, patrz sekcja [DOD]). Tło kosztowe: Wang, Casado 2021 (opis w temacie 3).
- Dalej: tło dla tematu 2 i dla wstępu; sam temat krótki.

### Temat 2 — hasła: repatriacja, definicja, rodzaje, skala
- Pytania: jak literatura definiuje repatriację? Czym różni się pełna od częściowej (wybrane obciążenia)? Jak częste jest każde z tych podejść?
- Źródła:
  - Saroff, „Storm clouds ahead: missed expectations in cloud computing”, IDC, 2024, https://idc.com/resource-center/blog/storm-clouds-ahead-missed-expectations-in-cloud-computing (8–9% firm planuje pełną repatriację)
  - Roslan i in., IJACSA 2026, doi:10.14569/ijacsa.2026.0170737 (przegląd systematyczny)
  - Tablan, Olariu, INISTA 2025, doi:10.1109/inista68122.2025.11249515
- Dalej: definicja „częściowej” potrzebna do tabeli „co wróciło / co zostało” [KB technologie/05 §4.1–4.2]; wniosek z końca §4.2 tam jest, nie kopiować go.
- Ostrzeżenia: IDC to wpis na blogu analityka, nie raport z metodyką. Liczba 8–9% dotyczy firm.

### Temat 3 — hasła: motywy, rynek, ankiety
- Pytania: jakie motywy podaje literatura (koszt, kontrola, prywatność i suwerenność danych, uzależnienie od dostawcy)? Które z nich dotyczą gospodarstwa domowego, a które tylko firm? Jakie ramy prawne stoją za argumentem suwerenności?
- Źródła:
  - Wang, Casado, „The Cost of Cloud, a Trillion Dollar Paradox”, a16z, 2021, https://a16z.com/the-cost-of-cloud-a-trillion-dollar-paradox/
  - 37signals, „Cloud exit”, https://basecamp.com/cloud-exit
  - Flexera, 2026 State of the Cloud Report, https://info.flexera.com/CM-REPORT-State-of-the-Cloud
  - Opara-Martins i in., J. Cloud Computing 2016, doi:10.1186/s13677-016-0054-z (vendor lock-in; pełną listę autorów spisać przy lekturze)
  - Rozporządzenie (UE) 2023/2854 (Data Act), https://eur-lex.europa.eu/eli/reg/2023/2854/oj
  - Wyrok TSUE C-311/18 (Schrems II), https://curia.europa.eu/juris/liste.jsf?num=C-311/18
- Dalej: motywy autora (brak w KB, patrz „Czego brakuje”) zestawione z motywami z literatury; uzależnienie od dostawcy wraca przy usługach, które zostały w chmurze [KB technologie/05 §4.2].
- Ostrzeżenia:
  - a16z: autorzy sami nazywają liczby szacunkami.
  - 37signals: blog firmowy, przypadek jednej firmy.
  - Barclays CIO Survey 2024 (83%): tylko źródła wtórne, nie cytować [KB struktura-pracy §5].
  - Dane rynkowe dotyczą firm, nie domów; zaznaczyć w tekście.
  - Liczb z Flexery ani 37signals nie ma w KB; żadnych nie wpisywać przed lekturą.

### Temat 4 — hasła: IaC, deklaratywność, idempotencja, dryf
- Pytania: jak źródła definiują IaC? Czym różni się podejście deklaratywne od imperatywnego? Co znaczą idempotencja, dryf konfiguracji, serwer „płatek śniegu” i serwer niezmienny? Gdzie w tej taksonomii są Terraform, Ansible i Kustomize?
- Źródła:
  - Morris, *Infrastructure as Code*, O'Reilly, wyd. 3, 2025, ISBN 9781098150358 (https://www.thoughtworks.com/insights/books/infrastructure-as-code-3rd-ed); wyd. 2, 2021, ISBN 9781098114671. Cytować jedno wydanie.
  - Rahman, Mahdavi-Hezaveh, Williams, *Inf. Softw. Technol.* 108 (2019) 65–77, doi:10.1016/j.infsof.2018.12.004
  - Humble, Farley, *Continuous Delivery*, 2010, ISBN 9780321601919
  - Fowler, „SnowflakeServer”, https://martinfowler.com/bliki/SnowflakeServer.html
  - Morris, „ImmutableServer”, https://martinfowler.com/bliki/ImmutableServer.html
- Dalej: pojęcia do założeń metodycznych (wybór narzędzi [KB technologie/02 §1, §3–5]) i do pomiaru dryfu (`terraform plan -detailed-exitcode`) [KB struktura-pracy §6 pkt 4].
- Ostrzeżenia: numerów rozdziałów i stron u Morrisa nie sprawdzono [KB struktura-pracy §5]. Bliki Fowlera to wpisy internetowe, nie recenzowane.

### Temat 5 — hasła: GitOps, zasady, ArgoCD
- Pytania: jakie są cztery zasady OpenGitOps? Jak ArgoCD w układzie app-of-apps je realizuje? Gdzie projekt od nich odstępuje (ręczny bootstrap Ciliuma, Terraform w CI w modelu push) i dlaczego?
- Źródła:
  - OpenGitOps, GitOps Principles v1.0.0, https://opengitops.dev/
  - Beetz, Harrer, *IEEE Software* 39(4) 2022, doi:10.1109/MS.2021.3119106
- Dalej: zasady jako kryteria oceny w projekcie i we wnioskach; odstępstwa w [KB technologie/02 §6] oraz w root CLAUDE.md (Cilium z ArgoCD, faza 0 ręcznie) [plik `CLAUDE.md`].
- Ostrzeżenia: OpenGitOps to specyfikacja społeczności, nie norma.

### Temat 6 — hasła: odtwarzanie, RTO, RPO, testy
- Pytania: jak NIST definiuje RTO i RPO? Jak ustala się wartości docelowe dla klas danych? Co Google SRE mówi o testowaniu odtwarzania i integralności danych?
- Źródła:
  - NIST SP 800-34 Rev. 1, §3.2.1, s. 17, doi:10.6028/NIST.SP.800-34r1
  - Google SRE Book, rozdz. 17 „Testing for Reliability” i 26 „Data Integrity”, https://sre.google/sre-book/data-integrity/ (KB podaje tylko adres; redaktorów i rok spisać przy lekturze)
  - ISO/IEC 27031:2025: płatna, brak dostępu
- Dalej: definicje do wymagań niefunkcjonalnych i do testów odbudowy, odtworzenia z Borga i RPO [KB struktura-pracy §6 pkt 1–3]; plan testu [KB odtwarzanie-i-koszty §B.8].
- Ostrzeżenia: ISO cytować tylko po przeczytaniu.

### Temat 7 — hasła: kopie, 3-2-1, nośniki
- Pytania: co dokładnie mówi reguła 3-2-1 i skąd pochodzi? Które kopie się liczą (snapshoty w tym samym centrum danych, repliki na tych samych dyskach)?
- Źródła:
  - Ruggiero, Heckathorn, „Data Backup Options”, US-CERT, 2012, https://www.cisa.gov/sites/default/files/publications/data_backup_options.pdf
  - Krogh, *The DAM Book*, wyd. 2, 2009, s. 207 (źródło reguły według US-CERT)
- Dalej: ocena strategii („raczej 2-2-1” to [wniosek] KB) [KB technologie/04 §7, ocena względem 3-2-1].
- Ostrzeżenia: Krogh znany tylko z drugiej ręki; cytować dopiero po przeczytaniu albo jako „za: Ruggiero, Heckathorn”.

### Temat 8 — hasła: zero trust, tożsamość, segmentacja
- Pytania: jakie zasady zero trust podaje NIST SP 800-207? Które z nich obejmuje dostęp przez tożsamość (Authentik) i polityki sieciowe, a których projekt nie spełnia? Jak dojrzałość mierzy model CISA?
- Źródła:
  - NIST SP 800-207, §2.1, s. 6–7, doi:10.6028/NIST.SP.800-207
  - CISA, Zero Trust Maturity Model v2.0, 2023, https://www.cisa.gov/sites/default/files/2023-04/zero_trust_maturity_model_v2_508.pdf
- Dalej: kryteria tabeli wyników testu bezpieczeństwa [KB struktura-pracy §6 pkt 7]; model dostępu [KB technologie/03 §12].
- Ostrzeżenia: zasady sprawdzone testem, nie samym opisem [KB struktura-pracy §5].

### Temat 9 — hasła: TCO, energia, amortyzacja, usługi
- Pytania: jakie modele kosztów porównują własny sprzęt z chmurą? Jakie składniki ujmują (energia, amortyzacja, usługi zewnętrzne, praca)? Jak liczy się próg opłacalności i analizę wrażliwości?
- Źródła:
  - Walker, „The Real Cost of a CPU Hour”, *IEEE Computer* 42(4) 2009, doi:10.1109/MC.2009.135
  - Kashef, Altmann, „A Cost Model for Hybrid Clouds”, GECON 2011, LNCS 2012, doi:10.1007/978-3-642-28675-9_4
  - dane wejściowe, nie literatura: ustawa o PIT, Dz.U. 2026 poz. 592, zał. 1, KŚT 487, stawka 30%, https://api.sejm.gov.pl/eli/acts/DU/2026/592/text/O/D20260592.pdf; taryfa Enea G11 od 1.01.2026, 0,4980 zł/kWh netto, https://www.enea.pl/media/6583/taryfa-energii-elektrycznej-dla-odbiorcow-w-grupie-taryfowej-g-od-01012026-r.pdf
- Dalej: uzasadnienie metody z [KB odtwarzanie-i-koszty §C.4]; tabele kosztów [KB struktura-pracy §6 pkt 6].
- Ostrzeżenia:
  - Walker: często podawany `10.1109/MC.2009.364` to inny artykuł; pełnego tekstu nie sprawdzono.
  - Enea: sama energia, bez dystrybucji i VAT.
  - Oba modele są firmowe, nie domowe.

### Temat 10 — hasła: SLI, SLO, dostępność
Uwaga: temat opcjonalny.
- Pytania: czym są SLI i SLO? Czy praca mierzy dostępność, a jeśli nie, czy ten temat w ogóle jest potrzebny?
- Źródła: Google SRE Book, rozdz. 4 „Service Level Objectives”, https://sre.google/sre-book/service-level-objectives/
- Dalej: tylko jeśli powstanie sonda spoza klastra [KB struktura-pracy §6 pkt 8]. Bez pomiaru temat wypada ([U7]).

### Temat 11 — hasła: homelaby, GitOps, porównanie
- Pytania: jakie otwarte homelaby z IaC/GitOps istnieją? Czym ten projekt się od nich różni (repatriacja, odtwarzanie, koszty, model dostępu)? Według jakich kryteriów je porównać?
- Źródła: khuedoan/homelab, https://github.com/khuedoan/homelab. Prac dyplomowych ani artykułów o homelabie z IaC nie znaleziono [KB struktura-pracy §5].
- Dalej: porównanie wymagane przez [DOD] i [U2]; wraca w weryfikacji i we wnioskach.
- Ostrzeżenia: jedno repo nie wystarczy do krytycznego porównania (luka).

## Lista lektur do przeczytania przed pisaniem

Priorytet 1 (recenzowane i normy, cytowane z numerem strony):
1. NIST SP 800-34 Rev. 1, §3.2.1
2. NIST SP 800-207, §2.1
3. Rahman i in. 2019
4. Beetz, Harrer 2022
5. Roslan i in. 2026
6. Tablan, Olariu 2025
7. Opara-Martins i in. 2016
8. Walker 2009 (pełny tekst)
9. Kashef, Altmann 2012

Priorytet 2 (książki):
10. Morris, wyd. 3 (wybrać rozdziały, zanotować strony)
11. Google SRE Book, rozdz. 4, 17, 26
12. Humble, Farley 2010
13. Krogh 2009, s. 207 (jeśli dostępna)

Priorytet 3 (raporty, specyfikacje, akty):
14. OpenGitOps v1.0.0
15. CISA ZTMM v2.0
16. Ruggiero, Heckathorn 2012
17. Data Act, Schrems II (tylko fragmenty o przenoszeniu danych i transferach)
18. Flexera 2026, IDC 2024

Priorytet 4 (blogi i przykłady): Wang, Casado 2021; 37signals; Fowler i Morris (bliki); khuedoan/homelab.

## Wymóg [DOD]: liczba pozycji

Reguła liczenia: dwa wydania Morrisa to jedna pozycja, SRE Book liczy się raz (rozdz. 4, 17, 26), Barclays wykluczony.

| Typ | Pozycje z §5 | Liczba |
| --- | --- | --- |
| Recenzowane | Roslan 2026, Tablan 2025, Opara-Martins 2016, Rahman 2019, Beetz 2022, Walker 2009, Kashef 2012 | 7 |
| Książki | Morris, Humble/Farley, SRE Book, Krogh (z drugiej ręki) | 4 |
| Normy i dokumenty rządowe | NIST 800-34, NIST 800-207, CISA ZTMM, US-CERT 2012, ISO 27031 | 5 |
| Akty prawne i orzeczenia | Data Act, Schrems II, ustawa o PIT | 3 |
| Raporty branżowe, blogi, specyfikacje | IDC, a16z, 37signals, Flexera, Fowler, Morris (bliki), OpenGitOps | 7 |
| Inne | taryfa Enea, khuedoan/homelab | 2 |
| Razem | | 28 |

- Po odjęciu niedostępnych lub nieprzeczytanych (ISO 27031, Krogh) i danych wejściowych, które nie są literaturą (PIT, Enea): 24.
- Rdzeń naukowy (recenzowane + książki bez Kroga + normy bez ISO): 14.
- Liczba formalnie spełnia [DOD] (min. 15, ok. 20).

Luki:
- brak źródeł polskojęzycznych (PIT i taryfa Enea to nie literatura); [Z100] dopuszcza „krajową i/lub zagraniczną”, ale recenzent może zapytać
- brak książki o Kubernetesie i kontenerach (w `bibliography.bib` są tylko kurs i dokumentacja)
- brak źródła definicyjnego o chmurze (temat 1)
- brak literatury o homelabie lub self-hostingu w gospodarstwie domowym; „podobne rozwiązania” opierają się na jednym repo
- aktualność: Walker 2009, Krogh 2009, Humble/Farley 2010, Kashef 2012, US-CERT 2012, Opara-Martins 2016 wobec „aktualnej literatury” [Z100]
- brak źródeł o zarządzaniu sekretami i o wirtualizacji (Proxmox, Talos), jeśli przegląd ma je obejmować (do decyzji, [U7])

## Rysunki i tabele do przygotowania
- tabela porównania z podobnymi rozwiązaniami (kryteria: IaC, GitOps, odtwarzanie, kopie poza domem, model dostępu, koszty)
- tabela zasad OpenGitOps: spełnione / odstępstwo / gdzie w repo
- tabela zasad NIST SP 800-207 do późniejszego wypełnienia wynikami testów (szkielet tu, wyniki w weryfikacji)
- opcjonalnie: taksonomia narzędzi IaC (deklaratywne a imperatywne, Terraform/Ansible/Kustomize)

## Czego brakuje (pomiary, odpowiedzi autora)
- `bibliography.bib` ma 5 wpisów. Klucze: `devops-directive-terraform`, `devops-directive-kubernetes`, `kubernetes-docs`, `github-actions-quickstart`, `ansible-getting-started` [plik `docs/thesis/bibliography.bib`]. Żadna z tych pozycji nie pochodzi z §5; to kursy i dokumentacja. Wszystkie 28 pozycji z §5 trzeba dopiero dopisać.
- Motywy autora do zestawienia z literaturą (temat 3): brak w KB. W pytania-do-autora.md nie ma pytania o ogólny motyw startu homelabu; najbliższe: „Najpierw” (płatne usługi przed homelabem i rezygnacje) oraz „Aplikacje i repatriacja” („Dlaczego 2024-02-11 wyłączyłeś Immicha…”, „Czy telefony domowników robią kopię zdjęć tylko do Immicha…”).
- Co faktycznie zrezygnowano z chmury (do definicji „częściowej”): kolumna „Abonament był / zrezygnowano” to pytanie [KB technologie/05 §4.1].
- Lista kryteriów porównania z podobnymi rozwiązaniami: brak w KB.
- Strony i rozdziały Morrisa, pełny tekst Walkera, ISO 27031: nieprzeczytane [KB struktura-pracy §5].

## Pułapki
- Układ: osobny przegląd (wzór [WII], [DOD]) czy przegląd w ramach wstępu ([Z100] §7) rozstrzyga promotor [KB struktura-pracy §8 pkt 1].
- Przegląd dłuższy od projektu i testów [U15].
- Temat bez dalszego użycia, np. SLO bez pomiaru dostępności, kłóci się z [U7].
- Opis narzędzi „jak w dokumentacji” należy do założeń metodycznych, a i tam jest źle widziany [U1, U2].
- Dane rynkowe o firmach przeniesione wprost na gospodarstwo domowe.
- Cytowanie z drugiej ręki (Krogh, Barclays) i niewłaściwy DOI Walkera.
- Brak krytyki: [DOD] wymaga odniesienia do podobnych rozwiązań, nie samego opisu.
- Powtarzanie treści z założeń metodycznych lub projektu [DOD].
- Zasady GSI: źródła wskazane przez GSI trzeba sprawdzić ([PO9] §4); ta ściąga i baza wiedzy powstały z pomocą GSI [KB struktura-pracy §7].

## Checklista przed oddaniem tej części
- [ ] Każdy temat prowadzi do konkretnego miejsca dalej (wymaganie, test, tabela kosztów, wniosek).
- [ ] Co najmniej 15 pozycji przeczytanych i wpisanych do `bibliography.bib`, w tym książki.
- [ ] Definicje (repatriacja, IaC, GitOps, RTO/RPO, 3-2-1, zero trust) z numerem strony lub sekcji.
- [ ] Przy a16z, 37signals i IDC zaznaczony charakter źródła; Barclays nieużyty.
- [ ] Porównanie z podobnymi rozwiązaniami ma kryteria i ocenę, nie tylko opis.
- [ ] Wnioski z przeglądu odniesione do celu pracy.
- [ ] Objętość mniejsza niż projekt + weryfikacja.
- [ ] Fragmenty powstałe z pomocą GSI oznaczone według [Z93] i [PO9].
