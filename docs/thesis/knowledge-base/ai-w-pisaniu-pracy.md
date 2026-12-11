# Claude przy pisaniu pracy: zasady SGGW, prawo i wykrywanie tekstu z AI

Plik odpowiada na dwa pytania. Jak w praktyce wykrywa się tekst pisany przez AI, w tym przez Claude'a. Na ile Claude może pomagać przy pracy inżynierskiej w SGGW, żeby później nie było problemów. Na końcu jest macierz form pomocy i lista zasad oparta na ustaleniach z sekcji 1–4.

To nie jest porada prawna. Plik nie zawiera gotowych sformułowań do pracy ani do oświadczenia, tylko elementy, które muszą się w nich znaleźć.

Stan na 2026-12-11. Oznaczenia jak w [README.md](README.md): [źródło: …], [wniosek], [nieznane]. Skróty w nawiasach kwadratowych, np. [Z93], odsyłają do tabeli źródeł na końcu pliku. Wszystkie źródła sprawdzono 2026-12-11. Skróty [Z93], [PO9], [RA], [Z100] i [WII] znaczą to samo co w [struktura-pracy.md](struktura-pracy.md).

## 1. Jak działa wykrywanie

### 1.1. JSA (OPI), czyli to, czego używa SGGW

- SGGW sprawdza prace dyplomowe w Jednolitym Systemie Antyplagiatowym. Regulamin nie wymienia innych systemów [źródło: [RA] §1 ust. 1 i 3]. Ustawa wymaga sprawdzenia pisemnej pracy w JSA przed egzaminem dyplomowym [źródło: [PSWiN] art. 76 ust. 4].
- Moduł wykrywania AI działa w JSA od lutego 2024 r. i jest bezpłatny dla uczelni [źródło: [GOV-JSA]].
- Metoda według ministerstwa: miara perplexity. Tekst „bardzo szablonowy i przewidywalny” ma niską perplexity, a to daje „zasadne podejrzenie” użycia AI [źródło: [GOV-JSA]].
- Metoda według opisu JSA, przytoczonego w prezentacji Biblioteki Głównej SGGW: model językowy wyznacza prawdopodobieństwo kolejnych wyrazów i fraz w danym kontekście. Detekcja „opiera się na hipotezie, że im większa regularność w tekście, tym jest większe prawdopodobieństwo, że tekst został wytworzony przez model językowy” [źródło: [BG-SGGW], slajd „Działanie analizy SI”, cytat z jsa.opi.org.pl].
- JSA ma też analizę stylu. Fragmenty pisane innym stylem niż reszta pracy są wskazywane w raporcie [źródło: [BG-SGGW]]. Regulamin antyplagiatowy SGGW z 2022 r., czyli sprzed modułu AI, każe promotorowi przeanalizować „analizę manipulacji na tekście pracy, stylometrię oraz procentowy rozmiar prawdopodobieństwa” [źródło: [RA] §4 ust. 4]. To nie jest wynik detekcji AI [wniosek].
- JSA podaje tylko prawdopodobieństwo: „JSA nie daje stuprocentowej pewności”, a decyzję podejmuje promotor [źródło: [GOV-JSA]]. W SGGW promotor „może” użyć detektora AI z JSA i musi przy tym „zachować szczególną ostrożność przy interpretacji wyników” [źródło: [Z93] §4 ust. 5].
- Na innej uczelni (UR w Rzeszowie) analiza AI to osobny checkbox „Analiza SI”, który promotor zaznacza albo nie [źródło: [UR]]. Czy w SGGW wygląda to tak samo, nie wiadomo [nieznane].
- Jak wygląda część raportu JSA o AI (procent, podświetlone fragmenty, progi), nie ustaliłem. OPI nie opisuje tego publicznie, a jsa.opi.org.pl to aplikacja bez treści dla niezalogowanych. Blogi komercyjne przeczą sobie nawzajem [nieznane].
- Na jakich danych trenowano model JSA, jak radzi sobie z polskim tekstem technicznym i ile ma fałszywych alarmów, OPI nie podaje [źródło: [GOV-JSA] (brak liczb)], [nieznane].
- Niezależnych testów JSA nie znalazłem. Raport pracowników Uniwersytetu Szczecińskiego (2024, bez recenzji) opisuje 15 stron tekstu z GPT-4 i GPT-3.5, przy których JSA z usługą „Sprawdź SI” pokazał 0% podobieństwa i nie wykrył AI [źródło: [USZ]]. Forsal (2026-06-26) pisze o masowych fałszywych alarmach JSA w sezonie obron, ale nie podaje uczelni ani liczb [źródło: [FORSAL]]. Obie relacje są słabe: jedno studium przypadku i jeden artykuł prasowy [wniosek].
- Detektor oparty na perplexity szacuje, czy tekst jest przewidywalny. Nie wskaże, który model go napisał, a sama ta metoda nie odczytuje znaku wodnego Anthropic, bo do tego potrzebny jest klucz [wniosek: z opisu metody w [GOV-JSA] i [ANT-W]]. Czy OPI ma dostęp do detektora Anthropic, nie wiadomo (sekcja 1.4) [nieznane].

### 1.2. Plagiat.pl (dla porównania)

Regulamin SGGW wymienia tylko JSA (patrz 1.1), więc Plagiat.pl raczej nie będzie sprawdzał tej pracy [wniosek]. Jest tu, bo jego instrukcja dokładniej opisuje, jak czytać taki raport.

