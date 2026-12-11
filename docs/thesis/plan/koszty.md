# Przewodnik: chapters/koszty.md

Rola: koszt utrzymania i kryterium celu „≤ 2 × suma subskrypcji o podobnym efekcie”.
Budżet: ~600 słów, 2–3 strony; decyzja autora 2026-12-11: kryterium kosztu zostaje, `koszty.md` w minimum ([README.md](README.md), sekcja 0; [wstep.md](wstep.md), pytanie 7).
Zastępuje w minimum: [08-koszty.md](08-koszty.md) (tematy 1–3, 6, 7); tematy 4, 5, 8, 9 zostają tam jako dodatki.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [wniosek] rozumowanie bazy wiedzy, nie fakt z repo; [nieznane] repo nie mówi; [pytanie do autora] wpisujesz Ty albo zdanie wypada.

## Część 1: model i kryterium (~100 słów)

### Akapit 1: co wchodzi do kosztu, warunek (5–6 zdań, ~100 słów)
- Powiedz: kryterium jednym zdaniem; składniki (prąd, czas, magazyn kopii); koszt krańcowy; r = koszt utrzymania / koszyk ≤ 2; PLN brutto, kursy NBP z jednego dnia.
- Fakty: składniki w słowach autora, 2026-12-08 ([02-cel-i-zakres.md](02-cel-i-zakres.md)); wzory `K_utrz`, `r` i koszt krańcowy ([08-koszty.md](08-koszty.md), temat 1); kursy NBP 2026-12-08: EUR 4,4382 zł, USD 4,0913 zł.
- Literatura: [do uzupełnienia] — definicja TCO, jedno odesłanie (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: uzasadnienia mnożnika 2 (to `wstep.md`); wzorów amortyzacji i czasu.
- Decyzja: czas autora i amortyzacja w kwocie czy osobno [pytanie do autora].

## Część 2: moc i energia (~150 słów)

### Akapit 1: pomiar, energia roczna, cena kWh (8 zdań, ~150 słów: pomiar ~90, cena ~60)
- Powiedz: wtyczka z licznikiem w HA, 31 dni XI–XII 2026; licznik jako wartość główna; ekstrapolacja na rok; granice (brak watomierza, jedno okno); × cena kWh brutto.
- Fakty: `sensor.gabinet_serwer_summation_delivered`, dane w [energia-serwera-ha-godzinowo.csv](../knowledge-base/dane/energia-serwera-ha-godzinowo.csv); 84,85 kWh / 745 h → 113,9 W → ok. 997,7 kWh/rok; przedział ok. 0,96–1,10 zł/kWh brutto G11 ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.3); `K_e` 971,8–1096,9 zł/rok [wniosek].
- Literatura: [do uzupełnienia] — składniki ceny energii (taryfa URE), tylko gdy cena nie z faktury (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: czerwcowych 147,4 / 130,2 W (inna encja); średniej z próbek 113,3 W bez słowa o zerach; ceny samej energii (~0,50 zł netto) jako ceny kWh.
- Decyzja: cena kWh i próg opłaty mocowej z faktury [pytanie do autora].

## Część 3: usługi zewnętrzne (~100 słów)

### Akapit 1: magazyn kopii, domena, Oracle, plany darmowe (5–6 zdań, ~100 słów)
- Powiedz: płatne pozycje rocznie brutto; reszta w planach darmowych jednym zdaniem.
- Fakty: Storage Box `bx11` 1 TB ([`Terraform/variables.tf`](../../../Terraform/variables.tf)), od [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec); 3,20 EUR/mies. netto → ≈ 209,63 zł/rok z VAT [wniosek]; domena `nerine.dev`, rejestrator i cena [pytanie do autora]; Oracle A1.Flex 4 OCPU / 24 GB z budżetem `free-tier-guard` ([`Terraform/oracle.tf`](../../../Terraform/oracle.tf)), może przekraczać Always Free [wniosek].
- Literatura: [do uzupełnienia] — cennik Hetzner Storage Box i kurs NBP (z datą dostępu) (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: ceny netto obok brutto; ceny domeny z agregatora (12,20 USD) jak z faktury; „Oracle = 0 zł” bez faktury.

## Część 4: koszyk subskrypcji (~130 słów + tabela)

### Akapit 1: usługi homelabu i odpowiedniki z ceną (6–7 zdań, ~130 słów)
- Powiedz: który koszyk i dlaczego; dobór planu do ilości danych; `K_sub` mies. i rocznie. Tabela: usługa, odpowiednik, plan, cena brutto, źródło z datą, efekt tak/częściowo.
- Fakty: Twoja lista subskrypcji [pytanie do autora]; ceny odpowiedników z dostępem 2026-11-27 ([05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), sekcja 3); pary usługa ↔ odpowiednik [wniosek] (tamże, sekcja 4.1); usługi, które zostały w chmurze, poza koszykiem.
- Literatura: [do uzupełnienia] — cenniki subskrypcji (z datą dostępu) (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: tej samej subskrypcji dwa razy (Google One 2 TB to zdjęcia i dysk).
- Decyzja: odpowiedniki dziś czy faktycznie zastąpione abonamenty [pytanie do autora].

## Część 5: sprawdzenie kryterium (~120 słów + tabela)

### Akapit 1: zestawienie i odpowiedź tak/nie (6 zdań, ~120 słów)
- Powiedz: `K_utrz`, `K_sub`, r; tak/nie z warunkami; który składnik decyduje. Tabela: składnik, kwota roczna, źródło.
- Fakty: bez czasu `K_e + K_k` = 1181,4–1306,5 zł/rok, kryterium zachodzi od ok. 49–54 zł/mies. koszyka [wniosek]; z czasem potrzeba ok. 365–430 zł/mies. [wniosek] ([08-koszty.md](08-koszty.md), temat 7).
- Nie pisz: wyniku bez faktury jako ostatecznego; „opłaca się” bez wartości r.
- Decyzja: czas poza kwotą jako wynik dla 0 h plus budżet godzin `h_max`? [pytanie do autora]

## Pytania do autora

1. Lista subskrypcji z cenami i wybór koszyka.
2. Czas i amortyzacja: w kwocie czy osobno; stawka ze źródłem.
3. Faktura za prąd: sprzedawca, OSD, taryfa, roczne zużycie gospodarstwa.
4. Co jeszcze wisi na wtyczce `gabinet_serwer`; porównanie z watomierzem?
5. Rejestrator i cena `nerine.dev`, czy wchodzi do kosztu; VAT Hetznera; faktury OCI.

Szablony tabel: [08-koszty.md](08-koszty.md), „Tabele do wypełnienia”; wykres mocy tylko jako dodatek.
