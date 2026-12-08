# Ściąga: omówienie wyników, analiza kosztów (TCO)

- Rola tej części (hasła): roczny koszt środowiska domowego a zastąpione abonamenty; wrażliwość na moc i cenę prądu.
- Wymagania: element 12 „omówienie wyników” [Z100] §7; metoda z uzasadnieniem, wyniki i ich interpretacja, porównanie z innymi rozwiązaniami [U1], [U2], [U12] [KB struktura-pracy.md §4]; zakres TCO z [KB struktura-pracy.md §5] („Koszty (TCO)”).
- Orientacyjna objętość: patrz plan/README.md §2

## Tematy, w kolejności

### Temat 1 — hasła: model kosztów, granice, wzory
- Pytania: co wchodzi do kosztu (energia, amortyzacja, usługi zewnętrzne), a co nie? Czy liczony jest koszt krańcowy serwera, czy pełny koszt gospodarstwa? W jakiej walucie, z VAT czy bez, na jaki dzień?
- Fakty: wzory `K_e`, `K_a`, `K_u`, `K_dom = K_e + K_a + K_u`, `K_chmura = Σ abonamentów` [KB odtwarzanie-i-koszty.md C.4]; opłaty stałe (abonament, stała sieciowa) poza kosztem krańcowym, z wyjątkiem opłaty mocowej, jeśli serwer przesuwa gospodarstwo do wyższego progu [C.3, C.4]; serwer ok. 1,1 MWh/rok to [wniosek] z pomiaru czerwcowego [C.3].
- Cytować: Walker, „The Real Cost of a CPU Hour”, IEEE Computer 42(4) 2009, doi:10.1109/MC.2009.135 (nie mylić z `10.1109/MC.2009.364`); Kashef, Altmann, GECON 2011, doi:10.1007/978-3-642-28675-9_4 [KB struktura-pracy.md §5]. Pełnego tekstu Walkera nie sprawdzono [KB struktura-pracy.md §5].

### Temat 2 — hasła: energia, moc, cena kWh, pomiar
- Pytania: jaka jest średnia moc z ≥ 30 dni po wszystkich optymalizacjach? Na ile wiarygodna jest wtyczka Tuya (kontrola 24 h watomierzem)? Co jeszcze wisi na tej wtyczce (router, UPS)? Jaka cena za kWh wynika z faktury, ze wszystkimi opłatami zmiennymi?
- Fakty: czujnik `sensor.serwer_current_consumption`, wtyczka Tuya `TS011F` [C.1]; czerwiec 2026: 147,4 W przed fazą 1, 130,2 W po fazie 1, minimum 83,3 W; cel fazy 2 (110–115 W) to plan, nie pomiar [C.1]; dalsze optymalizacje po ostatnim pomiarze bez pomiaru zbiorczego [C.1]; liczby cząstkowe (RAPL, HDD, GPU) z różnych metod się nie sumują [C.1].
- Cena: cena „wszystko zmienne” = (energia + akcyza + zmienna sieciowa + jakościowa + OZE + kogeneracyjna) × 1,23 [C.3]; przedział ok. 0,96–1,10 zł/kWh brutto zależnie od OSD [C.3]; średnia URE 0,49516 zł/kWh netto za samą energię [C.3]; Enea G11 0,4980 zł/kWh netto, sama energia [KB struktura-pracy.md §5] (rozbieżność niżej).
- Procedura pomiaru: eksport historii HA (statystyki długoterminowe albo REST `/api/history/period`; REST wymaga nagłówka z tokenem Long-Lived Access Token, a każde żądanie bez niego HA liczy jako nieudane logowanie: powiadomienie „Login attempt failed”, a przy dodatnim `login_attempts_threshold` ban IP bez automatycznego zdjęcia [plik `CLAUDE.md`, gotcha o `/api/*` HA]) za ≥ 30 dni, różnica liczników kWh, jeśli wtyczka je ma; 24 h równolegle z watomierzem [C.6], [KB struktura-pracy.md §6.5].