- Raport wykrywania AI koloruje fragmenty: zielony 0–40% („z dużym prawdopodobieństwem przez człowieka”), żółty 41–60% (nie da się określić), czerwony 61–100% („z dużym prawdopodobieństwem przy użyciu sztucznej inteligencji”) [źródło: [PLAG]].
- Producent podaje „skuteczność wynosi 95%” i błędy „nie przekracza 5%” [źródło: [PLAG]]. To deklaracja dostawcy, nie niezależny test. Ta sama strona myli przy tym definicje wyników fałszywie pozytywnych i fałszywie negatywnych [wniosek: porównanie z tekstem [PLAG]].
- Instrukcja ostrzega, że teksty „naukowe, specjalistyczne lub silnie sformalizowane” bywają błędnie oznaczane jako AI. Liczb nie należy czytać dosłownie: 80% to pewność modelu co do fragmentu, a nie udział AI w tekście [źródło: [PLAG]].
- Instrukcja zaleca dać autorowi szansę na wyjaśnienia i na przedstawienie „szkiców, notatek roboczych lub historii tworzenia tekstu” [źródło: [PLAG]].

### 1.3. Ile warte są detektory: badania niezależne

- Weber-Wulff i in. (2023) przetestowali 12 publicznych narzędzi oraz Turnitin i PlagiarismCheck. Wniosek: „neither accurate nor reliable”. Narzędzia częściej uznają tekst za ludzki, a zaciemnianie treści wyraźnie pogarsza ich wyniki [źródło: [WW23]].
- Liang i in. (2023): siedem detektorów oznaczyło średnio 61,22% esejów TOEFL pisanych przez osoby, dla których angielski nie jest językiem ojczystym, jako tekst AI. Eseje amerykańskich ósmoklasistów rozpoznawały niemal bezbłędnie. Przyczyną jest niższa perplexity, czyli węższe słownictwo. Po wzbogaceniu słownictwa odsetek fałszywych alarmów spadł do 11,77% [źródło: [LI23]].
- Polski, PolEval 2025 (zadanie Śmigiel): najlepszy system miał 92,5% trafności. Teksty ludzkie rozpoznał jako ludzkie w 94,4% przypadków, czyli około 5,6% fałszywych alarmów. Najlepsza metoda bez nadzoru (Binoculars, z rodziny opartej na perplexity) rozpoznała je w 88,9%, czyli około 11% fałszywych alarmów. Dla nowej domeny i nowego modelu trafność najlepszego systemu spadła do 61% [źródło: [PE25], tabela 3]. Generatorami były Bielik, Llama, Mistral, PLLuM i Gemma. Claude'a wśród nich nie było [źródło: [PE25] sekcja 3.2].
- Polski, CEAID (2025): dostrojone detektory osiągają AUC 0,97–0,98, a statystyczny Fast-DetectGPT 0,78. Przy 5% fałszywych alarmów dostrojone wykrywają około 89% tekstów AI, a Fast-DetectGPT 45%. Parafraza maszynowa nie osłabiła dostrojonych detektorów, ale detektory statystyczne myli zarówno parafraza, jak i podmiana znaków na podobne (homoglify) [źródło: [CEAID], tabela 6 i sekcja 4.3].
- Wniosek dla tej pracy: JSA według opisu należy do słabszej klasy, opartej na przewidywalności tekstu. Formalny, techniczny polski tekst też jest przewidywalny, więc fałszywy alarm jest możliwy także przy tekście pisanym w całości samodzielnie [wniosek: [GOV-JSA], [PE25], [LI23], [PLAG]].

### 1.4. Znak wodny w tekście Claude'a

- Anthropic dodaje znak wodny do tekstu generowanego przez Claude'a. Ogłosił to 2026-08-14 i zrobił to, żeby spełnić wymogi AI Act [źródło: [ANT-W]]. Podstawą jest art. 50 ust. 2 AI Act i Kodeks Praktyk UE, który Anthropic podpisał [źródło: [ANT-H]].
- Metoda to wersja SynthID-Text (Google DeepMind, Nature 2024). Model wybiera między równie dobrymi słowami według klucza zamiast zwykłego losowania. „Nothing is added to the text and there are no hidden characters” [źródło: [ANT-W]].
- Znak niesie Claude Opus 5.5, czyli model, którego używa ta sesja, a także m.in. Fable 5.x, Opus 4.6–5 i Sonnet 4.5–5.5. Obejmuje Claude Code [źródło: [ANT-H], tabela modeli]. Przy starszych modelach (Opus 4.6, Opus 4.5, Sonnet 4.6, Sonnet 4.5, Haiku 4.5, Opus 3) znak może zniknąć, gdy zapytanie ustawia `temperature`, `top_p` lub `top_k` [źródło: [ANT-D], [ANT-H]].
- Kto może go sprawdzić: nikt publicznie. API do wykrywania jest w prywatnym podglądzie dla uprawnionych podmiotów, wśród nich „educational organizations” [źródło: [ANT-W], [ANT-H]]. Czy OPI albo SGGW mają do niego dostęp, nie wiadomo [nieznane].
- Odporność na edycję: „Light editing probably won't remove the watermark completely; a complete rewrite where every word is replaced will” [źródło: [ANT-W]]. Help center podaje, że znak może zniknąć po mocnej edycji, parafrazie, tłumaczeniu albo zmieszaniu z innym tekstem, a w krótkich fragmentach bywa niewykrywalny [źródło: [ANT-H]].
- Korekta: przy poprawie cudzego tekstu znak ma „very little (if anything)” do zaczepienia, bo prawie wszystkie słowa należą do człowieka [źródło: [ANT-W]].
- Tłumaczenie wykonane przez Claude'a niesie znak, bo „every word is chosen by Claude” [źródło: [ANT-W]].
- Kod ma go mniej, bo tam, gdzie wynik musi być dokładny, znak nie działa. W komentarzach w kodzie może się pojawić [źródło: [ANT-W]].
- Obrazy (.png, .jpg, .svg) wygenerowane jako pliki dostają metadane C2PA, a nie znak wodny [źródło: [ANT-W]]. Czy pliki źródłowe zapisane przez Claude Code (np. kod TikZ) też je dostają, nie ustaliłem [nieznane].
- Co znak udowadnia: tylko tyle, że Claude „was likely involved with the content at some point”. Nie odróżnia „Claude to napisał” od „Claude to mocno zredagował”. Nie mówi nic o autorstwie ani o własności [źródło: [ANT-W]].
- Czy znak działa tak samo w polskim tekście, Anthropic nie podaje [nieznane].

