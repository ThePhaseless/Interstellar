# Ściąga: Wnioski (element 13 w [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2])

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [podsumowanie.md](../podsumowanie.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): odpowiedź na problem i cel; który element celu jest spełniony i na podstawie którego wyniku; ograniczenia; dalsze prace; zalecenia praktyczne.
- Granice z innymi częściami ([plan/README.md](../README.md) §2, „Granice części”):
  - wnioski nie wnoszą nowych faktów. Każdy fakt z tej ściągi musi najpierw stać w części, którą wskazuje kolumna „gdzie opisany”; tutaj idzie tylko odesłanie i ocena;
  - wyniki i ich interpretacja jednego testu: [plan/07](07-weryfikacja.md) i [plan/08](08-koszty.md); tu tylko zestawienie z celem;
  - cel, cechy i kryterium kosztu: [plan/02](02-cel-i-zakres.md) „Ustalenia autora”; wymagania F1–F9 i N1–N10: [plan/04](04-zalozenia-wymagania-technologie.md) tematy 2–3;
  - ograniczenia architektury (jeden host, korzenie zaufania): opisane w [plan/05](05-projekt.md); tu ich skutek dla celu.
- Wymagania:
  - [Z100] §7 ust. 1 pkt 1 lit. f: wnioski to osobny element pracy inżynierskiej [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2];
  - [Z100] §1 ust. 2 pkt 2 lit. d: praca inżynierska „prowadzi do przedstawienia konkretnych rozwiązań, sformułowania zaleceń, ewentualnych wskazówek do wykorzystania praktycznego” (tekst zarządzenia sprawdzony 2026-12-08);
  - [DOD]: wnioski odnoszą się wprost do celu; elementów się nie powtarza [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3];
  - [U1], [U2]: stopień realizacji celu, ograniczenia, dalsze prace, krytyczna ocena; [U12]: wynik z interpretacją, nie sama liczba [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4].
- Objętość: patrz [plan/README.md](../README.md) §2. Plik w pracy: [`chapters/podsumowanie.md`](../../chapters/podsumowanie.md).
- Kiedy pisać: po [plan/07](07-weryfikacja.md) i [plan/08](08-koszty.md), przed wstępem i streszczeniem ([plan/README.md](../README.md) §3, krok 9).
- Oznaczenia jak w KB: [plik], [commit] sprawdzone w repo; [wniosek] to rozumowanie, nie motyw autora; [nieznane] to coś, czego repo nie mówi.

Ta ściąga nie zawiera wniosków, oceny ani odpowiedzi na problem. Kolumny „wynik” i „spełnione?” wypełnia autor po pomiarach.

## Temat 1 — hasła: cel, cechy, kryterium, pomiar, wynik

Cel w słowach autora (notatka robocza z [plan/02](02-cel-i-zakres.md), nie tekst pracy): „zrobić na własnych zasobach odtworzenie jakości i zaufania chmury kosztem utrzymania (czyli prąd, czas, remote storage na backupy) jak najbliższy odpowiednikom”. Wiersze tabeli idą w kolejności ważności cech ustalonej przez autora 2026-12-08: prywatność, odtwarzalność, dostępność, trwałość danych, bezpieczeństwo dostępu, potem kryterium kosztu i oba człony tytułu [plan/02](02-cel-i-zakres.md) „Ustalenia autora”.

Mapa (numery pomiarów z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6]; ID wymagań według kolumny „Z cechy” w [plan/04](04-zalozenia-wymagania-technologie.md) tematy 2–3, stan 2026-12-08; te same ID w [plan/07](07-weryfikacja.md) temat 0):

