# Przewodnik: chapters/koszty.md

Rola: rozdział liczy, ile rocznie kosztuje utrzymanie homelabu (prąd serwera, zdalny magazyn kopii w Hetznerze, ewentualnie czas autora), i zestawia to z koszykiem subskrypcji, które dają dziś podobny efekt w chmurze (Google AI Plus 2 TB, NextDNS Pro, G-Portal Valheim, razem 1187,12 zł/rok). Na końcu daje odpowiedź tak albo nie na wymaganie N5 z `technologie.md`: koszt utrzymania nie większy niż 2 × koszyk, czyli 2374,24 zł/rok. Jedyne miejsce z rachunkiem kosztu i parami usługa ↔ odpowiednik; `technologie.md` podaje tylko próg N5 i skład koszyka, `podsumowanie.md` przywołuje wynik `r`.
Budżet: około 550 słów (90 + 140 + 80 + 120 + 120), 28 zdań (5 + 7 + 4 + 6 + 6), plus 2 tabele; 2–3 strony.
Kiedy: dane zbierasz w tygodniu 2 (15–21.12): faktura za prąd, ceny koszyka odczytane ponownie z datą, faktura Hetznera, rejestrator domeny. Piszesz w tygodniu 5 (05–11.01), razem z `weryfikacja.md`. Przed pisaniem musi być: cel z kryterium kosztu we wstępie (tydzień 1, `wstep.md` część 2), wiersz N5 w tabeli wymagań (tydzień 2, `technologie.md`), odpowiedź na pytanie 2 (czas i amortyzacja) i, jeśli się da, faktura (pytanie 3).

## Część 1: model i kryterium (~90 słów)

### Akapit 1: co wchodzi do kosztu, warunek (5 zdań, ~90 słów)

**Po co:** czytelnik dowiaduje się, co dokładnie liczysz i po czym poznasz, że kryterium zachodzi, zanim zobaczy pierwszą kwotę. Model kosztu to po prostu lista składników i wzór; „koszt krańcowy” znaczy, że liczysz tylko to, co dochodzi przez serwer, a nie cały rachunek domu.

**Treść do przekazania:**
- Kryterium N5 (autor, 2026-12-08, potwierdzone decyzją 2026-12-11): roczny koszt utrzymania homelabu nie większy niż dwukrotność rocznej sumy subskrypcji, które dają podobny efekt.
- Składniki kosztu utrzymania w słowach autora: „prąd, czas, remote storage na backupy”. Oznaczenia:
  - `K_e` energia = energia roczna `E_rok` [kWh] × cena kWh `c_kWh` [zł/kWh brutto];
  - `K_k` zdalny magazyn kopii = cena Storage Boxa za miesiąc × 12;
  - `K_t` czas = godziny utrzymania w roku `h_rok` × stawka `s` [zł/h]; w kwocie albo osobno (decyzja niżej);
  - opcjonalnie `K_u'` inne usługi (domena, Oracle, jeśli płatne) i `K_a` amortyzacja sprzętu;
  - `K_utrz = K_e + K_k + K_t [+ K_u'] [+ K_a]`.
- `K_sub` = suma cen rocznych koszyka subskrypcji (część 4).
- Warunek: `K_utrz ≤ 2 × K_sub`, czyli wskaźnik `r = K_utrz / K_sub ≤ 2`.
- Koszt krańcowy: opłaty stałe za prąd (abonament, opłata stała sieciowa) płacisz i bez serwera, więc wypadają. Opłatę mocową też pomijasz: koszt liczysz tylko z licznika gniazdka serwera, bez zużycia całego gospodarstwa [autor, 2026-12-12].
- Konwencje: PLN, brutto (VAT 23%), ceny z jednego dnia; kursy NBP z tabeli A nr 238/A/NBP/2026 z 2026-12-08: EUR 4,4382 zł, USD 4,0913 zł. Przy oddaniu możesz wziąć nowszy kurs, ale jeden dla wszystkich pozycji.

**Rozkład na zdania:**
1. Kryterium N5 słownie, z odesłaniem do celu we wstępie i do wymagania N5 w technologiach.
2. Składniki kosztu utrzymania: wyliczenie trzech (energia, zdalny magazyn kopii, czas) i co dochodzi zależnie od decyzji (domena, Oracle, amortyzacja).
3. Koszt krańcowy: co znaczy, które opłaty za prąd wypadają, wyjątek opłaty mocowej.
4. Wskaźnik `r` jako iloraz kosztu utrzymania i koszyka, warunek `r ≤ 2` (wzór w linii albo w osobnym równaniu).
5. Konwencje: waluta, brutto, kurs NBP z numerem tabeli i datą.