### 1.5. Odcisk stylu: czy da się poznać, że to Claude

- Sun i in., „Idiosyncrasies in Large Language Models” (ICML 2025): klasyfikator odróżnia ChatGPT, Claude'a, Groka, Gemini i DeepSeeka z trafnością 97,1% [źródło: [IDIO]]. Sygnał siedzi głównie w doborze słów. Po przemieszaniu słów trafność wynosi 88,9%, a same elementy markdown dają 73,1% [źródło: [IDIO]].
- Claude według tej pracy częściej używa „here”, „according to”, „based on” i rzadziej słów „the”, „and”, „to”, „of”. Odpowiada też krócej i prościej niż ChatGPT [źródło: [IDIO]].
- Przepisanie przez inny model nie usuwa sygnału: klasyfikatory trenowane na tekstach sparafrazowanych albo przetłumaczonych przez LLM dalej mają ponad 90%. Na streszczeniach trafność spada, ale zostaje wyraźnie powyżej losowej [źródło: [IDIO]].
- Ograniczenia tej pracy: badano Claude 3.5 Sonnet, tekst angielski i odróżnianie modeli od siebie, a nie AI od człowieka. Przepisywania przez człowieka nie badano [źródło: [IDIO]], [nieznane]. Badań przypisujących polski tekst konkretnemu modelowi nie znalazłem [nieznane].
- Anthropic pisze, że komercyjne detektory szukają „tells”. Podaje przykłady: konstrukcję „this isn't [X], it's [Y]” i nadużywanie słowa „quietly” [źródło: [ANT-W]].
- Źródło praktyków, nie naukowe: Wikipedia „Signs of AI writing” (WikiProject AI Cleanup). Strona sama mówi, że nie jest polityką Wikipedii. Wymienia m.in. nadęte podkreślanie znaczenia, „regułę trzech”, negatywne paralelizmy, słownictwo typu „delve”, nadmiar pogrubień i markdown. Myślniki (em dash) oznacza jako sygnał historyczny („2022–September 2026”). Ostrzega: „Humans are notoriously bad at distinguishing human and LLM-generated text” i „Not all text featuring these indicators is AI-generated” [źródło: [WIKI]].
- Część tych sygnałów nie przenosi się na polski. Cudzysłów „…” i półpauza są w polskiej typografii zwykłe [wniosek].

## 2. Co mówią zasady SGGW i prawo

### 2.1. SGGW: akty, które obowiązują

Strona SGGW „Praca dyplomowa” podaje dwa akty o AI: [Z93] i [PO9]. Nowszych nie podaje [źródło: [SGGW-PD]]. Strona WII o pracy dyplomowej odsyła do tej samej strony („Zarządzenie Rektora SGGW dot. prac dyplomowych i wykorzystania AI”). Własnych zasad wydziału o AI nie znalazłem [źródło: [WII-PD]], [nieznane]. WZIM nie istnieje, informatykę prowadzi WII (patrz [struktura-pracy.md](struktura-pracy.md)).

Data [Z93]: w treści stoi „z dnia 30 września 2024 r.”, a w nazwie pliku na stronie SGGW „26 września”. Wiążąca jest data z treści [wniosek: [Z93], [PO9] wstęp].

#### Zarządzenie nr 93 [Z93]