### Temat 3 — hasła: amortyzacja, sprzęt, okres
- Pytania: które części kupiono na homelab, a które pochodzą z dawnego komputera? Po jakiej wartości liczyć sprzęt używany? Jaki okres amortyzacji i dlaczego? Czy przepisy podatkowe są tu normą, czy tylko konwencją okresu (prywatne gospodarstwo, nie działalność)?
- Fakty: `K_a = Σ (cena − wartość rezydualna) / okres`, liniowo, przykład 5 lat [C.4]; KŚT 487 „Zespoły komputerowe”, stawka 30% (czyli ok. 3,33 roku), ustawa o PIT, Dz.U. 2026 poz. 592, zał. 1 [KB struktura-pracy.md §5]; jednorazowy odpis do 10 000 zł: brak w KB, sprawdzić w tekście tej samej ustawy przed użyciem.
- Sprzęt [KB odtwarzanie-i-koszty.md A.1]: Ryzen 9 3950X, MSI MS-7C37, 64 GB DDR4, Arc B580, 5 × HDD 3 TB, NVMe (2 × 1 TB + 238 GiB). Ceny katalogowe tylko jako punkt odniesienia: 3950X 749 USD (premiera 2019), B580 249 USD (premiera 2024-12) [C.5]. README podaje inny sprzęt (i5-12600K) [A.1].

### Temat 4 — hasła: usługi zewnętrzne, plany, ceny
- Pytania: na jakim planie jest każda usługa? Czy OCI nalicza opłaty za nadwyżkę ponad Always Free? Ile kosztuje domena i u którego rejestratora?
- Fakty [KB odtwarzanie-i-koszty.md C.2], ceny z 2026-11-27: Hetzner BX11 3,20 EUR/mies. netto; OCI A1 4 OCPU / 24 GB wobec Always Free 2 OCPU / 12 GB od 2026-06-15 (rozbieżność, budżet `free-tier-guard` z progiem 1) [A.4, C.2]; domena `nerine.dev` 12,20 USD/rok przy odnowieniu w Cloudflare Registrar (agregator, rejestrator nieznany); Cloudflare DNS w planie darmowym; Tailscale Personal (niekomercyjnie, 50 zasobów otagowanych); Bitwarden SM Free (3 projekty, używane 2); GitHub Actions bez limitu dla repo publicznego; Google OAuth, Discord, Let's Encrypt bez opłat [wniosek].
- Dawne VPS-y (HAProxy do 2026-08-20, `argon`): koszt nieznany [KB pytania-do-autora.md „Sprzęt i koszty”, pytanie o koszt VPS-ów].

### Temat 5 — hasła: abonamenty, zamienniki, porównanie
- Pytania: które abonamenty autor faktycznie miał i z których zrezygnował (z datą)? Które usługi homelabu nie zastępują niczego płatnego? Czy zamiennik jest pełny? Do sprawdzenia: nowości w VOD a Jellyfin, klient synchronizacji a copyparty.
- Fakty: tabela repatriacji „zamiennik działa / abonament był” [KB technologie/05 §4.1]; co zostało w chmurze i dlaczego [KB technologie/05 §4.2]; ceny katalogowe z typem OF/ART [KB technologie/05 §3]; ceny referencyjne w PLN brutto [C.5].
- Cytować: IDC Saroff 2024 (8–9% planuje pełną repatriację); Wang, Casado, a16z 2021 (autorzy nazywają liczby szacunkami); 37signals „Cloud exit” (blog firmowy); Flexera 2026 [KB struktura-pracy.md §5].

### Temat 6 — hasła: wrażliwość, próg opłacalności, warianty
- Pytania: jak zmienia się koszt roczny dla 3 wartości mocy i 2 cen prądu? Po ilu miesiącach sprzęt się zwraca? Co, jeśli abonamenty kosztują mniej niż energia plus usługi (mianownik wzoru ≤ 0)?
- Fakty: wzór progu `cena_sprzętu / (K_chmura/12 − (K_e + K_u)/12)` [miesiące] [C.4]; propozycja mocy 83 / 110 / 130 W [C.4]; tabela C.5 to ilustracja metody, nie wyniki [C.5]; [wniosek] w KB: faza 1 obniżyła średnią o 17,2 W, ok. 158 zł/rok przy 1,05 zł/kWh [C.5].