| # | Element celu | Wymaganie | Pomiar §6 i gdzie opisany | Wynik | Spełnione? | Ograniczenia pomiaru (punkty niżej) |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | prywatność | N1 (też N2, F1) | brak w §6; nowy test: inwentarz i pomiar ruchu, [plan/07](07-weryfikacja.md) temat 1 | | | punkt 1 |
| C2 | odtwarzalność | F5, F6, N3, N4, N10 | 1 odbudowa z gita, 4 dryf; [plan/07](07-weryfikacja.md) tematy 2–3 | | | punkt 2 |
| C3 | dostępność | N7, F9 | 8 dostępność z Grafany; [plan/07](07-weryfikacja.md) temat 6 | | | punkt 3 |
| C4 | trwałość danych | F7, F8, N5, N6 | 2 odtworzenie z Borga, 3 RPO; [plan/07](07-weryfikacja.md) tematy 4–5 | | | punkt 4 |
| C5 | bezpieczeństwo dostępu | F2–F4, N8 (też N2) | 7 skan portów, żądania bez sesji, NetworkPolicy; [plan/07](07-weryfikacja.md) temat 7 | | | punkt 5 |
| C6 | koszt ≤ 2 × suma subskrypcji o podobnym efekcie | N9 (też F1) | 5 pobór mocy, 6 tabele kosztów; [plan/08](08-koszty.md) temat 7 | | | punkt 6 |
| C7 | człon tytułu: IaC | F5, F6 | 1, 4; [plan/07](07-weryfikacja.md) tematy 2–3 | | | punkt 7 |
| C8 | człon tytułu: częściowa repatriacja | F1 | 6 oraz tabele repatriacji; [plan/08](08-koszty.md) | | | punkt 8 |

Punkty do napisania:

1. C1 prywatność. W §6 pomiaru nie ma; [plan/07](07-weryfikacja.md) temat 1 dodaje nowy test: inwentarz przepływu danych („kto poza autorem czyta jawnie, kto widzi tylko szyfrogram lub metadane”) i pomiar ruchu wychodzącego. Autor uznał prywatność 2026-12-08 za wymaganie, najważniejsze ([plan/04](04-zalozenia-wymagania-technologie.md) N1), ale kryterium akceptacji to nadal [od autora] ([plan/07](07-weryfikacja.md) temat 1 punkt 6). Z czym porównać prywatność w chmurze, [plan/02](02-cel-i-zakres.md) też zostawia otwarte.

   Fakty z KB, które wynik musi uwzględnić (ich miejsce to inwentarz w części 07):
   - do domu przeniesiono media, zdjęcia, pliki, DNS i automatykę; w chmurze zostało to, co musi przeżyć awarię domu (stan Terraformu, sekrety, kopie, repo), oraz to, co wymaga reputacji i adresu, których łącze domowe nie ma (poczta, publiczny DNS) [wniosek, KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2];
   - konto Google to jedyna metoda logowania do Authentika: „Google-only authentication flow” [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2, commit `2b33dec`];
   - kopie u Hetznera są w repozytorium Borg w trybie `repokey`, a do odczytu wystarcza passphrase [wniosek, KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.3];
   - serwer koordynacji Tailscale to SaaS [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2];
   - rekordy Cloudflare mają `proxied = false`, więc ruch HTTP nie przechodzi przez Cloudflare [plik [`CLAUDE.md`](../../../../CLAUDE.md), gotcha „There is no split-horizon DNS”].

   Czy telefony robią kopię zdjęć także do Google albo Apple: [nieznane], pytanie w „Od ciebie”.
2. C2 odtwarzalność. Wynik dają pomiary 1 i 4, czyli czasy faz, RTO, kroki ręczne, interwencje, kod wyjścia `terraform plan` i stan ArgoCD [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8, tabela mierzonych wielkości]. Ograniczenia, które wiadomo już dziś:
   - warstwy odtwarzane ręcznie: instalacja Proxmoxa, pule ZFS, mapowania PCI i USB, VM Home Assistanta, router; w klastrze ręcznie tylko krok E (`Terraform/apps` przez port-forwardy), a Cilium i Argo CD wgrywa ten sam `terraform apply`, który tworzy VM [plik [`SETUP.md`](../../../../SETUP.md)], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2];
   - rekomendacja KB: S1 i S2 naprawdę, S3 na zapasowych dyskach albo opisowo, S4 tylko analitycznie [wniosek, KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8]; jeśli tak zostanie, utrata hosta i domu nie ma wyniku pomiaru;
   - przed testem z pracy repo nie ma runbooka DR ani zmierzonej odbudowy [wniosek, KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.7];
   - `SETUP.md` nie ma procedury odtworzenia aplikacji ani bazy z Borga: błędne polecenia (`sonarr-0` przy Deploymencie, `immich-postgres-0`, którego nie ma, zrzut niekopiowany do poda) usunął PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)), który też zastąpił `bws secret get` z kluczem zamiast ID funkcją `bws_get`, a procedury sprawdzonej próbą jeszcze nie napisano; test układa ją sam [plan/07](07-weryfikacja.md) temat 4, [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5];
   - wartości docelowej RTO i liczby kroków ręcznych w KB brak; to [plan/04](04-zalozenia-wymagania-technologie.md) N3 i N4.