- Definicja narzędzi GSI obejmuje generowanie „tekst, obrazy, wideo, dźwięk, wykresy, kod komputerowy” [źródło: [Z93] §1 pkt 4]. Praca dyplomowa to „szczególny rodzaj pracy” [źródło: [Z93] §1 pkt 3].
- SGGW jest „otwarta” na GSI [źródło: [Z93] §2 ust. 1]. Zarządzenie nie zawiera listy dozwolonych ani zakazanych zastosowań [wniosek: pełny tekst [Z93]].
- Student musi zachować krytycyzm i „gruntownie” weryfikować wyniki [źródło: [Z93] §3 ust. 1].
- Zakaz: do powszechnie dostępnych narzędzi GSI nie wolno przekazywać danych osobowych, tajemnic prawnie chronionych, „dzieł osób trzecich” w rozumieniu prawa autorskiego ani rezultatów twórczych objętych zasadami komercjalizacji SGGW [źródło: [Z93] §3 ust. 2]. Odpowiada za to osoba, która je przekazała [źródło: [Z93] §5 ust. 3].
- Promotor „ma obowiązek ustalenia w porozumieniu z podopiecznym” zasad korzystania z GSI w pracy [źródło: [Z93] §4 ust. 3]. Listę dozwolonych zastosowań ustala więc promotor [wniosek].
- Student musi wskazać „w sposób jawny i niebudzący wątpliwości formy i zakresu” użycia GSI. Musi też oznaczyć wygenerowane fragmenty tekstu i obiekty (tabele, wykresy, ilustracje, obrazy) [źródło: [Z93] §4 ust. 4].
- Treści z GSI bez takiego wskazania „nie są uznawane za treści stworzone przez osobę przygotowującą tę pracę” [źródło: [Z93] §5 ust. 1]. To czyn uchybiający godności studenta z odpowiedzialnością dyscyplinarną [źródło: [Z93] §5 ust. 4]. Nie wyklucza to innych form odpowiedzialności, w szczególności z prawa autorskiego [źródło: [Z93] §5 ust. 5]. Tryb opisuje regulamin antyplagiatowy [źródło: [Z93] §5 ust. 2].
- Obowiązek oznaczenia powstaje w chwili użycia GSI. Wynik detektora go nie zmienia [wniosek: [Z93] §4 ust. 4, §5 ust. 1].

#### Pismo okólne nr 9 [PO9]: jak oznaczać

- Dotyczy GSI użytego „do tworzenia koncepcji i planu pracy, prowadzenia analiz i konstruowania tekstu pracy” oraz wygenerowanych fragmentów i obiektów [źródło: [PO9] §1].
- Treść bez zmian: cudzysłów albo inne wyróżnienie uzgodnione z opiekunem oraz przypis dolny. Obiekty dostają podpis identyfikujący narzędzie [źródło: [PO9] §2 pkt 1–2].
- Przypis zawiera producenta lub dostawcę, nazwę i wersję narzędzia, nazwę modelu niestandardowego (jeśli był) i datę wygenerowania [źródło: [PO9] §2 pkt 3].
- Treść przetworzona w którąkolwiek stronę dostaje odnośnik na końcu akapitu albo w podpisie obiektu, z elementami z §2 pkt 3 i informacją „Fragment powstał przy wykorzystaniu…”. Dotyczy to dwóch kierunków: tekstu wygenerowanego, który student przerobił, oraz tekstu studenta, który przerobiło GSI [źródło: [PO9] §3].
- Źródła wskazane przez GSI trzeba sprawdzić i dopisać do przypisu [źródło: [PO9] §4].
- Jeśli GSI pomagało formułować zagadnienia, plan pracy, wnioskowanie albo analizę, sposób użycia opisuje się we wstępie [źródło: [PO9] §5].
- Na końcu pracy jest osobna część zestawienia literatury, „Narzędzia generatywnej sztucznej inteligencji”: producent, narzędzie, wersja [źródło: [PO9] §6].
- O szczegółowej formie decyduje opiekun pracy [źródło: [PO9] §7].

#### Oświadczenie

- Osobnego oświadczenia o użyciu AI w SGGW nie znalazłem. Przeszukałem pełne teksty [Z93], [PO9], [RA], [Z100] z załącznikami, wzoru pracy WII z 2026-11, regulaminu studiów od 1.10.2026 (rozdz. XI), listy dokumentów przed egzaminem z [WII-PD] i załącznika do Zarządzenia nr 78/2025 (dotyczy doktoratów). Żaden nie ma takiego oświadczenia ani klauzuli o AI w oświadczeniu autora [źródło: [Z93], [PO9], [RA], [Z100], [WII], [RS], [WII-DPE], [Z78]]. Pozostałych dokumentów ze strony [SGGW-PD] (przewodniki z 2020 r., zarządzenie nr 46/2020 o egzaminach zdalnych) nie otwierałem, bo powstały przed GSI [wniosek].
- Wzór oświadczenia autora mówi, że praca została „napisana przeze mnie samodzielnie” i „nie zawiera treści uzyskanych w sposób niezgodny z obowiązującymi przepisami prawa”. Autor składa je „Świadom/a odpowiedzialności prawnej, w tym odpowiedzialności karnej za złożenie fałszywego oświadczenia” [źródło: [WII], [Z100] zał.].
- Ujawnienie użycia GSI odbywa się więc w samej pracy: przypisy i odnośniki ([PO9] §2–3), opis we wstępie (§5) i wykaz narzędzi (§6). Oświadczenie o samodzielności czyta się razem z [Z93] §5 ust. 1: treść oznaczona nie jest przypisywana autorowi, a treść nieoznaczona zostaje mu przypisana [wniosek].
- [Z100] §1 ust. 1 i ustawa wymagają, żeby praca była „samodzielnym opracowaniem” [źródło: [Z100] §1 ust. 1, [PSWiN] art. 76 ust. 2].

#### Regulamin antyplagiatowy [RA]

Promotor ocenia raport JSA i akceptuje pracę albo stwierdza niesamodzielność. Wtedy informuje dziekana, a ten może skierować wniosek do rektora o zbadanie sprawy przez komisję dyscyplinarną [źródło: [RA] §4 ust. 4–9]. Regulamin pochodzi z 2022 r. i nie ma osobnej procedury dla AI ani dla przedstawiania szkiców przez autora [wniosek: pełny tekst [RA]].