### Temat 7 — hasła: koszty pominięte, ograniczenia
- Pytania: ile godzin pracy autor włożył i czy je wycenia? Jak ująć ryzyko utraty danych (dane bez kopii, jeden host) i wartość edukacyjną? Czym różni się sytuacja gospodarstwa od firm z raportów rynkowych?
- Fakty: koszty pominięte nazwane wprost: czas autora, ryzyko utraty danych, wartość edukacyjna [C.4]; dane rynkowe dotyczą firm, nie gospodarstw domowych [KB struktura-pracy.md §5]; dane bez kopii i granica jednego hosta [KB odtwarzanie-i-koszty.md B.1, B.5].

## Tabele do wypełnienia (każda wartość z jednostką i źródłem)

Źródło = faktura (nr, data), pomiar (okres, narzędzie) albo cennik (URL, data dostępu).

Parametry wejściowe:

| Parametr | Wartość | Jednostka | Źródło |
|---|---|---|---|
| `P_śr` (≥ 30 dni) | | W | pomiar HA, okres |
| zużycie w okresie | | kWh | pomiar HA |
| odchyłka wtyczki wobec watomierza (24 h) | | % | pomiar |
| cena energii, wszystkie opłaty zmienne, brutto | | zł/kWh | faktura |
| zmiana progu opłaty mocowej przez serwer | | zł/mies. | faktura / taryfa |
| kurs EUR, USD | | zł | NBP, data |

Sprzęt (amortyzacja):

| Element | Cena zakupu [zł] | Data zakupu | Kupiony na homelab? | Wartość rezydualna [zł] | Okres [lata] lub stawka [%] | `K_a` [zł/rok] | Źródło |
|---|---|---|---|---|---|---|---|

Usługi zewnętrzne:

| Usługa | Plan | Cena | Waluta, netto/brutto | Okres rozliczenia | Koszt roczny [zł] | Źródło |
|---|---|---|---|---|---|---|
| Hetzner BX11 | | | | | | |
| OCI | | | | | | |
| domena `nerine.dev` | | | | | | |
| Cloudflare, Tailscale, Bitwarden, GitHub | | | | | | |

Abonamenty zastąpione:

| Usługa | Plan | Cena [zł/mies. brutto] | Od–do (rezygnacja) | Zamiennik w homelabie | Pełny zamiennik? | Źródło |
|---|---|---|---|---|---|---|

Wrażliwość (3 × 2) i próg:

| `P_śr` [W] | kWh/rok | `K_e` przy cenie A [zł/rok] | `K_e` przy cenie B [zł/rok] | `K_dom` A | `K_dom` B | Próg A [mies.] | Próg B [mies.] |
|---|---|---|---|---|---|---|---|
| niska (np. minimum) | | | | | | | |
| zmierzona średnia | | | | | | | |
| wysoka (np. sprzed fazy 1) | | | | | | | |

## Rysunki i tabele do przygotowania
- Struktura kosztu rocznego (energia, amortyzacja, usługi) jako wykres słupkowy skumulowany.
- Wykres skumulowanego kosztu w czasie: homelab a abonamenty, z punktem przecięcia.
- Tabele z sekcji wyżej; obliczenia pośrednie do dodatku.