3. C3 dostępność. Metoda to Grafana/Mimir, wybrana przez autora 2026-12-08 zamiast sondy spoza klastra; pomiar nie jest już opcjonalny [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8]. Ograniczenia, które ten sam punkt wymienia:
   - Mimir działa w mierzonym klastrze, więc przy awarii klastra nie ma próbek; luki trzeba liczyć jako niedostępność albo opisać osobno;
   - metryki Traefika nie widzą awarii przed Traefikiem (łącze, router, DNS);
   - retencja Mimira to 90 dni (`compactor_blocks_retention_period: 90d`), więc dane trzeba wyeksportować przed oddaniem;
   - okna testów odbudowy trzeba wyłączyć z wyniku.

   Dalsze fakty:
   - router restartuje się w każdy poniedziałek o 03:00 [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.3];
   - SLO nie ustalono ([plan/04](04-zalozenia-wymagania-technologie.md) N7);
   - metodę, eksport i luki opisuje [plan/07](07-weryfikacja.md) temat 6.
4. C4 trwałość danych. Wynik dają pomiary 2 i 3. Ograniczenia znane dziś:
   - ocena „raczej 2-2-1” zamiast 3-2-1; migawki Hetznera leżą w tym samym centrum danych, a repliki Longhorna na tych samych dyskach `rpool`, więc żadne z nich nie jest trzecią kopią [wniosek, KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7 „Ocena względem 3-2-1”];
   - bez kopii poza domem są `/Storage/Media` (BX11 ma 1 TB, pula ok. 10,77 TiB), `clips-sftp-state`, `pagewire-data`, `crowdsec-web-ui-data`, PVC serwerów gier w `pelican-servers`, VM HA, `/etc/pve` i konfiguracja routera [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5];
   - poza bazami Postgres (zrzut logiczny) i AdGuardem (zatrzymywanym na czas kopii) wolumeny są kopiowane na żywo, czyli crash-consistent, w tym SQLite aplikacji *arr i panelu Pelican [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7];
   - RPO „do ~24 h” to [wniosek] z harmonogramu, nie pomiar [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5];
   - docelowe RPO dla klas danych: brak w KB ([plan/04](04-zalozenia-wymagania-technologie.md) N5).
5. C5 bezpieczeństwo dostępu. Autor uważa, że tę cechę „daje już podejście” [plan/02](02-cel-i-zakres.md); weryfikuje ją pomiar 7. Świadome wyjątki, które wynik musi uwzględnić [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.2]:
   - LAN i pody (`192.168.1.0/24`, `10.244.0.0/16`) omijają CrowdSec i WAF przez `clientTrustedIPs`;
   - `auth.nerine.dev` i apeks są bez forward-auth;
   - copyparty udostępnia `/public` anonimowo;
   - Jellyfin i Immich chroni tylko ich własne OIDC;
   - na `games.nerine.dev` trasy z `ClientIP(10.244.0.0/16)` omijają Authentika;
   - od 2026-08-21 nie ma ograniczeń po adresie źródłowym.

   Dalsze fakty:
   - porty gier `25565-25600` omijają Traefika, CrowdSec i Authentika [plan/07](07-weryfikacja.md) temat 7;
   - agent CrowdSec przez 3,5 dnia (2026-12-02 → 12-06) nie czytał logu Traefika [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.6].