### 2.2. Ustawy

- Praca dyplomowa jest „samodzielnym opracowaniem […] prezentującym […] umiejętności samodzielnego analizowania i wnioskowania” [źródło: [PSWiN] art. 76 ust. 2].
- Nieważność dyplomu: rektor ją stwierdza, gdy autor „przypisała sobie autorstwo istotnego fragmentu lub innych elementów cudzego utworu lub ustalenia naukowego” [źródło: [PSWiN] art. 77 ust. 5].
- Postępowanie wyjaśniające wszczyna się z urzędu przy „przywłaszczeniu sobie autorstwa albo wprowadzeniu w błąd co do autorstwa całości lub części cudzego utworu” [źródło: [PSWiN] art. 287 ust. 2 pkt 1, art. 312 ust. 3]. Kary dyscyplinarne sięgają od upomnienia do wydalenia z uczelni [źródło: [PSWiN] art. 308].
- Prawo autorskie: utwór to „przejaw działalności twórczej o indywidualnym charakterze” [źródło: [PA] art. 1 ust. 1]. Przywłaszczenie autorstwa cudzego utworu grozi grzywną, ograniczeniem wolności albo pozbawieniem wolności do lat 3 [źródło: [PA] art. 115 ust. 1].
- Sporne: art. 77 ust. 5 PSWiN i art. 115 PA mówią o „cudzym utworze”. Prezentacja Biblioteki Głównej SGGW stwierdza, że utwór „z definicji jest wyłącznie rezultatem pracy ludzkiej” [źródło: [BG-SGGW]]. Jeśli tak, nieoznaczony tekst Claude'a nie musi podpadać pod te przepisy. Pewną podstawą odpowiedzialności jest za to [Z93] §5 ust. 1 i 4, czyli odpowiedzialność dyscyplinarna. Dochodzi do tego treść podpisanego oświadczenia o samodzielności [wniosek]. Orzecznictwa w tej sprawie nie szukałem [nieznane].

### 2.3. Wytyczne krajowe

- Ministerstwa (MNiSW) ani KRASP nie wydały rekomendacji o AI w pracach dyplomowych. Szukałem na gov.pl/web/nauka, w wynikach dla krasp.org.pl i w protokołach RGNiSW [nieznane].
- Na posiedzeniu RGNiSW 2026-04-02 minister mówiła, że resort zakłada, iż trwające dyskusje „zaowocują rekomendacjami”. Przewodniczący powiedział, że dyskusja to „jedynie początek stałego procesu, a nie jednorazowa debata” [źródło: [RG]]. Zasady ustalają więc uczelnie, w SGGW [Z93] i [PO9] [wniosek].

## 3. Macierz: forma pomocy, zasady, ryzyko wykrycia

Kolumna „Zasady SGGW”: żaden akt nie mówi wprost „dozwolone”. Każda komórka podaje przepis, który ma zastosowanie, a ostateczne zasady ustala promotor ([Z93] §4 ust. 3). Kolumna „Ryzyko wykrycia”: „brak” znaczy, że pomoc nie dotyka tekstu pracy, „niskie”, że wpływa na treść, ale nie na słowa, a „wysokie”, że słowa wygenerowane przez AI trafiają do oddanego tekstu.