**Nie pisz:** uzasadnienia mnożnika 2, bo kryterium z mnożnikiem pada w celu (`wstep.md` część 2), a ten rozdział go nie uzasadnia (README §2); wzorów amortyzacji i progu opłacalności w miesiącach, bo amortyzacja to dodatek (temat 4 w materiale źródłowym), chyba że pytanie 2 ją wprowadzi; definicji TCO bez przeczytanego źródła (patrz „Cytuj”); listy kosztów pominiętych (ryzyko utraty danych, wartość edukacyjna), bo to dodatek.

**Cytuj:** nic z `literatura.md` w wersji minimum (luka 6). Kandydaci do odesłania przy modelu kosztu: `walker-2009` (porównanie zakupu i najmu jednego zasobu; przeczytane tylko streszczenie) i `kashef-altmann-2012` (lista składników kosztu chmury hybrydowej; czytana wolna wersja TEMEP); wpisy BibTeX są w `03-przeglad-literatury.md` (temat 9), w `bibliography.bib` ich nie ma; cytujesz dopiero po lekturze. Kurs NBP podajesz jako źródło z datą dostępu.

**Decyzja przed pisaniem:** amortyzacja (pytanie 2); czas rozstrzygnięty 2026-12-12: osobno, jako `h_max`.
- Czas: A) w kwocie ze stawką ze źródłem (np. minimalna stawka godzinowa 2026: 31,40 zł brutto, rozporządzenie Rady Ministrów z 2025-09-11); B) osobno: wynik dla 0 h plus próg godzin `h_max`, przy którym kryterium jeszcze zachodzi (część 5). [wniosek] Przy A i szacunku z gita (242–285 h/rok) kryterium nie zachodzi.
- Amortyzacja: w kwocie (konwencja okresu: KŚT 487 „Zespoły komputerowe”, 30% rocznie, ok. 3,33 roku liniowo, albo 5 lat liniowo z wartością rezydualną; obie wymagają cen i dat zakupu części) albo poza kwotą, nazwana jako pominięta.

**Dowody:** [02-cel-i-zakres.md](zrodla/02-cel-i-zakres.md) („Ustalenia autora (2026-12-08)”), [08-koszty.md](zrodla/08-koszty.md) (temat 1: wzory, kursy NBP; temat 4: amortyzacja; temat 5: stawka), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (C.3 opłaty stałe, C.4 metoda), [README.md](README.md) (§0, decyzje 5 i 9), [literatura.md](literatura.md) (luka 6), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md) (temat 9)

## Część 2: moc i energia (~140 słów)

### Akapit 1: pomiar, energia roczna, cena kWh (7 zdań, ~140 słów)

**Po co:** energia to największy składnik kosztu bez czasu (ok. 82–84% `K_utrz`, [wniosek] z części 5), więc czytelnik musi zobaczyć, skąd jest liczba kWh i ile kosztuje kWh. Akapit daje jedną wartość z pomiaru, jej granice i cenę.

