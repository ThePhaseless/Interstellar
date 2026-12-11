# Ściąga: Weryfikacja: koszty (część „omówienie wyników”: analiza kosztów)

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [koszty.md](../koszty.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): roczny koszt utrzymania środowiska domowego; sprawdzenie kryterium autora „koszt utrzymania ≤ 2 × suma subskrypcji o podobnym efekcie”; wrażliwość wyniku na moc, cenę prądu i wycenę czasu; koszty pominięte.
- Granice z innymi częściami:
  - sformułowanie kryterium, mnożnik 2 i jego uzasadnienie, co wchodzi do kosztu: decyzje w [plan/02](02-cel-i-zakres.md) („Ustalenia autora”); tu tylko rachunek i wynik;
  - wymaganie N9 (próg kosztu; pobór mocy jest wejściem do `K_e` bez osobnego wymagania) oraz metoda weryfikacji: [plan/04](04-zalozenia-wymagania-technologie.md); tu wynik i interpretacja;
  - definicja TCO, Walker 2009, Kashef i Altmann 2012, motywy repatriacji z literatury: [plan/03](03-przeglad-literatury.md) temat 9; tu tylko odesłanie przy metodzie;
  - sprzęt jako element architektury (co, gdzie stoi): [plan/05](05-projekt.md); tu tylko ceny, daty zakupu i amortyzacja;
  - optymalizacje poboru mocy jako praca wykonana (commity, problemy): [plan/06](06-implementacja.md) ich dziś nie opisuje (kandydat do tematu 4 albo 5, decyzja autora; materiał w [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1]); tu tylko ich skutek w W;
  - odpowiedź na problem i cel, ograniczenia: [plan/09](09-wnioski.md).
- Wymagania: element 12 „omówienie wyników” [Z100] §7; metoda z uzasadnieniem, wyniki z interpretacją, porównanie z innymi rozwiązaniami [U1], [U2], [U12] [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4]; zakres TCO: energia, amortyzacja, usługi, wrażliwość, próg, koszty pominięte [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Koszty (TCO)”]; pomiary 5 i 6 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6].
- Objętość: patrz [plan/README.md](../README.md) §2.
- Stan sprawdzenia: repo `main` na [`cf37e429`](https://github.com/ThePhaseless/Interstellar/commit/cf37e429) (2026-12-08); pomiar mocy z [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1] przeliczony ponownie z plików CSV 2026-12-08; ceny Hetznera, limit OCI, ceny domeny, kursy NBP, ustawa o PIT i płaca minimalna sprawdzone u źródła 2026-12-08; ceny subskrypcji wzięte z KB (dostęp 2026-11-27), bez ponownego odczytu.
- Oznaczenia jak w KB: [plik], [commit] sprawdzone w repo; [źródło: URL, dostęp] strona WWW; [wniosek] rachunek albo rozumowanie, nie fakt z dokumentu; [nieznane] nikt tego nie zapisał.

## Tematy, w kolejności pisania

### Temat 1 — hasła: model kosztu, granice, kryterium

Punkty do napisania:

1. Kryterium autora (2026-12-08): koszt utrzymania nie większy niż dwukrotność sumy subskrypcji dających podobny efekt; koszt utrzymania w słowach autora: „prąd, czas, remote storage na backupy” [[plan/02](02-cel-i-zakres.md), „Ustalenia autora”]. Otwarte tam: amortyzacja w kosztach czy poza nimi, wycena czasu, uzasadnienie mnożnika 2. Ta część wymaga odpowiedzi na wszystkie trzy przed liczeniem.
2. Wzory (oznaczenia własne; `K_e`, `K_a`, `K_u` jak w KB):
   - energia `K_e = E_rok × c_kWh` [zł/rok]; `E_rok` z pomiaru (temat 2); `c_kWh` cena ze wszystkimi opłatami zmiennymi, brutto [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.4];
   - zdalny magazyn kopii `K_k` = Storage Box × 12 [zł/rok] (temat 3);
   - czas `K_t = h_rok × s` [zł/rok], `h_rok` godziny utrzymania w roku, `s` stawka zł/h (temat 5);
   - opcjonalnie: amortyzacja `K_a = Σ (cena_i − wartość_rezydualna_i) / okres_i` [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.4] (temat 4); pozostałe usługi `K_u'` (domena, OCI, jeśli płatne; temat 3);
   - koszt utrzymania `K_utrz = K_e + K_k + K_t [+ K_a] [+ K_u']`;
   - subskrypcje `K_sub = Σ_j cena_j × 12` po koszyku z tematu 6;
   - warunek: `K_utrz ≤ 2 × K_sub`, równoważnie wskaźnik `r = K_utrz / K_sub ≤ 2`.
3. Postać odwrócona, gdy czas jest trudny do zmierzenia: budżet godzin, przy którym kryterium jeszcze zachodzi, `h_max = (2 × K_sub − K_e − K_k [− K_a − K_u']) / s` [wniosek: przekształcenie warunku z pkt 2]. Wynik do porównania z szacunkiem `h_rok` z tematu 5.
4. Liczy się koszt krańcowy serwera: opłaty stałe (abonament, stała sieciowa) płaci się bez serwera, więc wypadają; wyjątek to opłata mocowa, jeśli serwer przesuwa gospodarstwo do wyższego progu (temat 2, pkt 6) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.3, §C.4].
5. Konwencje do ustalenia i zapisania raz: PLN, brutto (z VAT 23%), ceny z jednego dnia; kursy NBP, tabela A nr 238/A/NBP/2026 z 2026-12-08: EUR 4,4382 zł, USD 4,0913 zł [źródło: https://api.nbp.pl/api/exchangerates/rates/a/eur/?format=json, dostęp 2026-12-08], [źródło: https://api.nbp.pl/api/exchangerates/rates/a/usd/?format=json, dostęp 2026-12-08]; przy oddaniu pracy ewentualnie nowszy kurs, ale jeden dla wszystkich pozycji.
6. Odesłanie do literatury przy metodzie: Walker, doi:10.1109/MC.2009.135 (nie `10.1109/MC.2009.364`); Kashef, Altmann, doi:10.1007/978-3-642-28675-9_4; opis i ocena źródeł w [plan/03](03-przeglad-literatury.md) temat 9 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]. Pełnego tekstu Walkera nie sprawdzono.