| Forma pomocy | Zasady SGGW | Ryzyko wykrycia |
| --- | --- | --- |
| Mentoring sokratejski: pytania, zadania pisarskie | Wsparcie planu i wnioskowania, więc opis we wstępie ([PO9] §5) i wykaz narzędzi (§6) [wniosek] | Brak. Tekst pisze autor |
| Recenzja szkiców autora: uwagi bez zdań zastępczych | Jak wyżej: wstęp (§5) i wykaz (§6) [wniosek]. Przekazanie własnego szkicu nie narusza [Z93] §3 ust. 2, chyba że szkic zawiera cytaty z cudzych utworów albo rezultat twórczy w rozumieniu zasad komercjalizacji. To drugie ustalić z promotorem (§4 ust. 3) [wniosek] | Brak, dopóki autor nie przejmuje sformułowań z uwag. Jeśli przejmuje, niskie lub wysokie |
| Zdania przykładowe w czacie, które autor przepisuje | Treść „pierwotnie wygenerowana”, potem „przetworzona” przez studenta, więc odnośnik na końcu akapitu ([PO9] §3), niezależnie od tego, ile autor zmienił. Bez oznaczenia nie jest uznana za treść autora ([Z93] §5 ust. 1) [wniosek] | Lekka edycja: wysokie. Znak wodny przetrwa ([ANT-W]), choć JSA go nie odczytuje (1.1), a dobór słów niesie sygnał modelu ([IDIO]). Pełne przepisanie własnymi słowami: niskie. Znak znika ([ANT-W]), zostaje treść i układ zdania. Jak to działa na ludzką parafrazę, nie zbadano [nieznane] |
| Konspekt i struktura rozdziałów | Plan pracy, więc opis we wstępie ([PO9] §5) | Brak lub niskie. Struktura to nie słowa |
| Fakty z bazy wiedzy o repo (ta baza powstała z pomocą agentów Claude) | Weryfikacja ([Z93] §3 ust. 1). Jeśli baza wpływa na analizę, opis we wstępie ([PO9] §5). Fakt sprawdzony w repo (plik, commit) cytuje się jako repo [wniosek] | Niskie, jeśli autor pisze fakt własnymi słowami. Wysokie, jeśli przepisuje zdania z bazy |
| Wyszukiwanie literatury | Źródła wskazane przez GSI trzeba sprawdzić ([PO9] §4). Czy samo wyszukiwanie wymaga przypisu, czy wystarczy wstęp i wykaz, decyduje opiekun ([PO9] §7) [nieznane] | Brak. Autor czyta i cytuje źródło sam |
| Narzędzia LaTeX/Pandoc, bibliografia (`.bib`), skrypty budujące | Kod z GSI mieści się w definicji ([Z93] §1 pkt 4), ale nie jest treścią ani obiektem pracy. Czy wymaga wzmianki, nie ustalono. Najbezpieczniej podać w wykazie (§6) i uzgodnić z promotorem [nieznane] | Brak. Do JSA trafia tekst pracy |
| Tłumaczenie źródeł | Wklejenie cudzego utworu do publicznego narzędzia GSI łamie [Z93] §3 ust. 2. Przepis nie wyłącza tekstów na wolnej licencji [wniosek] | Wysokie, jeśli tłumaczenie trafia do pracy. Tłumaczenie Claude'a niesie znak ([ANT-W]) |
| Korekta językowa tekstu autora | Tekst studenta „przetworzony z wykorzystaniem” GSI, więc odnośnik na końcu akapitu ([PO9] §3) | Niskie. Znak ma mało miejsca ([ANT-W]). Wygładzony, przewidywalny tekst może jednak podnieść wynik detektora opartego na perplexity [wniosek: [GOV-JSA], [LI23]] |
| Rysunki, diagramy, tabele | Obiekty pracy, więc podpis z narzędziem ([PO9] §2 pkt 2 albo §3). Wymaga tego [Z93] §4 ust. 4 | Niskie dla JSA, które bada tekst [wniosek]. Pliki obrazów z Claude'a mają metadane C2PA ([ANT-W]) |
| Listingi kodu | Kod z GSI mieści się w definicji ([Z93] §1 pkt 4). Listing kodu napisanego przez agenta dostaje podpis według [PO9] §2 albo §3 [wniosek]. Które pliki repo napisał agent, wie tylko autor [nieznane] | Niskie. Kod ma mało znaku ([ANT-W]). Komentarze w kodzie mogą go nieść |

Co ująć w pracy, bo osobnego oświadczenia o AI nie ma (sekcja 2.1): opis roli Claude'a we wstępie ([PO9] §5), przypisy i odnośniki przy fragmentach i obiektach (§2–3) oraz wykaz narzędzi (§6). Wykaz podaje producenta, narzędzie i wersję, np. dostawcę, nazwę produktu (Claude Code) i modele. Lokalne transkrypcje Claude Code w `~/.claude/projects/` zapisują identyfikator modelu (w tym repo `claude-opus-5-5`, `claude-fable-5-2` i `claude-sonnet-5-5`) oraz znacznik czasu każdej wiadomości [wniosek: odczyt plików `.jsonl` 2026-12-11]. To dane, których [PO9] §2 pkt 3 wymaga w przypisie.

## 4. Dowody własnego autorstwa

- Plagiat.pl zaleca promotorom dać autorowi szansę na przedstawienie „szkiców, notatek roboczych lub historii tworzenia tekstu” [źródło: [PLAG]]. Czy SGGW przyjmuje historię gita jako dowód, żaden akt nie mówi [nieznane].
- Rozdziały pracy leżą w repo w `docs/thesis/chapters/`. Historia tej ścieżki na gałęzi `thesis-docs-update` ma pięć commitów od 2026-12-07, m.in. `76b0ef7` i `a392688` [wniosek: `git log -- docs/thesis/chapters`, 2026-12-11]. To za mało, żeby pokazać, jak tekst powstawał zdanie po zdaniu [wniosek].
- Commity agentów mają tę samą tożsamość autora git co commity człowieka i nie mają dopisku o współautorstwie, bo tak ustawiono globalne zasady agentów. Sama historia gita nie pokazuje więc, kto napisał zmianę [wniosek: `git log --format=%an`, `~/.claude/CLAUDE.md`, sekcja „Commit attribution”].
- Transkrypcje Claude Code pokazują, co Claude napisał w czacie, i dają w ten sposób przeciwny dowód: czego Claude nie napisał. Domyślnie są usuwane po 30 dniach (`cleanupPeriodDays`, domyślnie `30`) [źródło: [CC-SET]]. W tym repo najstarszy zachowany wpis pochodzi z 2026-11-27, więc wcześniejsze sesje mogły już zniknąć [wniosek: najmniejszy `timestamp` ze wszystkich plików `.jsonl`, odczyt 2026-12-11].

## 5. Jak pomagać, żeby nie było problemów

Lista wynika tylko z sekcji 1–4.