6. C6 kryterium kosztu. Autor przyjął 2026-12-08 kryterium „koszt utrzymania nie większy niż dwukrotność sumy subskrypcji dających podobny efekt”. Otwarte zostały skład kosztu (prąd, czas, zdalny magazyn kopii; czy amortyzacja), wycena czasu i uzasadnienie mnożnika 2 [plan/02](02-cel-i-zakres.md). Rachunek, warunek `K_utrz ≤ 2 × K_sub` i wynik opisuje [plan/08](08-koszty.md) (tematy 1, 2, 5, 7). Do wniosków potrzebne są stamtąd:
   - prąd: pomiar z 31 dni już jest; okno 2026-11-07 14:00 → 2026-12-08 13:00 UTC, 744 godziny bez przerw, licznik 84,85 kWh w 745 h, czyli 113,9 W i ok. 998 kWh/rok [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1], [plan/08](08-koszty.md) temat 2; dane godzinowe w [`dane/energia-serwera-ha-godzinowo.csv`](../../knowledge-base/dane/energia-serwera-ha-godzinowo.csv) i [`dane/moc-serwera-ha-godzinowo.csv`](../../knowledge-base/dane/moc-serwera-ha-godzinowo.csv);
   - zastrzeżenia do pomiaru mocy:
     - wtyczki nie porównano z niezależnym watomierzem [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1];
     - nie wiadomo, co jeszcze wisi na wtyczce;
     - w 742 z 744 godzin minimum próbki to 0 W, dlatego [plan/08](08-koszty.md) bierze za wartość główną licznik energii [wniosek];
     - że czerwcowa encja `sensor.serwer_current_consumption` to dzisiejsza `sensor.gniazdko_tapo_current_consumption`, a pomiar listopadowy idzie z innej wtyczki (`sensor.gabinet_serwer_power`), to [wniosek] [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1];
     - HA nie ma danych z okresu 2026-08-17 → 2026-11-07, więc jest jedno okno, listopad–grudzień [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1];
   - czas autora: pomiaru nie ma; [plan/08](08-koszty.md) temat 5 szacuje 242–285 h w 12 miesiącach z sesji commitów i sam zastrzega, że sesje nie są pomiarem i obejmują budowę, nie tylko utrzymanie; według tego tematu wynik kryterium zależy głównie od wyceny czasu [wniosek];
   - zdalny magazyn kopii: Hetzner BX11, 3,20 EUR/mies. netto (cena z 2026-11-27) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.2];
   - subskrypcje „o podobnym efekcie”: kategorie i ceny referencyjne w [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.5]; które autor miał: [nieznane];
   - koszty pominięte, nazwane wprost w metodzie: ryzyko utraty danych, wartość edukacyjna [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.4], [plan/08](08-koszty.md) temat 9.
7. C7 IaC. Rola IaC w celu (środek do odtwarzalności?) jest w [plan/02](02-cel-i-zakres.md) otwarta. Odstępstwa od GitOps, które ograniczają odpowiedź: Terraform w CI w modelu push, także dla Ciliuma i Argo CD, które instaluje i aktualizuje Terraform [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „GitOps”]. CI Terraformu na `main` może paść na blokadzie stanu w OCI i nic go nie ponawia; tak 2026-12-01 nie zastosował się Talos v1.14.7 / Kubernetes 1.37.3 [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.6].
8. C8 częściowa repatriacja. Tabela 4.1 rozdziela „zamiennik działa” (dowód w repo) i „abonament był / zrezygnowano” (pytanie do autora); 4.2 wymienia, co zostało w chmurze i dlaczego [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1, §4.2]. Literatura: tylko 8–9% firm planuje pełną repatriację (IDC, Saroff 2024); dane rynkowe dotyczą firm, nie gospodarstw domowych [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]. Zestawienie z literaturą pisze się w części 03 ([plan/03](03-przeglad-literatury.md)), tu tylko odesłanie.
9. Problem badawczy i hipoteza: [Z100] §1 ust. 2 pkt 2 lit. b wymaga problemu, hipoteza jest dobrowolna; brzmienia problemu jeszcze nie ma [plan/02](02-cel-i-zakres.md). Wnioski odpowiadają na problem tymi samymi słowami co część 02.

Tabele:
- Tab. „element celu → wymaganie → pomiar → wynik → spełnione? → ograniczenie”: szkielet z tabeli wyżej, wartości z części 07 i 08.