**Treść do przekazania:**
- Przyrząd: wtyczka Zigbee z licznikiem energii, odczyt w Home Assistancie: moc `sensor.gabinet_serwer_power`, licznik `sensor.gabinet_serwer_summation_delivered` (kWh). W domu są trzy wtyczki Tuya `TS011F`; że to jedna z nich, to [wniosek] (encja pochodzi z integracji ZHA).
- Dane: eksport 2026-12-08 ze statystyk długoterminowych HA (średnie godzinowe).
- Okno: 2026-11-07 14:00 → 2026-12-08 13:00 UTC, 744 godziny, 31 dni bez przerw (warunek ≥ 30 dni spełniony). Dwie pierwsze godziny (0 i 30,7 W, start wtyczki) są poza oknem.
- Wynik z licznika: 84,85 kWh w 745 h (od 2026-11-07 12:00) → średnio 113,9 W → 84,85 × 8760 / 745 = 997,7 kWh/rok, ok. 1,0 MWh.
- Rozrzut: średnie dobowe 101,2–125,5 W, średnie godzinowe 89,1–162,4 W.
- Dlaczego licznik, a nie średnia z próbek: minimalna próbka 0 W w 742 z 744 godzin (okresowe zera z wtyczki) → średnia z próbek 113,3 W, niżej niż 113,9 W z licznika.
- Granice pomiaru: brak porównania z niezależnym watomierzem, więc dokładność wtyczki nieznana; nie wiadomo, co poza serwerem wisi na tej wtyczce [autor uzupełnia: lista urządzeń, UPS?]; jedno okno (listopad i grudzień), bez lata i innego obciążenia.
- Cena kWh do rachunku: ze wszystkimi opłatami zmiennymi, brutto: (energia + akcyza 0,0050 + zmienna sieciowa + jakościowa 0,0332 + OZE 0,0073 + kogeneracyjna 0,0030) × 1,23 zł/kWh.
- Do czasu faktury przedział G11 2026, brutto: Tauron 0,9740, PGE 1,0991, Energa 1,0994 zł/kWh (Stoen 0,9627 tylko z agregatora), czyli ok. 0,96–1,10 zł/kWh. Sprzedawca E.ON Polska, OSD Stoen Operator, G11 [autor, 2026-12-12]: 0,9627 zł/kWh brutto z taryfy E.ON i taryfy Stoen na 2026 ([cena-pradu-eon-2026.md](../knowledge-base/dane/cena-pradu-eon-2026.md)); faktura potwierdzi, że umowa nie ma innej ceny.
- `K_e` przy 997,7 kWh [wniosek]: 960,5 zł/rok przy 0,9627 (E.ON, Stoen).
- Opłata mocowa (netto/mies., według rocznego zużycia gospodarstwa): 4,29 zł (< 0,5 MWh), 10,31 zł (0,5–1,2), 17,18 zł (1,2–2,8), 24,05 zł (> 2,8). Serwer sam: ok. 1,0 MWh/rok; przesunięcie gospodarstwa o próg: tylko z rocznego zużycia na fakturze. Przykład [wniosek]: próg 0,5–1,2 → 1,2–2,8 MWh: +6,87 zł/mies. netto, +101,40 zł/rok brutto.

**Rozkład na zdania:**
1. Przyrząd i co mierzy: wtyczka z licznikiem energii w Home Assistancie.
2. Okno pomiaru: daty, liczba godzin, brak przerw.
3. Wynik z okna: energia z licznika i średnia moc.
4. Ekstrapolacja na rok: kWh/rok, z zaznaczeniem, że to przeliczenie jednego okna.
5. Dlaczego licznik, a nie średnia z próbek: zera zgłaszane przez wtyczkę.
6. Granice: brak watomierza, nieznany zestaw urządzeń na wtyczce, jedno okno zimowe.
7. Cena kWh brutto ze źródłem (faktura albo przedział G11) i wynik `K_e` w zł/rok; jeśli faktura pokaże zmianę progu opłaty mocowej, dopisz ją tu.

**Nie pisz:** czerwcowych 147,4 i 130,2 W, bo to inny przyrząd (encja `sensor.serwer_current_consumption`, najpewniej wtyczka Tapo [wniosek]) i inny stan systemu; średniej z próbek 113,3 W bez słowa o zerach; ceny samej energii (ok. 0,50 zł/kWh netto, np. średnia URE 0,49516) jako ceny kWh, bo zaniża koszt mniej więcej o połowę; opłat stałych, bo liczysz koszt krańcowy; optymalizacji poboru mocy (ASPM, hd-idle, D3cold GPU), bo to praca wykonana, a nie koszt, i nie ma jej w minimum; percentyli i maksimów próbek, bo nie zmieniają wyniku; wykresu mocy, bo to dodatek.

**Cytuj:** nic z `literatura.md`. Fakturę albo taryfy URE i cennik OSD podajesz jako źródła z datą dostępu (luka 6).

**Decyzja przed pisaniem:** cena kWh. A) czekasz na fakturę (pytanie 3) i podajesz jedną cenę; B) piszesz z przedziałem 0,96–1,10 zł/kWh i nazywasz go szacunkiem. Wtyczka (pytanie 4): bez watomierza zdanie 6 musi nazwać brak kontroli jako ograniczenie.

