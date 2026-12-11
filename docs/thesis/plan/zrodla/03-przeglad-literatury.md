# Ściąga: Przegląd literatury i istniejących rozwiązań

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [wstep.md](../wstep.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): definicje pojęć używanych dalej, każda ze źródłem; kto definiuje i czym definicje się różnią; podobne rozwiązania z kryteriami porównania; stan prawny potrzebny do zakresu; tylko to, co ma dalsze użycie.
- Granice z innymi częściami [plan/README.md](../README.md) §2, „Granice części”:
  - tu: definicje (chmura, repatriacja, IaC, GitOps, RTO/RPO, 3-2-1, zero trust, TCO, SLI/SLO, prywatność i ochrona danych, dostępność, integralność danych), podobne rozwiązania, stan prawny (ochrona danych, przenoszenie danych z chmury, prawo autorskie przy stosie mediów);
  - nie tu: opis twojego systemu, także „gdzie projekt spełnia albo łamie zasadę X” ([plan/05](05-projekt.md), [plan/07](07-weryfikacja.md)); wybór narzędzi ([plan/04](04-zalozenia-wymagania-technologie.md)); wyniki pomiarów ([plan/07](07-weryfikacja.md), [plan/08](08-koszty.md)); fakty z repo o stosie mediów ([plan/02](02-cel-i-zakres.md), [plan/06](06-implementacja.md)).
- Wymagania:
  - [Z100] §1 ust. 2 pkt 2: praca inżynierska „wykorzystuje aktualną literaturę naukową krajową i/lub zagraniczną” [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3]
  - [Z100] §7: przegląd jako element wstępu; wzór [WII] i [DOD] wydzielają go jako osobną część [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2]
  - [DOD]: przegląd „wymagany”, krytyczny, odniesiony do podobnych rozwiązań; ok. 20 pozycji, min. 15, w tym książki [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3, §4]
  - [U7]: tylko to, co jest potrzebne dalej; wnioski odniesione do celu [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4]
  - [U15]: przegląd nie dłuższy od projektu i testów [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4]
- Objętość: patrz [plan/README.md](../README.md) §2 (6–8 stron). Górna granica z [U15]: krócej niż projekt + weryfikacja.
- Jak czytać tę ściągę:
  - [cytat]: słowa źródła w cudzysłowie, z miejscem (strona, sekcja, artykuł); w pracy cytat w cudzysłowie z przypisem albo własne tłumaczenie oznaczone jako tłumaczenie;
  - [parafraza]: streszczenie twórcy ściągi, nie słowa źródła; nie wstawiać w cudzysłów;
  - [wniosek]: rozumowanie twórcy ściągi, nie teza źródła;
  - [niesprawdzone]: źródła nie przeczytano albo adres nie odpowiadał; nie cytować przed lekturą;
  - [nieznane]: przeczytane źródła tego nie rozstrzygają; pytanie zostaje otwarte;
  - daty dostępu: 2026-12-08, o ile nie podano innej; wszystkie adresy sprawdzono tego dnia (kod HTTP przy źródle, gdy inny niż 200);
  - klucz BibTeX przy każdym źródle (`klucz`), pełny wpis w sekcji „Wpisy BibTeX”.
- Numeracja tematów: do numerów 1–11 odsyłają [plan/01](01-wstep.md) („tematy 2–3”) i [plan/08](08-koszty.md) („temat 9”), więc ich nie zmieniać; prywatność i stan prawny stosu mediów mają numery 12–13. Kolejność w pliku to kolejność pisania.

## Cechy z części 02 a definicje z tej części

Autor ustalił cechy „jakości i zaufania chmury” w kolejności ważności oraz kryterium kosztu [plan/02](02-cel-i-zakres.md), „Ustalenia autora”. Każda cecha potrzebuje definicji ze źródła, zanim dostanie wymaganie i test.

| Cecha (plan/02) | Temat tu | Definicja ze źródła | Używa dalej |
| --- | --- | --- | --- |
| prywatność | 12 | RODO art. 4 pkt 1–2, 9, art. 5 ust. 1 lit. c, f; NIST Privacy Framework (ryzyko prywatności, CT.DP-P1); Karta art. 7–8; Konstytucja RP art. 47, 51 | wymaganie prywatności w [plan/04](04-zalozenia-wymagania-technologie.md); test „kto widzi co” w [plan/07](07-weryfikacja.md) temat 1; [plan/09](09-wnioski.md) cecha C1 |
| odtwarzalność | 4, 5, 6 | IaC (Rahman i in.; Kumara i in.; Fowler), GitOps (OpenGitOps), RTO (NIST SP 800-34) | [plan/07](07-weryfikacja.md) tematy 2–3 (dryf, odbudowa) |
| dostępność | 10 | Avižienis i in. 2004 (availability); SRE Book rozdz. 3–4 (SLI, SLO, wzory dostępności) | [plan/07](07-weryfikacja.md) temat 6 |
| trwałość danych | 6, 7 | brak definicji „durability” w źródłach normowych (NIST: 404); najbliżej: „data integrity” ze słownika NIST, RPO (NIST SP 800-34), reguła 3-2-1 | [plan/07](07-weryfikacja.md) tematy 4–5 |
| bezpieczeństwo dostępu | 8 | NIST SP 800-207 §2, §2.1; CISA ZTMM v2.0 | [plan/07](07-weryfikacja.md) temat 7 |
| kryterium kosztu | 9 | TCO (Ellram 1995); modele chmura a własny sprzęt (Walker 2009; Kashef, Altmann 2012) | [plan/08](08-koszty.md) temat 1 |
| częściowa repatriacja (człon tytułu) | 2, 3 | Roslan i in. 2026; Data Act art. 2 pkt 33–34 | [plan/02](02-cel-i-zakres.md), [plan/08](08-koszty.md), [plan/09](09-wnioski.md) |

## Tematy, w kolejności pisania

### Temat 1 — hasła: chmura obliczeniowa, modele usług i wdrożenia

Punkty do napisania:

1. Definicja normowa: Mell, Grance, „The NIST Definition of Cloud Computing”, NIST SP 800-145, wrzesień 2011, doi:10.6028/NIST.SP.800-145. Klucz `nist-sp800-145`.
   - §2, s. 2 [cytat]: „Cloud computing is a model for enabling ubiquitous, convenient, on-demand network access to a shared pool of configurable computing resources (e.g., networks, servers, storage, applications, and services) that can be rapidly provisioned and released with minimal management effort or service provider interaction. This cloud model is composed of five essential characteristics, three service models, and four deployment models.”
   - §2, s. 2: pięć cech („On-demand self-service”, „Broad network access”, „Resource pooling”, „Rapid elasticity”, „Measured service”) i trzy modele usług (SaaS, PaaS, IaaS) [cytat: nazwy].
   - §2, s. 3, modele wdrożenia [cytat]: „Private cloud. The cloud infrastructure is provisioned for exclusive use by a single organization comprising multiple consumers (e.g., business units). It may be owned, managed, and operated by the organization, a third party, or some combination of them, and it may exist on or off premises.”; „Public cloud. […] It exists on the premises of the cloud provider.”; „Hybrid cloud. The cloud infrastructure is a composition of two or more distinct cloud infrastructures (private, community, or public) that remain unique entities, but are bound together by standardized or proprietary technology that enables data and application portability”.
