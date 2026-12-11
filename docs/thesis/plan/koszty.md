# Przewodnik: chapters/koszty.md

Rola: rozdział z kosztem utrzymania i sprawdzeniem kryterium celu „koszt utrzymania ≤ 2 × suma subskrypcji o podobnym efekcie”: model, zmierzona energia × cena kWh, usługi zewnętrzne, koszyk subskrypcji, wynik.
Budżet: ~600 słów, 2–3 strony; decyzja autora 2026-12-11: kryterium kosztu zostaje, `koszty.md` w minimum ([README.md](README.md), sekcja 0; [wstep.md](wstep.md), pytanie 7).
Zastępuje w wersji minimum: [08-koszty.md](08-koszty.md) (tematy 1–3, 6, 7). Amortyzacja, pomiar czasu autora, wrażliwość i koszty pominięte (tematy 4, 5, 8, 9) zostają tam jako dodatki.

Oznaczenia: [wniosek] to rozumowanie autora bazy wiedzy, nie fakt z repo; [nieznane] repo nie mówi; [pytanie do autora] wpisujesz Ty albo zdanie wypada.

## Część 1: model i kryterium (~100 słów)

### Akapit 1: co wchodzi do kosztu, warunek

- Długość: 5–6 zdań, ~100 słów
- Co powiedzieć: kryterium z celu jednym zdaniem; składniki kosztu utrzymania według autora: prąd, czas, zdalny magazyn kopii; koszt krańcowy serwera (opłaty stałe pominięte, płacone i bez serwera); warunek jako wskaźnik r = koszt utrzymania / koszyk ≤ 2; konwencje: PLN, brutto, kursy NBP z jednego dnia; co poza rachunkiem (amortyzacja, czas, jeśli tak zdecydujesz)
- Fakty:
  - kryterium i składniki w słowach autora: „prąd, czas, remote storage na backupy” ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora”, 2026-12-08)
  - wzory `K_utrz = K_e + K_k + K_t [+ K_a] [+ K_u']`, `r = K_utrz / K_sub ≤ 2` ([08-koszty.md](08-koszty.md), temat 1 pkt 2)
  - koszt krańcowy, wyjątek: opłata mocowa ([08-koszty.md](08-koszty.md), temat 1 pkt 4; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.4)
  - kursy NBP tab. 238/A/NBP/2026 z 2026-12-08: EUR 4,4382 zł, USD 4,0913 zł ([08-koszty.md](08-koszty.md), temat 1 pkt 5)
- Literatura: [do uzupełnienia] — definicja TCO (Walker 2009 albo Kashef, Altmann 2012; [08-koszty.md](08-koszty.md), temat 1 pkt 6), jedno odesłanie
- Nie pisz: uzasadnienia mnożnika 2 (należy do celu we `wstep.md`); wzorów amortyzacji i wyceny czasu (dodatki)
- Decyzja: czas autora w kwocie (stawka ze źródłem, szacunek z git: [08-koszty.md](08-koszty.md), temat 5) czy osobno w godzinach; amortyzacja w kwocie czy poza [pytanie do autora]

## Część 2: moc i energia (~150 słów)

### Akapit 1: pomiar, energia roczna, cena kWh

- Długość: 8 zdań, ~150 słów (pomiar i granice ~90, cena i `K_e` ~60)
- Co powiedzieć, w tej kolejności:
  - przyrząd: wtyczka z licznikiem energii w Home Assistancie; okno 31 dni, listopad–grudzień 2026; licznik energii jako wartość główna (nie średnia z próbek)
  - wynik: energia w oknie → średnia moc → energia roczna (ekstrapolacja liniowa)
  - granice: brak porównania z niezależnym watomierzem; jedno okno, bez sezonowości; nieznana lista urządzeń na wtyczce
  - koszt energii: energia roczna × cena kWh brutto ze wszystkimi opłatami zmiennymi (z faktury)
- Fakty (pomiar):
  - encje: moc `sensor.gabinet_serwer_power`, licznik `sensor.gabinet_serwer_summation_delivered`; eksport 2026-12-08 ze statystyk długoterminowych HA ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.1); dane: [moc-serwera-ha-godzinowo.csv](../knowledge-base/dane/moc-serwera-ha-godzinowo.csv), [energia-serwera-ha-godzinowo.csv](../knowledge-base/dane/energia-serwera-ha-godzinowo.csv)
  - licznik: 0,00 kWh o 2026-11-07 12:00 UTC → 84,85 kWh o 2026-12-08 13:00 UTC, 745 h → średnio 113,9 W → ok. 997,7 kWh/rok (84,85 × 8760 / 745) (przeliczenie z CSV, kolumna `suma_kWh`; zgodne z [08-koszty.md](08-koszty.md), temat 2 pkt 2)
  - średnia z próbek 2026-11-07 14:00 → 2026-12-08 13:00 UTC: 113,3 W, 744 h bez przerw; średnie godzinowe 89,1–162,4 W; maksimum próbki 244 W (przeliczenie z CSV)
  - w 742 z 744 h minimum próbki = 0 W, stąd średnia z próbek niższa od licznika [wniosek] ([08-koszty.md](08-koszty.md), temat 2 pkt 3)
  - wtyczki Zigbee w domu: Tuya `TS011F` ([`CLAUDE.md`](../../../CLAUDE.md), gotcha o ZHA); że serwer wisi na jednej z nich: [wniosek] ([08-koszty.md](08-koszty.md), temat 2 pkt 1)
