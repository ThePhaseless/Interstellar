# Przewodnik: chapters/koszty.md

Rola: koszt utrzymania i kryterium celu „≤ 2 × suma subskrypcji o podobnym efekcie” (N5); w minimum z decyzji 2026-12-11 ([README.md](README.md), §0). Materiał: [08-koszty.md](zrodla/08-koszty.md) tematy 1–3, 6, 7; tematy 4, 5, 8, 9 to dodatki.
Budżet: około 550 słów (90 + 140 + 80 + 120 + 120), około 30 zdań, plus 2 tabele; 2–3 strony.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu. Cenniki, taryfy i kursy podajesz z datą dostępu (luka 6).

## Część 1: model i kryterium (~90 słów)

### Akapit 1: co wchodzi do kosztu, warunek (5 zdań, ~90 słów)
- Powiedz: kryterium jednym zdaniem; składniki: prąd, magazyn kopii, czas; koszt krańcowy; r = koszt utrzymania / koszyk ≤ 2; PLN brutto, kursy NBP z jednego dnia.
- Fakty: składniki w słowach autora, 2026-12-08 ([02-cel-i-zakres.md](zrodla/02-cel-i-zakres.md), „Ustalenia autora”); wzory `K_utrz`, `r`, koszt krańcowy ([08-koszty.md](zrodla/08-koszty.md), temat 1); kursy NBP 2026-12-08: EUR 4,4382 zł, USD 4,0913 zł.
- Literatura: [do uzupełnienia] (luka 6: TCO, kandydaci `walker-2009`, `kashef-altmann-2012`).
- Nie pisz: uzasadnienia mnożnika 2 (to [wstep.md](wstep.md), część 2); wzorów amortyzacji.
- Decyzja: czas autora i amortyzacja w kwocie czy osobno (pytanie 2).

## Część 2: moc i energia (~140 słów)

### Akapit 1: pomiar, energia roczna, cena kWh (7 zdań, ~140 słów)
- Powiedz: wtyczka z licznikiem w Home Assistant, 31 dni XI–XII 2026; licznik jako wartość główna; ekstrapolacja na rok; granice (brak watomierza, jedno okno); × cena kWh brutto.
- Fakty: `sensor.gabinet_serwer_summation_delivered`, dane w [energia-serwera-ha-godzinowo.csv](../knowledge-base/dane/energia-serwera-ha-godzinowo.csv); 84,85 kWh / 745 h → 113,9 W → ok. 997,7 kWh/rok; ok. 0,96–1,10 zł/kWh brutto G11 ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.3) → `K_e` 971,8–1096,9 zł/rok [wniosek].
- Nie pisz: czerwcowych 147,4 / 130,2 W (inna encja); średniej z próbek 113,3 W bez słowa o zerach; ceny samej energii (~0,50 zł netto) jako ceny kWh.
- Decyzja: cena kWh z faktury (pytanie 3).

## Część 3: usługi zewnętrzne (~80 słów)

### Akapit 1: magazyn kopii, domena, Oracle (4 zdania, ~80 słów)
- Powiedz: płatne pozycje rocznie brutto; reszta w planach darmowych jednym zdaniem.
- Fakty: Storage Box `bx11` 1 TB ([`variables.tf`](../../../Terraform/variables.tf)), od [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec); 3,20 EUR/mies. netto → ≈ 209,63 zł/rok z VAT [wniosek]; domena `nerine.dev` (pytanie 5); Oracle z budżetem `free-tier-guard` ([`oracle.tf`](../../../Terraform/oracle.tf)), może przekraczać Always Free [wniosek].
- Nie pisz: ceny netto obok brutto; ceny domeny z agregatora jak z faktury; „Oracle = 0 zł” bez faktury.

## Część 4: koszyk subskrypcji (~120 słów + tabela)