Pułapki:
- Kryterium bez rozstrzygniętej amortyzacji i wyceny czasu: wynik zależy od tych dwóch decyzji bardziej niż od mocy (temat 7).
- Mnożnik 2 bez uzasadnienia: uzasadnienie należy do [plan/02](02-cel-i-zakres.md), tu jest tylko rachunek.

Checklista:
- [ ] Skład `K_utrz` zapisany jawnie, z listą tego, co poza nim.
- [ ] Jedna waluta, brutto, kursy z jednego dnia.

### Temat 2 — hasła: pobór mocy, energia roczna, cena kWh

Punkty do napisania:

1. Metoda pomiaru:
   - wtyczka Zigbee w Home Assistancie: moc `sensor.gabinet_serwer_power`, licznik energii `sensor.gabinet_serwer_summation_delivered` [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1]; model wtyczki: w domu są trzy wtyczki Tuya `TS011F` [plik [`CLAUDE.md`](../../../../CLAUDE.md), gotcha o ZHA]; że to jedna z nich: [wniosek] (encja `summation_delivered` pochodzi z ZHA);
   - eksport 2026-12-08 ze statystyk długoterminowych HA (średnie godzinowe) przez WebSocket `recorder/statistics_during_period` [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1]; dane: [`dane/moc-serwera-ha-godzinowo.csv`](../../knowledge-base/dane/moc-serwera-ha-godzinowo.csv) (kolumny: encja, początek godziny UTC, średnia/min/max W), [`dane/energia-serwera-ha-godzinowo.csv`](../../knowledge-base/dane/energia-serwera-ha-godzinowo.csv) (licznik kWh, suma kWh);
   - przy ponownym eksporcie przez REST `/api/*` każde żądanie bez tokenu HA liczy jako nieudane logowanie, a dodatni `login_attempts_threshold` banuje IP bez automatycznego zdjęcia [plik [`CLAUDE.md`](../../../../CLAUDE.md), gotcha o `192.168.1.186:8123/api/*`].
2. Wynik (okno 2026-11-07 14:00 → 2026-12-08 13:00 UTC, 744 godziny, bez przerw) [wniosek: przeliczenie z CSV 2026-12-08, zgodne z KB §C.1]:
   - energia z licznika: 84,85 kWh w 745 h (od 2026-11-07 12:00), czyli średnio 113,9 W; w skali roku 84,85 × 8760 / 745 = 997,7 kWh, ok. 1,0 MWh;
   - średnia z próbek mocy: 113,3 W;
   - średnie dobowe (30 pełnych dób): 101,2–125,5 W; średnie godzinowe: 89,1–162,4 W; percentyle godzinowe p5 95,3 W, p50 117,3 W, p95 128,2 W;
   - pojedyncze próbki: maksimum 244 W, 10 godzin z próbką > 220 W;
   - przed 2026-12-01: 113,7 W (562 h), od 2026-12-01: 111,9 W (182 h); w tym okresie weszły Cilium i Pelican (2026-12-01) i większa pamięć węzłów (2026-12-02) [KB [os-czasu.md](../../knowledge-base/os-czasu.md), „Wykres aktywności”, wiersz 2026-12];
   - warunek ≥ 30 dni z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 5] spełniony; dwie pierwsze godziny (0 i 30,7 W, start wtyczki) poza oknem.
3. Ograniczenia pomiaru:
   - dokładność wtyczki nieznana: brak porównania z niezależnym watomierzem [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1, §C.6]; procedura: 24 h równolegle z watomierzem gniazdkowym, porównać średnie; wynik jako odchyłka w % do tematu 8;
   - w 742 z 744 godzin minimum próbki to 0 W [wniosek: CSV, kolumna `min_W`]: wtyczka co jakiś czas zgłasza zero; stąd średnia z próbek (113,3 W) niższa od średniej z licznika (113,9 W) [wniosek]; licznik energii jako wartość główna;
   - nieznane: jakie urządzenia poza serwerem wiszą na tej wtyczce (router, switch, UPS?) [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) „Najpierw”, pytanie o eksport z HA; „Sprzęt i koszty”, pytanie o UPS];
   - jedno okno, listopad–grudzień; brak danych sezonowych (lato, inne obciążenie); okien testów odbudowy z [plan/07](07-weryfikacja.md) w nim nie ma, bo testy jeszcze się nie odbyły [wniosek: harmonogram w [plan/README.md](../README.md) §4].