**Dowody:** [energia-serwera-ha-godzinowo.csv](../knowledge-base/dane/energia-serwera-ha-godzinowo.csv), [moc-serwera-ha-godzinowo.csv](../knowledge-base/dane/moc-serwera-ha-godzinowo.csv), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (C.1 pomiar, C.3 ceny i opłata mocowa), [08-koszty.md](zrodla/08-koszty.md) (temat 2), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: wtyczki Tuya `TS011F`), commit czerwcowego pomiaru [4367315](https://github.com/ThePhaseless/Interstellar/commit/4367315)

## Część 3: usługi zewnętrzne (~80 słów)

### Akapit 1: magazyn kopii, domena, Oracle (4 zdania, ~80 słów)

**Po co:** czytelnik widzi, które usługi w chmurze homelab opłaca i ile, a które działają w planach darmowych. To strona kosztów homelabu, nie koszyk subskrypcji.

**Treść do przekazania:**
- Hetzner Storage Box BX11, 1 TB: cel kopii BorgBackup, zasób `hcloud_storage_box.backups` w Terraformie, od 2026-02-24 (commit `2b33dec`). Cena 3,20 EUR/mies. netto, w cenie 10 migawek (cennik Hetznera, dostęp 2026-12-08). Rocznie [wniosek]: 38,40 EUR netto; z VAT 23% 47,23 EUR = 209,63 zł. Czy Hetzner nalicza polski VAT i czy była opłata jednorazowa „Setup” (strona nie podaje kwoty): [autor uzupełnia: z faktury Hetznera].
- Domena `nerine.dev`: strefa w Cloudflare założona poza Terraformem (Terraform tylko ją odczytuje). Rejestrator i cena: [autor uzupełnia]. Jeśli Cloudflare Registrar: odnowienie .dev 12,20 USD/rok = 49,91 zł [wniosek], ale ta cena jest z agregatora (costgoat.com, dostęp 2026-12-08), nie z faktury.
- Oracle Cloud: VM `compute` typu `VM.Standard.A1.Flex`, 4 OCPU i 24 GB, dysk 150 GB, plus bucket `tf-state` na stan Terraform. Always Free według dokumentacji Oracle (dostęp 2026-12-08): 1500 OCPU-godzin i 9000 GB-godzin miesięcznie, „equivalent to 2 OCPUs and 12 GB of memory”; konto płatne: opłata tylko za nadwyżkę ponad limit. VM wobec limitu: 2 × [wniosek]. Budżet `free-tier-guard`: kwota 1, okres `MONTHLY` (waluta konta nieznana), alert typu `ACTUAL` po przekroczeniu 1, opis „Steady state is 0”. Tryb konta (Free Tier czy Pay As You Go) i kwoty z faktur: [autor uzupełnia: z konsoli OCI]. 0 zł tylko przy zerowych fakturach.
- Usługi w planach darmowych (ceny i limity z dostępem 2026-11-27): Cloudflare DNS (autorytatywny DNS w każdym planie), Bitwarden Secrets Manager Free (3 projekty, 3 konta maszynowe; w repo 2 projekty i 2 konta), Tailscale Personal (do 6 użytkowników, 50 zasobów otagowanych, tylko niekomercyjnie), GitHub Actions (bez limitu minut dla repo publicznego); Google OAuth, webhooki Discorda, Let's Encrypt bez opłat [wniosek]. Plany kont: [autor uzupełnia: potwierdź, że to plany darmowe].

**Rozkład na zdania:**
1. Magazyn kopii: co to jest, plan, kwota roczna brutto, od kiedy działa.
2. Domena: kwota roczna albo wyłączenie z kosztu, z rodzajem źródła ceny (faktura czy agregator).
3. Oracle: 0 zł z warunkiem albo kwota z faktur, z powodem niepewności (VM większa niż darmowy limit).
4. Pozostałe usługi w planach darmowych: wyliczenie nazw.

**Nie pisz:** ceny netto obok brutto, bo konwencja z części 1 to brutto; ceny .dev z agregatora tak, jakby była z faktury; „Oracle = 0 zł” bez faktury; daty „od 2026-06-15” dla limitu Oracle, bo strony Oracle jej nie podają (niepotwierdzona); alternatyw cenowych (BX21 5 TB 10,90 EUR, S3 Glacier Deep Archive), bo to porównanie technologii, nie koszt; kosztów dawnych VPS-ów (`oracle-proxy` do 2026-08-20, `argon` z 2025), bo nieznane i to historia; tych usług w koszyku subskrypcji, bo zostały w chmurze po stronie homelabu.

**Cytuj:** nic z `literatura.md`. Cennik Hetznera, dokumentację Always Free Oracle i cennik rejestratora podajesz jako źródła z datą dostępu (luka 6).

**Decyzja przed pisaniem:** domena w koszcie czy poza (pytanie 5): A) w `K_u'` z ceną z faktury; B) poza, z jednym słowem, że domena to koszt niezależny od repatriacji. Oracle: kwota z faktur albo 0 zł z warunkiem.