### Akapit 1: usługi homelabu i odpowiedniki z ceną (6 zdań, ~120 słów)
- Powiedz: który koszyk i dlaczego; dobór planu do ilości danych; `K_sub` miesięcznie i rocznie. Tabela: usługa, odpowiednik, plan, cena brutto, źródło z datą, efekt tak / częściowo.
- Fakty: koszyk A (autor, 2026-12-11), ceny brutto z dostępem 2026-12-11, kurs NBP z 2026-12-08:
  - Immich i copyparty → Google AI Plus 2 TB (Google One): 46,99 zł/mies., 469,99 zł/rok ([Telepolis, 2026-06-09](https://www.telepolis.pl/tech/aplikacje/google-ai-plus-nowa-cena-400-gb-danych)); sprawdź na [one.google.com](https://one.google.com/about/plans?hl=pl&gl=PL) z polskiego IP, bo strona pokazuje cennik kraju, z którego wchodzisz. Zajęte dziś: 49,66 GB zdjęć (15 536 plików) + 2,1 GB plików, mieści się też w 400 GB (239,99 zł/rok); 2 TB to wybór autora z zapasem na wzrost i trzeba to powiedzieć.
  - AdGuard Home → NextDNS Pro: 19,90 € = 88,32 zł/rok ([nextdns.io/pricing](https://nextdns.io/pricing)); wersja darmowa nie wystarcza przy ok. 950 tys. zapytań/mies.
  - Pelican (Valheim) → G-Portal Valheim, 10 slotów, Central Europe: 141,68 € = 628,81 zł/rok (69,87 €/180 dni × 365/180; [g-portal.com](https://www.g-portal.com/pl/serwery-gier/hosting-serwerow-valheim)); strona nie podaje RAM ani VAT.
  - `K_sub` = 1187,12 zł/rok (ok. 98,93 zł/mies.) [wniosek].
  - Poza koszykiem, efekt częściowy: Netflix Standardowy 660 zł, Home Assistant Link (Nabu Casa) 409,42 zł, Mullvad 266,29 zł (razem 1335,71 zł/rok); jedno zdanie jako wariant szerszy.
  - Pary usługa ↔ odpowiednik [wniosek] ([technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), sekcja 4.1); usługi, które zostały w chmurze, poza koszykiem.
- Nie pisz: tej samej subskrypcji dwa razy (Google One 2 TB to zdjęcia i dysk).

## Część 5: sprawdzenie kryterium (~120 słów + tabela)

### Akapit 1: zestawienie i odpowiedź tak / nie (6 zdań, ~120 słów)
- Powiedz: `K_utrz`, `K_sub`, r; tak / nie z warunkami; który składnik decyduje. Tabela: składnik, kwota roczna, źródło.
- Fakty: bez czasu `K_e + K_k` = 1181,4–1306,5 zł/rok, kryterium zachodzi od ok. 49–54 zł/mies. koszyka; z czasem potrzeba ok. 365–430 zł/mies. [wniosek] ([08-koszty.md](zrodla/08-koszty.md), temat 7). Z koszykiem A (1187,12 zł/rok, próg 2× = 2374,24 zł): r ≈ 1,00–1,10 bez czasu, kryterium zachodzi; z czasem nie zachodzi [wniosek].
- Nie pisz: wyniku bez faktury jako ostatecznego; „opłaca się” bez wartości r.

## Pytania do autora

1. Rozstrzygnięte 2026-12-11: koszyk A z dzisiejszych odpowiedników (część 4).
2. Czas i amortyzacja: liczysz w kwocie czy osobno (wynik dla 0 h plus próg godzin), i jaką stawkę ze źródłem przyjmujesz?
3. Co mówi faktura za prąd: sprzedawca, OSD, taryfa, cena brutto kWh, roczne zużycie gospodarstwa?
4. Co jeszcze wisi na wtyczce `gabinet_serwer`; czy sprawdzisz ją watomierzem?
5. Rejestrator i cena `nerine.dev`: czy wchodzi do kosztu? VAT Hetznera, faktury OCI?

Szablony tabel: [08-koszty.md](zrodla/08-koszty.md), „Tabele do wypełnienia”; wykres mocy tylko jako dodatek.