Pułapki:
- wiersz bez kryterium albo bez danych (C1, dopóki kryterium N1 jest otwarte; C6, dopóki brak wyceny czasu i koszyka subskrypcji) opisany tak, jakby miał wynik;
- liczba z [wniosek] w KB (RPO ~24 h, „2-2-1”, ok. 4 GiB zapasu RAM) podana jako zmierzona;
- wynik pomiaru mocy podany we wnioskach, zanim pojawi się w części 08.

Checklista:
- [ ] Każdy wiersz C1–C8 ma wynik z części 07 albo 08 albo jawne „nie zmierzono” z powodem.
- [ ] Kryterium liczbowe ustalone przed pomiarem dla C1–C6 ([plan/04](04-zalozenia-wymagania-technologie.md) N1, N3–N5, N7, N9).
- [ ] Odpowiedź na problem badawczy tymi samymi słowami co w części 02.

## Temat 2 — hasła: ograniczenia znane z KB

Każde ograniczenie ma już swoje miejsce w części 05, 07 albo 08; tu idzie jego skutek dla celu. Kolumna „gdzie opisany” to część, w której musi stać fakt.

Punkty do napisania:

1. Jeden host fizyczny (część 05):
   - trzy węzły Talosa, etcd i wszystkie repliki Longhorna leżą na tym samym lustrze NVMe `rpool`, „etcd's WAL and the Longhorn data disks are both zvols on the rpool NVMe mirror” [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.1];
   - repliki chronią przed utratą VM, nie hosta ani dysku; przed utratą hosta chronią tylko odtworzenie z gita i kopie Borg [wniosek, B.1], [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §4 „Ważne zastrzeżenie architektoniczne”];
   - zapas RAM hosta po 2026-12-02 to ok. 4 GiB [wniosek, KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.2].
2. Dostępność mierzona od środka (część 07): Temat 1 punkt 3. Monitoring działa w klastrze, który monitoruje; przy awarii klastra albo CoreDNS alerty Grafany nie wyjdą, a niezależne są tylko smartd i ZED na hoście [wniosek, KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §9 „Ograniczenia napotkane w repo”].
3. Pomiar mocy (część 08): Temat 1 punkt 6, zastrzeżenia do wtyczki i luki w danych HA.
4. Warstwy poza kodem i korzenie zaufania (część 05):
   - ręczne warstwy z B.2: Temat 1 punkt 2;
   - bez `BWS_ACCESS_TOKEN`, konta Bitwarden SM z oboma projektami (w `interstellar` 17 sekretów ręcznych, które od 2026-12-11 Terraform tylko czyta i przy braku albo pustej wartości zatrzymuje plan [plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf)]; dla External Secrets osobne konto maszynowe z samym odczytem obu projektów [plik [`SETUP.md`](../../../../SETUP.md)]), bucketu `tf-state` w OCI z poświadczeniami, passphrase i klucza SSH Borga oraz dostępu administratora do GitHuba, Tailscale, Cloudflare i Hetznera nic się nie odtworzy [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.3];
   - passphrase i klucz SSH Borga są tylko w Bitwardenie i w stanie Terraformu, więc bez nich archiwów nie da się odszyfrować; kopia offline: [nieznane] [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7 „Zależność cykliczna”].