**Dowody:** [hetzner.tf](../../../Terraform/hetzner.tf), [variables.tf](../../../Terraform/variables.tf) (`hetzner_storagebox_type = "bx11"`, `cluster_domain`), [oracle.tf](../../../Terraform/oracle.tf) (VM, `free-tier-guard`), [backend.tf](../../../Terraform/backend.tf) i [bitwarden.tf](../../../Terraform/bitwarden.tf) (bucket `tf-state` na stan), [cloudflare.tf](../../../Terraform/cloudflare.tf) (`data "cloudflare_zone"`), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (C.2), [08-koszty.md](zrodla/08-koszty.md) (temat 3), commity [2b33dec](https://github.com/ThePhaseless/Interstellar/commit/2b33dec) (Storage Box, 2026-02-24) i [7158f21](https://github.com/ThePhaseless/Interstellar/commit/7158f21) (VM 4 OCPU / 24 GB, 2026-08-20)

## Część 4: koszyk subskrypcji (~120 słów + tabela)

### Akapit 1: usługi homelabu i odpowiedniki z ceną (6 zdań, ~120 słów)

**Po co:** czytelnik dostaje drugą stronę porównania: ile kosztowałby ten sam efekt w chmurze. Akapit uzasadnia wybór koszyka i planów, żeby nie wyglądało, że koszyk dobrano pod wynik.

**Treść do przekazania:**
- Koszyk A (decyzja autora 2026-12-11): dzisiejsze mocne odpowiedniki usług, które przejął homelab, niezależnie od tego, czy autor je kupował. Zgodność z brzmieniem kryterium („subskrypcje o podobnym efekcie”). Odrzucony wariant: koszyk abonamentów faktycznie zastąpionych; wymagałby listy abonamentów i dat rezygnacji od autora [wniosek].
- Ceny brutto z dostępem 2026-12-11, kurs NBP z 2026-12-08.
- Immich (zdjęcia, od 2026-02-01) i copyparty (pliki, od 2026-02-01) → jedna subskrypcja Google AI Plus 2 TB (Google One; jedno miejsce na zdjęcia i dysk): 46,99 zł/mies. albo 469,99 zł/rok. Źródło ceny w PLN: artykuł Telepolis z 2026-06-09; oficjalna strona Google One 2026-11-27: tylko EUR (9,99 EUR/mies.), bo pokazuje cennik kraju, z którego wchodzisz. [autor uzupełnia: odczyt ceny na stronie Google One z polskiego IP, z datą].
- Wybór planu: zajęte [pomiar, 2026-12-11]: 49,66 GB zdjęć (15 536 plików) i 2,1 GB plików → mieści się w planie 400 GB (239,99 zł/rok); 2 TB: wybór autora z zapasem na wzrost, do nazwania w tekście.
- AdGuard Home (filtr DNS z blokowaniem reklam) → NextDNS Pro: 19,90 EUR/rok = 88,32 zł. Darmowy NextDNS: 300 000 zapytań/mies. (potem rozwiązywanie nazw bez blokowania); homelab: ok. 950 tys. zapytań/mies. [pomiar, 2026-12-11] → darmowy plan za mały.
- Pelican (od 2026-12-01; pierwszy serwer Valheim z 8 GB RAM od 2026-12-02, commit `d361923`) → G-Portal, serwer Valheim, 10 slotów, lokalizacja Central Europe: 69,87 EUR za 180 dni → × 365/180 = 141,68 EUR/rok = 628,81 zł. Strona G-Portal nie podaje RAM ani VAT.
- `K_sub` = 469,99 + 88,32 + 628,81 = 1187,12 zł/rok (ok. 98,93 zł/mies.); próg kryterium 2 × `K_sub` = 2374,24 zł/rok [wniosek].
- Wariant szerszy, poza `K_sub`, odpowiedniki o efekcie częściowym: Jellyfin → Netflix Standardowy 55 zł/mies. = 660 zł/rok (cena z artykułu, nie z Netfliksa; VOD nie daje własnej biblioteki, a nowości są tylko w VOD [wniosek]); Home Assistant z dostępem przez Tailscale → Home Assistant Link (dawniej Home Assistant Cloud, Nabu Casa): 75 EUR/rok bez VAT (nabucasa.com, dostęp 2026-11-27) × 1,23 × 4,4382 = 409,42 zł/rok [wniosek] (przy płatności miesięcznej 7,50 EUR: ok. 491 zł/rok); exit node Tailscale na `carbon` → Mullvad 5 EUR/mies. = 266,29 zł/rok. Razem 1335,71 zł/rok.
- Poza koszykiem: Pagewire (drukarka, nie ma odpowiednika w chmurze) i usługi, które zostały w chmurze (logowanie kontem Google, hostowana poczta, Cloudflare DNS, Hetzner, Tailscale, Bitwarden, GitHub, Oracle, webhooki Discorda); to koszty po stronie homelabu (część 3).

**Rozkład na zdania:**
1. Który koszyk i dlaczego: dzisiejsze odpowiedniki, zgodne z brzmieniem kryterium, decyzja autora.
2. Zdjęcia i pliki → jedna subskrypcja: nazwa, plan, cena roczna.
3. Dlaczego ten plan: zajętość danych w liczbach wobec mniejszego planu, zapas jako świadomy wybór.
4. Filtr DNS → NextDNS Pro z ceną i powodem, dla którego darmowy plan nie wystarcza (liczba zapytań wobec limitu).
5. Serwer gry → G-Portal: cena przeliczona na rok, zastrzeżenie o braku RAM i VAT na stronie.
6. Suma `K_sub` rocznie (i miesięcznie) z odesłaniem do tabeli 1 oraz wariant szerszy poza tabelą: trzy nazwy, ich suma, „efekt częściowy”.

**Nie pisz:** tej samej subskrypcji dwa razy (Google One 2 TB to i zdjęcia, i dysk); cen z artykułów jako cen oficjalnych; wariantu szerszego w sumie `K_sub`, bo decyzja autora daje mu jedno zdanie; Plex Pass ani Emby Premiere, bo to licencje na własny serwer, nie odpowiednik efektu; innych odpowiedników (iCloud+, Dropbox, Ente, Disney+, HBO Max), bo koszyk jest już wybrany; usług, które zostały w chmurze, bo to część 3; par usługa ↔ odpowiednik jako faktu, bo dobór odpowiednika to [wniosek] i tak go opisujesz.

**Cytuj:** nic z `literatura.md`. Cenniki (Google One albo artykuł Telepolis, NextDNS, G-Portal, Netflix, Nabu Casa, Mullvad) i kurs NBP podajesz jako źródła z datą dostępu (luka 6).

**Dowody:** [README.md](README.md) (§0, decyzja 9), [05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) (4.1 pary usługa ↔ zamiennik, 4.2 co zostało w chmurze, 3 ceny: limit NextDNS, Nabu Casa 75 EUR/rok), [komponenty-aplikacje.md](../knowledge-base/komponenty-aplikacje.md) (NextDNS, Valheim 8 GB), commit [d361923](https://github.com/ThePhaseless/Interstellar/commit/d361923) (Valheim 8 GB RAM, 2026-12-02), cenniki [Telepolis, Google AI Plus](https://www.telepolis.pl/tech/aplikacje/google-ai-plus-nowa-cena-400-gb-danych), [one.google.com](https://one.google.com/about/plans?hl=pl&gl=PL), [nextdns.io/pricing](https://nextdns.io/pricing), [g-portal.com, Valheim](https://www.g-portal.com/pl/serwery-gier/hosting-serwerow-valheim), [nabucasa.com/pricing](https://www.nabucasa.com/pricing/), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (C.5 ceny referencyjne), [08-koszty.md](zrodla/08-koszty.md) (temat 6), aplikacje [immich](../../../Kubernetes/apps/immich/kustomization.yaml), [copyparty](../../../Kubernetes/apps/copyparty/kustomization.yaml), [adguard](../../../Kubernetes/apps/adguard/kustomization.yaml), [pelican-panel](../../../Kubernetes/apps/pelican-panel/kustomization.yaml), commity [6757719](https://github.com/ThePhaseless/Interstellar/commit/6757719) (Immich i copyparty, 2026-02-01), [4c6442c](https://github.com/ThePhaseless/Interstellar/commit/4c6442c) (Pelican, 2026-12-01), [92d4b125](https://github.com/ThePhaseless/Interstellar/commit/92d4b125) (zapis koszyka A z cenami i zajętością, 2026-12-11; pliku z pomiarem zajętości i liczby zapytań nie ma)

## Część 5: sprawdzenie kryterium (~120 słów + tabela)

### Akapit 1: zestawienie i odpowiedź tak / nie (6 zdań, ~120 słów)

**Po co:** tu pada odpowiedź na wymaganie N5: liczba `r` i tak albo nie, z warunkami. Czytelnik ma też zobaczyć, który składnik decyduje o wyniku, bo `podsumowanie.md` ocenia cel tylko na tej podstawie.

**Treść do przekazania:**
- Bez czasu i amortyzacji: `K_utrz = K_e + K_k` = 960,5 + 209,63 = 1170,1 zł/rok [wniosek]; cena prądu 0,9627 zł/kWh (E.ON, Stoen, G11).
- `r` = 1170,1 / 1187,12 ≈ 0,99 → `r ≤ 2`, kryterium zachodzi; zapas do progu 2374,24 zł: ok. 1204 zł/rok [wniosek]. Z domeną za 49,91 zł: 1220,0 zł/rok, `r` ≈ 1,03, kryterium zachodzi.
- Który składnik decyduje bez czasu: energia, ok. 82% `K_utrz` [wniosek].
- Najmniejszy koszyk, przy którym kryterium zachodzi (połowa `K_utrz`): ok. 590,7–653,3 zł/rok, ok. 49–54 zł/mies. [wniosek].
- Czas jako budżet godzin: `h_max = (2 × K_sub − K_e − K_k) / s`. Przy `s` = 31,40 zł/h: (2374,24 − 1170,1) / 31,40 ≈ 38 h/rok [wniosek].
- Szacunek czasu z gita (sesje commitów ludzi w 12 miesiącach 2025-12-08 → 2026-12-08, 30 min na sesję): ok. 242 h (przerwa w sesji ≤ 1 h) do ok. 285 h (≤ 2 h). Ograniczenia (nie pomiar czasu): budowa nowych funkcji w środku (Cilium, Pelican), brak pracy bez commita, część commitów od agentów AI [wniosek]. Proxy utrzymania: miesiąc bez nowych funkcji (2026-10): ok. 11,0 h sesji.
- Z czasem wycenionym tym szacunkiem (31,40 zł/h): `K_utrz` ok. 8,8–10,3 tys. zł/rok, `r` ≈ 7,4–8,6, kryterium nie zachodzi; koszyk potrzebny do `r ≤ 2`: ok. 4,4–5,2 tys. zł/rok, ok. 365–430 zł/mies. [wniosek]. Czynnik rozstrzygający: decyzja o czasie, nie moc ani cena prądu [wniosek].
- Cena kWh ustalona 2026-12-12 z taryf E.ON i Stoen (faktury w poczcie autora nie ma; [cena-pradu-eon-2026.md](../knowledge-base/dane/cena-pradu-eon-2026.md)). Zostaje decyzja o czasie autora: [autor uzupełnia: przelicz `h_max` przy `K_utrz` = 1170,1 zł/rok].

**Rozkład na zdania:**
1. Koszt utrzymania rocznie (bez czasu albo z czasem, według decyzji z części 1) i z czego się składa.
2. Koszyk `K_sub` i próg 2 × `K_sub`.
3. Wartość `r` i odpowiedź tak albo nie dla tego wariantu.
4. Który składnik decyduje (udział energii) i jak mało zmienia wynik rozrzut ceny prądu.
5. Budżet godzin `h_max` przy podanej stawce ze źródłem (albo, przy czasie w kwocie, `r` z czasem).
6. Zestawienie `h_max` z szacunkiem godzin i jego ograniczeniami, odpowiedź warunkowa: od czego zależy, czy kryterium zachodzi.

**Nie pisz:** wyniku bez faktury jako ostatecznego; „opłaca się” albo „taniej niż chmura” bez wartości `r`; sesji commitów jako zmierzonego czasu pracy; porównania jakości (dostępność, prywatność), bo to `weryfikacja.md`; oceny celu, bo to `podsumowanie.md`; uzasadnienia mnożnika 2, bo ten rozdział tylko liczy (README §2); tabeli wrażliwości 3 × 2 i wykresu `r` od godzin, bo to dodatek.

**Cytuj:** nic. Stawkę minimalną podajesz z rozporządzeniem jako źródłem, jeśli jej używasz.

**Decyzja przed pisaniem:** czas (pytanie 2). A) czas w kwocie: zdania 1 i 3 dają `r` z czasem; B) czas osobno: zdania 1 i 3 dają `r` bez czasu, zdania 5 i 6 budżet godzin. Stawka 31,40 zł/h to tylko przykład; wybierasz stawkę ze źródłem albo 0 zł/h z czasem w godzinach.