## Czego brakuje (pomiary, odpowiedzi autora)
- Pomiar mocy ≥ 30 dni i kontrola watomierzem [KB pytania-do-autora.md „Najpierw”, pytanie o eksport `sensor.serwer_current_consumption`; „Sprzęt i koszty”, pytanie o porównanie z watomierzem].
- Sprzedawca, OSD, taryfa i cena z faktury [KB pytania-do-autora.md „Najpierw”, pytanie o sprzedawcę energii].
- Ceny i daty zakupu części; zasilacz, obudowa, UPS [KB pytania-do-autora.md „Najpierw” i „Sprzęt i koszty”].
- Abonamenty sprzed repatriacji z datami rezygnacji [KB pytania-do-autora.md „Najpierw”, pytanie o płatne usługi].
- Tryb konta OCI i ewentualne opłaty [KB pytania-do-autora.md „Najpierw”, pytanie Free Tier / Pay As You Go].
- Rejestrator i cena domeny; plany Cloudflare, Tailscale, Bitwarden [KB pytania-do-autora.md „Sprzęt i koszty”].
- Koszt dawnych VPS-ów [KB pytania-do-autora.md „Sprzęt i koszty”].
- Czas pracy autora: brak w KB i brak pytania w pytania-do-autora.md.

## Rozbieżności w źródłach (rozstrzygnąć przed liczeniem)
- Cena prądu: [KB struktura-pracy.md §5] podaje Enea G11 0,4980 zł/kWh netto z PDF taryfy (sama energia); [KB odtwarzanie-i-koszty.md C.3] ma Eneę „ok. 0,498” tylko ze źródeł wtórnych, w tabeli PGE 0,4982, Tauron 0,4970, Energa 0,4968, a C.4/C.5 liczą na cenie „wszystko zmienne” 0,96–1,10 zł/kWh brutto. Obie ceny wrażliwości mają być pełne, z dystrybucją i VAT; sama energia zaniża koszt mniej więcej o połowę.
- Okres amortyzacji: C.4 przykład 5 lat liniowo z wartością rezydualną; struktura §5 KŚT 487, 30%. Wybór i uzasadnienie po stronie autora.
- Moce do wrażliwości: C.4 proponuje 83 / 110 / 130 W, C.5 używa 147,4 / 130,2 / 110 / 83,3 W; 110 W to plan, nie pomiar [C.1].
- Google One w PLN: C.5 cytuje 46,99 zł z artykułu; technologie/05 §3 uznaje cenę w PLN za [nieznane] (strona pokazała EUR).
- OCI: 4 OCPU / 24 GB wobec Always Free 2 OCPU / 12 GB [C.2].

## Pułapki
- Sama cena energii (0,4980 netto) zamiast ceny z fakturą i opłatami zmiennymi.
- Liczby z C.5 podane jako wyniki (KB zastrzega: ilustracja metody).
- Ceny „ART” z artykułów jako ceny oficjalne; brak daty dostępu przy cenie [KB technologie/05 §3].
- Porównanie z abonamentami, których autor nie miał.
- Wnioski z danych rynkowych dla firm przeniesione na gospodarstwo domowe [KB struktura-pracy.md §5]; Barclays CIO Survey 2024 bez źródła pierwotnego, nie cytować [KB struktura-pracy.md §5].
- Próg opłacalności przy mianowniku ≤ 0 (wzór nie ma wtedy wyniku).
- Mieszanie walut, netto i brutto, kursów z różnych dni.
- Pominięte koszty bez nazwania ich wprost.

## Checklista przed oddaniem tej części
- [ ] Każda liczba ma jednostkę i źródło (faktura, pomiar, cennik z datą).
- [ ] Cena prądu z faktury, pełna; rozbieżność z ceną samej energii wyjaśniona.
- [ ] Moc z pomiaru ≥ 30 dni, sprawdzona watomierzem, z listą urządzeń na wtyczce.
- [ ] Okres amortyzacji wybrany i uzasadniony; sprzęt sprzed projektu potraktowany jawnie.
- [ ] Tabela wrażliwości 3 × 2 i próg opłacalności (albo stwierdzenie, że go nie ma).
- [ ] Tylko abonamenty potwierdzone przez autora, z datami rezygnacji.
- [ ] Koszty pominięte i ograniczenia porównania nazwane.
- [ ] Walker i Kashef & Altmann przeczytane przed cytowaniem.