- Fakty (cena kWh):
  - cena: [pytanie do autora] z faktury (sprzedawca, OSD, taryfa G11/G12/G12w); bez faktury tylko przedział
  - przedział zastępczy: ok. 0,96–1,10 zł/kWh brutto G11 2026 zależnie od OSD; wzór: (energia + akcyza + zmienna sieciowa + jakościowa + OZE + kogeneracyjna) × 1,23 ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.3)
  - `K_e` [wniosek]: 997,7 kWh × 0,9740 = 971,8 zł/rok; × 1,0994 = 1096,9 zł/rok ([08-koszty.md](08-koszty.md), temat 2 pkt 8)
  - opłata mocowa zależy od rocznego zużycia całego gospodarstwa (progi 0,5 / 1,2 / 2,8 MWh); serwer sam ok. 1,0 MWh/rok, więc może przesunąć próg [wniosek]; rozstrzyga faktura ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.3)
- Literatura: [do uzupełnienia] — składniki ceny energii (taryfa URE), tylko jeśli cena nie z faktury
- Nie pisz:
  - czerwcowych 147,4 / 130,2 W jako wyniku: inna encja (`sensor.serwer_current_consumption`, najpewniej inna wtyczka [wniosek]) i inny stan systemu ([`4367315`](https://github.com/ThePhaseless/Interstellar/commit/4367315); [08-koszty.md](08-koszty.md), temat 2 pkt 4)
  - ceny samej energii (ok. 0,50 zł/kWh netto) jako ceny kWh: zaniża koszt mniej więcej o połowę
  - średniej z próbek (113,3 W) jako wartości głównej bez słowa o zerach
  - historii optymalizacji poboru mocy: poza minimum ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.1)

## Część 3: usługi zewnętrzne (~100 słów)

### Akapit 1: magazyn kopii, domena, Oracle, plany darmowe

- Długość: 5–6 zdań, ~100 słów
- Co powiedzieć: płatne pozycje z repo z ceną roczną brutto; Oracle tylko z faktury; reszta dostawców w planach darmowych jednym zdaniem
- Fakty:
  - Storage Box: `hcloud_storage_box.backups` ([`Terraform/hetzner.tf`](../../../Terraform/hetzner.tf), wiersz 24), typ `bx11` = 1 TB, `fsn1` ([`Terraform/variables.tf`](../../../Terraform/variables.tf), wiersze 193–203); od 2026-02-24 ([`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec))
  - cena BX11: 3,20 EUR/mies. netto → 38,40 EUR/rok; z VAT 23% 47,23 EUR ≈ 209,63 zł [wniosek: przeliczenie] ([08-koszty.md](08-koszty.md), temat 3 pkt 1); czy Hetzner nalicza polski VAT: [pytanie do autora], faktura
  - domena: `nerine.dev` ([`Terraform/variables.tf`](../../../Terraform/variables.tf), wiersz 28), strefa jako `data "cloudflare_zone"`, założona poza Terraformem ([`Terraform/cloudflare.tf`](../../../Terraform/cloudflare.tf), wiersz 5); rejestrator i cena: [pytanie do autora]; 12,20 USD/rok (49,91 zł) to tylko agregator ([08-koszty.md](08-koszty.md), temat 3 pkt 2); czy domena wchodzi do kosztu: [pytanie do autora]
  - Oracle: VM `VM.Standard.A1.Flex`, 4 OCPU, 24 GB ([`Terraform/oracle.tf`](../../../Terraform/oracle.tf), wiersze 128–138); budżet `free-tier-guard`, kwota 1, „Steady state is 0” (tamże, wiersze 194–201); Always Free dziś 2 OCPU / 12 GB, więc VM może przekraczać limit [wniosek] ([08-koszty.md](08-koszty.md), temat 3 pkt 3); opłaty: [pytanie do autora], faktury OCI
  - pozostali (Bitwarden SM, Cloudflare, Tailscale, GitHub) najpewniej w planach darmowych [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.2)
- Literatura: [do uzupełnienia] — cennik Hetzner Storage Box i kurs NBP (źródła internetowe z datą dostępu)
- Nie pisz: ceny BX11 netto obok cen brutto; ceny domeny z agregatora jak z faktury; „Oracle = 0 zł” bez faktury

## Część 4: koszyk subskrypcji (~130 słów + tabela)

### Akapit 1: usługi homelabu i ich odpowiedniki z ceną

- Długość: 6–7 zdań, ~130 słów; tabela koszyka: usługa homelabu, odpowiednik, plan, cena mies. brutto, źródło z datą, podobny efekt tak/częściowo
- Co powiedzieć: który koszyk (odpowiedniki dziś czy faktycznie zastąpione abonamenty) i dlaczego; jak dobrano plan (ilość danych); suma miesięczna i roczna `K_sub`
- Fakty:
  - lista subskrypcji z cenami: [pytanie do autora] — wpisz tu swoją listę (usługa, plan, cena, od kiedy / do kiedy)
  - materiał do wyboru, ceny z dostępem 2026-11-27 ([technologie/05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), sekcja 3; przeliczenia: [08-koszty.md](08-koszty.md), temat 6 pkt 3): iCloud+ 200 GB / 2 TB 14,99 / 49,99 zł; Google One 100 GB / 2 TB 1,99 / 9,99 EUR (PLN [nieznane]); Ente 1 TB 9,99 USD; Dropbox Plus 2 TB 9,99 EUR; NextDNS Pro 1,99 EUR; Nabu Casa 7,50 EUR bez VAT; Mullvad 5 EUR ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.5)
  - pary usługa ↔ odpowiednik: Immich ↔ Zdjęcia Google / iCloud+; copyparty ↔ Dropbox / Drive (częściowo, brak synchronizacji); AdGuard ↔ NextDNS; HA + Tailscale ↔ Nabu Casa; exit node ↔ VPN; Jellyfin ↔ VOD (częściowo) [wniosek] ([technologie/05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), sekcja 4.1)
  - usługi, które zostały w chmurze (OCI, Hetzner, Cloudflare, Tailscale, Bitwarden, GitHub), nie wchodzą do koszyka ([08-koszty.md](08-koszty.md), temat 6 pkt 5)
- Literatura: [do uzupełnienia] — cenniki subskrypcji (źródła internetowe z datą dostępu)
- Nie pisz: tej samej subskrypcji dwa razy (Google One 2 TB to zdjęcia i dysk); cen z artykułów jak oficjalnych; najdroższych planów bez uzasadnienia
- Decyzja: koszyk odpowiedników czy zastąpionych abonamentów ([08-koszty.md](08-koszty.md), temat 6 pkt 1) [pytanie do autora]

## Część 5: sprawdzenie kryterium (~120 słów + tabela)

### Akapit 1: zestawienie i odpowiedź tak/nie

- Długość: 6 zdań, ~120 słów; tabela pozycji: składnik, kwota roczna brutto, źródło (faktura / pomiar / cennik)
- Co powiedzieć: suma `K_utrz`, `K_sub`, wskaźnik r; odpowiedź tak/nie z warunkami (jaka cena kWh, czy czas i domena w kwocie); który składnik decyduje
- Fakty:
  - stan pośredni [wniosek]: bez czasu i amortyzacji `K_e + K_k` = 1181,4–1306,5 zł/rok; kryterium zachodzi przy `K_sub` ≥ 590,7–653,3 zł/rok, ok. 49–54 zł/mies. ([08-koszty.md](08-koszty.md), temat 7 pkt 2)
  - z czasem 242–285 h × 31,40 zł/h `K_utrz` ok. 8,8–10,3 tys. zł/rok, potrzebne `K_sub` ok. 365–430 zł/mies. [wniosek] ([08-koszty.md](08-koszty.md), temat 7 pkt 3); sesje commitów to nie zmierzony czas pracy
- Nie pisz: wyniku bez faktury jako ostatecznego; „opłaca się” bez wartości r
- Decyzja: jak podać czas, jeśli nie w kwocie: wynik dla 0 h plus budżet godzin `h_max` ([08-koszty.md](08-koszty.md), temat 1 pkt 3) [pytanie do autora]

## Pytania do autora

1. Lista subskrypcji z cenami (część 4) i wybór koszyka: odpowiedniki czy faktycznie zastąpione abonamenty?
2. Czas autora i amortyzacja: w kwocie czy osobno / poza; jeśli czas w kwocie, stawka i jej źródło.
3. Cena kWh z faktury: sprzedawca, OSD, taryfa, roczne zużycie gospodarstwa (próg opłaty mocowej).
4. Jakie urządzenia poza serwerem są na wtyczce `gabinet_serwer`? Czy był porównany z niezależnym watomierzem? (Bez tego oba jako ograniczenie.)
5. Rejestrator i roczna cena `nerine.dev`, czy domena wchodzi do kosztu; czy Hetzner nalicza VAT; czy konto Oracle płaci za cokolwiek (faktury OCI, alert `free-tier-guard`).

## Rysunki i tabele

- Tab. koszyka subskrypcji (część 4) i tab. zestawienia z wynikiem r (część 5) ([08-koszty.md](08-koszty.md), „Tabele do wypełnienia”).
- Opcjonalnie (dodatek): wykres mocy godzinowej z CSV ([08-koszty.md](08-koszty.md), „Rysunki i tabele do przygotowania”).