**Dowody:** [08-koszty.md](zrodla/08-koszty.md) (temat 1 pkt 3 wzór `h_max`, temat 5 sesje z gita i stawka minimalna, temat 7 stan pośredni), [os-czasu.md](../knowledge-base/os-czasu.md) („Wykres aktywności”), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (C.4 metoda)

## Pytania do autora

1. Odpowiedziane 2026-12-11: koszyk A, czyli dzisiejsze mocne odpowiedniki (Google AI Plus 2 TB, NextDNS Pro, G-Portal Valheim), 1187,12 zł/rok, próg 2374,24 zł; słabe odpowiedniki tylko jednym zdaniem (część 4).
2. Czas: rozstrzygnięte 2026-12-12 [autor]: osobno, czyli wynik bez czasu (`K_utrz` = 1170,1 zł/rok, r ≈ 0,99) plus próg godzin `h_max` ≈ 38 h/rok przy stawce minimalnej 31,40 zł/h. Amortyzacja: otwarte (w kwocie czy osobno).
3. Co mówi faktura za prąd: sprzedawca, OSD, taryfa (G11, G12, G12w), cena brutto kWh ze wszystkimi opłatami zmiennymi, roczne zużycie gospodarstwa (do progu opłaty mocowej)?
4. Co poza serwerem wisi na wtyczce `gabinet_serwer` (router, switch, UPS)? Czy sprawdzisz ją przez 24 h watomierzem gniazdkowym?
5. Rejestrator i roczna cena `nerine.dev`: czy domena wchodzi do kosztu? Czy faktura Hetznera ma polski VAT i opłatę jednorazową? Konto OCI: Free Tier czy Pay As You Go, czy faktury są zerowe i czy budżet `free-tier-guard` kiedyś alarmował?
6. Cena koszyka do potwierdzenia przed pisaniem: Google AI Plus 2 TB na stronie Google One z polskiego IP (dziś 469,99 zł/rok tylko z artykułu Telepolis). Nazwa w wariancie szerszym rozstrzygnięta 2026-12-12: nabucasa.com/pricing podaje „Home Assistant Link (formerly Home Assistant Cloud)”, więc „Home Assistant Link”.