4. Pomiary wcześniejsze (tylko tło, inny przyrząd):
   - czerwiec 2026, z repo: 147,4 W przed fazą 1 (2026-06-10 → 06-14), 130,2 W po fazie 1 (06-15 → 06-18), minimum 83,3 W; cel fazy 2 110–115 W to plan, nie pomiar [commit [`4367315`](https://github.com/ThePhaseless/Interstellar/commit/4367315)], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1];
   - statystyki HA z drugiej wtyczki `sensor.gniazdko_tapo_current_consumption`: 2026-06-07 → 06-25: 129,5 W (434 h); 2026-07-19 → 07-31: 109,8 W (302 h); 2026-08-01 → 08-17: 108,5 W (408 h) [wniosek: CSV; KB §C.1 podaje „2026-07” bez dat, dane są tylko od 07-19];
   - [wniosek z KB §C.1] encja z commitu `4367315` (`sensor.serwer_current_consumption`) to najpewniej ta wtyczka Tapo; od 2026-11 mierzy ona coś innego (średnia 28,8 W, zera); przerwa w danych 2026-08-17 → 2026-11-07;
   - porównanie czerwiec → listopad łączy dwa różne przyrządy i różne obciążenie; dopuszczalne jako tło, nie jako zmierzony efekt optymalizacji.
5. Cena kWh do czasu faktury:
   - wzór: (energia + akcyza 0,0050 + zmienna sieciowa + jakościowa 0,0332 + OZE 0,0073 + kogeneracyjna 0,0030) × 1,23 [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.3];
   - warianty G11 2026, brutto: Tauron 0,9740 zł/kWh, PGE 1,0991 zł/kWh, Energa 1,0994 zł/kWh, Stoen 0,9627 zł/kWh (agregator) [KB §C.3]; przedział do pracy ok. 0,96–1,10 zł/kWh;
   - same ceny energii netto, bez dystrybucji: średnia URE 0,49516; PGE 0,4982; Tauron 0,4970; Energa 0,4968; Enea 0,4980 z PDF taryfy [KB §C.3], [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]; nie nadają się jako `c_kWh` (zaniżają koszt mniej więcej o połowę);
   - mrożenie ceny 500 zł/MWh netto skończyło się 2025-12-31 [KB §C.3].
6. Opłata mocowa (netto/mies., progi rocznego zużycia gospodarstwa): 4,29 zł (< 0,5 MWh), 10,31 zł (0,5–1,2), 17,18 zł (1,2–2,8), 24,05 zł (> 2,8) [KB §C.3]. Serwer sam zużywa ok. 1,0 MWh/rok (pkt 2); czy przesuwa gospodarstwo o próg, wynika dopiero z rocznego zużycia na fakturze. Przykład [wniosek]: przejście z progu 0,5–1,2 do 1,2–2,8 to 6,87 zł/mies. netto, 82,44 zł/rok netto, 101,40 zł/rok brutto.
7. Co faktura musi dać: sprzedawca, OSD, grupa taryfowa (G11/G12/G12w), cena energii, stawka zmienna sieciowa, jakościowa, OZE, kogeneracyjna, akcyza, VAT; roczne zużycie gospodarstwa (do progu opłaty mocowej); okres rozliczeniowy; dla G12/G12w także podział zużycia na strefy (serwer pracuje całą dobę, więc liczy się średnia ważona godzinami stref) [wniosek].
8. `K_e` przy zmierzonym `E_rok` = 997,7 kWh [wniosek]: 971,8 zł/rok przy 0,9740; 1047,6 zł/rok przy 1,05; 1096,9 zł/rok przy 1,0994. Wynik do pracy dopiero z ceną z faktury.

Tabele i rysunki:
- Rys. moc godzinowa w oknie 31 dni (linia) z zaznaczoną średnią; dane z CSV.
- Tab. parametrów wejściowych (sekcja „Tabele do wypełnienia”).

Pułapki:
- Cena samej energii (0,4980 netto) zamiast ceny ze wszystkimi opłatami zmiennymi.
- Średnia z próbek mocy zamiast licznika energii, bez słowa o zerach.
- Czerwcowe 147,4 / 130,2 W jako wynik pracy: to inny przyrząd i inny stan systemu.

Checklista:
- [ ] Okno pomiaru, przyrząd, encja i liczba godzin podane.
- [ ] Watomierz 24 h zrobiony albo brak kontroli nazwany jako ograniczenie.
- [ ] Lista urządzeń na wtyczce.
- [ ] Cena z faktury, z rozpisaniem składników.

### Temat 3 — hasła: usługi zewnętrzne

Punkty do napisania:

1. Hetzner Storage Box (zdalny magazyn kopii, część kosztu utrzymania według autora):
   - w repo: `hcloud_storage_box.backups`, typ `bx11` (1 TB), lokalizacja `fsn1`, SSH, ZFS, migawki co niedzielę o 06:00, maks. 10, `delete_protection`, `prevent_destroy` [plik [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf)], [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)]; utworzony [commit [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec)] (2026-02-24); migawki tygodniowe od [commit [`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81)] (2026-08-20);
   - cena: 3,20 EUR/mies. bez VAT, 1 TB, 10 migawek [źródło: https://www.hetzner.com/storage/storage-box/bx11, dostęp 2026-12-08]; strona wymienia opłatę jednorazową „Setup” bez kwoty [nieznane];
   - rocznie [wniosek]: 38,40 EUR netto = 170,43 zł; z VAT 23% (konsument w PL) 47,23 EUR = 209,63 zł (kurs z tematu 1 pkt 5); czy Hetzner nalicza polski VAT: faktura;
   - alternatywy cenowe (tylko porównanie): BX21 5 TB 10,90 EUR; S3 Glacier Deep Archive ok. 1 USD/TB/mies., minimum 180 dni [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §6, tabela alternatyw].
2. Domena `nerine.dev`:
   - w repo: strefa Cloudflare jako `data "cloudflare_zone"`, czyli założona poza Terraformem; domena z `var.cluster_domain` [plik [`Terraform/cloudflare.tf`](../../../../Terraform/cloudflare.tf)], [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)];
   - rejestrator: [nieznane]; Cloudflare Registrar .dev: 8,20 USD pierwszy rok, 12,20 USD/rok odnowienie; Porkbun 12,87 USD, Namecheap 21,18 USD odnowienie; hurtowa cena rejestru wzrosła do 12 USD w sierpniu 2024 [źródło: https://costgoat.com/compare/domains/dev, dostęp 2026-12-08] (agregator, nie cennik rejestratora);
   - 12,20 USD = 49,91 zł/rok [wniosek]; VAT od rejestratora: faktura;
   - pytanie do [plan/02](02-cel-i-zakres.md): domena w koszcie utrzymania czy poza nim (autor wymienił prąd, czas, magazyn kopii).
3. Oracle Cloud:
   - w repo: VM `VM.Standard.A1.Flex`, 4 OCPU, 24 GB, dysk 150 GB; bucket `tf-state`; budżet `free-tier-guard`: kwota 1 miesięcznie (waluta konta [nieznane]), alert `ACTUAL` po przekroczeniu progu 1, opis „Steady state is 0” [plik [`Terraform/oracle.tf`](../../../../Terraform/oracle.tf)];
   - limit Always Free dziś: 1500 OCPU-godz. i 9000 GB-godz. miesięcznie, „equivalent to 2 OCPUs and 12 GB of memory”; po przejściu na płatne konto Oracle „will only charge you for resource usage above the Always Free limits” [źródło: https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm, dostęp 2026-12-08];
   - od kiedy limit wynosi 2 OCPU / 12 GB: [nieznane]; KB §C.2 podaje 2026-06-15, ale ta strona ani strona Always Free nie podaje dziś żadnej daty (sprawdzone 2026-12-08);
   - [commit [`7158f21`](https://github.com/ThePhaseless/Interstellar/commit/7158f21)] (2026-08-20) ustawił 4 OCPU / 24 GB jako „the whole allowance”; [wniosek] VM przekracza dzisiejszy limit dwukrotnie; konto Free Tier czy Pay As You Go i czy budżet zgłosił przekroczenie: tylko z konsoli OCI;
   - wariant do pracy: 0 zł, jeśli faktury OCI są zerowe; w przeciwnym razie kwota z faktur.
4. Usługi bez opłat (plan darmowy wynika z cennika i z zużycia w repo; plan konta: autor):
   - Cloudflare DNS: autorytatywny DNS w każdym planie, także darmowym;
   - Bitwarden Secrets Manager Free: 3 projekty, 3 konta maszynowe, w repo 2 projekty;
   - Tailscale Personal: do 6 użytkowników, 50 zasobów otagowanych, tylko niekomercyjnie;
   - GitHub Actions: bez limitu minut dla repo publicznego;
   - Google OAuth, webhook Discorda, Let's Encrypt: bez opłat [wniosek];
   - źródła i daty dostępu (2026-11-27): [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.2].
5. Dawne VPS-y (HAProxy na `oracle-proxy` do 2026-08-20, `argon` z 2025): koszt [nieznane]; do opisu historii kosztów, nie do bilansu dziś [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) „Sprzęt i koszty”, pytanie o VPS-y].

Pułapki:
- Cena BX11 netto zestawiona z subskrypcjami brutto.
- Cena .dev z agregatora podana jak cena z faktury.
- OCI = 0 zł bez potwierdzenia z konsoli.

Checklista:
- [ ] Każda usługa: plan, cena, netto/brutto, okres, źródło z datą.
- [ ] OCI rozstrzygnięte fakturą albo opisane jako niepewne.

### Temat 4 — hasła: sprzęt, amortyzacja

Punkty do napisania:

1. Sprzęt hosta `carbon`: Ryzen 9 3950X, MSI MS-7C37, 64 GB DDR4, Intel Arc B580, 5 × HDD 3 TB 7200 obr./min (RAIDZ1), 2 × NVMe 1 TB (lustro `rpool`), NVMe 238 GiB (`SSDStage`, dodany ok. 2026-08-31); zasilacz, obudowa, UPS [nieznane] [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §A.1]. README podaje i5-12600K i 32 GB; to sprzeczność do rozstrzygnięcia przed tabelą (opis w [plan/05](05-projekt.md)).
2. Daty z repo, które ograniczają okres amortyzacji [wniosek]:
   - B580 pierwszy raz w repo 2025-12-17 [commit [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)], premiera 2024-12, więc zakup między 2024-12 a 2025-12;
   - 3950X: premiera 2019; data zakupu [nieznane];
   - NVMe 238 GiB: ok. 2026-08-31 [KB §A.1].
3. Ceny katalogowe tylko jako punkt odniesienia, gdy brak faktur: 3950X 749 USD (premiera 2019); B580 249 USD (cena doradcza, 2024-12); aktualnych cen B580, HDD 3 TB i NVMe 1 TB w PL nie potwierdzono [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.5].
4. Konwencje amortyzacji:
   - KŚT 487 „Zespoły komputerowe”, roczna stawka 30%, czyli ok. 3,33 roku liniowo [źródło: ustawa o PIT, Dz.U. 2026 poz. 592, zał. nr 1, s. 210, https://api.sejm.gov.pl/eli/acts/DU/2026/592/text/O/D20260592.pdf, dostęp 2026-12-08];
   - art. 22a ust. 1: amortyzacji podlegają środki trwałe „wykorzystywane przez podatnika na potrzeby związane z prowadzoną przez niego działalnością gospodarczą”; art. 22d ust. 1: składniki do 10 000 zł można rozliczyć jednorazowo [ta sama ustawa, sprawdzone 2026-12-08]; [wniosek] homelab prywatny nie jest działalnością, więc przepisy dają tylko konwencję okresu, nie obowiązek;
   - alternatywa z KB: liniowo z wartością rezydualną, np. 5 lat [KB §C.4];
   - sprzęt sprzed projektu (np. z dawnego komputera): wartość rynkowa używanego albo pominięcie, z uzasadnieniem [KB §C.4].
5. Skutek konwencji 30% [wniosek]: część kupiona ponad 3,33 roku przed dniem porównania ma `K_a = 0`; przy zakupie 3950X przed 2023 cały CPU jest już zamortyzowany; B580 i nowe dyski nadal się amortyzują.
6. Próg opłacalności (opcjonalnie, jeśli amortyzacja wchodzi do kosztu): `cena_sprzętu / (K_sub/12 − (K_e + K_k + K_u')/12)` [miesiące] [KB §C.4]; przy mianowniku ≤ 0 progu nie ma.

Tabele:
- Tab. sprzętu z amortyzacją (sekcja „Tabele do wypełnienia”).

Pułapki:
- Ceny premierowe z 2019 jako cena zakupu.
- Okres 3,33 roku podany jako wymóg prawa dla osoby prywatnej.

Checklista:
- [ ] Decyzja z [plan/02](02-cel-i-zakres.md): amortyzacja w `K_utrz` czy osobno.
- [ ] Każda część: cena, data, nowa/używana/z dawnego komputera.

### Temat 5 — hasła: czas autora

Punkty do napisania:

1. Stan: brak pomiaru czasu pracy w repo i w KB; czas jest w koszcie utrzymania według autora [[plan/02](02-cel-i-zakres.md), „Ustalenia autora”].
2. Rozróżnienie do zapisania: budowa i rozbudowa (jednorazowo) a utrzymanie (powtarzalne: aktualizacje, awarie, kopie); do kryterium wchodzi utrzymanie [wniosek: autor mówi o „koszcie utrzymania”].
3. Sposoby oszacowania, od najtańszego:
   - aktywność w git, sesje commitów [wniosek: `git log main --since=2025-12-08 --format='%at|%an'` bez autorów `[bot]`, 2026-12-08]: 902 commity ludzi w 12 miesiącach (2025-12-08 → 2026-12-08), 124 dni z commitem; sesje = commity z przerwą ≤ 2 h plus 30 min na sesję: 180 sesji, ok. 285 h; przy przerwie ≤ 1 h: 231 sesji, ok. 242 h;
   - te same sesje po miesiącach (przerwa ≤ 2 h): 2026-02 47,4 h (migracja na Talosa), 2026-08 49,1 h (wystawienie publiczne), 2026-09 36,9 h, 2026-10 11,0 h, 2026-11 16,0 h; reszta miesięcy 0,5–32,3 h;
   - ograniczenia sesji commitów: nie widzą pracy bez commita (czytanie, diagnoza, czekanie na odbudowę); zawierają budowę nowych funkcji (Cilium, Pelican), nie tylko utrzymanie; część commitów zrobili agenci AI (np. 27 z `Co-Authored-By: Claude`) [[plan/06](06-implementacja.md) temat 6 pkt 4];
   - proxy utrzymania: miesiące bez nowych funkcji (np. 2026-10: 11,0 h, 2025-11: 0 commitów ludzi [KB [os-czasu.md](../../knowledge-base/os-czasu.md), „Wykres aktywności”]) [wniosek];
   - dziennik czasu od teraz do oddania (np. 4 tygodnie, plik albo aplikacja do mierzenia czasu): data, czynność, minuty, utrzymanie/rozbudowa; najbliższy pomiaru, ale krótki;
   - deklaracja autora z uzasadnieniem (np. godzin w typowym miesiącu), oznaczona jako szacunek.
4. Stawka `s` (decyzja autora w [plan/02](02-cel-i-zakres.md)):
   - 0 zł/h: czas jako hobby i nauka, liczony osobno w godzinach;
   - minimalna stawka godzinowa 2026: 31,40 zł brutto; minimalne wynagrodzenie 4806 zł brutto (rozporządzenie Rady Ministrów z 2025-09-11) [źródło: https://zielonalinia.gov.pl/wynagrodzenie-minimalne-w-2026-1/, dostęp 2026-12-08];
   - inna stawka (np. rynkowa dla administratora): tylko ze źródłem.
5. Przykład skali [wniosek]: 242–285 h × 31,40 zł = 7602–8952 zł/rok, kilka razy więcej niż energia (temat 2 pkt 8); dlatego wynik kryterium zależy głównie od tej decyzji.

Pułapki:
- Sesje commitów podane jako zmierzony czas pracy.
- Czas budowy wliczony do rocznego kosztu utrzymania.

Checklista:
- [ ] Metoda szacunku i jej ograniczenia nazwane.
- [ ] Stawka ze źródłem albo czas wyłączony z kwoty i podany w godzinach.

### Temat 6 — hasła: subskrypcje o podobnym efekcie

Punkty do napisania:

1. Dwa możliwe koszyki (wybór autora, zapisać który):
   - koszyk odpowiedników: co kosztowałoby dziś uzyskanie podobnego efektu w chmurze, niezależnie od tego, czy autor to kupował; zgodny z brzmieniem kryterium [[plan/02](02-cel-i-zakres.md)];
   - koszyk faktycznie zastąpionych abonamentów, z datami rezygnacji: pokazuje oszczędność, wymaga odpowiedzi autora [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) „Najpierw”, pytanie o płatne usługi].
2. Usługi homelabu z zamiennikiem w chmurze [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1]:
   - Jellyfin + *arr + Seerr (od [`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5), 2024-01-15) ↔ VOD; [wniosek] efekt częściowy: nowości dalej tylko w VOD, a VOD nie daje własnej biblioteki;
   - Immich (od [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719), 2026-02-01) ↔ Google One / Zdjęcia Google, iCloud+, Ente;
   - copyparty, clips-sftp (od 2026-02-01 i [`cf24c25`](https://github.com/ThePhaseless/Interstellar/commit/cf24c25), 2026-11-17) ↔ Dropbox, Google Drive; [wniosek] brak klienta synchronizacji;
   - AdGuard Home ↔ NextDNS;
   - Home Assistant + Tailscale ↔ Nabu Casa;
   - exit node Tailscale na `carbon` ↔ VPN (Mullvad) [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)];
   - Pelican (od [`4c6442c`](https://github.com/ThePhaseless/Interstellar/commit/4c6442c), 2026-12-01) ↔ hosting serwerów gier: cena [nieznane], brak w KB;
   - Pagewire: nie dotyczy chmury.
3. Ceny (miesięcznie; EUR i USD po kursie z tematu 1 pkt 5) [wniosek: przeliczenie]; źródła i typ OF/ART: [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §3], dostęp 2026-11-27:
   - Google One 100 GB / 2 TB: 1,99 / 9,99 EUR = 8,83 / 44,34 zł (OF, strona pokazała EUR; cena w PLN [nieznane]);
   - iCloud+ 200 GB / 2 TB: 14,99 / 49,99 zł (OF);
   - Ente 1 TB / 2 TB: 9,99 / 19,99 USD = 40,87 / 81,79 zł (OF);
   - Dropbox Plus 2 TB: 9,99 EUR = 44,34 zł miesięcznie, 7,99 EUR = 35,46 zł przy płatności rocznej (OF);
   - Netflix 37 / 55 / 75 zł (ART); Disney+ 24,99 / 34,99 / 59,99 zł (OF); HBO Max 29,99 / 39,99 / 49,99 zł (OF, bez promocji); SkyShowtime 24,99 / 34,99 / 49,99 zł (ART); Amazon Prime 15,50 zł (ART);
   - Plex Pass 6,99 USD = 28,60 zł (ART); Emby Premiere 4,99 USD (OF): to licencje oprogramowania na własny serwer, nie odpowiednik efektu [wniosek];
   - NextDNS Pro 1,99 EUR = 8,83 zł (OF);
   - Nabu Casa 7,50 EUR bez VAT = 33,29 zł; z VAT 23% 40,94 zł (OF);
   - Mullvad 5 EUR = 22,19 zł [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.5].
4. Wybór planu zależy od ilości danych: rozmiar biblioteki zdjęć i plików decyduje o progu (200 GB / 2 TB / więcej) [wniosek]; rozmiar [nieznane].
5. Co zostało w chmurze (OCI, Hetzner, Cloudflare, Tailscale, Bitwarden, GitHub, Google OAuth, poczta) nie trafia do koszyka; to koszt albo plan darmowy po stronie homelabu (temat 3) [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2].

Tabele:
- Tab. koszyka: usługa homelabu, odpowiednik, plan, cena, typ źródła, podobny efekt tak/częściowo (sekcja „Tabele do wypełnienia”).

Pułapki:
- Jedna subskrypcja liczona dwa razy (Google One 2 TB obejmuje i zdjęcia, i dysk).
- Ceny ART jako oficjalne; brak daty dostępu.
- Koszyk z najdroższymi planami bez uzasadnienia, dobrany pod wynik.

Checklista:
- [ ] Wybrany koszyk nazwany i uzasadniony.
- [ ] Każda pozycja: plan, cena, źródło, data, ocena „podobnego efektu”.

### Temat 7 — hasła: sprawdzenie kryterium

Punkty do napisania:

1. Wejścia i ich stan (2026-12-08):

   | Składnik | Wartość | Stan |
   | --- | --- | --- |
   | `E_rok` | 997,7 kWh | zmierzone (temat 2); brak kontroli watomierzem |
   | `c_kWh` | 0,9740–1,0994 zł/kWh | przedział z KB; brak faktury |
   | `K_e` | 971,8–1096,9 zł/rok | [wniosek] |
   | `K_k` (BX11) | 209,63 zł/rok brutto (170,43 netto) | cennik; brak faktury |
   | `K_u'` domena | 49,91 zł/rok, jeśli Cloudflare | rejestrator [nieznane]; decyzja, czy wchodzi |
   | `K_u'` OCI | 0 zł albo kwota z faktur | [nieznane] |
   | `K_t` | `h_rok` × `s` | brak pomiaru, brak stawki |
   | `K_a` | | brak cen; decyzja, czy wchodzi |
   | `K_sub` | | brak wyboru koszyka |

2. Stan pośredni [wniosek, z tabeli wyżej]: bez czasu i amortyzacji `K_e + K_k` = 1181,4–1306,5 zł/rok (z domeną 1231,3–1356,4 zł/rok); kryterium zachodzi wtedy przy `K_sub` ≥ 590,7–653,3 zł/rok, ok. 49–54 zł/mies. subskrypcji (z domeną 615,7–678,2 zł/rok, ok. 51–57 zł/mies.).
3. Z czasem z tematu 5 (242–285 h × 31,40 zł) `K_utrz` rośnie do ok. 8,8–10,3 tys. zł/rok, a potrzebne `K_sub` do ok. 4,4–5,2 tys. zł/rok, ok. 365–430 zł/mies. [wniosek]; budżet godzin `h_max` z tematu 1 pkt 3 pokazuje to samo od strony czasu.
4. Interpretacja do napisania: który składnik decyduje (czas czy energia), przy jakim koszyku kryterium zachodzi, co się zmienia, jeśli autor liczy czas osobno w godzinach.

Checklista:
- [ ] Wszystkie wiersze tabeli z pkt 1 mają wartość ze źródłem albo opisane wyłączenie.
- [ ] Wynik: `r` i odpowiedź tak/nie na kryterium, z warunkami.

### Temat 8 — hasła: wrażliwość

Punkty do napisania:

1. Moc, trzy warianty z jednego okna i jednego przyrządu [wniosek: CSV]: 101,2 W (najniższa średnia dobowa), 113,9 W (licznik), 125,5 W (najwyższa średnia dobowa); energia roczna 886,5 / 997,8 / 1099,4 kWh.
2. Cena, dwa warianty: 0,9740 i 1,0994 zł/kWh (krańce z KB §C.3); po fakturze: cena z faktury i jeden kraniec.
3. `K_e` dla 3 × 2 [wniosek]: 101,2 W: 863 / 975 zł; 113,9 W: 972 / 1097 zł; 125,5 W: 1071 / 1209 zł (zaokrąglone do 1 zł).
4. Dokładność wtyczki: po teście z watomierzem przeskalować `E_rok` o odchyłkę d% w obie strony.
5. Czas: 0 h, szacunek z git (242 / 285 h), dziennik; stawka 0 i 31,40 zł/h.
6. Wariant historyczny jako punkt odniesienia, nie wynik: 147,4 W przed fazą 1 (1291 kWh/rok) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.5]; inny przyrząd (temat 2 pkt 4).

Tabele:
- Tab. wrażliwości (sekcja „Tabele do wypełnienia”).
- Rys. `r` w funkcji godzin czasu autora dla dwóch cen prądu, z linią `r = 2` [wniosek: pomysł na rysunek].

Pułapki:
- Moce z różnych przyrządów (Tapo, Zigbee) w jednej tabeli wrażliwości.
- Liczby z [KB §C.5](../../knowledge-base/odtwarzanie-i-koszty.md) jako wyniki: KB zastrzega, że to ilustracja metody.

### Temat 9 — hasła: koszty pominięte, ograniczenia porównania

Punkty do napisania:

1. Nazwane wprost koszty pominięte: ryzyko utraty danych (jeden host, dane bez kopii poza domem), wartość edukacyjna, czas (jeśli liczony osobno), amortyzacja (jeśli poza kryterium) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.4, §B.1, §B.5].
2. Różnice jakości, których cena nie oddaje: dostępność i trwałość w chmurze (SLA) a w domu (pomiary z [plan/07](07-weryfikacja.md)); treść VOD a własna biblioteka.
3. Dane rynkowe o repatriacji dotyczą firm, nie gospodarstw [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]; opis w [plan/03](03-przeglad-literatury.md); Barclays CIO Survey 2024 bez źródła pierwotnego, nie cytować.
4. Ograniczenia pomiaru z tematu 2 pkt 3 i ceny z agregatorów.

## Tabele do wypełnienia (każda wartość z jednostką i źródłem)

Źródło = faktura (nr, data), pomiar (okres, narzędzie) albo cennik (URL, data dostępu).

Parametry wejściowe:

| Parametr | Wartość | Jednostka | Źródło |
| --- | --- | --- | --- |
| `E_rok` (licznik, 745 h → rok) | 997,7 | kWh/rok | HA, `sensor.gabinet_serwer_summation_delivered`, 2026-11-07 → 2026-12-08 |
| `P_śr` (licznik) | 113,9 | W | j.w. |
| odchyłka wtyczki wobec watomierza (24 h) | | % | pomiar |
| urządzenia na wtyczce poza serwerem | | lista | autor |
| `c_kWh`, wszystkie opłaty zmienne, brutto | | zł/kWh | faktura |
| roczne zużycie gospodarstwa, próg opłaty mocowej | | kWh, zł/mies. | faktura |
| kurs EUR | 4,4382 | zł | NBP, tab. 238/A/NBP/2026, 2026-12-08 |
| kurs USD | 4,0913 | zł | j.w. |
| `h_rok` | | h | metoda z tematu 5 |
| `s` | | zł/h | decyzja autora, źródło |

Sprzęt (amortyzacja):

| Element | Cena zakupu [zł] | Data zakupu | Nowy / używany / z dawnego PC | Wartość rezydualna [zł] | Okres [lata] lub stawka [%] | `K_a` [zł/rok] | Źródło |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Ryzen 9 3950X | | | | | | | |
| MSI MS-7C37 | | | | | | | |
| 64 GB DDR4 | | | | | | | |
| Arc B580 | | | | | | | |
| 5 × HDD 3 TB | | | | | | | |
| 2 × NVMe 1 TB | | | | | | | |
| NVMe 238 GiB | | | | | | | |
| zasilacz, obudowa, UPS | | | | | | | |

Usługi zewnętrzne:

| Usługa | Plan | Cena | Waluta, netto/brutto | Okres | Koszt roczny [zł brutto] | W `K_utrz`? | Źródło |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Hetzner Storage Box | BX11, 1 TB | 3,20 | EUR netto | mies. | 209,63 | tak (autor) | cennik 2026-12-08; faktura |
| domena `nerine.dev` | | 12,20? | USD | rok | 49,91? | decyzja | agregator 2026-12-08; faktura |
| OCI | Free Tier / PAYG? | | | mies. | | decyzja | konsola OCI |
| Cloudflare, Tailscale, Bitwarden SM, GitHub | darmowe? | 0 | | | 0 | | KB §C.2; autor |

Koszyk subskrypcji:

| Usługa homelabu | Odpowiednik w chmurze | Plan | Cena [zł/mies. brutto] | Typ (OF/ART), data | Podobny efekt? | Autor miał? (od–do) |
| --- | --- | --- | --- | --- | --- | --- |
| Immich | | | | | | |
| copyparty, clips-sftp | | | | | | |
| Jellyfin + *arr | | | | | | |
| AdGuard Home | NextDNS Pro | | 8,83 | OF, 2026-11-27 | | |
| Home Assistant + Tailscale | Nabu Casa | | 40,94 | OF, 2026-11-27 | | |
| exit node | Mullvad | | 22,19 | KB §C.5, 2026-11-27 | | |
| Pelican | hosting gier | | | | | |
| Razem `K_sub` | | | | | | |

Kryterium i wrażliwość:

| `P` [W] | `E_rok` [kWh] | `c_kWh` | `K_e` | `K_k` | `K_t` | `K_a` | `K_u'` | `K_utrz` | `K_sub` | `r` | `r ≤ 2`? |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 101,2 | 886,5 | A | | | | | | | | | |
| 101,2 | 886,5 | B | | | | | | | | | |
| 113,9 | 997,8 | A | | | | | | | | | |
| 113,9 | 997,8 | B | | | | | | | | | |
| 125,5 | 1099,4 | A | | | | | | | | | |
| 125,5 | 1099,4 | B | | | | | | | | | |

## Rysunki i tabele do przygotowania

- Rys. moc godzinowa z okna 31 dni (temat 2).
- Rys. struktura `K_utrz` (energia, magazyn kopii, czas, opcjonalnie amortyzacja i domena) jako słupek skumulowany obok `2 × K_sub`.
- Rys. `r` w funkcji godzin czasu autora (temat 8).
- Tabele z sekcji wyżej; obliczenia pośrednie i pełna wrażliwość do dodatku [[plan/10](10-streszczenie-i-elementy-formalne.md)].

## Rozbieżności w źródłach (rozstrzygnąć przed liczeniem)

- Cena prądu: Enea 0,4980 zł/kWh netto z PDF taryfy [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5] a „ok. 0,498” ze źródeł wtórnych [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.3]; obie to sama energia; do rachunku tylko cena ze wszystkimi opłatami zmiennymi.
- Okres amortyzacji: 5 lat liniowo z wartością rezydualną [KB §C.4] a KŚT 487, 30% (temat 4).
- Zużycie roczne serwera: ok. 1,1 MWh to wynik z czerwca (inna encja), ok. 1,0 MWh (998 kWh) z pomiaru listopad–grudzień (temat 2); KB §C.3 podaje oba (poprawione 2026-12-08), do rachunku idzie pomiar z listopada–grudnia.
- Limit OCI: KB §C.2 i [plan/09](09-wnioski.md) podają „od 2026-06-15”, od 2026-12-08 z oznaczeniem [niepotwierdzone]; strony Oracle z 2026-12-08 nie podają daty zmiany (temat 3 pkt 3).
- Google One w PLN: 46,99 zł z artykułu [KB §C.5] a [nieznane] w [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §3].
- Koszyk: dawna ściąga zakazywała porównania z abonamentami, których autor nie miał; kryterium autora mówi o „subskrypcjach o podobnym efekcie”, czyli dopuszcza koszyk odpowiedników (temat 6 pkt 1).

## Pułapki wspólne

- Mieszanie walut, netto i brutto, kursów z różnych dni.
- Wnioski z danych rynkowych dla firm przeniesione na gospodarstwo domowe.
- Koszty pominięte bez nazwania ich wprost.
- Wyniki z [plan/07](07-weryfikacja.md) (dostępność, RPO) powtórzone tu zamiast odesłania.

## Checklista przed oddaniem tej części

- [ ] Każda liczba ma jednostkę i źródło (faktura, pomiar, cennik z datą).
- [ ] Skład `K_utrz` zgodny z decyzjami w [plan/02](02-cel-i-zakres.md).
- [ ] Cena prądu z faktury; moc z ≥ 30 dni, z kontrolą watomierzem albo jawnym ograniczeniem.
- [ ] Koszyk subskrypcji wybrany i uzasadniony.
- [ ] Tabela wrażliwości 3 × 2 i wynik `r` z odpowiedzią na kryterium.
- [ ] Koszty pominięte nazwane.
- [ ] Walker i Kashef & Altmann przeczytane przed cytowaniem.

## Od ciebie

Tylko pytania, na które odpowiedź znasz ty. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md), jeśli pytanie tam jest.

1. Faktura za prąd: sprzedawca, OSD, taryfa, wszystkie stawki zmienne, roczne zużycie gospodarstwa (temat 2 pkt 7). *„Najpierw”, pytanie o sprzedawcę energii.*
2. Jakie urządzenia poza serwerem są na wtyczce `gabinet_serwer` i czy jest tam UPS; czy zrobisz 24 h z watomierzem? *„Najpierw”, pytanie o eksport z HA; „Sprzęt i koszty”, pytania o UPS i o watomierz.*
3. Wtyczka Tapo w czerwcu–sierpniu 2026: czy mierzyła ten sam serwer i ten sam zestaw urządzeń, co Zigbee od listopada? Czy aplikacja Tapo ma historię kWh za 2026-08-17 → 2026-11-07, której brakuje w HA? *Brak w pytania-do-autora.md.*
4. Ceny i daty zakupu części; które nowe, które używane, które z dawnego komputera; zasilacz i obudowa. *„Najpierw”, pytanie o ceny elementów; „Sprzęt i koszty”, pytanie o modele dysków.*
5. Czas: ile godzin miesięcznie zajmuje ci utrzymanie (bez nowych funkcji); czy prowadzisz albo zaczniesz dziennik czasu; jaka stawka i dlaczego, albo czas osobno w godzinach. *Brak w pytania-do-autora.md.*
6. Decyzje do [plan/02](02-cel-i-zakres.md): amortyzacja w koszcie czy poza; domena w koszcie czy poza; skąd mnożnik 2. *Brak w pytania-do-autora.md; otwarte w plan/02 „Ustalenia autora”.*
7. Koszyk: odpowiedniki czy faktycznie zastąpione abonamenty; które subskrypcje miałeś i kiedy zrezygnowałeś. *„Najpierw”, pytanie o płatne usługi.*
8. Rozmiar biblioteki zdjęć i plików (wyznacza plan Google One / iCloud / Dropbox). *Brak w pytania-do-autora.md.*
9. Konto OCI: Free Tier czy Pay As You Go, czy były opłaty i alert budżetu `free-tier-guard`. *„Najpierw”, pytanie o tryb konta Oracle.*
10. Rejestrator i roczna cena `nerine.dev`; plany Cloudflare, Tailscale, Bitwarden. *„Sprzęt i koszty”, pytania o domenę i plany.*
11. Faktura Hetznera: kwota z VAT i ewentualna opłata jednorazowa. *Brak w pytania-do-autora.md.*
12. Czy Pelican zastąpił płatny hosting gier, a jeśli tak, za ile. *„Aplikacje i repatriacja”, pytanie o gry na Pelicanie.*