5. Kopie (część 07): Temat 1 punkt 4. Do tego AdGuard ma jedną replikę i na czas `home-backup` (od 04:30) DNS w LAN przestaje odpowiadać, jeśli klienci nie mają zapasowego resolvera [wniosek, KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7].
6. Odstępstwa od GitOps i CI (część 06 albo 07): Temat 1 punkt 7.
7. Zależność od SaaS, który został w chmurze (część 05): Google (logowanie), OCI (stan Terraformu, VPS, poczta wychodząca), Hetzner, Cloudflare DNS, Tailscale, Bitwarden SM, GitHub, Discord [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2].
8. Brak split-horizon (część 05): od 2026-12-02 każdy klient, także w LAN, rozwiązuje `*.nerine.dev` na publiczny adres domowy, a ruch zawraca na routerze. Gdy łącze leży, klienci w LAN nie dojdą do usług po nazwie; Jellyfin traktuje odtwarzacze w domu jak zdalne [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §3.6].
9. Oracle (część 08): VM `compute` ma 4 OCPU / 24 GB, a Always Free od 2026-06-15 [niepotwierdzone: strony Oracle tej daty nie podają] obejmuje 2 OCPU / 12 GB; czy OCI nalicza opłaty: [nieznane] [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.2].
10. Wymagania ustalone po fakcie (część 04): [plan/04](04-zalozenia-wymagania-technologie.md) pyta, czy wymagania istniały przed budową, czy są rekonstrukcją ex post; od odpowiedzi zależy, jak opisać „stopień realizacji”.
11. Diagnozy poprawiane po czasie (część 06):
    - co najmniej cztery wpisy gotcha sprostowano w E5: Orange 80/443, „Funbox”, przypięcie portów Tailscale, rozmiar bufora ZFS [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §8];
    - siedem twierdzeń z E4 zrewidowano później [KB [historia/04](../../knowledge-base/historia/04-przebudowa-gitops.md) §11];
    - przyczyna restartów węzła GPU w czerwcu 2026 do dziś jest sporna: `CLAUDE.md` podaje OOM, raport z dochodzenia stare dane etcd [KB [historia/04](../../knowledge-base/historia/04-przebudowa-gitops.md) §11].
12. Przenośność wyników (część 03): dane rynkowe o repatriacji dotyczą firm, nie gospodarstw domowych [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

Tabele:
- Tab. ograniczeń: ograniczenie, skutek dla którego wiersza C1–C8, część z faktem, świadoma decyzja czy brak (ostatnia kolumna od autora).

Pułapki:
- ograniczenie, którego nie ma w części 05, 07 ani 08, wpisane dopiero tutaj (nowy fakt);
- same zalety, bez krytycznej oceny [U1], [U2];
- obalone twierdzenie z dokumentacji repo podane jako fakt [KB [historia/04](../../knowledge-base/historia/04-przebudowa-gitops.md) §11], [KB [README.md](../../knowledge-base/README.md) „Znane rozbieżności”].

Checklista:
- [ ] Każde ograniczenie ma odesłanie do części, w której stoi fakt.
- [ ] Przy każdym wiadomo, czy to świadoma decyzja, czy brak.

## Temat 3 — hasła: dalsze prace, kandydaci z KB

Zasada: w pracy zostają tylko kandydaci, których potrzebę pokazał wynik z części 07 albo 08. Lista niżej to materiał, nie wybór.

Punkty do napisania:

1. Niezrealizowane punkty planu migracji z 2025-12 [KB [historia/04](../../knowledge-base/historia/04-przebudowa-gitops.md) §10]:
   - Longhorn na targetach iSCSI z zvoli ZFS: dziś Longhorn leży na dyskach VM, a `iscsi-tools` to tylko rozszerzenie Talosa;
   - osobny VLAN 100 (`10.100.0.0/24`): węzły są w LAN `192.168.1.x`, a `git grep vlan` nic nie znajduje;
   - ArgoCD z ApplicationSets: jest jedna `Application` na cały `Kubernetes/`.

   Powód: [nieznane].
2. Sonda dostępności spoza klastra, np. na `compute`: usuwa ograniczenia z Temat 1 punkt 3 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8]; w repo nie ma ani blackbox-exportera, ani Uptime Kuma.
3. Kopie danych, które ich nie mają (lista: Temat 1 punkt 4), i trzecia kopia. Dziś nie istnieją ani migawki ZFS w repo (sanoid, zrepl), ani `RecurringJob` i backup target Longhorna, ani `talosctl etcd snapshot` [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7 „Czego nie ma w kopii”], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5].
4. Jeden spójny runbook DR. `SETUP.md` (stan po PR porządków z 2026-12-11, #820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) nie obejmuje:
   - wariantu „stan w OCI istnieje”; czy przy zachowanym stanie potrzebna jest jeszcze `-var talos_upgrade_gates=false`, zależy od planu [plan/07](07-weryfikacja.md) temat 3;
   - DNS bez AdGuarda;
   - hosta Proxmoxa, routera, HA;
   - procedury odtworzenia aplikacji i baz z Borga (zostały tylko przygotowanie zmiennych, `borg list` i tabela rodzin archiwów);
   - kolejności odtwarzania danych względem `Terraform/apps`;
   - pomiaru czasu.

   Zamknięte 2026-12-11 (ten sam PR): budowa od zera bez `-var talos_upgrade_gates=false` (bramka Longhorna działa tylko przed aktualizacją węzła w miejscu [plik [`Terraform/modules/talos-node/main.tf`](../../../../Terraform/modules/talos-node/main.tf)]); krok A, który z `terraform init -backend=false` nie mógł działać, zastąpiony stanem lokalnym przez `backend_override.tf` i importem `tailscale_acl.main`; sekrety ręczne bez pustych placeholderów; błędne polecenia odtwarzania usunięte bez zastępstwa [plik [`SETUP.md`](../../../../SETUP.md)], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.7].