1. Ustalić z promotorem zasady korzystania z Claude'a, najlepiej mailem, żeby został ślad. Ustalenie należy do promotora ([Z93] §4 ust. 3), a formę oznaczeń wybiera opiekun ([PO9] §7). Do uzgodnienia: wyszukiwanie literatury, narzędzia LaTeX/Pandoc, korekta i baza wiedzy.
2. Wybierać formy pomocy, które nie wkładają słów AI do tekstu: pytania, uwagi do szkiców bez zdań zastępczych, wskazanie, co akapit ma zawierać, i fakty z odnośnikiem do pliku w repo. Ryzyko wykrycia jest wtedy żadne albo niskie (sekcja 3), a ujawnienie sprowadza się do wstępu i wykazu ([PO9] §5–6).
3. Akapit napisany na podstawie zdania przykładowego wymaga odnośnika ([PO9] §3), także po pełnym przepisaniu. Ryzyko wykrycia zależy od tego, ile słów zostanie: lekka edycja zostawia znak wodny, pełne przepisanie go usuwa ([ANT-W]). Bez odnośnika obchodzi się schemat treści albo pytanie, na które akapit ma odpowiadać. Jeśli zdanie przykładowe jednak powstanie, autor przepisuje je w całości i oznacza akapit.
4. Nie wklejać do Claude'a cudzych tekstów do tłumaczenia ani streszczenia ([Z93] §3 ust. 2). Do ustalenia z promotorem: czy agenci, którzy sami pobierają strony z dokumentacją przy budowie bazy wiedzy, też „przekazują” cudze utwory w rozumieniu tego przepisu [nieznane].
5. Każdy fakt i źródło od Claude'a sprawdzić u źródła ([Z93] §3 ust. 1, [PO9] §4). W pracy cytować repo (plik, commit) albo oryginalne źródło, a nie bazę wiedzy.
6. Zapisywać na bieżąco, w czym Claude pomógł: model i datę (z transkrypcji) oraz formę pomocy. Z tego powstaje opis we wstępie, wykaz i ewentualne przypisy ([PO9] §2 pkt 3, §5, §6).
7. Pisać rozdziały samemu i commitować często, osobno od zmian robionych przez agentów (baza wiedzy, plan, narzędzia). Agenci nie powinni commitować w `docs/thesis/chapters/`. Wtedy historia tego katalogu odpowiada pracy autora [wniosek: sekcja 4].
8. Zachować transkrypcje dłużej niż domyślne 30 dni, np. przez zmianę `cleanupPeriodDays` albo kopię katalogu, jeśli mają posłużyć za dowód [wniosek: [CC-SET], sekcja 4].
9. Wynik detektora nie decyduje o obowiązku oznaczenia, bo ten wynika z samego użycia ([Z93] §5 ust. 1). Fałszywy alarm przy tekście technicznym jest możliwy ([PLAG], [PE25]). Wtedy autor pokazuje zasady uzgodnione z promotorem, oznaczenia w pracy i zapis z punktów 6–8.

## Źródła

Wszystkie z dostępem 2026-12-11.