## Rysunki i tabele

- Tabela 1 (część 4), koszyk A. Kolumny: usługa w homelabie | odpowiednik w chmurze | plan | cena brutto [zł/rok] | źródło ceny i data dostępu | podobny efekt (tak / częściowo). Wiersze:
  - Immich + copyparty | Google AI Plus (Google One) | 2 TB, płatność roczna | 469,99 | artykuł Telepolis 2026-06-09, do zastąpienia odczytem ze strony Google One | tak;
  - AdGuard Home | NextDNS | Pro, rocznie 19,90 EUR | 88,32 | nextdns.io, 2026-12-11 | tak;
  - Pelican (Valheim) | G-Portal | Valheim, 10 slotów, Central Europe, 69,87 EUR/180 dni | 628,81 | g-portal.com, 2026-12-11 | tak;
  - wiersz sumy: `K_sub` 1187,12 zł/rok; pod tabelą kurs NBP (EUR 4,4382 zł, 2026-12-08). Wariantu szerszego w tabeli nie ma.
- Tabela 2 (część 5), zestawienie. Kolumny: składnik | kwota roczna brutto [zł] | źródło. Wiersze:
  - energia `K_e` | 960,5 | pomiar HA 2026-11-07 → 2026-12-08 (gniazdko serwera) i taryfy E.ON i Stoen 2026;
  - magazyn kopii `K_k` | 209,63 | cennik Hetznera 2026-12-08, po fakturze kwota z faktury;
  - domena | 49,91 albo poza kosztem | rejestrator (pytanie 5);
  - Oracle | 0 albo kwota z faktur | konsola OCI (pytanie 5);
  - czas `K_t` | `h_rok` × `s` albo „osobno, w godzinach” | decyzja (pytanie 2);
  - `K_utrz` | 1170,1 bez czasu, domeny i Oracle | suma;
  - `K_sub` | 1187,12 | tabela 1; 2 × `K_sub` | 2374,24;
  - `r` | ok. 1,00–1,10 bez czasu | wynik.
- Rysunków w minimum nie ma. Wykres mocy godzinowej z okna 31 dni (dane z pliku CSV mocy) tylko jako dodatek, jeśli zostanie czas.