5. Kolejność „NFS przed VM” (`Before=pve-guests.service`) w playbooku: opisuje ją `CLAUDE.md`, ale [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml) jej nie ustawia [wniosek z `git grep`, KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2].
6. VM Home Assistanta i konfiguracja routera jako kod albo przynajmniej z kopią: dziś obie poza repo [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2].
7. Ponawianie CI Terraformu po blokadzie stanu w OCI: dziś trzeba ręcznie sprawdzić, czy apply przeszedł [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.4, „Ryzyka w trakcie odbudowy”].
8. Zwalnianie nazw w Tailscale przy odbudowie: [`scripts/tailscale-release-hostname.sh`](../../../../scripts/tailscale-release-hostname.sh) nigdy nie usuwa najnowszego rekordu, więc rekord martwego węzła trzeba kasować ręcznie po `id` [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8, „Nazwy w Tailscale”].
9. Ponowny pomiar zawieszenia montowań RWX przy restarcie bez drenażu: ok. 12 min zmierzono jeszcze przy Flannelu i kube-proxy, przed 2026-12-01 [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.4].
10. Migracja z Promtaila, który stracił wsparcie 2026-03-02, do Alloya [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) „Dane i kopie”].
11. Drugi host fizyczny albo test S3 na zapasowym sprzęcie [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8].
12. Pomiar prywatności z [plan/07](07-weryfikacja.md) temat 1, jeśli w pracy go zabraknie albo zostanie bez kryterium.

Pułapki:
- „dalsze prace” jako lista wszystkiego, czego nie zrobiono;
- kandydat bez związku z wynikiem albo z celem.

Checklista:
- [ ] Każda pozycja dalszych prac ma odesłanie do wyniku albo ograniczenia, z którego wynika.

## Temat 4 — hasła: zalecenia, przenośność, ocena krytyczna

Punkty do napisania:

1. Zalecenia praktyczne: [Z100] §1 ust. 2 pkt 2 lit. d oczekuje „sformułowania zaleceń, ewentualnych wskazówek do wykorzystania praktycznego”. Materiał na zalecenia to przyczyny interwencji zapisane w teście odbudowy (licznik „interwencje naprawcze z przyczyną” w [plan/07](07-weryfikacja.md) temat 0 punkt 4, interpretacja w temacie 3) i ograniczenia z Tematu 2.
2. Złożoność w liczbach, do oceny przez autora:
   - trzy węzły control plane na jednym hoście [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.2];
   - dwa rooty Terraformu (`Terraform/` i `Terraform/apps/`, stan w OCI) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2];
   - runbook `SETUP.md` z pięcioma krokami A–E, z których w klastrze ręczny jest tylko E (`Terraform/apps`) [plik [`SETUP.md`](../../../../SETUP.md)], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.4].

   Motyw trzech węzłów: [nieznane].