| Skrót | Źródło |
| --- | --- |
| [Z93] | Zarządzenie nr 93 Rektora SGGW z dnia 30 września 2024 r. w sprawie zasad wykorzystania narzędzi generatywnej sztucznej inteligencji w pracach osób kształcących się w SGGW. <https://www.sggw.edu.pl/wp-content/uploads/2024/11/Zarzadzenie-Nr-93-Rektora-Szkoly-Glownej-Gospodarstwa-Wiejskiego-w-Warszawie-z-dnia-26-wrzesnia-2024-r.-5.pdf> |
| [PO9] | Pismo okólne nr 9 Rektora SGGW z dnia 7 grudnia 2024 r. w sprawie sposobu oznaczania fragmentów tekstu oraz obiektów prac wygenerowanych przez narzędzia GSI. <https://www.sggw.edu.pl/wp-content/uploads/2025/04/Pismo-okolne-Nr-9-Rektora-SGGW-w-Warszawie-z-dnia-7-grudnia-2024-r.pdf> |
| [RA] | Regulamin antyplagiatowy SGGW, załącznik do Zarządzenia nr 3 Rektora SGGW z 19 stycznia 2022 r. <https://www.sggw.edu.pl/wp-content/uploads/2024/10/Zalacznik-do-Zarzadzenia-Nr-3-Rektora-SGGW-z-dnia-19-stycznia-2022-r.-1.pdf> |
| [Z100] | Zarządzenie nr 100 Rektora SGGW z 22 września 2021 r., Wytyczne dotyczące przygotowywania prac dyplomowych, z wzorem oświadczeń. <https://www.sggw.edu.pl/wp-content/uploads/2021/11/Zarzadzenie-Nr-100-Rektora-SGGW-z-dnia-22-wrzesnia-2021-r.-w-sprawie-wprowadzenia-Wytycznych-dotyczacych-przygotowywania-prac-dyplomowych-w-Szkole-Glownej-Gospodarstwa-Wiejskiego-w-Warszawie1.pdf> |
| [WII] | Wzór pracy inżynierskiej WII (DOCX), strona z oświadczeniami. <https://wii.sggw.edu.pl/wp-content/uploads/sites/15/2026/11/Wzor-Praca-inzynierska-szablon-WII.docx> |
| [RS] | Regulamin studiów SGGW od 1.10.2026, załącznik do uchwały nr 76/2025/2026, rozdz. XI. <https://www.sggw.edu.pl/wp-content/uploads/2026/05/Zalacznik-do-Uchwaly-nr-76-2025_2026-w-sprawie-zmian-w-Regulaminie-Studiow.pdf> |
| [WII-DPE] | WII, „Dokumenty przed egzaminem” (lista). <https://wii.sggw.edu.pl/wp-content/uploads/sites/15/2026/10/Dokumenty-przed-egzaminem.pdf> |
| [Z78] | Załącznik nr 1 do Zarządzenia nr 78 Rektora SGGW z 21 lipca 2025 r. (wytyczne rozpraw doktorskich). <https://www.sggw.edu.pl/wp-content/uploads/2025/09/Zalacznik-Nr-1-do-Zarzadzenia-Nr-78-Rektora-SGGW-z-dnia-21-lipca-2025-r.docx> |
| [WII-PD] | WII, „Praca i egzamin dyplomowy”. <https://wii.sggw.edu.pl/strefa-studenta/praca-i-egzamin-dyplomowy/> |
| [SGGW-PD] | SGGW, „Praca dyplomowa” (lista aktów). <https://www.sggw.edu.pl/studenci/praca-dyplomowa/> |
| [BG-SGGW] | Biblioteka Główna SGGW, prezentacja „Generatywna SI a plagiat” (PDF z 2024-03-15). <https://bg.sggw.edu.pl/wp-content/uploads/sites/57/2024/03/Generatywna-SI-a-plagiat-K-Fraczak.pdf> |
| [PSWiN] | Ustawa Prawo o szkolnictwie wyższym i nauce, tekst jednolity Dz.U. 2026 poz. 1362. <https://api.sejm.gov.pl/eli/acts/DU/2026/1362/text.pdf> |
| [PA] | Ustawa o prawie autorskim i prawach pokrewnych, tekst jednolity Dz.U. 2025 poz. 24, tekst ujednolicony. <https://eli.gov.pl/api/acts/DU/2025/24/text/U/D20250024Lj.pdf> |
| [RG] | Protokół posiedzenia RGNiSW z 2 kwietnia 2026 r. <https://rgnisw.nauka.gov.pl/wp-content/uploads/2026/03/Protokol-RG-02.04.2026-r_MP2026-05-10-p.pdf> |
| [GOV-JSA] | MNiSW, „JSA – promotor sprawdzi, czy student korzystał z technologii ChatGPT”, 2024-02-15. <https://www.gov.pl/web/nauka/jsa--promotor-sprawdzi-czy-student-korzystal-z-technologii-chatgpt> |
| [UR] | Uniwersytet Rzeszowski, pismo do promotorów i recenzentów 2026 (obieg pracy, „Analiza SI”). <https://www.ur.edu.pl/files/ur/import/private/113/Student-Praca%20dyplomowa%20i%20egzamin%20dyplomowy/Pismo%20do%20Prom.%20i%20Recenz.%202026.pdf> |
| [USZ] | T. Miller, A. Krzemińska, „Wykorzystanie ChatGPT-4 i GPT-3.5 w pisaniu prac magisterskich”, Uniwersytet Szczeciński, 2024-04-10 (raport bez recenzji). <https://ai.usz.edu.pl/wp-content/uploads/2024/04/Raport-JSA.pdf> |
| [FORSAL] | K. Kania, „Fałszywe alarmy AI blokują obrony prac”, Forsal, 2026-06-26 (prasa). <https://forsal.pl/lifestyle/edukacja/artykuly/11268267,falszywe-alarmy-ai-blokuja-obrony-prac-uczelnie-maja-powazny-problem.html> |
| [PLAG] | Plagiat.pl, „Interpretacja – raport wykrywania AI” (materiał producenta). <https://instytucje-raport.plagiat.pl/interpretacja-raport-dai> |
| [WW23] | D. Weber-Wulff i in., „Testing of detection tools for AI-generated text”, International Journal for Educational Integrity 19, 26 (2023), doi:10.1007/s40979-023-00146-z. <https://arxiv.org/abs/2306.15666> |
| [LI23] | W. Liang i in., „GPT detectors are biased against non-native English writers”, Patterns (2023). <https://arxiv.org/html/2304.02819v3> |
| [PE25] | P. Przybyła, J. Strebeyko, A. Wróblewska, „PolEval 2025 Task 1 Śmigiel: Spotting Machine-Generated Text from LLMs for Polish”, Proceedings of the PolEval 2025 Workshop, s. 5–15. <https://aclanthology.org/2025.poleval-main.2.pdf> |
| [CEAID] | D. Macko, J. Kopal, „CEAID: Benchmark of Multilingual Machine-Generated Text Detection Methods for Central European Languages”, arXiv:2509.26051. <https://arxiv.org/html/2509.26051v1> |
| [IDIO] | M. Sun, Y. Yin, Z. Xu, J. Z. Kolter, Z. Liu, „Idiosyncrasies in Large Language Models”, ICML 2025 (PMLR 267). <https://arxiv.org/html/2502.12150v2>, <https://proceedings.mlr.press/v267/sun25z.html> |
| [WIKI] | Wikipedia, „Signs of AI writing”, WikiProject AI Cleanup (źródło praktyków, nie polityka). <https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing> |
| [ANT-W] | Anthropic, „How Claude's text watermark works”, 2026-08-14, aktualizacja 2026-09-01. <https://www.anthropic.com/news/claude-text-watermark> |
| [ANT-H] | Claude Help Center, „How Claude marks AI-generated content”. <https://support.claude.com/en/articles/16266773-how-claude-marks-ai-generated-content> |
| [ANT-D] | Claude Platform Docs, „Text watermark”. <https://platform.claude.com/docs/en/build-with-claude/text-watermark> |
| [CC-SET] | Claude Code Docs, ustawienie `cleanupPeriodDays`. <https://code.claude.com/docs/en/settings-reference> |