2. Definicja prawna UE: Data Act, rozporządzenie (UE) 2023/2854, art. 2 pkt 8 [cytat]: „„usługa przetwarzania danych” oznacza świadczoną na rzecz klienta usługę cyfrową umożliwiającą wszechobecny sieciowy dostęp na żądanie do wspólnego zbioru konfigurowalnych, skalowalnych i elastycznych zasobów obliczeniowych o charakterze scentralizowanym, rozproszonym lub wysoce rozproszonym, które mogą być szybko przydzielone i uwolnione przy minimalnym wysiłku pod względem zarządzania lub interakcji z dostawcą usług;” [źródło: http://publications.europa.eu/resource/celex/32023R2854 (dostęp 2026-12-08)]. Klucz `data-act`.
3. Różnica [parafraza]: Data Act powtarza rdzeń definicji NIST (dostęp na żądanie, wspólna pula, szybkie przydzielanie i zwalnianie, minimalny wysiłek), bez podziału na modele usług i wdrożenia; NIST to dokument opisowy, Data Act wiąże dostawców w UE.
4. Pytanie do tekstu: czy homelab spełnia definicję chmury prywatnej z NIST (samoobsługa na żądanie, pula zasobów, elastyczność)? Odpowiedź to [wniosek] do części 05, nie do przeglądu.

Dalej: tło dla tematu 2 (czym jest powrót „z chmury”) i dla wstępu ([plan/01](01-wstep.md)); temat krótki.

Ostrzeżenia: NIST SP 800-145 jest z 2011 r.; w pracy podać, że to wciąż definicja odniesienia, a nie najnowsza literatura (aktualność wymaga [Z100]).

### Temat 2 — hasła: repatriacja, definicja, rodzaje, skala

Punkty do napisania:

1. Definicja z przeglądu systematycznego: Roslan, Ali, Qamar, Zaabar, Yunus, „From Cloud to On-Premises: A Systematic Review of Cloud Repatriation Drivers, Strategies, and Governance Challenges”, International Journal of Advanced Computer Science and Applications 17(7), 2026, s. 410–423, doi:10.14569/ijacsa.2026.0170737, CC BY 4.0; pełny tekst czytany. Klucz `roslan-2026`.
   - Rozbieżność metadanych: w PDF czwarta autorka to „Liyana Safra Zaabar”, Crossref podaje „Liyana Safra”; zakres stron 410–423 jest z PDF (Crossref go nie ma).
   - streszczenie, s. 410 [cytat]: „Cloud repatriation is the migration of workloads from public cloud to private, on-premises, and hybrid clouds.”
   - §I, s. 410 [cytat]: „cloud repatriation (CR), the process of relocating workloads from public clouds to private or hybrid environments”.
   - korpus [cytat]: „124 articles published between 2021 and 2025, 20 key studies were selected”.
   - pełna a częściowa: brak formalnej typologii, ale s. 410 [cytat]: GEICO „adopted a partial workload repatriation to gain economies of scale and have more control over important applications.”; s. 418 [cytat]: „organizations are progressively embracing the idea of selective repatriation, which moves only the latency-sensitive workloads on-premises”; tabela VII, s. 420: „Selective repatriation of latency-sensitive workloads to on-premises” oraz „Cloud-agnostic technologies: Kubernetes, open APIs, and IaC” [cytaty]. Ostatni wiersz łączy oba człony tytułu pracy (IaC i repatriacja) [wniosek].
   - Przegląd dotyczy głównie sektora publicznego i firm.
2. Drugie źródło naukowe (koszt i wydajność): Tablan, Olariu, „Evaluating the Cost-Performance Trade-Offs of Cloud Repatriation”, 2025 International Conference on INnovations in Intelligent SysTems and Applications (INISTA), IEEE, s. 1–6, doi:10.1109/inista68122.2025.11249515. Dostęp: tylko streszczenie (IEEE Xplore płatny, brak wolnej kopii). Klucz `tablan-olariu-2025`.
   - streszczenie [cytat]: „This study investigates the process and implications of repatriating a complex, full-stack e-commerce application from a cloud-based environment to an on-premises infrastructure.”; „The article presents a comparative cost analysis across three deployment models—cloud, on-premises, and hybrid—highlighting the trade-offs and decision-making factors involved in infrastructure repatriation.”
   - Studium przypadku jednej aplikacji (Azure → infrastruktura lokalna). Wyników liczbowych streszczenie nie podaje; nie cytować liczb przed lekturą.
3. Definicja prawna przejścia z chmury do własnej infrastruktury: Data Act, art. 2 [cytaty, źródło jak w temacie 1]:
   - pkt 33: „„lokalna infrastruktura ICT” oznacza infrastrukturę ICT i zasoby obliczeniowe będące własnością klienta, przedmiotem najmu, dzierżawy lub leasingu przez niego, znajdujące się w jego własnym centrum danych i obsługiwane przez tego klienta lub osobę trzecią;”
   - pkt 34: „„zmiana dostawcy” oznacza proces […] w ramach którego klient korzystający z usługi przetwarzania danych przechodzi od korzystania z jednej usługi przetwarzania danych do korzystania z innej usługi tego samego typu lub z innej usługi oferowanych przez innego dostawcę usług przetwarzania danych, lub z lokalnej infrastruktury ICT, w tym poprzez ekstrakcję, transformację i załadowanie danych;”
   - pkt 30: „klient” to „osobę fizyczną lub prawną, która nawiązała stosunek umowny z dostawcą usług przetwarzania danych” [cytat, fragment], czyli także konsument [wniosek].
   - Przejście do „lokalnej infrastruktury ICT” prawo UE nazywa „zmianą dostawcy”; słowa „repatriacja” polski tekst Data Act nie zawiera [wniosek z przeszukania tekstu, 0 wystąpień].
4. Skala zjawiska (dane rynkowe o firmach): Saroff, „Storm Clouds Ahead: Missed Expectations in Cloud Computing”, IDC, blog, 28.10.2024 [źródło: https://www.idc.com/resource-center/blog/storm-clouds-ahead-missed-expectations-in-cloud-computing/ (dostęp 2026-12-08)]. Klucz `idc-saroff-2024`.
   - [cytat]: „Repatriation refers to the process of moving workloads from public cloud environments back to on-premises or private cloud infrastructure.”
   - [cytat]: „According to IDC's Server and Storage Workloads Survey, only 8-9% of companies plan full workload repatriation. Instead, most organizations repatriate specific elements of their workloads, such as production data, backup processes, and compute resources.”
   - Różnica definicji [parafraza]: IDC mówi o powrocie „back” do infrastruktury lokalnej lub chmury prywatnej; Roslan i in. dodają chmurę hybrydową jako cel; Data Act (pkt 3) nie zakłada, że obciążenie było wcześniej lokalne.
5. Repatriacja pełna a częściowa: rozróżnienie potrzebne do tabeli „co wróciło / co zostało” [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1–4.2]; wniosek z końca §4.2 jest tam, nie kopiować go.

Dalej: definicja „częściowej” do zakresu ([plan/02](02-cel-i-zakres.md)) i do tabeli repatriacji w [plan/08](08-koszty.md) i [plan/09](09-wnioski.md) (cecha C8).

Ostrzeżenia:
- Dane rynkowe dotyczą firm, nie gospodarstw domowych; zaznaczyć w tekście.
- IDC to wpis na blogu analityka, nie raport z metodyką.

### Temat 3 — hasła: motywy, uzależnienie od dostawcy, suwerenność danych, rynek

Punkty do napisania:

1. Motywy w literaturze naukowej: czynniki z przeglądu Roslan i in. 2026 (temat 2) [cytat ze streszczenia]: „cost and economic factors, data security and sovereignty, vendor lock-in and portability, performance and latency needs, and governance and exit strategies.” Pytanie do tekstu: które z pięciu czynników mają odpowiednik w gospodarstwie domowym (koszt, prywatność, uzależnienie od dostawcy tak; ład korporacyjny raczej nie) [wniosek].
2. Uzależnienie od dostawcy (vendor lock-in): Opara-Martins, Sahandi, Tian, „Critical analysis of vendor lock-in and its impact on cloud computing migration: a business perspective”, Journal of Cloud Computing 5, art. 4, 2016, 18 s., doi:10.1186/s13677-016-0054-z, CC BY 4.0; pełny tekst czytany. Klucz `opara-martins-2016`.
   - s. 2, podrozdział „Vendor lock-in” [cytat; autorzy przytaczają cudzą definicję, swoje źródło [23]]: „The vendor lock-in problem in cloud computing is the situation where customers are dependent (i.e. locked-in) on a single cloud provider technology implementation and cannot easily move in the future to a different vendor without substantial costs, legal constraints, or technical incompatibilities”.
   - próba: ankieta online, 114 odpowiedzi na 200 zaproszonych firm (57%), plus 12 ankiet papierowych (s. 4); streszczenie podaje tylko 114.
   - wyniki [cytaty]: s. 9 „as many as 71 % of the participants claimed vendor lock-in risks will deter their organisations from adopting more cloud services.”; s. 8 „only 44 % of respondents indicated to have a basic understanding of the term.”
   - Badanie firm z 2016 r.; zaznaczyć wiek i perspektywę biznesową.
3. Koszt jako motyw (źródła branżowe): 
   - Wang, Casado, „The Cost of Cloud, a Trillion Dollar Paradox”, a16z, 27.05.2021 [źródło: https://a16z.com/the-cost-of-cloud-a-trillion-dollar-paradox/ (dostęp 2026-12-08)]. Klucz `wang-casado-2021`. [cytaty]: „several experts we spoke to converged on this "formula": Repatriation results in one-third to one-half the cost of running equivalent workloads in the cloud.”; „You're crazy if you don't start in the cloud; you're crazy if you stay on it.”; firmy po repatriacji „still retained 10 to 30% or more in the cloud.” Kwota „an estimated $100B of market value is being lost” to szacunek autorów. Formalnej definicji repatriacji tekst nie podaje.
   - 37signals: strona https://basecamp.com/cloud-exit (bez daty, dostęp 2026-12-08) [cytat]: „Leaving the cloud will save us ~$10 million over five years”; datowane źródło: Heinemeier Hansson, wpis z 17.10.2024 https://world.hey.com/dhh/our-cloud-exit-savings-will-now-top-ten-million-over-five-years-c7d9b5bd (dostęp 2026-12-08) [cytat]: „For 2024, we've brought the cloud bill down from the original $3.2 million/year run rate to $1.3 million.” Klucz `dhh-2024`. Adres https://37signals.com/cloud-exit zwraca 404.
   - Flexera, *2026 State of the Cloud Report* [źródło: https://info.flexera.com/CM-REPORT-State-of-the-Cloud (dostęp 2026-12-08)], ankieta N=753. Klucz `flexera-2026`. [cytaty]: „After five years of decline, wasted cloud spend increased slightly to 29%, reflecting growing cost complexity from AI and new IaaS and PaaS services.”; „The percentage of cloud-based workloads and cloud-based data that organizations have repatriated each increased by 2 percentage points year over year”. Wartości bezwzględne repatriacji są tylko na wykresach (rys. 11–12); nie przepisywać bez odczytu z raportu. Komunikat prasowy 18.03.2026: https://www.flexera.com/about-us/press-center/flexera-finds-cloud-value-is-rising-while-ai-waste-grows (dostęp 2026-12-08).
4. Przenoszenie danych i opłaty za wyjście z chmury (Data Act):
   - art. 29 ust. 1 [cytat]: „Od dnia 12 stycznia 2027 r. dostawcy usług przetwarzania danych nie nakładają na klienta opłat z tytułu zmiany dostawcy za procedurę zmiany dostawcy.”; ust. 2: od 11.01.2024 do 12.01.2027 opłaty „obniżone” [cytat, fragment]; ust. 3: nie wyższe niż koszty dostawcy „bezpośrednio związanych z danym procesem zmiany dostawcy” [cytat, fragment].
   - art. 2 pkt 36: „opłaty z tytułu zmiany dostawcy” obejmują „opłaty z tytułu wychodzącego ruchu danych” [cytat, fragment].
   - art. 50: rozporządzenie „stosuje się od dnia 12 września 2025 r.” [cytat].
   - motyw 88 [cytat, fragment]: „Nadmiernie wysokie opłaty z tytułu wychodzącego ruchu danych i inne nieuzasadnione opłaty niezwiązane z rzeczywistymi kosztami zmiany dostawcy utrudniają klientom zmianę dostawcy, ograniczają swobodny przepływ danych, mogą ograniczać konkurencję i dają efekt uzależnienia klientów od jednego dostawcy”.
   - art. 23 (rozdział VI „Zmiana dostawcy usług przetwarzania danych”) [cytat, fragment]: dostawcy mają umożliwić klientom zmianę usługi „na usługę tego samego typu świadczoną przez innego dostawcę usług przetwarzania danych, lokalną infrastrukturę ICT lub w stosownym przypadku korzystanie z usług kilku dostawców usług przetwarzania danych równocześnie”.
5. Suwerenność danych i transfery do USA (stan prawny na 2026-12-08):
   - TSUE C-311/18 Facebook Ireland i Schrems („Schrems II”), wyrok z 16.07.2020, ECLI:EU:C:2020:559, sentencja pkt 5 [cytat]: „Decyzja wykonawcza Komisji (UE) 2016/1250 […] w sprawie adekwatności ochrony zapewnianej przez Tarczę Prywatności UE–USA jest nieważna.” [źródło: http://publications.europa.eu/resource/celex/62018CJ0311 (dostęp 2026-12-08); strona sprawy https://curia.europa.eu/juris/liste.jsf?num=C-311/18 (dostęp 2026-12-08)]. Klucz `tsue-schrems-ii`.
   - Następca Tarczy: decyzja wykonawcza Komisji (UE) 2023/1795 z 10.07.2023 stwierdzająca odpowiedni stopień ochrony w ramach ochrony danych UE–USA (Data Privacy Framework), Dz.U. UE L 231 z 20.9.2023, s. 118 [źródło: http://publications.europa.eu/resource/celex/32023D1795 (dostęp 2026-12-08)]. Klucz `decyzja-dpf`.
   - Sąd UE, T-553/23 Latombe/Komisja, wyrok z 3.09.2025, ECLI:EU:T:2025:831: skarga na decyzję 2023/1795 oddalona [źródło: http://publications.europa.eu/resource/celex/62023TJ0553 (dostęp 2026-12-08)]. Klucz `sue-latombe`.
   - Odwołanie do TSUE wniesione 31.10.2025, sprawa C-703/25 P (Dz.U. UE C/2025/6610 z 22.12.2025) [źródło: http://publications.europa.eu/resource/celex/62025CN0703 (dostęp 2026-12-08)]. Wyroku w tej sprawie nie znaleziono 2026-12-08 [niesprawdzone na curia.europa.eu]; przed oddaniem pracy sprawdzić stan sprawy.
   - Wniosek do zaznaczenia jako [wniosek]: Schrems II bez decyzji 2023/1795 opisuje stan nieaktualny; argument suwerenności opiera się dziś na niepewności, czy decyzja przetrwa, nie na braku podstawy transferu.
6. Które motywy dotyczą gospodarstwa domowego, a które tylko firm: pytanie do tekstu; motywy autora są tylko częściowo w [plan/02](02-cel-i-zakres.md) („Ustalenia autora”: cechy i kryterium kosztu), ogólny motyw startu homelabu to pytanie w [plan/01](01-wstep.md) („Od ciebie” pkt 4).

Dalej: motywy autora zestawione z motywami z literatury ([plan/01](01-wstep.md), [plan/02](02-cel-i-zakres.md)); uzależnienie od dostawcy wraca przy usługach, które zostały w chmurze [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2] i przy kryterium licencji w [plan/04](04-zalozenia-wymagania-technologie.md).

Ostrzeżenia:
- a16z: autorzy sami nazywają liczby szacunkami; 37signals: blog firmowy, przypadek jednej firmy.
- Barclays CIO Survey 2024 (83%): tylko źródła wtórne, nie cytować [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].
- Liczb z Flexery ani 37signals nie wpisywać przed lekturą źródła.
- Data Act art. 29 dotyczy dostawców usług przetwarzania danych (IaaS, PaaS, SaaS); czy obejmuje konkretną usługę konsumencką (np. zdjęcia w chmurze), sprawdzić w rozdziale VI rozporządzenia (art. 23–31) przed tezą.

### Temat 12 — hasła: prywatność, dane osobowe, użytek domowy, przepływ danych

Prywatność to cecha nr 1 autora [plan/02](02-cel-i-zakres.md), „Ustalenia autora”; KB nie ma do niej źródła definicyjnego.

Punkty do napisania:

1. Prywatność jako prawo (źródła prawne, poziom ogólny):
   - Konstytucja RP, art. 47 [cytat]: „Każdy ma prawo do ochrony prawnej życia prywatnego, rodzinnego, czci i dobrego imienia oraz do decydowania o swoim życiu osobistym.”; art. 51 ust. 1 [cytat]: „Nikt nie może być obowiązany inaczej niż na podstawie ustawy do ujawniania informacji dotyczących jego osoby.” [źródło: https://eli.gov.pl/api/acts/DU/1997/483/text/O/D19970483.pdf (dostęp 2026-12-08)]; status „obowiązujący” według https://eli.gov.pl/api/acts/DU/1997/483 (dostęp 2026-12-08). Klucz `konstytucja-rp`.
   - Karta praw podstawowych UE, art. 7 [cytat]: „Każdy ma prawo do poszanowania życia prywatnego i rodzinnego, domu i komunikowania się.”; art. 8 ust. 1 [cytat]: „Każdy ma prawo do ochrony danych osobowych, które go dotyczą.” [źródło: Dz.U. UE C 202 z 7.6.2016, s. 389, tekst przez http://publications.europa.eu/resource/celex/12016P%2FTXT (dostęp 2026-12-08)]. Klucz `karta-praw-podstawowych`.
   - Różnica do zaznaczenia [parafraza]: prywatność (art. 7 Karty, art. 47 Konstytucji) jest szersza niż ochrona danych osobowych (art. 8 Karty, RODO); TSUE w Ryneš pkt 28 wiąże wykładnię wyjątku domowego z art. 7 Karty (pkt 3 niżej).
2. Ochrona danych osobowych: definicje z RODO (rozporządzenie (UE) 2016/679; Dz.U. UE L 119 z 4.5.2016, s. 1, sprostowania Dz.U. UE L 127 z 23.5.2018, s. 2 i L 74 z 4.3.2021, s. 35). Cytaty z tekstu skonsolidowanego 02016R0679-20160504, bo sprostowanie z 2018 zmieniło polskie brzmienie art. 4 pkt 1, art. 25 ust. 1 i art. 32 ust. 1 [źródło: http://publications.europa.eu/resource/celex/02016R0679-20160504 (dostęp 2026-12-08)], [źródło: lista zmian w sprostowaniu, http://publications.europa.eu/resource/celex/32016R0679R%2802%29 (dostęp 2026-12-08)]. Klucz `rodo`.
   - art. 4 pkt 1 [cytat]: „„dane osobowe” oznaczają wszelkie informacje o zidentyfikowanej lub możliwej do zidentyfikowania osobie fizycznej […]”; wśród identyfikatorów wymienia „dane o lokalizacji, identyfikator internetowy”. Pierwotne brzmienie z 2016 nie miało słowa „wszelkie”.
   - art. 4 pkt 2: „przetwarzanie” obejmuje m.in. „zbieranie, utrwalanie, […] przechowywanie, […] ujawnianie poprzez przesłanie” [cytat, skrócony].
   - art. 4 pkt 8 [cytat]: „„podmiot przetwarzający” oznacza osobę fizyczną lub prawną, organ publiczny, jednostkę lub inny podmiot, który przetwarza dane osobowe w imieniu administratora;”; art. 4 pkt 9 („odbiorca”): podmiot, „któremu ujawnia się dane osobowe” [cytat]. Te dwa pojęcia odpowiadają kolumnom testu „kto czyta jawnie / kto widzi szyfrogram” w [plan/07](07-weryfikacja.md) temat 1 [wniosek].
   - art. 5 ust. 1 lit. c [cytat]: „adekwatne, stosowne oraz ograniczone do tego, co niezbędne do celów, w których są przetwarzane („minimalizacja danych”);”; lit. f: przetwarzanie „w sposób zapewniający odpowiednie bezpieczeństwo danych osobowych, w tym ochronę przed niedozwolonym lub niezgodnym z prawem przetwarzaniem oraz przypadkową utratą, zniszczeniem lub uszkodzeniem […] („integralność i poufność”)” [cytat].
   - art. 25 ust. 2 [cytat, fragment]: administrator wdraża środki, „aby domyślnie przetwarzane były wyłącznie te dane osobowe, które są niezbędne dla osiągnięcia każdego konkretnego celu przetwarzania”.
   - art. 32 ust. 1 lit. b–d [cytat]: „zdolność do ciągłego zapewnienia poufności, integralności, dostępności i odporności systemów i usług przetwarzania;”, „zdolność do szybkiego przywrócenia dostępności danych osobowych i dostępu do nich w razie incydentu fizycznego lub technicznego;”, „regularne testowanie, mierzenie i ocenianie skuteczności środków technicznych i organizacyjnych mających zapewnić bezpieczeństwo przetwarzania.” Jeden przepis łączy cztery cechy z [plan/02](02-cel-i-zakres.md) (poufność, dostępność, odtworzenie, testowanie) [wniosek].
   - art. 20 ust. 1 (prawo do przenoszenia danych) [cytat, fragment]: osoba ma prawo otrzymać dane „w ustrukturyzowanym, powszechnie używanym formacie nadającym się do odczytu maszynowego” i przesłać je innemu administratorowi; podstawa prawna wyjęcia własnych danych z usługi chmurowej (temat 2).
3. Wyjątek domowy: kiedy RODO nie obowiązuje osoby prywatnej.
   - art. 2 ust. 2 lit. c [cytat]: rozporządzenie nie ma zastosowania do przetwarzania „przez osobę fizyczną w ramach czynności o czysto osobistym lub domowym charakterze;”.
   - motyw 18 [cytat, z Dz.U. UE L 119; sprostowanie z 2018 motywu 18 nie zmienia]: działalność osobista lub domowa to działalność „bez związku z działalnością zawodową lub handlową” i może polegać m.in. na „podtrzymywaniu więzi społecznych oraz działalności internetowej podejmowanej w ramach takiej działalności”; ostatnie zdanie: „Niniejsze rozporządzenie ma jednak zastosowanie do administratorów lub podmiotów przetwarzających, którzy udostępniają środki przetwarzania danych osobowych na potrzeby takiej działalności osobistej lub domowej.” [źródło: http://publications.europa.eu/resource/celex/32016R0679 (dostęp 2026-12-08)].
   - Wniosek do zaznaczenia jako [wniosek], nie jako teza źródła: dostawca chmury, który trzyma zdjęcia osoby prywatnej, podlega RODO (ostatnie zdanie motywu 18); ta sama osoba trzymająca zdjęcia u siebie może być w wyjątku domowym.
   - Granice wyjątku według TSUE. Oba wyroki wykładają art. 3 ust. 2 tiret drugie dyrektywy 95/46/WE, poprzedniczki RODO, nie samo RODO; brzmienie wyjątku w RODO jest takie samo („czysto osobistym lub domowym”):
     - Lindqvist, C-101/01, wyrok z 6.11.2003, ECLI:EU:C:2003:596 (identyfikator rozpoznany w Publications Office), pkt 47 [cytat]: wyłączenie obejmuje „wyłącznie działania wchodzące w zakres życia prywatnego lub rodzinnego jednostki, co w sposób oczywisty nie ma miejsca w przypadku przetwarzania danych osobowych polegającego na ich opublikowaniu w Internecie w taki sposób, że staną się one dostępne dla nieograniczonej liczby osób.” [źródło: http://publications.europa.eu/resource/celex/62001CJ0101.POL (dostęp 2026-12-08)]. Klucz `tsue-lindqvist`.
     - Ryneš, C-212/13, wyrok z 11.12.2014, ECLI:EU:C:2014:2428: pkt 29 wyjątek „musi podlegać ścisłej wykładni”; pkt 33 [cytat]: nadzór kamer, który „rozciąga się choćby częściowo na przestrzeń publiczną i tym samym jest skierowany poza sferę prywatną osoby dokonującej w ten sposób przetwarzania danych”, nie jest czynnością o czysto osobistym lub domowym charakterze [źródło: http://publications.europa.eu/resource/celex/62013CJ0212 (dostęp 2026-12-08)]. Klucz `tsue-rynes`.
   - Pytanie otwarte, bez źródła rozstrzygającego [nieznane]: czy usługi udostępniane znajomym spoza domu (konta logujące się przez Google) to jeszcze podtrzymywanie więzi społecznych, czy już udostępnianie środków przetwarzania w rozumieniu motywu 18 [parafraza]. Fakty o dostępie znajomych są w [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §3.4]; ocena należy do zakresu ([plan/02](02-cel-i-zakres.md)), nie do tej części.
4. Prywatność jako ryzyko (ujęcie inżynierskie): NIST Privacy Framework v1.0, 16.01.2020, doi:10.6028/NIST.CSWP.01162020. Klucz `nist-privacy-framework`.
   - §1.2.1, s. 3 [cytat]: „privacy risks can also arise by means unrelated to cybersecurity incidents”; podejście: „consider privacy events as potential problems individuals could experience arising from system, product, or service operations with data […] through a complete life cycle from data collection through disposal”.
   - Dodatek B (słownik), s. 30 [cytat]: „Privacy Risk: The likelihood that individuals will experience problems resulting from data processing, and the impact should they occur.”; „Problematic Data Action: A data action that could cause an adverse effect for individuals.”
   - Dodatek A, podkategoria CT.DP-P1, s. 24 [cytat]: „Data are processed to limit observability and linkability (e.g., data actions take place on local devices, privacy-preserving cryptography).” Przykład w nawiasie pasuje do repatriacji danych do domu i do szyfrowanych kopii [wniosek].
   - §1.2.1, s. 3 [parafraza]: przykład z inteligentnymi licznikami prądu, których szczegółowe dane o zużyciu w domu mogą zdradzać zachowanie domowników; dotyczy też danych o poborze mocy z Home Assistanta, jeśli trafiają do chmury [wniosek].
5. Różnice między ujęciami [parafraza]:
   - RODO: kategorie prawne (dane osobowe, administrator, podmiot przetwarzający, odbiorca) i zasady (minimalizacja, poufność); obowiązki ma administrator;
   - NIST PF: prywatność jako ryzyko dla osób, także bez naruszenia bezpieczeństwa; dobrowolne ramy dla organizacji, bez mocy prawnej w Polsce;
   - Karta i Konstytucja: prawo podstawowe, punkt wyjścia dla obu.
   - Test w [plan/07](07-weryfikacja.md) temat 1 („kto poza autorem i użytkownikami może odczytać każdą kategorię danych w postaci jawnej”) mierzy poufność wobec stron trzecich i obserwowalność danych, czyli bliżej NIST PF (CT.DP-P1) i art. 5 ust. 1 lit. f RODO niż pełnej definicji prywatności [wniosek]. Która definicja jest kryterium, decydujesz ty („Od ciebie”).
6. Źródła naukowe o przechowywaniu danych osobowych u siebie: Janssen, Cobbe, Singh, „Personal information management systems: a user-centric privacy utopia?”, Internet Policy Review 9(4), 2020, doi:10.14763/2020.4.1536, licencja CC BY 3.0 DE; pełny tekst czytany, czasopismo bez paginacji, strony to strony PDF. Klucz `janssen-2020`.
   - §1, s. 2 [cytat]: „Personal data stores (PDSs), otherwise known as personal information management systems (PIMS), represent one class of such technology, focused on data management. In essence, a PDS equips an individual (user) with a technical system for managing their data (a 'device').”
   - §2, s. 3 [cytat]: „PDSs represent a class of data management technologies that seek to localise data capture, storage and the computation over that data towards the individual.”
   - §2, s. 4–5: urządzenia bywają w chmurze albo fizyczne („a box or hub”), a dostawcy oferują od samego kodu „for users to compile and self-manage the operation of their devices” po pełną infrastrukturę [cytat, fragmenty].
   - krytyka, streszczenie [cytat]: „We show that, despite the purported benefits of PDSs, many of the systemic issues of online/data ecosystems remain.”; §5, s. 19 [cytat]: „PDSs therefore remain firmly grounded in the logic of 'privacy self-management'”; „they put too much onus on the individual and not enough focus on the business models”.
   - Do tekstu: przechowywanie danych u siebie nie rozwiązuje samo problemów prywatności; argument do krytycznej oceny własnego rozwiązania [wniosek]. Recenzowanego artykułu o prywatności w homelabie nie znaleziono (wyszukiwanie 2026-12-08).
7. ENISA (źródło instytucjonalne UE): Danezis, Domingo-Ferrer, Hansen, Hoepman, Le Métayer, Tirtea, Schiffner, *Privacy and Data Protection by Design – from policy to engineering*, ENISA, grudzień 2014 (na okładce; Publications Office: 2014; strona ENISA: 12.01.2015), ISBN 978-92-9204-108-3, doi:10.2824/38623 (DOI rozwiązuje się do op.europa.eu, dostęp 2026-12-08). Klucz `enisa-privacy-by-design`.
   - rozdz. 1, s. 2 [cytat]: „Cavoukian coined the term "Privacy by Design", that is, privacy should be taken into account throughout the entire engineering process from the earliest design stages to the operation of the productive system.”
   - rozdz. 2, s. 3 [cytat]: „privacy by design is neither a collection of mere general principles nor can it be reduced to the implementation of PETs. In fact, it is a process involving various technological and organisational components, which implement privacy and data protection principles.”
   - Raport odnosi się do art. 23 projektu RODO z 2012 r.; w ostatecznym tekście to art. 25 (pkt 2 wyżej).
   - Uzupełniająco: ENISA, *Cloud Security Guide for SMEs*, kwiecień 2015, ISBN 978-92-9204-122-9, doi:10.2824/508412; s. 4 [cytat]: „It is not uncommon for SMEs to be confused about their responsibilities concerning security, for example, who makes backups of data or software, which type of failover/redundancy is offered by the provider and what needs to be done still by the customer.” Klucz `enisa-cloud-smes`. Użyć tylko, jeśli praca porównuje odpowiedzialność za kopie w chmurze i w domu.

Dalej:
- definicja do wymagania prywatności w [plan/04](04-zalozenia-wymagania-technologie.md) i do kryterium testu w [plan/07](07-weryfikacja.md) temat 1 (kryterium tam jeszcze otwarte);
- art. 32 ust. 1 lit. c–d RODO wraca przy odtwarzaniu i testach (tematy 6–7);
- wyjątek domowy wraca w zakresie ([plan/02](02-cel-i-zakres.md)) przy użytkownikach spoza domu.

Ostrzeżenia:
- Wyroki Lindqvist i Ryneš dotyczą dyrektywy 95/46/WE; przy cytowaniu napisać, że chodzi o poprzednie brzmienie tego samego wyjątku.
- Art. 4 pkt 1 RODO cytować w brzmieniu po sprostowaniu („wszelkie informacje”); EUR-Lex odpowiadał kodem 202 (strona weryfikacji), teksty czytano przez Publications Office.
- Nie przesądzać w pracy, czy homelab mieści się w wyjątku domowym; źródła tego nie rozstrzygają (pkt 3).
- NIST PF to dokument dobrowolny dla organizacji w USA; pokazuje ujęcie inżynierskie, nie obowiązek.

### Temat 4 — hasła: IaC, deklaratywność, idempotencja, dryf, serwer „płatek śniegu”

Punkty do napisania:

1. Definicje IaC; trzy brzmienia ze źródeł czytanych (Rahman i in., Kumara i in., Fowler) i książka nieczytana (Morris):
   - Rahman, Mahdavi-Hezaveh, Williams, „A systematic mapping study of infrastructure as code research”, Information and Software Technology 108 (2019) 65–77, doi:10.1016/j.infsof.2018.12.004. Czytany preprint autorów (wersja zgłoszona do IST 10.12.2018), nie wersja wydawnicza; cytować z sekcją, bez strony IST. Klucz `rahman-2019`.
     - streszczenie i §1 [cytat]: „Infrastructure as code (IaC) is the practice to automatically configure system dependencies and to provision local and remote instances.”
     - [cytat]: „we identify 32 publications related to IaC”; cztery obszary: „(i) framework/tool for infrastructure as code; (ii) adoption of infrastructure as code; (iii) empirical study related to infrastructure as code; and (iv) testing in infrastructure as code.”
     - Nie cytować liczb z wcześniejszej wersji arXiv 1807.04872 („Where Are The Gaps?…”: 31 publikacji, inne liczby).
   - Kumara, Garriga, Urbano Romeu, Di Nucci, Palomba, Tamburri, van den Heuvel, „The do's and don'ts of infrastructure code: A systematic gray literature review”, Information and Software Technology 137 (2021) 106593, doi:10.1016/j.infsof.2021.106593, CC BY 4.0. Czytany preprint autorów; cytować z sekcją. Klucz `kumara-2021`.
     - streszczenie [cytat]: „Infrastructure-as-code (IaC) is the DevOps tactic of managing and provisioning software infrastructures through machine-readable definition files, rather than manual hardware configuration or interactive configuration tools.”
     - §5.2.4 [cytat]: „Infrastructure-as-Code (IaC) is a model for provisioning and managing a computing environment using the explicit definition of the desired state of the environment in source code and applying software engineering principles, methodologies, and tools.”
     - §5.2.1, idempotencja [cytat]: „Idempotence of a task makes the multiple executions of it yielding the same result.”
     - §5.2.2, deklaratywne a imperatywne [cytat]: „In the declarative model, the developers define the desired end state of the environment and let IaC tools determine how to achieve the defined state. In the imperative model, the developers need to specify the process that transforms the current state of the environment to the desired end state as an ordered set of steps. Puppet uses a declarative style, whereas Chef and Ansible use an imperative style.”
   - Fowler, „InfrastructureAsCode”, bliki, 1.03.2016 [źródło: https://martinfowler.com/bliki/InfrastructureAsCode.html (dostęp 2026-12-08)] [cytat]: „Infrastructure as code is the approach to defining computing and network infrastructure through source code that can then be treated just like any software system.” Klucz `fowler-iac`.
   - Morris, *Infrastructure as Code*, O'Reilly: wyd. 3, marzec 2025, ISBN 9781098150358 (podtytuł według Open Library: „Designing and Delivering Dynamic Systems for the Cloud Age”; [źródło: https://www.thoughtworks.com/insights/books/infrastructure-as-code-3rd-ed (dostęp 2026-12-08)]); wyd. 2, grudzień 2020 według O'Reilly (Open Library podaje 2021), ISBN 9781098114671. Cytować jedno wydanie. Treści książki nie czytano: żadnej definicji Morrisa nie ma w wolnym dostępie, a definicja z bliki „InfrastructureAsCode” jest Fowlera, nie Morrisa (poprawka względem wcześniejszych notatek). Klucz `morris-iac-3`.
   - Różnice [parafraza]: Rahman i in. definiują IaC przez czynność (automatyczna konfiguracja i tworzenie instancji); Kumara i in. przez model z jawnie opisanym stanem docelowym i praktykami inżynierii oprogramowania; Fowler przez kod źródłowy traktowany jak każde oprogramowanie. Tylko Kumara i in. wprost wiążą IaC ze „stanem pożądanym”, tym samym pojęciem co OpenGitOps (temat 5).
2. Taksonomia narzędzi (pytanie do tekstu): Kumara i in. zaliczają Ansible do stylu imperatywnego (§5.2.2). Gdzie są Terraform i Kustomize, źródła nie mówią; nie dopisywać bez źródła (dokumentacja narzędzi należy do [plan/04](04-zalozenia-wymagania-technologie.md)).
3. Serwer ręczny i dryf konfiguracji (bliki, nierecenzowane):
   - Fowler, „SnowflakeServer”, 10.07.2012 [źródło: https://martinfowler.com/bliki/SnowflakeServer.html (dostęp 2026-12-08)] [cytat]: „The first problem with a snowflake server is that it's difficult to reproduce.” Klucz `fowler-snowflake`.
   - Fowler, „PhoenixServer”, 10.07.2012 [źródło: https://martinfowler.com/bliki/PhoenixServer.html (dostęp 2026-12-08)] [cytat]: „The primary advantage of using phoenix servers is to avoid configuration drift: ad hoc changes to a systems configuration that go unrecorded.” Klucz `fowler-phoenix`.
   - Morris, „ImmutableServer”, 13.06.2013 [źródło: https://martinfowler.com/bliki/ImmutableServer.html (dostęp 2026-12-08)] [cytat]: „An Immutable Server is the logical conclusion of this approach, a server that once deployed, is never modified, merely replaced with a new updated instance.” Klucz `morris-immutable`.
   - Morris, „ConfigurationSynchronization”, 13.06.2013 [źródło: https://martinfowler.com/bliki/ConfigurationSynchronization.html (dostęp 2026-12-08)] [cytat]: „If someone makes a change to a server outside the tool, it will be reverted to the centrally specified configuration the next time the server is synchronized.” Klucz `morris-sync`. Bliki „ConfigurationDrift” nie istnieje (404).
4. Humble, Farley, *Continuous Delivery*, Addison-Wesley 2010, ISBN 9780321601919 (potwierdzone w Open Library; treści książki nie czytano). Klucz `humble-farley-2010`. Pokrewne zdanie, ze strony autorów, nie z książki [źródło: https://continuousdelivery.com/principles/ (dostęp 2026-12-08)]: „try and get every change in version control as far towards release as we can” [cytat, fragment].
5. Polskie źródło recenzowane o orkiestracji kontenerów (tło, jeśli przegląd ma objąć Kubernetesa): Pankowski, Powroźnik, „Porównanie platform do orkiestracji kontenerów aplikacji” (tytuł angielski w Crossref: „Comparison of application container orchestration platforms”), Journal of Computer Sciences Institute 29 (2023) 383–390, doi:10.35784/jcsi.3823, CC BY-SA 4.0, tekst po polsku, czytany. §6, s. 389 [cytat]: „Złożona architektura Kubernetes oraz Apache Mesos może czasami powodować znaczne obciążenie, co może wpływać na ich wydajność. Przodują one pod względem funkcjonalności.” Klucz `pankowski-2023`.
6. Kubernetes na małym sprzęcie (tło): Koziolek, Eskandani, „Lightweight Kubernetes Distributions: A Performance Comparison of MicroK8s, k3s, k0s, and Microshift”, ICPE '23, ACM, s. 17–29, doi:10.1145/3578244.3583737; tylko streszczenie (PDF ACM zablokowany dla automatów) [cytat]: „there is an increasing interest to use container orchestration frameworks not only in data centers, but also on resource-constrained hardware, such as Internet-of-Things devices, Edge gateways, or developer workstations.” Klucz `koziolek-2023`.

Dalej: pojęcia do założeń (kryterium deklaratywności przy wyborze narzędzi w [plan/04](04-zalozenia-wymagania-technologie.md)); dryf i odbudowa w [plan/07](07-weryfikacja.md) tematy 2–3; ewolucja od serwera ręcznego w [plan/06](06-implementacja.md) i [plan/01](01-wstep.md). Fakty o narzędziach projektu: [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §1, §3–5]; pomiar dryfu (`terraform plan -detailed-exitcode`): [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 4].

Ostrzeżenia:
- Bliki Fowlera i Morrisa to wpisy internetowe, nie recenzowane; Rahman i in. oraz Kumara i in. to źródła naukowe do tych samych pojęć.
- Rahman i Kumara czytano w preprintach: cytować sekcję, nie stronę wydawniczą, albo sprawdzić strony w wersji z biblioteki.
- Morrisa nie cytować z numerem strony przed lekturą.

### Temat 5 — hasła: GitOps, stan pożądany, uzgadnianie, model pull

Punkty do napisania:

1. Specyfikacja społeczności: OpenGitOps, „GitOps Principles v1.0.0”, tag `v1.0.0` opublikowany 8.10.2021 [źródło: https://opengitops.dev/ (dostęp 2026-12-08)], [źródło: https://raw.githubusercontent.com/open-gitops/documents/v1.0.0/PRINCIPLES.md (dostęp 2026-12-08)]; licencja treści CC BY 4.0 według `LICENSE.md` na `main`. Cytować tag `v1.0.0`, bo gałąź `main` dodała później hasło „Pull” do słownika. Klucz `opengitops-v1`.
   - [cytat]: „GitOps is a set of principles for operating and managing software systems.” i „The desired state of a GitOps managed system must be:”
   - cztery zasady [cytat]: 1. Declarative: „A system managed by GitOps must have its desired state expressed declaratively.” 2. Versioned and Immutable: „Desired state is stored in a way that enforces immutability, versioning and retains a complete version history.” 3. Pulled Automatically: „Software agents automatically pull the desired state declarations from the source.” 4. Continuously Reconciled: „Software agents continuously observe actual system state and attempt to apply the desired state.”
   - słownik v1.0.0, „Desired State” [cytat]: „The aggregate of all configuration data that is sufficient to recreate the system so that instances of the system are behaviourally indistinguishable. This configuration data generally does not include persistent application data, eg. database contents”. Według tej definicji dane aplikacji nie są częścią stanu pożądanego, więc odtwarzalność z gita nie obejmuje danych; dane to tematy 6–7 [wniosek].
   - słownik, „Drift” [cytat]: „When a system's actual state has moved or is in the process of moving away from the desired state, this is often referred to as drift.”; „Reconciliation” [cytat]: „The process of ensuring the actual state of a system matches its desired state.”
2. Źródło recenzowane: Beetz, Harrer, „GitOps: The Evolution of DevOps?”, IEEE Software 39(4), 2022, s. 70–75, doi:10.1109/MS.2021.3119106. Dostęp: tylko streszczenie (brak wolnej kopii). Klucz `beetz-harrer-2022`.
   - streszczenie [cytat]: „Since neither DevOps nor GitOps has a standard definition, we synthesize one for each and compare them by their key elements.”
   - Czy artykuł omawia model push i pull, nie sprawdzono. Strona gitops.tech tych samych autorów (z Kammerem) to inny, nierecenzowany tekst: „GitOps is a way of implementing Continuous Deployment for cloud native applications.”; „There are two ways to implement the deployment strategy for GitOps: Push-based and Pull-based deployments.” [cytaty; źródło: https://www.gitops.tech/ (dostęp 2026-12-08)]. Klucz `gitops-tech`.
3. Źródło recenzowane, badanie: Shrestha, Nur Ali, „Configuration Management in Kubernetes Environments: A GitOps Approach”, 2024 IEEE/ACM 17th International Conference on Utility and Cloud Computing (UCC), s. 497–502, doi:10.1109/ucc63386.2024.00077; czytany rękopis przyjęty do druku z repozytorium OsloMet (dostęp 2026-12-08): https://hdl.handle.net/11250/3186414 ; możliwe, że to praca warsztatowa w tomie UCC (nie sprawdzono). Klucz `shrestha-2024`.
   - [cytat]: „GitOps [13] offers a solution to these challenges by leveraging Git repositories as the single source of truth for managing system configurations.”; o Argo CD: „It uses a pull-based operation to implement GitOps”.
   - wynik [parafraza]: w ich eksperymencie GitOps usuwał dryf konfiguracji szybciej niż Ansible.
4. Różnice [parafraza]: OpenGitOps definiuje GitOps przez cztery właściwości stanu pożądanego, bez wskazania gita (git to „canonical example” magazynu stanu, hasło „State Store”); gitops.tech przez sposób wdrażania (Continuous Deployment); Shrestha i Nur Ali przez git jako „single source of truth”. Tylko OpenGitOps wymaga modelu pull (zasada 3).

Dalej: zasady jako kryteria w założeniach ([plan/04](04-zalozenia-wymagania-technologie.md)) i w ocenie we wnioskach ([plan/09](09-wnioski.md)); dryf w [plan/07](07-weryfikacja.md) temat 2. Gdzie projekt odstępuje od zasad (ręczny bootstrap Ciliuma, Terraform w CI w modelu push): opis systemu, należy do [plan/05](05-projekt.md) i [plan/07](07-weryfikacja.md); fakty w [KB [technologie/02-iac-gitops-ci.md](../../knowledge-base/technologie/02-iac-gitops-ci.md) §6] i w [`CLAUDE.md`](../../../../CLAUDE.md).

Ostrzeżenia:
- OpenGitOps to specyfikacja społeczności, nie norma.
- Beetz i Harrer: bez lektury pełnego tekstu cytować tylko streszczenie.

### Temat 6 — hasła: odtwarzanie, RTO, RPO, MTD, testy odtworzenia

Punkty do napisania:

1. Definicje RTO i RPO: NIST SP 800-34 Rev. 1, Swanson, Bowen, Phillips, Gallup, Lynes, „Contingency Planning Guide for Federal Information Systems”, maj 2010 (z erratą z 21.05.2010), doi:10.6028/NIST.SP.800-34r1. Klucz `nist-sp800-34`. Ten sam dokument podaje trzy brzmienia, różnią się słowem „can”/„must” i zakresem:
   - §3.2.1, s. 17 [cytat]: „RTO defines the maximum amount of time that a system resource can remain unavailable before there is an unacceptable impact on other system resources, supported mission/business processes, and the MTD.”
   - §3.2.1, s. 17 [cytat]: „The RPO represents the point in time, prior to a disruption or system outage, to which mission/business process data can be recovered (given the most recent backup copy of the data) after an outage. Unlike RTO, RPO is not considered as part of MTD. Rather, it is a factor of how much data loss the mission/business process can tolerate during the recovery process.”
   - §3.2.1, s. 17 [cytat]: MTD to „the total amount of time the system owner/authorizing official is willing to accept for a mission/business process outage or disruption and includes all impact considerations”; „the RTO must normally be shorter than the MTD”.
   - dodatek B (wzór BIA), s. B-3 [cytat]: RPO to punkt w czasie, „to which mission/business process data must be recovered (given the most recent backup copy of the data) after an outage” („must” zamiast „can”).
   - dodatek G (słownik), s. G-2 [cytat]: „Recovery Point Objective: The point in time to which data must be recovered after an outage.”; „Recovery Time Objective: The overall length of time an information system’s components can be in the recovery phase before negatively impacting the organization’s mission or mission/business processes.”
   - Różnica [parafraza]: w §3.2.1 RPO opisuje, do jakiego punktu dane da się odtworzyć z ostatniej kopii (właściwość systemu); w słowniku i wzorze BIA, do jakiego punktu trzeba je odtworzyć (wymaganie). W pracy rozdzielić wartość docelową (wymaganie w [plan/04](04-zalozenia-wymagania-technologie.md)) od zmierzonej ([plan/07](07-weryfikacja.md) tematy 3 i 5).
2. Wymóg testowania odtworzenia w prawie: RODO art. 32 ust. 1 lit. c–d (cytaty w temacie 12, pkt 2).
3. Google SRE Book, rozdz. 17 i 26: Beyer, Jones, Petoff, Murphy (red.), *Site Reliability Engineering: How Google Runs Production Systems*, O’Reilly 2016, ISBN 978-1-491-92912-4; wersja online na licencji CC BY-NC-ND 4.0 (stopka strony: „Copyright © 2017”, przedmowa: „Copyright 2016”). Klucz `sre-book`. Strona https://sre.google/books/ wymienia też nowe, drugie wydanie (sześcioro redaktorów); jego roku i ISBN nie sprawdzono, cytaty niżej są z wydania pierwszego.
   - rozdz. 26 „Data Integrity: What You Read Is What You Wrote” (autorzy rozdziału: Raymond Blum, Rhandeev Singh) [źródło: https://sre.google/sre-book/data-integrity/ (dostęp 2026-12-08)] [cytat]: „No one really wants to make backups; what people really want are restores.”; „The most important difference between backups and archives is that backups can be loaded back into an application, while archives cannot.”; „you only know that you can recover your recent state if you actually do so.”; „automate these tests whenever possible and then run them continuously.”
   - rozdz. 17 „Testing for Reliability” (Alex Perry, Max Luebbe) ma o odtwarzaniu tylko podrozdział „Testing Disaster” [cytat]: „Many disaster recovery tools can be carefully designed to operate offline.” Do testów odtworzenia cytować rozdz. 26, nie 17 (poprawka względem poprzedniej wersji ściągi i [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]).
4. ISO/IEC 27031:2025: płatna, nieczytana; nie cytować [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

Dalej: wartości docelowe RTO/RPO w [plan/04](04-zalozenia-wymagania-technologie.md); pomiary w [plan/07](07-weryfikacja.md) temat 3 (odbudowa, RTO), temat 4 (odtworzenie z Borga), temat 5 (RPO); plan testu [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.8]; pomiary 1–3 w [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 1–3].

Ostrzeżenia:
- NIST SP 800-34 pisze o systemach federalnych USA i procesach „mission/business”; przeniesienie na dom zaznaczyć.
- MTD nie jest potrzebne, jeśli praca nie ustala progu niedostępności; wtedy pominąć ([U7]).

### Temat 7 — hasła: kopie, 3-2-1, integralność i trwałość danych

Punkty do napisania:

1. Reguła 3-2-1: Ruggiero, Heckathorn, „Data Backup Options”, US-CERT, 2012 (wyprodukowane przez Carnegie Mellon University dla US-CERT), s. 1 i powtórzenie na s. 5 [cytat]: „3 – Keep 3 copies of any important file: 1 primary and 2 backups.”, „2 – Keep the files on 2 different media types to protect against different types of hazards.”, „1 – Store 1 copy offsite (e.g., outside your home or business facility).” [źródło: https://www.cisa.gov/sites/default/files/publications/data_backup_options.pdf (dostęp 2026-12-08)]. Klucz `ruggiero-2012`.
   - Adresaci, s. 1 [cytat]: „All computer users, from home users to professional information security officers, should back up the critical data”; źródło wprost obejmuje użytkowników domowych.
   - Pochodzenie reguły, przypis 1 na s. 1: Krogh, *The DAM Book: Digital Asset Management for Photographers*, wyd. 2, O’Reilly 2009, s. 207. Krogha nie czytano; cytować jako „za: Ruggiero, Heckathorn 2012” albo po lekturze.
   - Pytania do tekstu: czy snapshot w tym samym centrum danych albo replika na tych samych dyskach to osobna kopia? Ocena projektu („raczej 2-2-1”) to [wniosek] KB i należy do [plan/07](07-weryfikacja.md) temat 5, nie tutaj [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7].
2. Trwałość danych: źródła normowe nie mają definicji „durability”; słownik NIST nie ma takiego hasła (https://csrc.nist.gov/glossary/term/durability zwraca 404, dostęp 2026-12-08). Najbliższe definicje:
   - słownik NIST, hasło „data integrity” [cytat]: „The property that data has not been changed, destroyed, or lost in an unauthorized or accidental manner.”, źródło hasła: CNSSI 4009-2022 przez NIST SP 1800-25B [źródło: https://csrc.nist.gov/glossary/term/data_integrity (dostęp 2026-12-08)]; inne brzmienia w tym samym haśle (SP 800-57) mówią tylko o zmianie „in an unauthorized manner”, bez utraty. Klucz `nist-glossary-data-integrity`.
   - Avižienis i in. 2004, integrity: §2.3, s. 13 [cytat]: „integrity: absence of improper system alterations.” Dotyczy systemu, nie samych danych; pełny opis źródła w temacie 10.
   - punkt odniesienia po stronie chmury (dokumentacja dostawcy, nie definicja): Amazon S3 FAQ [cytat]: „S3 is designed to provide 99.999999999% (11 nines) data durability. Additionally, S3 stores data redundantly across a minimum of 3 Availability Zones (AZ) by default” [źródło: https://aws.amazon.com/s3/faqs/ (dostęp 2026-12-08)]. „Designed to provide” to deklaracja projektowa, nie gwarancja umowna. Klucz `aws-s3-faq`. Wybór punktu odniesienia należy do [plan/02](02-cel-i-zakres.md).
3. Google SRE Book, rozdz. 26 „Data Integrity”: [cytat]: „What is "data integrity"? When users come first, data integrity is whatever users think it is.”; „We might say data integrity is a measure of the accessibility and accuracy of the datastores needed to provide users with an adequate level of service. But this definition is insufficient.” [źródło: https://sre.google/sre-book/data-integrity/ (dostęp 2026-12-08)]. Różnica [parafraza]: NIST definiuje integralność jako właściwość danych (brak zmiany, zniszczenia, utraty), SRE jako miarę dostępności i poprawności z punktu widzenia użytkownika.

Dalej: ocena strategii kopii w [plan/07](07-weryfikacja.md) temat 5 (tabela 3-2-1); wymaganie kopii poza domem w [plan/04](04-zalozenia-wymagania-technologie.md).

Ostrzeżenia:
- US-CERT 2012 to poradnik instytucji, nie recenzowany artykuł; reguła 3-2-1 nie ma źródła normowego.
- „Trwałość” w pracy zdefiniować przez źródło (pkt 2) albo jawnie jako własną definicję roboczą.

### Temat 10 — hasła: dostępność, SLI, SLO, SLA

Autor wskazał dostępność jako cechę i wybrał pomiar z Grafany (2026-12-08) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8], [plan/07](07-weryfikacja.md) temat 6.

Punkty do napisania:

1. Definicja dostępności, ujęcie teorii niezawodności: Avižienis, Laprie, Randell, Landwehr 2004: „Basic concepts and taxonomy of dependable and secure computing”, IEEE Transactions on Dependable and Secure Computing 1(1), 2004, s. 11–33, doi:10.1109/TDSC.2004.2; pełny tekst czytany (wersja wydawnicza z archiwum uczelnianego). Klucz `avizienis-2004`.
   - §2.3, s. 13 [cytat]: „The original definition of dependability is the ability to deliver service that can justifiably be trusted.”; „availability: readiness for correct service.”; „reliability: continuity of correct service.”; „integrity: absence of improper system alterations.”; „maintainability: ability to undergo modifications and repairs.”
   - §2.3, s. 13 [cytat]: „Security is a composite of the attributes of confidentiality, integrity, and availability, requiring the concurrent existence of 1) availability for authorized actions only, 2) confidentiality, and 3) integrity with 'improper' meaning 'unauthorized.'”
   - Rozbieżność w samym tekście: §2.3 definiuje niezawodność jako zdolność do unikania awarii „more frequent and more severe than is acceptable”, a §4.1 (s. 22) powtarza to z „or” zamiast „and”.
2. Definicja dostępności, ujęcie bezpieczeństwa informacji: słownik NIST, hasło „availability” [cytat]: „Ensuring timely and reliable access to and use of information.” (źródła hasła: FIPS 200 za 44 U.S.C. § 3542; CNSSI 4009-2022; NIST SP 800-53 Rev. 5); drugie brzmienie: „Property of being accessible and usable on demand by an authorized entity.” (NIST SP 800-160 Vol. 1 Rev. 1 za ISO/IEC 7498-2:1989) [źródło: https://csrc.nist.gov/glossary/term/availability (dostęp 2026-12-08)]. Klucz `nist-glossary-availability`. To samo pojęcie w RODO art. 32 ust. 1 lit. b („dostępności i odporności systemów”), temat 12.
3. SLI, SLO, SLA i wzory dostępności: Google SRE Book rozdz. 3 i 4: SRE Book (opis w temacie 6). Klucz `sre-book`.
   - rozdz. 4 „Service Level Objectives” (Chris Jones, John Wilkes, Niall Murphy, Cody Smith) [źródło: https://sre.google/sre-book/service-level-objectives/ (dostęp 2026-12-08)] [cytat]: „An SLI is a service level indicator—a carefully defined quantitative measure of some aspect of the level of service that is provided.”; „An SLO is a service level objective: a target value or range of values for a service level that is measured by an SLI. A natural structure for SLOs is thus SLI ≤ target, or lower bound ≤ SLI ≤ upper bound.”; „SLAs are service level agreements: an explicit or implicit contract with your users that includes consequences of meeting (or missing) the SLOs they contain.”; „if there is no explicit consequence, then you are almost certainly looking at an SLO.”
   - rozdz. 4 [cytat]: „Another kind of SLI important to SREs is availability, or the fraction of the time that a service is usable. It is often defined in terms of the fraction of well-formed requests that succeed, sometimes called yield.”
   - rozdz. 3 „Embracing Risk” (Marc Alvidrez) [źródło: https://sre.google/sre-book/embracing-risk/ (dostęp 2026-12-08)]: dwa wzory (w książce jako obrazki, przepisane): dostępność czasowa = uptime / (uptime + downtime); dostępność zagregowana = udane żądania / wszystkie żądania. [cytat]: „a system with an availability target of 99.99% can be down for up to 52.56 minutes in a year and stay within its availability target”; „we define availability in terms of the request success rate.”
4. Różnice [parafraza]: Avižienis i in. definiują dostępność jako gotowość do poprawnej usługi (miara czasu); SRE dopuszcza miarę czasową i miarę opartą na żądaniach; ujęcie bezpieczeństwa (NIST) mówi o dostępie do informacji, bez miary. Pomiar z Traefika w [plan/07](07-weryfikacja.md) temat 6 to SLI oparty na żądaniach, więc wymaga definicji z SRE, nie czasowej [wniosek].

Dalej: wymaganie dostępności (SLO albo sam wynik) w [plan/04](04-zalozenia-wymagania-technologie.md); pomiar i jego luki w [plan/07](07-weryfikacja.md) temat 6.

Ostrzeżenia:
- SRE Book opisuje praktykę Google; w pracy zaznaczyć skalę.
- Bez wartości SLO ustalonej przed pomiarem temat zostaje przy definicjach i wyniku, bez oceny „spełnione/niespełnione”.

### Temat 8 — hasła: zero trust, tożsamość, najmniejsze uprawnienia

Punkty do napisania:

1. NIST SP 800-207, Rose, Borchert, Mitchell, Connelly, „Zero Trust Architecture”, sierpień 2020, doi:10.6028/NIST.SP.800-207. Klucz `nist-sp800-207`.
   - streszczenie (s. ii) [cytat]: „Zero trust (ZT) is the term for an evolving set of cybersecurity paradigms that move defenses from static, network-based perimeters to focus on users, assets, and resources.”; „Zero trust assumes there is no implicit trust granted to assets or user accounts based solely on their physical or network location (i.e., local area networks versus the internet) or based on asset ownership (enterprise or personally owned).”
   - §2, s. 4, definicja operacyjna [cytat]: „Zero trust (ZT) provides a collection of concepts and ideas designed to minimize uncertainty in enforcing accurate, least privilege per-request access decisions in information systems and services in the face of a network viewed as compromised. Zero trust architecture (ZTA) is an enterprise’s cybersecurity plan that utilizes zero trust concepts and encompasses component relationships, workflow planning, and access policies.”
   - §2.1, s. 6–7, siedem zasad (pogrubione zdania z tekstu) [cytat]: 1. „All data sources and computing services are considered resources.” 2. „All communication is secured regardless of network location.” 3. „Access to individual enterprise resources is granted on a per-session basis.” 4. „Access to resources is determined by dynamic policy—including the observable state of client identity, application/service, and the requesting asset—and may include other behavioral and environmental attributes.” 5. „The enterprise monitors and measures the integrity and security posture of all owned and associated assets.” 6. „All resource authentication and authorization are dynamic and strictly enforced before access is allowed.” 7. „The enterprise collects as much information as possible about the current state of assets, network infrastructure and communications and uses it to improve its security posture.”
   - §2.1, s. 6 [cytat]: „These tenets are the ideal goal, though it must be acknowledged that not all tenets may be fully implemented in their purest form for a given strategy.”
   - §2.1, s. 7, ograniczenie zakresu [cytat]: „These tenets apply to work done within an organization or in collaboration with one or more partner organizations and not to anonymous public or consumer-facing business processes.” Dotyczy to usług dla znajomych spoza domu [wniosek].
2. CISA, „Zero Trust Maturity Model”, wersja 2.0, kwiecień 2023 [źródło: https://www.cisa.gov/sites/default/files/2023-04/zero_trust_maturity_model_v2_508.pdf (dostęp 2026-12-08)]. Klucz `cisa-ztmm`.
   - s. 10 [cytat]: pięć filarów „Identity, Devices, Networks, Applications and Workloads, and Data” oraz trzy zdolności przekrojowe „Visibility and Analytics, Automation and Orchestration, and Governance”.
   - s. 8 [cytat]: „The three stages of the ZTM journey that advance from a Traditional starting point to Initial, Advanced, and Optimal”: trzy etapy postępu od punktu wyjścia „Traditional”, razem cztery nazwane poziomy.
   - s. 9, kryterium poziomu „Traditional” [cytat, fragment]: „manually configured lifecycles […] static security policies […] least privilege established only at provisioning”; „Optimal” [cytat, fragment]: „fully automated, just-in-time lifecycles […] dynamic least privilege access”.
3. Różnice [parafraza]: NIST definiuje zasady i architekturę (co ma być spełnione), CISA daje skalę dojrzałości per filar (jak daleko jest organizacja); oba piszą dla administracji federalnej USA.

Dalej: kryteria tabeli wyników testu bezpieczeństwa w [plan/07](07-weryfikacja.md) temat 7 (brzmienie zasad z §2.1 przepisane wyżej); model dostępu opisuje [plan/05](05-projekt.md). Pomiar: [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 7]; fakty o modelu dostępu: [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12].

Ostrzeżenia:
- Zasady sprawdza test, nie opis [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].
- Tabela „zasada → mechanizm w projekcie” to opis systemu: należy do [plan/05](05-projekt.md) i [plan/07](07-weryfikacja.md), nie tutaj.

### Temat 9 — hasła: TCO, koszt własnego sprzętu a chmura, składniki kosztu

Punkty do napisania:

1. Definicja TCO: Ellram, „Total cost of ownership: an analysis approach for purchasing”, International Journal of Physical Distribution & Logistics Management 25(8), 1995, s. 4–23, doi:10.1108/09600039510099928 (Crossref skraca tytuł do „Total cost of ownership”; pełny tytuł na stronie Emerald). Dostęp: tylko streszczenie (płatny). Klucz `ellram-1995`.
   - streszczenie [cytat, zapis z Crossref]: „Total cost of ownership is a methodology and philosophy which looks beyond the price of a purchase to include many other purchaserelated costs.” W druku najpewniej „purchase-related”; sprawdzić przy lekturze.
   - streszczenie: studium 11 firm; modele „dollar‐based or value‐based” [cytat, fragment].
   - Źródło z zakupów w logistyce, nie z IT; pokazuje pochodzenie pojęcia.
2. Koszt godziny procesora, zakup a najem: Walker, „The Real Cost of a CPU Hour”, Computer (IEEE) 42(4), 2009, s. 35–41, doi:10.1109/MC.2009.135. Dostęp: tylko streszczenie. Klucz `walker-2009`.
   - streszczenie [cytat]: „A proposed modeling tool can quantitatively compare the cost of leasing CPU time from these online services to that of purchasing and using a server cluster of equivalent capability.”
   - Metody (np. NPV) nie sprawdzono, bo pełny tekst jest płatny.
   - Często podawany `10.1109/MC.2009.364` to inny artykuł: Cameron, „My IT Carbon Footprint”, Computer 42(11), s. 99–101.
3. Model kosztu chmury hybrydowej: Kashef, Altmann, „A Cost Model for Hybrid Clouds”, w: Vanmechelen, Altmann, Rana (red.), *Economics of Grids, Clouds, Systems, and Services* (GECON 2011), LNCS 7150, Springer 2012, s. 46–60, doi:10.1007/978-3-642-28675-9_4. Czytana wolna wersja: TEMEP Discussion Paper 2011:82 (paginacja inna; cytować sekcje). Klucz `kashef-altmann-2012`.
   - streszczenie [cytat]: „we cover this gap by suggesting a cost model for hybrid Clouds (i.e., the combinations of a private data center (private Cloud) and the public Cloud).”
   - §2.4 [cytat]: „All 20 cost factors […] are structured and categorized into six groups: electricity, hardware, software, labor, business premises, and service.”
   - §3.3 [parafraza]: koszty stałe (sprzęt, licencje, pomieszczenie) i zmienne w czasie; założenie „a depreciation time of three years” [cytat].
   - Sześć grup kosztów to gotowa lista kontrolna do pytania „czego model kosztu nie ujmuje” (np. praca, pomieszczenie) [wniosek]; sam rachunek należy do [plan/08](08-koszty.md).
4. Przykład porównania z drugiej strony (prace naukowe z kosztem własnego sprzętu): Hossain, Rodrigues, Lopes, „Self-Hosted High-Availability IAM System: A Reproducible Architecture”, CLOSER 2026, SciTePress, s. 217–224, doi:10.5220/0014779200004039, CC BY-NC-ND; tylko streszczenie [cytat]: „Complete infrastructure-as-code artifacts … enable reproducible one-command deployment on commodity hardware … achieving 61% cost reduction versus AWS-managed equivalents.” Klucz `hossain-2026`. Wynik dotyczy jednego systemu IAM.
5. Różnice [parafraza]: Ellram definiuje TCO ogólnie (wszystkie koszty związane z zakupem, nie tylko cena); Walker porównuje dwie opcje dla jednego zasobu (godzina CPU); Kashef i Altmann dają listę składników dla połączenia własnego centrum danych i chmury. Żadne nie dotyczy gospodarstwa domowego.
6. Dane wejściowe do rachunku (ustawa o PIT, KŚT 487, stawka 30%; taryfa Enea G11) nie są literaturą przeglądu; są w [plan/08](08-koszty.md) tematy 2 i 4.

Dalej: uzasadnienie metody w [plan/08](08-koszty.md) temat 1 (odsyła tu jako „temat 9”); [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.4]; tabele kosztów [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 6].

Pytania do tekstu: jak źródła liczą próg opłacalności (po ilu latach własny sprzęt wychodzi taniej) i czy robią analizę wrażliwości? Sprawdzić przy lekturze Walkera i Kashefa z Altmannem; sam rachunek w [plan/08](08-koszty.md).

Ostrzeżenia:
- Wszystkie modele są firmowe; zaznaczyć przeniesienie na dom.
- Walker i Ellram: cytować tylko streszczenia, dopóki nie przeczytasz pełnego tekstu (biblioteka SGGW).
- Aktualność: Ellram 1995, Walker 2009, Kashef 2012; nowsze źródło o koszcie to Tablan, Olariu 2025 (temat 2) i Hossain i in. 2026.

### Temat 13 — hasła: stan prawny stosu mediów (prawo autorskie)

Materiał: [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §1] (przepisy, orzeczenia, doktryna; wszystkie adresy sprawdzone tam 2026-12-08). Tu tylko stan prawny; fakty z repo (seedowanie, brak VPN, dostęp znajomych, §3–§4 tamtego pliku) należą do [plan/02](02-cel-i-zakres.md) i [plan/06](06-implementacja.md). To nie jest porada prawna; miejsca sporne oznaczono jako sporne.

Punkty do napisania:

1. Ustawa z 4.02.1994 o prawie autorskim i prawach pokrewnych, t.j. Dz.U. 2025 poz. 24, zm. Dz.U. 2026 poz. 1296 i 1477 (zmiany nie dotykają przepisów niżej) [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §1.1]; [źródło: https://eli.gov.pl/api/acts/DU/2025/24 (dostęp 2026-12-08)]. Klucz `ustawa-prawo-autorskie`.
   - art. 23 ust. 1 [cytat]: „Bez zezwolenia twórcy wolno nieodpłatnie korzystać z już rozpowszechnionego utworu w zakresie własnego użytku osobistego.”; ust. 2: krąg osób „pozostających w związku osobistym, w szczególności pokrewieństwa, powinowactwa lub stosunku towarzyskiego” [cytat] [KB §1.2].
   - art. 35 [cytat]: „Dozwolony użytek nie może naruszać normalnego korzystania z utworu lub godzić w słuszne interesy twórcy.” [KB §1.2].
   - art. 77 ust. 1: art. 23 nie obejmuje programów komputerowych [KB §1.2].
   - art. 50 pkt 3: publiczne udostępnianie „w taki sposób, aby każdy mógł mieć do niego dostęp w miejscu i w czasie przez siebie wybranym” [cytat]; art. 116 (rozpowszechnianie bez uprawnienia), art. 117, art. 122 (ściganie na wniosek) [KB §1.4].
   - art. 6 ust. 1 pkt 10–11 (techniczne zabezpieczenia), art. 79 ust. 6, art. 118¹ (urządzenia do obchodzenia zabezpieczeń) [KB §1.5].
2. Pobieranie z nielegalnego źródła: TSUE C-435/12 ACI Adam, 10.04.2014, ECLI:EU:C:2014:254, pkt 41 [cytat]: art. 5 ust. 2 lit. b dyrektywy 2001/29 „nie obejmuje on przypadków sporządzania kopii na użytek prywatny z nielegalnego źródła” [KB §1.3]. Klucz `tsue-aci-adam`.
   - W Polsce sporne, bo art. 23 nie odróżnia źródeł [KB §1.3]:
     - Gołba, Rodak, „Nowa przesłanka dozwolonego użytku prywatnego? Legalność kopii źródłowej w świetle art. 23…”, Transformacje Prawa Prywatnego 1/2017, s. 39–73, s. 66 [cytat]: „rozsądniejsze […] wydaje się przyjęcie w Polsce (w tym momencie) obowiązywania wykładni zgodnej z poglądem restrykcyjnym” [źródło: https://journals.law.uj.edu.pl/TPP/article/download/612/330/3409 (dostęp 2026-12-08)]. Klucz `golba-rodak-2017`.
     - Ślęzak, „Głos w sprawie wymogu legalności kopii filmowych w ramach instytucji dozwolonego użytku prywatnego”, Transformacje Prawa Prywatnego 1/2022, s. 77–90, s. 86 [cytat]: „Póki wskazany przepis nie zostanie znowelizowany, należy przyjmować, że dozwolony użytek prywatny obejmuje także »ściąganie« nielegalnych kopii z Internetu” [źródło: https://journals.law.uj.edu.pl/TPP/article/download/1033/615/4514 (dostęp 2026-12-08)]. Klucz `slezak-2022`.
   - Strumieniowanie z nielegalnej strony: TSUE C-527/15 Stichting Brein (Filmspeler), 26.04.2017, sentencja pkt 2 [KB §1.3].
3. Udostępnianie w BitTorrent: TSUE C-597/19 Mircom, 17.06.2021, sentencja pkt 1: wysyłanie pobranych segmentów pliku innym uczestnikom sieci p2p to podawanie do publicznej wiadomości, także gdy odbywa się automatycznie [parafraza; cytat w KB §1.4]; TSUE C-610/15 Ziggo, 14.06.2017, pkt 27 („publiczność”); SO Warszawa-Praga VI Ka 1056/17; SO Gliwice VI Ka 815/13 [KB §1.4]. Klucze `tsue-mircom`, `tsue-ziggo`.
4. Obchodzenie zabezpieczeń przy kopii własnej płyty: sporne [KB §1.5–§1.6]: Kawecki, Kozieł, „Systemy DRM a dozwolony użytek – propozycje zmian”, Internetowy Przegląd Prawniczy TBSP UJ 2012 nr 2(9), s. 15–20, s. 18 [cytat]: „zgodnie z przepisami ustawy […] obchodzenie zabezpieczeń przed kopiowaniem jest nielegalne” [źródło: https://ruj.uj.edu.pl/xmlui/handle/item/50463 (2026-12-08: przekierowanie 301 na https://ruj.uj.edu.pl/handle/item/50463 ; ten adres nie odpowiedział w 30 s z tej maszyny; KB podaje go jako sprawdzony tego samego dnia)]. Klucz `kawecki-koziel-2012`. Pogląd przeciwny (Kępiński, Kleban) znany tylko z drugiej ręki, przez Konopczyńską 2013 [KB §1.5].
5. Polskiego orzeczenia rozstrzygającego kwestię źródła przy art. 23 nie znaleziono [KB §1.3, „nieznane”].

Dalej: zastrzeżenie o stosie mediów w zakresie ([plan/02](02-cel-i-zakres.md)); ograniczenie zastępowania serwisów VOD w kosztach ([plan/08](08-koszty.md)); ograniczenia we wnioskach ([plan/09](09-wnioski.md)). Pytania do promotora: [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §6].

Ostrzeżenia:
- Temat wchodzi do przeglądu tylko wtedy, gdy stos mediów jest w zakresie albo zakres go wyłącza z podaniem powodu ([U7]); decyzja w [plan/02](02-cel-i-zakres.md).
- Teksty TSUE czytano przez Publications Office, bo EUR-Lex i curia nie zwracały treści [KB §7].
- Komentarzy w Legalis/LEX nie sprawdzano [KB §7].

### Temat 11 — hasła: podobne rozwiązania, kryteria porównania

Punkty do napisania:

1. Kryteria porównania (propozycja do wyboru, „Od ciebie”): IaC (narzędzie), GitOps (narzędzie, model pull), system i wirtualizacja, sekrety, kopia poza domem, model dostępu (VPN, tunel, SSO), opisane odtwarzanie po awarii, licencja. Kryteria wynikają z cech z [plan/02](02-cel-i-zakres.md); prywatności i kosztu nie da się ocenić z README cudzych repozytoriów [wniosek].
2. Otwarte repozytoria homelabów (stan z `gh api` 2026-12-08; komórka „?” = README tego nie mówi):

   | Repozytorium | Gwiazdki / licencja / ostatni commit | IaC | GitOps | System / wirtualizacja | Sekrety | Kopia poza domem | Dostęp | Odtwarzanie opisane |
   | --- | --- | --- | --- | --- | --- | --- | --- | --- |
   | khuedoan/homelab https://github.com/khuedoan/homelab | 9766 / GPL-3.0 / 2026-12-06 | OpenTofu + Terragrunt, Nix | Argo CD | NixOS na sprzęcie (PXE) + K3s | OpenBao | Velero → Backblaze B2 | Tailscale albo WireGuard; Cloudflare Tunnel; SSO Kanidm | instrukcja kopii i odtworzenia, testy e2e |
   | onedr0p/home-ops https://github.com/onedr0p/home-ops | 2940 / WTFPL / 2026-12-08 | szablony konfiguracji Talosa | Flux | Talos na sprzęcie (3 × NUC) | External Secrets + 1Password | kopiur → Cloudflare R2 („R2 for off-site backups”) | Cloudflare Tunnel | ? |
   | onedr0p/cluster-template https://github.com/onedr0p/cluster-template | 2844 / MIT / 2026-12-06 | szablony (makejinja) dla Talosa, Kubernetesa i Fluxa | Flux | Talos | SOPS | ? | Cloudflare Tunnel | odtworzenie etcd przez przewodnik Talosa |
   | buroa/home-ops https://github.com/buroa/home-ops | 399 / WTFPL / 2026-12-08 | OpenTofu (Cloudflare, UniFi) | Flux | Talos na sprzęcie | External Secrets + 1Password | kopiur; poza domem ? | cloudflared; operator Tailscale | ? |
   | mitchross/talos-argocd-proxmox https://github.com/mitchross/talos-argocd-proxmox | 92 / brak licencji / 2026-12-08 | szablony Sidero Omni + dostawca Proxmox | Argo CD | Talos na Proxmoxie i na sprzęcie | 1Password + External Secrets | kopiur → RustFS na NAS w domu (nie poza domem) | cloudflared | tak, `docs/disaster-recovery.md` |
   | blake-hamm/bhamm-lab https://github.com/blake-hamm/bhamm-lab | 46 / BSD-3-Clause / 2026-12-08 | OpenTofu + Ansible | Argo CD | Proxmox + Talos (też Debian, NixOS, TrueNAS) | SOPS + Vault | Cloudflare R2, 3-2-1 | Authelia (OIDC, MFA); WireGuard | tak; README: „Regular disaster recovery testing” |

   - Najbliższy stos (Proxmox, Talos, OpenTofu, Ansible, Argo CD): bhamm-lab, ale ma 46 gwiazdek, czyli mały zasięg [wniosek].
   - Głos przeciwny z README cluster-template [cytat]: „Bare Metal is strongly recommended over virtualized platforms like Proxmox.”
   - Klucze: `khuedoan-homelab`, `onedr0p-home-ops`, `bhamm-lab` (pozostałe dopisać, jeśli trafią do tabeli w pracy).
3. Prace dyplomowe (pliki w [`examples/`](../../examples/README.md); spisy treści i wstępy opisuje [examples/README.md](../../examples/README.md)):
   - PUT 2026, „Projekt i wdrożenie aplikacji do zbierania i wizualizacji danych sieciowych w klastrze Kubernetes na platformie Microsoft Azure”, Politechnika Poznańska, praca inż. zespołowa (Mazoń, Medyński, Zdrojewski), CC BY 4.0, https://zenodo.org/records/23776223 (2026-12-08: strona zwraca automatom 403, rekord potwierdzony przez API Zenodo, data publikacji 2026-02-12): Kubernetes w Azure (AKS), Terraform (podrozdz. 4.7), Flux jako GitOps (podrozdz. 3.3, s. 25 druku); ma osobny „2.4 Przegląd podobnych systemów i rozwiązań” z kryteriami (dane, funkcje, „Aspekty prywatności i bezpieczeństwa”, architektura) [plik [`examples/put-2026-kubernetes-azure-gitops.pdf`](../../examples/put-2026-kubernetes-azure-gitops.pdf), spis treści]. Wzór budowy porównania; chmura publiczna, nie dom. Klucz `put-2026`.
   - VUT 2021, „Setup of Application-Computation On-Premise Mini-Cloud Based on Kubernetes”, VUT Brno FIT, bachelor's: mały klaster on-premise, Kubespray (Ansible), monitoring, testy wyłączenia węzła; słowo „GitOps” nie występuje w tekście [wniosek: przeszukanie tekstu PDF] [plik [`examples/vut-2021-on-premise-kubernetes.pdf`](../../examples/vut-2021-on-premise-kubernetes.pdf)]. Autor Samuel Stuchlý; strona tytułowa podaje 2020, examples/README.md 2021. Klucz `vut-stuchly`.
   - PW 2018, „Implementacja i testy wydajności środowiska Kubernetes na maszynach bezdyskowych”, Politechnika Warszawska, inż., Informatyka: Kubespray i Ansible w sieci uczelnianej [plik [`examples/pw-2018-kubernetes-maszyny-bezdyskowe.pdf`](../../examples/pw-2018-kubernetes-maszyny-bezdyskowe.pdf)]. Autor Krzysztof Nazarewski. Klucz `pw-nazarewski-2018`.
   - WSIiU 2017, „Monitorowanie otoczenia za pomocą mikrokontrolerów Raspberry Pi w oparciu o system zarządzania klastrem Kubernetes”, mgr: Kubernetes na Raspberry Pi; jedyna z ośmiu prac z podrozdziałem „Przegląd literatury w dziedzinie” (1.4) [plik [`examples/wsiiu-2017-kubernetes-raspberry-pi.pdf`](../../examples/wsiiu-2017-kubernetes-raspberry-pi.pdf)]. Autora nie odczytano (pusta pierwsza strona PDF); bez wpisu BibTeX.
   - UZ 2024, „Projekt i implementacja aplikacji do bezpiecznego zarządzania kopiami zapasowymi baz danych SQL”: przykład podrozdziału „Przegląd aktualnych rozwiązań na rynku” (1.3) [plik [`examples/uz-2024-kopie-zapasowe-baz-danych.pdf`](../../examples/uz-2024-kopie-zapasowe-baz-danych.pdf)]. Autor Marcel Zawadzki. Klucz `uz-zawadzki-2024`.
   - Politecnico di Torino 2025, Abdusamatov, „Automating Deployment and Operation of a Scalable Bare-Metal Kubernetes Cluster”, praca magisterska, https://webthesis.biblio.polito.it/id/eprint/38950 (dostęp 2026-12-08): klaster bare-metal z Argo CD, Cluster API, Metal3 i Ansible, nie homelab; czytano tylko metadane.
   - Poprzednia notatka „nie znaleziono prac dyplomowych o homelabie z IaC” [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5] jest nieścisła: prac o homelabie nie ma, ale są prace o własnych klastrach Kubernetes z IaC (wyżej).
4. Artykuły naukowe: recenzowanego artykułu o homelabie z IaC/GitOps nie znaleziono (arXiv, Crossref, wyszukiwarka; 2026-12-08). Najbliższe: Hossain i in. 2026 (temat 9: własny system IAM z IaC na zwykłym sprzęcie), Shrestha, Nur Ali 2024 (temat 5), Koziolek, Eskandani 2023 (temat 4). Preprint nierecenzowany: Albrechtsen, Mauro, Worm, „GitOps for Capture the Flag Platforms”, arXiv:2603.16265, 2026 (nie czytano).
5. Pytania do tekstu (porównanie krytyczne, [DOD]): który element tego projektu nie występuje w żadnym repozytorium z tabeli (pomiar kosztu? pomiar prywatności? częściowa repatriacja jako cel?); które rozwiązania z tabeli są lepsze i dlaczego (np. testy kopii e2e w khuedoan/homelab).

Dalej: porównanie wymagane przez [DOD] i [U2]; wraca w weryfikacji ([plan/07](07-weryfikacja.md)) i we wnioskach ([plan/09](09-wnioski.md)).

Ostrzeżenia:
- Repozytoria to nie literatura naukowa; liczyć osobno (sekcja „Liczba pozycji”).
- Gwiazdki i daty commitów się zmieniają; sprawdzić tuż przed oddaniem i podać datę.
- Komórki tabeli pochodzą z README; nie twierdzić więcej, niż README mówi.

## Lista lektur do przeczytania przed pisaniem

Priorytet 1, do przeczytania w pełnym tekście, bo ściąga ma z nich tylko streszczenie albo nic (biblioteka SGGW, dostęp przez uczelnię):
1. Walker 2009 (temat 9): metoda porównania, wzory.
2. Ellram 1995 (temat 9): definicja TCO w druku, pisownia „purchase-related”.
3. Beetz, Harrer 2022 (temat 5): ich definicja GitOps, model push i pull.
4. Tablan, Olariu 2025 (temat 2): wyniki liczbowe kosztu.
5. Morris, *Infrastructure as Code*, wyd. 3 (temat 4): rozdział z definicją IaC, numery stron.

Priorytet 2, czytane przy tworzeniu ściągi; przed cytowaniem sprawdzić cytat i stronę w źródle:
6. NIST SP 800-145 §2; NIST SP 800-34 §3.2.1 i dodatki B, G; NIST SP 800-207 §2, §2.1
7. RODO art. 2 ust. 2 lit. c, art. 4, 5, 25, 32 i motyw 18; Data Act art. 2, 23, 29
8. Roslan i in. 2026; Rahman i in. 2019; Kumara i in. 2021; Avižienis i in. 2004
9. OpenGitOps v1.0.0 (tag, nie `main`); SRE Book rozdz. 3, 4, 26
10. NIST Privacy Framework §1.2.1, dodatki A–B; Janssen i in. 2020

Priorytet 3, tylko jeśli temat wchodzi do pracy:
11. Koziolek, Eskandani 2023 i Hossain i in. 2026 (pełny tekst; dziś streszczenia)
12. Humble, Farley 2010 (dziś nieczytana)
13. Krogh 2009, s. 207 (źródło reguły 3-2-1; dziś z drugiej ręki)
14. Temat 13: ustawa i wyroki z [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §1]

Priorytet 4, źródła branżowe i przykłady: IDC 2024, a16z 2021, 37signals, Flexera 2026, bliki Fowlera i Morrisa, gitops.tech, repozytoria i prace z tematu 11.

## Wymóg [DOD]: liczba pozycji

Reguła liczenia:
- pozycja = jeden dokument; dwa hasła słownika NIST to jedna pozycja (dwa wpisy BibTeX);
- do progu „min. 15, ok. 20” [DOD] liczą się tylko pozycje przeczytane w pełni (także preprint autorów albo rękopis przyjęty do druku) z grup: recenzowane, doktryna, książki, normy i dokumenty instytucji;
- cytowane tylko ze streszczenia: liczone osobno, wchodzą do progu po lekturze pełnego tekstu;
- akty prawne, orzeczenia, źródła branżowe, prace dyplomowe i repozytoria: w bibliografii tak, w progu nie;
- wykluczone: Barclays 2024 (tylko źródła wtórne), ISO/IEC 27031 (płatna, nieczytana), Krogh (z drugiej ręki), Filmspeler i wyroki sądów okręgowych (tylko przez KB, bez wpisu BibTeX).

| Grupa | Pozycje (klucze) | Razem | Przeczytane w pełni |
| --- | --- | --- | --- |
| Recenzowane, informatyka i zarządzanie | `roslan-2026`, `opara-martins-2016`, `rahman-2019`, `kumara-2021`, `pankowski-2023`, `shrestha-2024`, `avizienis-2004`, `janssen-2020`, `kashef-altmann-2012`; tylko streszczenie: `tablan-olariu-2025`, `koziolek-2023`, `beetz-harrer-2022`, `ellram-1995`, `walker-2009`, `hossain-2026` | 15 | 9 |
| Doktryna prawnicza (czasopisma) | `golba-rodak-2017`, `slezak-2022`, `kawecki-koziel-2012` | 3 | 3 (Kawecki, Kozieł: według KB; adres nie odpowiedział 2026-12-08) |
| Książki | `sre-book` (rozdziały online); nieczytane: `morris-iac-3`, `humble-farley-2010` | 3 | 1 |
| Normy i dokumenty instytucji | `nist-sp800-145`, `nist-sp800-34`, `nist-sp800-207`, `nist-privacy-framework`, słownik NIST (`nist-glossary-data-integrity`, `nist-glossary-availability`), `cisa-ztmm`, `ruggiero-2012`, `enisa-privacy-by-design`, `enisa-cloud-smes` | 9 | 9 |
| Akty prawne i orzeczenia | `konstytucja-rp`, `karta-praw-podstawowych`, `rodo`, `data-act`, `decyzja-dpf`, `ustawa-prawo-autorskie`, `tsue-schrems-ii`, `sue-latombe`, `tsue-lindqvist`, `tsue-rynes`, `tsue-aci-adam`, `tsue-mircom`, `tsue-ziggo` | 13 | poza progiem |
| Źródła branżowe, blogi, specyfikacje | `idc-saroff-2024`, `wang-casado-2021`, `dhh-2024`, `flexera-2026`, `fowler-iac`, `fowler-snowflake`, `fowler-phoenix`, `morris-immutable`, `morris-sync`, `opengitops-v1`, `gitops-tech`, `aws-s3-faq` | 12 | poza progiem |
| Prace dyplomowe | `put-2026`, `vut-stuchly`, `pw-nazarewski-2018`, `uz-zawadzki-2024` (WSIiU 2017 i PoliTo 2025 bez wpisu) | 4 | poza progiem |
| Repozytoria | `khuedoan-homelab`, `onedr0p-home-ops`, `bhamm-lab` | 3 | poza progiem |
| Razem wpisów BibTeX | | 63 | |

- Do progu [DOD]: 9 + 3 + 1 + 9 = 22 pozycje przeczytane; bez Kaweckiego i Kozieła 21. Po lekturze sześciu streszczeń: 28.
- Książki: przeczytana jedna (SRE Book, rozdziały). [DOD] wymaga książek w liczbie mnogiej; bez lektury Morrisa albo Humble'a i Farleya ten warunek jest słaby („Od ciebie”).
- Podział do raportu: naukowe (recenzowane, doktryna, książki) 21, z tego przeczytane 13; dokumentacja (normy, instytucje, źródła branżowe) 21; prawne 13; prace i repozytoria 7.
- Źródła polskie: Pankowski, Powroźnik 2023; Gołba, Rodak 2017; Ślęzak 2022; Kawecki, Kozieł 2012; Konstytucja RP; ustawa o prawie autorskim; prace PW 2018, UZ 2024, PUT 2026. Po polsku są źródła o prawie i orkiestracji kontenerów; o IaC, GitOps i repatriacji nie ma żadnego.
- Aktualność [Z100]: z ostatnich 5 lat (2021–2026) są Roslan, Tablan, Hossain, Shrestha, Pankowski, Koziolek, Beetz, Kumara, Ślęzak, Data Act, Latombe, CISA ZTMM, Flexera, IDC, Morris wyd. 3; starsze definicje (NIST 2010–2011, Avižienis 2004, Ellram 1995) są źródłami odniesienia, w tekście nazwać je tak.

## Wpisy BibTeX

Do skopiowania do [`bibliography.bib`](../../bibliography.bib) dopiero po lekturze pozycji. Format jak w tamtym pliku: pole `key`, tytuł w podwójnych nawiasach, adres w `note` z datą dostępu. Użyte tylko typy i pola obsługiwane przez [`SGGW-thesis.bst`](../../SGGW-thesis.bst) (bez `isbn` i `urldate`: ISBN w `note`). Adresy EUR-Lex odpowiadają automatom kodem 202 (strona weryfikacji przeglądarki); treść aktów sprawdzono przez publications.europa.eu, adresy w tematach.

```bibtex
% Temat 1
@techreport{nist-sp800-145,
  key = {Mell2011},
  author = {Mell, Peter and Grance, Timothy},
  title = {{The NIST Definition of Cloud Computing}},
  institution = {National Institute of Standards and Technology},
  type = {NIST Special Publication},
  number = {800-145},
  address = {Gaithersburg, MD},
  year = {2011},
  doi = {10.6028/NIST.SP.800-145},
}

@misc{data-act,
  key = {DataAct2023},
  title = {{Rozporządzenie Parlamentu Europejskiego i Rady (UE) 2023/2854 z dnia 13 grudnia 2023 r. w sprawie zharmonizowanych przepisów dotyczących sprawiedliwego dostępu do danych i ich wykorzystywania oraz w sprawie zmiany rozporządzenia (UE) 2017/2394 i dyrektywy (UE) 2020/1828 (akt w sprawie danych)}},
  howpublished = {Dz.U. UE L, 2023/2854, 22.12.2023},
  note = {\url{https://eur-lex.europa.eu/eli/reg/2023/2854/oj} [Dostęp: 2026.12.08]},
}

% Temat 3
@misc{tsue-schrems-ii,
  key = {SchremsII2020},
  author = {{Trybunał Sprawiedliwości Unii Europejskiej}},
  title = {{Wyrok z dnia 16 lipca 2020 r., Data Protection Commissioner przeciwko Facebook Ireland Ltd, Maximillian Schrems, C-311/18}},
  howpublished = {ECLI:EU:C:2020:559},
  note = {\url{https://curia.europa.eu/juris/liste.jsf?num=C-311/18} [Dostęp: 2026.12.08]},
}

@misc{decyzja-dpf,
  key = {DPF2023},
  title = {{Decyzja wykonawcza Komisji (UE) 2023/1795 z dnia 10 lipca 2023 r. na podstawie rozporządzenia Parlamentu Europejskiego i Rady (UE) 2016/679, stwierdzająca odpowiedni stopień ochrony danych osobowych zapewniony w ramach ochrony danych UE--USA}},
  howpublished = {Dz.U. UE L 231 z 20.9.2023, s. 118},
  note = {\url{https://eur-lex.europa.eu/eli/dec_impl/2023/1795/oj} [Dostęp: 2026.12.08]},
}

@misc{sue-latombe,
  key = {Latombe2025},
  author = {{Sąd Unii Europejskiej}},
  title = {{Wyrok z dnia 3 września 2025 r., Latombe przeciwko Komisji Europejskiej, T-553/23}},
  howpublished = {ECLI:EU:T:2025:831; odwołanie: sprawa C-703/25 P},
  note = {\url{http://publications.europa.eu/resource/celex/62023TJ0553} [Dostęp: 2026.12.08]},
}

% Temat 12
@misc{konstytucja-rp,
  key = {Konstytucja1997},
  title = {{Konstytucja Rzeczypospolitej Polskiej z dnia 2 kwietnia 1997 r.}},
  howpublished = {Dz.U. 1997 nr 78 poz. 483 ze zm.},
  note = {\url{https://eli.gov.pl/api/acts/DU/1997/483} [Dostęp: 2026.12.08]},
}

@misc{karta-praw-podstawowych,
  key = {Karta2016},
  title = {{Karta praw podstawowych Unii Europejskiej}},
  howpublished = {Dz.U. UE C 202 z 7.6.2016, s. 389},
  note = {\url{https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:12016P/TXT} [Dostęp: 2026.12.08]},
}

@misc{rodo,
  key = {RODO2016},
  title = {{Rozporządzenie Parlamentu Europejskiego i Rady (UE) 2016/679 z dnia 27 kwietnia 2016 r. w sprawie ochrony osób fizycznych w związku z przetwarzaniem danych osobowych i w sprawie swobodnego przepływu takich danych oraz uchylenia dyrektywy 95/46/WE (ogólne rozporządzenie o ochronie danych)}},
  howpublished = {Dz.U. UE L 119 z 4.5.2016, s. 1, ze sprostowaniami},
  note = {\url{https://eur-lex.europa.eu/eli/reg/2016/679/oj} [Dostęp: 2026.12.08]},
}

@misc{tsue-lindqvist,
  key = {Lindqvist2003},
  author = {{Trybunał Sprawiedliwości Wspólnot Europejskich}},
  title = {{Wyrok z dnia 6 listopada 2003 r., postępowanie karne przeciwko Bodil Lindqvist, C-101/01}},
  howpublished = {ECLI:EU:C:2003:596},
  note = {\url{https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62001CJ0101} [Dostęp: 2026.12.08]},
}

@misc{tsue-rynes,
  key = {Rynes2014},
  author = {{Trybunał Sprawiedliwości Unii Europejskiej}},
  title = {{Wyrok z dnia 11 grudnia 2014 r., František Ryneš przeciwko Úřad pro ochranu osobních údajů, C-212/13}},
  howpublished = {ECLI:EU:C:2014:2428},
  note = {\url{https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62013CJ0212} [Dostęp: 2026.12.08]},
}

@techreport{nist-privacy-framework,
  key = {NISTPF2020},
  author = {{National Institute of Standards and Technology}},
  title = {{NIST Privacy Framework: A Tool for Improving Privacy through Enterprise Risk Management, Version 1.0}},
  institution = {National Institute of Standards and Technology},
  type = {NIST Cybersecurity White Paper},
  address = {Gaithersburg, MD},
  year = {2020},
  doi = {10.6028/NIST.CSWP.01162020},
}

% Temat 6
@techreport{nist-sp800-34,
  key = {Swanson2010},
  author = {Swanson, Marianne and Bowen, Pauline and Phillips, Amy Wohl and Gallup, Dean and Lynes, David},
  title = {{Contingency Planning Guide for Federal Information Systems}},
  institution = {National Institute of Standards and Technology},
  type = {NIST Special Publication},
  number = {800-34 Rev. 1},
  address = {Gaithersburg, MD},
  year = {2010},
  doi = {10.6028/NIST.SP.800-34r1},
}

% Temat 7
@misc{ruggiero-2012,
  key = {Ruggiero2012},
  author = {Ruggiero, Paul and Heckathorn, Matthew A.},
  title = {{Data Backup Options}},
  howpublished = {US-CERT, Carnegie Mellon University},
  year = {2012},
  note = {\url{https://www.cisa.gov/sites/default/files/publications/data_backup_options.pdf} [Dostęp: 2026.12.08]},
}

@misc{nist-glossary-data-integrity,
  key = {NISTGlossaryDataIntegrity},
  author = {{National Institute of Standards and Technology}},
  title = {{Glossary: data integrity}},
  howpublished = {Computer Security Resource Center},
  note = {\url{https://csrc.nist.gov/glossary/term/data_integrity} [Dostęp: 2026.12.08]},
}

@misc{aws-s3-faq,
  key = {AWSS3FAQ},
  author = {{Amazon Web Services}},
  title = {{Amazon S3 FAQs}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://aws.amazon.com/s3/faqs/} [Dostęp: 2026.12.08]},
}

% Temat 8
@techreport{nist-sp800-207,
  key = {Rose2020},
  author = {Rose, Scott and Borchert, Oliver and Mitchell, Stu and Connelly, Sean},
  title = {{Zero Trust Architecture}},
  institution = {National Institute of Standards and Technology},
  type = {NIST Special Publication},
  number = {800-207},
  address = {Gaithersburg, MD},
  year = {2020},
  doi = {10.6028/NIST.SP.800-207},
}

@techreport{cisa-ztmm,
  key = {CISA2023},
  author = {{Cybersecurity and Infrastructure Security Agency}},
  title = {{Zero Trust Maturity Model, Version 2.0}},
  institution = {Cybersecurity and Infrastructure Security Agency},
  year = {2023},
  note = {\url{https://www.cisa.gov/sites/default/files/2023-04/zero_trust_maturity_model_v2_508.pdf} [Dostęp: 2026.12.08]},
}

% Temat 13
@misc{ustawa-prawo-autorskie,
  key = {PrawoAutorskie1994},
  title = {{Ustawa z dnia 4 lutego 1994 r. o prawie autorskim i prawach pokrewnych}},
  howpublished = {t.j. Dz.U. 2025 poz. 24, zm. Dz.U. 2026 poz. 1296 i 1477},
  note = {\url{https://eli.gov.pl/api/acts/DU/2025/24} [Dostęp: 2026.12.08]},
}

@misc{tsue-aci-adam,
  key = {ACIAdam2014},
  author = {{Trybunał Sprawiedliwości Unii Europejskiej}},
  title = {{Wyrok z dnia 10 kwietnia 2014 r., ACI Adam BV i in. przeciwko Stichting de Thuiskopie i Stichting Onderhandelingen Thuiskopie vergoeding, C-435/12}},
  howpublished = {ECLI:EU:C:2014:254},
  note = {\url{https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62012CJ0435} [Dostęp: 2026.12.08]},
}

@misc{tsue-mircom,
  key = {Mircom2021},
  author = {{Trybunał Sprawiedliwości Unii Europejskiej}},
  title = {{Wyrok z dnia 17 czerwca 2021 r., Mircom International Content Management \& Consulting (M.I.C.M.) Limited przeciwko Telenet BVBA, C-597/19}},
  howpublished = {ECLI:EU:C:2021:492},
  note = {\url{https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62019CJ0597} [Dostęp: 2026.12.08]},
}

@misc{tsue-ziggo,
  key = {Ziggo2017},
  author = {{Trybunał Sprawiedliwości Unii Europejskiej}},
  title = {{Wyrok z dnia 14 czerwca 2017 r., Stichting Brein przeciwko Ziggo BV i XS4ALL Internet BV, C-610/15}},
  howpublished = {ECLI:EU:C:2017:456},
  note = {\url{https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62015CJ0610} [Dostęp: 2026.12.08]},
}

@article{golba-rodak-2017,
  key = {Golba2017},
  author = {Gołba, Łukasz and Rodak, Witold},
  title = {{Nowa przesłanka dozwolonego użytku prywatnego? Legalność kopii źródłowej w świetle art. 23 ustawy o prawie autorskim i prawach pokrewnych}},
  journal = {Transformacje Prawa Prywatnego},
  number = {1},
  pages = {39--73},
  year = {2017},
  note = {\url{https://journals.law.uj.edu.pl/TPP/article/download/612/330/3409} [Dostęp: 2026.12.08]},
}

@article{slezak-2022,
  key = {Slezak2022},
  author = {Ślęzak, Piotr},
  title = {{Głos w sprawie wymogu legalności kopii filmowych w ramach instytucji dozwolonego użytku prywatnego}},
  journal = {Transformacje Prawa Prywatnego},
  number = {1},
  pages = {77--90},
  year = {2022},
  note = {\url{https://journals.law.uj.edu.pl/TPP/article/download/1033/615/4514} [Dostęp: 2026.12.08]},
}

@article{kawecki-koziel-2012,
  key = {Kawecki2012},
  author = {Kawecki, M. and Kozieł, K.},
  title = {{Systemy DRM a dozwolony użytek -- propozycje zmian}},
  journal = {Internetowy Przegląd Prawniczy TBSP UJ},
  number = {2(9)},
  pages = {15--20},
  year = {2012},
  note = {\url{https://ruj.uj.edu.pl/handle/item/50463} [Dostęp: 2026.12.08]},
}

% Temat 2
@article{roslan-2026,
  key = {Roslan2026},
  author = {Roslan, Amzari Mohd and Ali, Fazlina Mohd and Qamar, Faizan and Zaabar, Liyana Safra and Yunus, Nur Arzilawati Md},
  title = {{From Cloud to On-Premises: A Systematic Review of Cloud Repatriation Drivers, Strategies, and Governance Challenges}},
  journal = {International Journal of Advanced Computer Science and Applications},
  volume = {17},
  number = {7},
  pages = {410--423},
  year = {2026},
  doi = {10.14569/IJACSA.2026.0170737},
}

@inproceedings{tablan-olariu-2025,
  key = {Tablan2025},
  author = {Tablan, Andrei and Olariu, Florin},
  title = {{Evaluating the Cost-Performance Trade-Offs of Cloud Repatriation}},
  booktitle = {2025 International Conference on INnovations in Intelligent SysTems and Applications (INISTA)},
  publisher = {IEEE},
  pages = {1--6},
  year = {2025},
  doi = {10.1109/INISTA68122.2025.11249515},
}

@misc{idc-saroff-2024,
  key = {Saroff2024},
  author = {Saroff, Daniel},
  title = {{Storm Clouds Ahead: Missed Expectations in Cloud Computing}},
  howpublished = {IDC, wpis na blogu, 28.10.2024},
  year = {2024},
  note = {\url{https://www.idc.com/resource-center/blog/storm-clouds-ahead-missed-expectations-in-cloud-computing/} [Dostęp: 2026.12.08]},
}

% Temat 3
@article{opara-martins-2016,
  key = {OparaMartins2016},
  author = {Opara-Martins, Justice and Sahandi, Reza and Tian, Feng},
  title = {{Critical analysis of vendor lock-in and its impact on cloud computing migration: a business perspective}},
  journal = {Journal of Cloud Computing},
  volume = {5},
  number = {4},
  year = {2016},
  doi = {10.1186/s13677-016-0054-z},
  note = {Artykuł nr 4},
}

@misc{wang-casado-2021,
  key = {Wang2021},
  author = {Wang, Sarah and Casado, Martin},
  title = {{The Cost of Cloud, a Trillion Dollar Paradox}},
  howpublished = {Andreessen Horowitz (a16z), 27.05.2021},
  year = {2021},
  note = {\url{https://a16z.com/the-cost-of-cloud-a-trillion-dollar-paradox/} [Dostęp: 2026.12.08]},
}

@misc{dhh-2024,
  key = {Hansson2024},
  author = {Heinemeier Hansson, David},
  title = {{Our cloud-exit savings will now top ten million over five years}},
  howpublished = {wpis na blogu, 17.10.2024},
  year = {2024},
  note = {\url{https://world.hey.com/dhh/our-cloud-exit-savings-will-now-top-ten-million-over-five-years-c7d9b5bd} [Dostęp: 2026.12.08]},
}

@misc{flexera-2026,
  key = {Flexera2026},
  author = {{Flexera}},
  title = {{2026 State of the Cloud Report}},
  howpublished = {raport branżowy},
  year = {2026},
  note = {\url{https://info.flexera.com/CM-REPORT-State-of-the-Cloud} [Dostęp: 2026.12.08]},
}

% Temat 12
@article{janssen-2020,
  key = {Janssen2020},
  author = {Janssen, Heleen and Cobbe, Jennifer and Singh, Jatinder},
  title = {{Personal information management systems: a user-centric privacy utopia?}},
  journal = {Internet Policy Review},
  volume = {9},
  number = {4},
  year = {2020},
  doi = {10.14763/2020.4.1536},
}

@techreport{enisa-privacy-by-design,
  key = {Danezis2014},
  author = {Danezis, George and Domingo-Ferrer, Josep and Hansen, Marit and Hoepman, Jaap-Henk and Le M{\'e}tayer, Daniel and Tirtea, Rodica and Schiffner, Stefan},
  title = {{Privacy and Data Protection by Design -- from policy to engineering}},
  institution = {European Union Agency for Network and Information Security (ENISA)},
  address = {Heraklion},
  year = {2014},
  doi = {10.2824/38623},
  note = {ISBN 978-92-9204-108-3},
}

@techreport{enisa-cloud-smes,
  key = {ENISA2015},
  author = {{European Union Agency for Network and Information Security (ENISA)}},
  title = {{Cloud Security Guide for SMEs}},
  institution = {ENISA},
  address = {Heraklion},
  year = {2015},
  doi = {10.2824/508412},
  note = {ISBN 978-92-9204-122-9},
}

% Temat 4
@article{rahman-2019,
  key = {Rahman2019},
  author = {Rahman, Akond and Mahdavi-Hezaveh, Rezvan and Williams, Laurie},
  title = {{A systematic mapping study of infrastructure as code research}},
  journal = {Information and Software Technology},
  volume = {108},
  pages = {65--77},
  year = {2019},
  doi = {10.1016/j.infsof.2018.12.004},
}

@article{kumara-2021,
  key = {Kumara2021},
  author = {Kumara, Indika and Garriga, Mart{\'i}n and Urbano Romeu, Angel and Di Nucci, Dario and Palomba, Fabio and Tamburri, Damian Andrew and van den Heuvel, Willem-Jan},
  title = {{The do's and don'ts of infrastructure code: A systematic gray literature review}},
  journal = {Information and Software Technology},
  volume = {137},
  pages = {106593},
  year = {2021},
  doi = {10.1016/j.infsof.2021.106593},
}

@misc{fowler-iac,
  key = {FowlerIaC},
  author = {Fowler, Martin},
  title = {{InfrastructureAsCode}},
  howpublished = {bliki, 1.03.2016},
  year = {2016},
  note = {\url{https://martinfowler.com/bliki/InfrastructureAsCode.html} [Dostęp: 2026.12.08]},
}

@misc{fowler-snowflake,
  key = {FowlerSnowflake},
  author = {Fowler, Martin},
  title = {{SnowflakeServer}},
  howpublished = {bliki, 10.07.2012},
  year = {2012},
  note = {\url{https://martinfowler.com/bliki/SnowflakeServer.html} [Dostęp: 2026.12.08]},
}

@misc{fowler-phoenix,
  key = {FowlerPhoenix},
  author = {Fowler, Martin},
  title = {{PhoenixServer}},
  howpublished = {bliki, 10.07.2012},
  year = {2012},
  note = {\url{https://martinfowler.com/bliki/PhoenixServer.html} [Dostęp: 2026.12.08]},
}

@misc{morris-immutable,
  key = {MorrisImmutable},
  author = {Morris, Kief},
  title = {{ImmutableServer}},
  howpublished = {bliki, 13.06.2013},
  year = {2013},
  note = {\url{https://martinfowler.com/bliki/ImmutableServer.html} [Dostęp: 2026.12.08]},
}

@misc{morris-sync,
  key = {MorrisSync},
  author = {Morris, Kief},
  title = {{ConfigurationSynchronization}},
  howpublished = {bliki, 13.06.2013},
  year = {2013},
  note = {\url{https://martinfowler.com/bliki/ConfigurationSynchronization.html} [Dostęp: 2026.12.08]},
}

@book{morris-iac-3,
  key = {Morris2025},
  author = {Morris, Kief},
  title = {{Infrastructure as Code}},
  edition = {3},
  publisher = {O'Reilly Media},
  address = {Sebastopol, CA},
  year = {2025},
  note = {ISBN 978-1-098-15035-8},
}

@book{humble-farley-2010,
  key = {Humble2010},
  author = {Humble, Jez and Farley, David},
  title = {{Continuous Delivery: Reliable Software Releases through Build, Test, and Deployment Automation}},
  publisher = {Addison-Wesley},
  address = {Upper Saddle River, NJ},
  year = {2010},
  note = {ISBN 978-0-321-60191-9},
}

@article{pankowski-2023,
  key = {Pankowski2023},
  author = {Pankowski, Adam and Powro{\'z}nik, Pawe{\l}},
  title = {{Porównanie platform do orkiestracji kontenerów aplikacji}},
  journal = {Journal of Computer Sciences Institute},
  volume = {29},
  pages = {383--390},
  year = {2023},
  doi = {10.35784/jcsi.3823},
}

@inproceedings{koziolek-2023,
  key = {Koziolek2023},
  author = {Koziolek, Heiko and Eskandani, Nafise},
  title = {{Lightweight Kubernetes Distributions: A Performance Comparison of MicroK8s, k3s, k0s, and Microshift}},
  booktitle = {Proceedings of the 2023 ACM/SPEC International Conference on Performance Engineering (ICPE '23)},
  publisher = {ACM},
  pages = {17--29},
  year = {2023},
  doi = {10.1145/3578244.3583737},
}

% Temat 5
@misc{opengitops-v1,
  key = {OpenGitOps2021},
  author = {{OpenGitOps}},
  title = {{GitOps Principles v1.0.0}},
  howpublished = {specyfikacja, tag v1.0.0, 8.10.2021},
  year = {2021},
  note = {\url{https://opengitops.dev/} [Dostęp: 2026.12.08]},
}

@misc{gitops-tech,
  key = {GitOpsTech},
  author = {Beetz, Florian and Kammer, Anja and Harrer, Simon},
  title = {{GitOps}},
  howpublished = {strona internetowa},
  note = {\url{https://www.gitops.tech/} [Dostęp: 2026.12.08]},
}

@article{beetz-harrer-2022,
  key = {Beetz2022},
  author = {Beetz, Florian and Harrer, Simon},
  title = {{GitOps: The Evolution of DevOps?}},
  journal = {IEEE Software},
  volume = {39},
  number = {4},
  pages = {70--75},
  year = {2022},
  doi = {10.1109/MS.2021.3119106},
}

@inproceedings{shrestha-2024,
  key = {Shrestha2024},
  author = {Shrestha, Raju and Nur Ali, Ali Abdi},
  title = {{Configuration Management in Kubernetes Environments: A GitOps Approach}},
  booktitle = {2024 IEEE/ACM 17th International Conference on Utility and Cloud Computing (UCC)},
  publisher = {IEEE},
  pages = {497--502},
  year = {2024},
  doi = {10.1109/UCC63386.2024.00077},
}

% Tematy 6, 7, 10
@book{sre-book,
  key = {Beyer2016},
  editor = {Beyer, Betsy and Jones, Chris and Petoff, Jennifer and Murphy, Niall Richard},
  title = {{Site Reliability Engineering: How Google Runs Production Systems}},
  publisher = {O'Reilly Media},
  address = {Sebastopol, CA},
  year = {2016},
  note = {ISBN 978-1-491-92912-4; wersja online: \url{https://sre.google/sre-book/table-of-contents/} [Dostęp: 2026.12.08]},
}

@article{avizienis-2004,
  key = {Avizienis2004},
  author = {Avi{\v z}ienis, Algirdas and Laprie, Jean-Claude and Randell, Brian and Landwehr, Carl},
  title = {{Basic concepts and taxonomy of dependable and secure computing}},
  journal = {IEEE Transactions on Dependable and Secure Computing},
  volume = {1},
  number = {1},
  pages = {11--33},
  year = {2004},
  doi = {10.1109/TDSC.2004.2},
}

@misc{nist-glossary-availability,
  key = {NISTAvailability},
  author = {{National Institute of Standards and Technology}},
  title = {{Glossary: availability}},
  howpublished = {Computer Security Resource Center},
  note = {\url{https://csrc.nist.gov/glossary/term/availability} [Dostęp: 2026.12.08]},
}

% Temat 9
@article{ellram-1995,
  key = {Ellram1995},
  author = {Ellram, Lisa M.},
  title = {{Total cost of ownership: an analysis approach for purchasing}},
  journal = {International Journal of Physical Distribution \& Logistics Management},
  volume = {25},
  number = {8},
  pages = {4--23},
  year = {1995},
  doi = {10.1108/09600039510099928},
}

@article{walker-2009,
  key = {Walker2009},
  author = {Walker, Edward},
  title = {{The Real Cost of a CPU Hour}},
  journal = {Computer},
  volume = {42},
  number = {4},
  pages = {35--41},
  year = {2009},
  doi = {10.1109/MC.2009.135},
}

@incollection{kashef-altmann-2012,
  key = {Kashef2012},
  author = {Kashef, Mohammad Mahdi and Altmann, J{\"o}rn},
  title = {{A Cost Model for Hybrid Clouds}},
  editor = {Vanmechelen, Kurt and Altmann, J{\"o}rn and Rana, Omer F.},
  booktitle = {Economics of Grids, Clouds, Systems, and Services (GECON 2011)},
  series = {Lecture Notes in Computer Science},
  volume = {7150},
  publisher = {Springer},
  address = {Berlin, Heidelberg},
  pages = {46--60},
  year = {2012},
  doi = {10.1007/978-3-642-28675-9_4},
}

@inproceedings{hossain-2026,
  key = {Hossain2026},
  author = {Hossain, Shahadat and Rodrigues, Nuno and Lopes, Rui},
  title = {{Self-Hosted High-Availability IAM System: A Reproducible Architecture}},
  booktitle = {Proceedings of the 16th International Conference on Cloud Computing and Services Science (CLOSER 2026)},
  publisher = {SciTePress},
  pages = {217--224},
  year = {2026},
  doi = {10.5220/0014779200004039},
}

% Temat 11
@misc{khuedoan-homelab,
  key = {KhuedoanHomelab},
  author = {{khuedoan}},
  title = {{homelab}},
  howpublished = {repozytorium GitHub, licencja GPL-3.0},
  note = {\url{https://github.com/khuedoan/homelab} [Dostęp: 2026.12.08]},
}

@misc{onedr0p-home-ops,
  key = {Onedr0pHomeOps},
  author = {{onedr0p}},
  title = {{home-ops}},
  howpublished = {repozytorium GitHub, licencja WTFPL},
  note = {\url{https://github.com/onedr0p/home-ops} [Dostęp: 2026.12.08]},
}

@misc{bhamm-lab,
  key = {BhammLab},
  author = {{blake-hamm}},
  title = {{bhamm-lab}},
  howpublished = {repozytorium GitHub, licencja BSD-3-Clause},
  note = {\url{https://github.com/blake-hamm/bhamm-lab} [Dostęp: 2026.12.08]},
}

@mastersthesis{put-2026,
  key = {Mazon2026},
  author = {Mazo{\'n}, Franciszek and Medy{\'n}ski, Jakub and Zdrojewski, Klaudiusz},
  title = {{Projekt i wdrożenie aplikacji do zbierania i wizualizacji danych sieciowych w klastrze Kubernetes na platformie Microsoft Azure}},
  type = {Praca inżynierska},
  school = {Politechnika Poznańska},
  address = {Poznań},
  year = {2026},
  note = {\url{https://zenodo.org/records/23776223} [Dostęp: 2026.12.08]},
}

@mastersthesis{vut-stuchly,
  key = {Stuchly2020},
  author = {Stuchl{\'y}, Samuel},
  title = {{Setup of Application-Computation On-Premise Mini-Cloud Based on Kubernetes}},
  type = {Bachelor's thesis},
  school = {Vysoké učení technické v Brně, Fakulta informačních technologií},
  address = {Brno},
  year = {2020},
  note = {\url{https://www.fit.vut.cz/study/thesis/23720/.en} [Dostęp: 2026.12.08]},
}

@mastersthesis{pw-nazarewski-2018,
  key = {Nazarewski2018},
  author = {Nazarewski, Krzysztof},
  title = {{Implementacja i testy wydajności środowiska Kubernetes na maszynach bezdyskowych}},
  type = {Praca inżynierska},
  school = {Politechnika Warszawska, Wydział Elektryczny},
  address = {Warszawa},
  year = {2018},
  note = {\url{https://github.com/nazarewk/diskless-kubernetes-docs} [Dostęp: 2026.12.08]},
}

@mastersthesis{uz-zawadzki-2024,
  key = {Zawadzki2024},
  author = {Zawadzki, Marcel},
  title = {{Projekt i implementacja aplikacji do bezpiecznego zarządzania kopiami zapasowymi baz danych SQL}},
  type = {Praca dyplomowa},
  school = {Uniwersytet Zielonogórski},
  address = {Zielona Góra},
  year = {2024},
  note = {\url{https://github.com/iCelo-git/Protecc} [Dostęp: 2026.12.08]},
}
```

## Rysunki i tabele do przygotowania
- tabela „cecha z części 02 → definicja → źródło” (szkielet w sekcji „Cechy z części 02 a definicje z tej części”)
- tabele porównania definicji: kto definiuje i czym brzmienia się różnią, dla repatriacji (temat 2), IaC (temat 4), GitOps (temat 5), RTO/RPO (temat 6), dostępności (temat 10), prywatności (temat 12); materiał w punktach „Różnice” każdego tematu
- tabela podobnych rozwiązań z kryteriami (temat 11); kryteria wybiera autor
- tabela zasad OpenGitOps i zasad NIST SP 800-207 §2.1, tylko brzmienie ze źródła; kolumny „spełnione / odstępstwo / gdzie w repo” to opis systemu, należą do [plan/05](05-projekt.md) i [plan/07](07-weryfikacja.md) temat 7
- opcjonalnie: styl deklaratywny i imperatywny, tylko z narzędziami, które klasyfikuje źródło (Kumara i in. §5.2.2: Puppet, Chef, Ansible); Terraforma i Kustomize źródło nie klasyfikuje

## Czego brakuje (pomiary, odpowiedzi autora)
- `bibliography.bib` ma 5 wpisów (kursy i dokumentacja): `devops-directive-terraform`, `devops-directive-kubernetes`, `kubernetes-docs`, `github-actions-quickstart`, `ansible-getting-started` [plik [`bibliography.bib`](../../bibliography.bib)]. Żaden wpis z tej ściągi nie jest tam jeszcze dopisany.
- Motywy autora do zestawienia z literaturą (temat 3): brak w KB. W [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) nie ma pytania o ogólny motyw startu homelabu; pytanie stoi w [plan/01](01-wstep.md) („Od ciebie” pkt 4). Najbliższe w pytaniach: „Najpierw” (płatne usługi przed homelabem i rezygnacje) oraz „Aplikacje i repatriacja”.
- Co faktycznie zrezygnowano z chmury (do definicji „częściowej”): kolumna „Abonament był / zrezygnowano” to pytanie [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1].
- Kryterium prywatności: otwarte w [plan/07](07-weryfikacja.md) temat 1 pkt 6; ta część daje tylko definicje do wyboru (temat 12).
- Trwałość danych: brak definicji normowej (temat 7 pkt 2).
- Pełne teksty: Walker, Ellram, Beetz i Harrer, Tablan i Olariu, Koziolek i Eskandani, Hossain i in.; książki Morrisa i Humble'a z Farleyem; Krogh; ISO/IEC 27031 (płatna).
- Brak literatury naukowej o homelabie: tylko repozytoria i prace dyplomowe (temat 11). Brak książki o Kubernetesie i źródeł o zarządzaniu sekretami i wirtualizacji (Proxmox, Talos), jeśli przegląd ma je obejmować ([U7]).
- Do sprawdzenia przed oddaniem: stan sprawy C-703/25 P (temat 3); czy art. 29 Data Act obejmuje usługi konsumenckie (temat 3); adres RUJ dla Kaweckiego i Kozieła (temat 13); rok i ISBN drugiego wydania SRE Book (temat 6); rok pracy VUT (strona tytułowa: 2020, [examples/README.md](../../examples/README.md): 2021).

## Pułapki
- Układ: osobny przegląd (wzór [WII], [DOD]) czy przegląd w ramach wstępu ([Z100] §7) rozstrzyga promotor [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 1].
- Przegląd dłuższy od projektu i testów [U15].
- Temat bez dalszego użycia, np. MTD bez progu niedostępności albo stos mediów poza zakresem, kłóci się z [U7].
- Opis narzędzi „jak w dokumentacji” należy do założeń metodycznych, a i tam jest źle widziany [U1, U2].
- Dane rynkowe o firmach (IDC, Flexera, a16z) przeniesione wprost na gospodarstwo domowe.
- Cytowanie z drugiej ręki (Krogh, Barclays, Kępiński i Kleban) i niewłaściwy DOI Walkera (`10.1109/MC.2009.364` to inny artykuł).
- Definicja z bliki „InfrastructureAsCode” przypisana Morrisowi; jest Fowlera.
- Testy odtworzenia cytowane z rozdz. 17 SRE Book; są w rozdz. 26.
- RODO art. 4 pkt 1, art. 25 ust. 1 i art. 32 ust. 1 cytowane w brzmieniu sprzed sprostowania z 2018.
- Lindqvist i Ryneš przedstawione jako wykładnia RODO; wykładają dyrektywę 95/46/WE.
- Jedno brzmienie RPO z NIST SP 800-34 bez zaznaczenia, że dokument ma trzy („can” a „must”).
- OpenGitOps cytowany z gałęzi `main` zamiast tagu `v1.0.0`.
- Schrems II bez decyzji 2023/1795 i wyroku Latombe: opis stanu nieaktualnego.
- „11 dziewiątek” S3 podane jako gwarancja; to deklaracja projektowa.
- Brak krytyki: [DOD] wymaga odniesienia do podobnych rozwiązań, nie samego opisu.
- Powtarzanie treści z założeń metodycznych lub projektu [DOD].
- Zasady GSI: źródła wskazane przez GSI trzeba sprawdzić ([PO9] §4); ta ściąga i baza wiedzy powstały z pomocą GSI [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §7].

## Checklista przed oddaniem tej części
- [ ] Każdy temat prowadzi do konkretnego miejsca dalej (wymaganie, test, tabela kosztów, wniosek).
- [ ] Co najmniej 15 pozycji przeczytanych w pełni i wpisanych do `bibliography.bib`, w tym książki (reguła liczenia wyżej).
- [ ] Definicje (chmura, repatriacja, IaC, GitOps, RTO/RPO, 3-2-1, zero trust, TCO, SLI/SLO, dostępność, prywatność) z numerem strony, sekcji albo artykułu.
- [ ] Przy każdym pojęciu z kilkoma definicjami zaznaczone, kto definiuje i czym się różnią.
- [ ] Cechy z [plan/02](02-cel-i-zakres.md) mają definicję ze źródła albo jawną definicję roboczą (trwałość).
- [ ] Przy a16z, 37signals, IDC i Flexerze zaznaczony charakter źródła; Barclays nieużyty.
- [ ] Porównanie z podobnymi rozwiązaniami ma kryteria i ocenę, nie tylko opis.
- [ ] Stan prawny podany z datą (2026-12-08 albo nowszą) i sprawdzony tuż przed oddaniem (C-703/25 P).
- [ ] Wnioski z przeglądu odniesione do celu pracy.
- [ ] Objętość mniejsza niż projekt + weryfikacja.
- [ ] Fragmenty powstałe z pomocą GSI oznaczone według [Z93] i [PO9].

## Od ciebie

Decyzje, których nie podejmie nikt poza tobą (albo promotorem):

1. Prywatność (temat 12): które ujęcie jest kryterium. Opcje: RODO (poufność i minimalizacja, art. 5 ust. 1 lit. c, f), NIST Privacy Framework (obserwowalność, CT.DP-P1), oba. Wynik trafia do wymagania w [plan/04](04-zalozenia-wymagania-technologie.md) i do kryterium w [plan/07](07-weryfikacja.md) temat 1.
2. Stos mediów (temat 13): wchodzi do przeglądu czy zakres go wyłącza z podaniem powodu; decyzja w [plan/02](02-cel-i-zakres.md).
3. Podobne rozwiązania (temat 11): które kryteria porównania i które repozytoria oraz prace trafiają do tabeli.
4. Tło o Kubernetesie (Pankowski, Powroźnik 2023; Koziolek, Eskandani 2023): wchodzi czy nie ([U7]).
5. Książki: czy czytasz Morrisa (wyd. 3, 2025, albo wyd. 2, 2020; cytować jedno) i Humble'a z Farleyem. Bez lektury nie liczą się do progu [DOD], a próg wymaga książek.
6. Płatne pełne teksty (Walker, Ellram, Beetz i Harrer, Tablan i Olariu, Koziolek, Hossain): lektura przez bibliotekę SGGW czy cytowanie tylko streszczeń.
7. Trwałość danych (temat 7): definicja ze źródła (słownik NIST, „data integrity”) czy jawna definicja robocza; punkt odniesienia po stronie chmury (np. S3) wybierasz w [plan/02](02-cel-i-zakres.md).
8. MTD (temat 6): tylko jeśli ustalasz próg niedostępności.
9. Układ (promotor): osobna część czy przegląd w ramach wstępu.
10. Tuż przed oddaniem: stan sprawy C-703/25 P, gwiazdki i daty commitów repozytoriów z tematu 11.