3. Porównanie z innym homelabem GitOps: jedyny znaleziony przykład to [khuedoan/homelab](https://github.com/khuedoan/homelab); prac dyplomowych ani artykułów o homelabie z IaC nie znaleziono [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]. Porównanie najpierw w części 03 albo 07.

Pułapki:
- streszczenie pracy zamiast oceny;
- wnioski z danych o firmach przeniesione na gospodarstwo domowe.

## Rysunki i tabele do przygotowania

- Tab. „element celu → pomiar → wynik → ocena” (Temat 1).
- Tab. ograniczeń (Temat 2).
- Bez nowych wykresów: wykresy wyników są w części 07 i 08.

## Pułapki (ogólne)

- Wnioski niepowiązane z celem [DOD].
- Nowe fakty lub wyniki, których nie było w części 07 albo 08.
- Inne nazwy cech i problemu niż we wstępie i w części 02.

## Checklista przed oddaniem tej części

- [ ] Każdy element celu (C1–C8) ma ocenę realizacji opartą na wyniku albo jawne „nie zmierzono”.
- [ ] Problem badawczy ma odpowiedź; hipoteza (jeśli jest) rozstrzygnięta.
- [ ] Ograniczenia mają odesłania do części z faktami.
- [ ] Dalsze prace wynikają z wyników.
- [ ] Są zalecenia praktyczne ([Z100] §1 ust. 2 pkt 2 lit. d).
- [ ] Brak faktów, których nie ma wcześniej w pracy.
- [ ] Te same nazwy i ten sam problem co we wstępie i w celu.

## Od ciebie

Tylko pytania, na które odpowiedź znasz ty albo promotor. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md), jeśli pytanie tam jest.

1. Brzmienie problemu badawczego i celu; czy praca ma hipotezę? *Brak w pytania-do-autora.md; otwarte w [plan/02](02-cel-i-zakres.md) „Ustalenia autora”.*
2. Wartości docelowe przed pomiarami: RTO, RPO dla klas danych, dopuszczalna liczba kroków ręcznych, SLO dostępności. *Brak w pytania-do-autora.md; [plan/04](04-zalozenia-wymagania-technologie.md) N3, N4, N5, N7.*
3. Kryterium prywatności: które kategorie danych nie mogą być jawne dla nikogo poza domem i z czym porównasz chmurę? *Brak w pytania-do-autora.md; [plan/07](07-weryfikacja.md) „Od ciebie” pkt 3, [plan/04](04-zalozenia-wymagania-technologie.md) N1.*
4. Kryterium kosztu: co wchodzi do kosztu (czy amortyzacja), jak wyceniasz swój czas i skąd mnożnik 2? *Brak w pytania-do-autora.md; [plan/02](02-cel-i-zakres.md), to samo w „Od ciebie” w [plan/08](08-koszty.md).*
5. Które płatne usługi miałeś, ile kosztowały i kiedy z nich zrezygnowałeś? *Sekcja „Najpierw”.*
6. Co jeszcze jest podłączone do wtyczki serwera (`sensor.gabinet_serwer_power`) i czy porównasz ją z watomierzem? *Sekcja „Najpierw” (pytanie o eksport z HA, częściowo nieaktualne: eksport jest już w KB C.1) i „Sprzęt i koszty” (watomierz); to samo w „Od ciebie” w [plan/08](08-koszty.md).*
7. Czy telefony domowników robią kopię zdjęć tylko do Immicha, czy też do Google albo iCloud? *Sekcja „Aplikacje i repatriacja”.*
8. Czy dopuszczasz, że przy awarii klastra alerty nie wyjdą? *Sekcja „Dane i kopie”.*
9. Które dane są celowo bez kopii i czy masz kopię offline korzeni zaufania (`BWS_ACCESS_TOKEN`, passphrase Borga)? *Sekcje „Dane i kopie” i „Najpierw”.*
10. Dlaczego nie zrealizowano iSCSI, VLAN-u i ApplicationSets z planu migracji? *Sekcja „Platforma”.*
11. Dlaczego trzy węzły control plane na jednym hoście? *Sekcja „Platforma”.*
12. Czy rezygnacja ze split-horizon kosztuje coś w praktyce? *Sekcja „Sieć i dostęp”.*
13. Czy planujesz migrację z Promtaila do Alloya? *Sekcja „Dane i kopie”.*
14. Co zrobiłbyś inaczej, zaczynając od zera, i dla kogo wynik jest przenośny (inny homelab, mała firma)? *Brak w pytania-do-autora.md.*
15. Które ograniczenia to świadoma decyzja (koszt, jeden serwer), a które brak do usunięcia? *Brak w pytania-do-autora.md.*
