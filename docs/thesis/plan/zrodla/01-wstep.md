# Ściąga: Wstęp (element 8 w [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2)

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [wstep.md](../wstep.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): kontekst (chmura, abonamenty, repatriacja jako trend); motywacja autora i historia sprzed repo; okresy E1–E5 jako tło; skąd wziął się problem; cel w skrócie z odesłaniem do części 02; układ pracy; opis użycia GSI (wymóg formalny).
- Granice z innymi częściami (tu tylko odesłanie, bez powtarzania):
  - problem badawczy, cel, cechy „jakości i zaufania chmury”, kryterium kosztu, zakres i wyłączenia: [plan/02](02-cel-i-zakres.md);
  - definicje (repatriacja, IaC, GitOps, 3-2-1, RTO/RPO, zero trust, TCO) i podobne rozwiązania: [plan/03](03-przeglad-literatury.md); tu tylko 2–4 cytaty, które pokazują trend;
  - wybór technologii i alternatywy: [plan/04](04-zalozenia-wymagania-technologie.md);
  - dzisiejsza architektura, dzisiejszy sprzęt `carbon`, tabela „co w domu, co w chmurze”: [plan/05](05-projekt.md);
  - co każdy okres poprawił technicznie (słabość → zmiana → commit), tabela porównawcza okresów, plan a realizacja przebudowy: [plan/06](06-implementacja.md) temat 4;
  - incydenty i diagnozy (w tym utrata danych po odtworzeniu app-of-apps w 2026): [plan/06](06-implementacja.md) temat 5;
  - wkład własny i ślady agentów AI w repo: [plan/06](06-implementacja.md) temat 6;
  - abonamenty w liczbach, ceny, energia: [plan/08](08-koszty.md).
- Wymagania:
  - [Z100] §7 ust. 1 pkt 1: „wstęp z elementami przeglądu literatury”; czy przegląd jest we wstępie, czy osobno (wzór [WII], [DOD]), ustala promotor [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2, §8 pkt 1];
  - [DOD]: praca rozwiązuje problem postawiony we wstępie; elementów się nie powtarza [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3];
  - [PO9] §5: opis pomocy GSI przy planie pracy, wnioskowaniu lub analizie idzie do wstępu [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §7];
  - wzór [WII]: wstęp zaczyna się na stronie nieparzystej; `main.tex` nie wywołuje dziś `\startchapterfromoddpage` [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2 poz. 8, §9];
  - typowa zawartość według innych uczelni: tło i motywacja, wkład własny, krótki układ pracy; [U17]: 1–3 strony [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4].
- Objętość: patrz [plan/README.md](../README.md) §2.
- Co pokazuje 8 przykładowych prac [[examples/README.md](../../examples/README.md), „Porównanie elementów Wstępu”]:
  - długość od ok. 240 do ok. 1190 słów, od 1 do 6 stron;
  - 6 z 8 zaczyna od szerokiego kontekstu (trend, historia, rynek) i zawęża do problemu; PK zaczyna od celu, PJATK od motywacji autorów;
  - motywacja osobista: VUT (koniec 1.1), PJATK (doświadczenia zawodowe autorów);
  - cel jawny w 7 z 8, w różnych miejscach (PK w pierwszym zdaniu, PUT, UZ i PW w środku, WSIiU w ostatniej sekcji); tutaj cel ma osobną część 02, więc we wstępie tylko w skrócie (temat 4);
  - układ pracy jako osobny fragment w 4 z 8, zwykle na końcu; w VUT zajmuje prawie połowę wstępu;
  - dane liczbowe ze źródłami w otwarciu: PUT, UZ, UWr.
- Stan repo, na którym sprawdzono fakty: `main` na [`cf37e429`](https://github.com/ThePhaseless/Interstellar/commit/cf37e429) (2026-12-08). Liczby commitów z KB policzono na [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c) (2026-12-07); późniejsze commity to tylko `docs(thesis)`.
- Oznaczenia: [autor, 2026-12-08] to relacja autora zapisana w KB, bez dowodu w repo; [commit], [plik], [PR] sprawdzone w repo; [wniosek] to rozumowanie, nie motyw autora; [nieznane] znaczy, że ani repo, ani relacja tego nie podają.

## Tematy, w kolejności pisania

Wstęp piszesz po wnioskach ([plan/README.md](../README.md) §3, krok 9). Kolejność tematów niżej to kolejność we wstępie.

### Temat 1 — hasła: chmura, abonamenty, repatriacja jako trend, ręcznie stawiany serwer

Punkty do napisania:

1. Repatriacja w firmach jako trend:
   - Saroff, „Storm clouds ahead: missed expectations in cloud computing”, IDC 2024: pełną repatriację planuje tylko 8–9% firm [link](https://idc.com/resource-center/blog/storm-clouds-ahead-missed-expectations-in-cloud-computing) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Repatriacja”];
   - przegląd systematyczny: Roslan i in., IJACSA 2026, [doi:10.14569/ijacsa.2026.0170737](https://doi.org/10.14569/ijacsa.2026.0170737); Tablan, Olariu, INISTA 2025, [doi:10.1109/inista68122.2025.11249515](https://doi.org/10.1109/inista68122.2025.11249515) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Repatriacja”];
   - Flexera 2026 State of the Cloud [link](https://info.flexera.com/CM-REPORT-State-of-the-Cloud): KB nie spisała z raportu żadnej liczby [nieznane]; liczbę bierzesz dopiero po lekturze.
2. Motywy z literatury, w kolejności, którą możesz zestawić z motywami autora (temat 2, punkt 9):
   - prywatność i suwerenność danych: rozporządzenie (UE) 2023/2854, Data Act [eur-lex](https://eur-lex.europa.eu/eli/reg/2023/2854/oj); wyrok TSUE C-311/18, Schrems II [curia](https://curia.europa.eu/juris/liste.jsf?num=C-311/18);
   - uzależnienie od dostawcy: Opara-Martins i in., J. Cloud Computing 2016, [doi:10.1186/s13677-016-0054-z](https://doi.org/10.1186/s13677-016-0054-z);
   - koszt: Wang, Casado, „The Cost of Cloud, a Trillion Dollar Paradox”, a16z 2021 [link](https://a16z.com/the-cost-of-cloud-a-trillion-dollar-paradox/) (autorzy sami nazywają liczby szacunkami); 37signals „Cloud exit” [link](https://basecamp.com/cloud-exit) (blog jednej firmy) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Motywy repatriacji”].
   - Pełne omówienie motywów i definicja repatriacji częściowej: [plan/03](03-przeglad-literatury.md) tematy 2–3; tu tylko tło.
3. Zastrzeżenia do źródeł:
   - dane rynkowe dotyczą firm, nie gospodarstw domowych; trzeba to napisać wprost [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5];
   - o domowym self-hostingu i homelabach KB nie ma żadnego sprawdzonego źródła, a prac dyplomowych ani artykułów o homelabie z IaC nie znaleziono [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Podobne rozwiązania”]; trend domowy jest więc dziś bez źródła [nieznane];
   - Barclays CIO Survey 2024 (83%): tylko źródła wtórne, nie cytować [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].
4. Strona gospodarstwa domowego: usługi chmurowe, które homelab zastępuje (hasła, bez tabeli; tabela „dom / chmura” jest w [plan/05](05-projekt.md)):
   - VOD (Netflix, Disney+, HBO Max, SkyShowtime, Prime Video) i Plex Pass → Jellyfin, w repo od 2024-01-15 [commit [`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5)];
   - Zdjęcia Google / Google One, iCloud+ → Immich, obecny od 2026-02-01 na gałęzi migracyjnej [commit [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719)], na `main` od 2026-02-26 [commit [`327eff3`](https://github.com/ThePhaseless/Interstellar/commit/327eff3)];
   - Google Drive, Dropbox, OneDrive → copyparty, clips-sftp; NextDNS → AdGuard Home; chmury producentów urządzeń → Home Assistant z ZHA; hosting gier → Pelican [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1];
   - co zostało w chmurze (logowanie Google, poczta, OCI, Hetzner, Cloudflare, Tailscale, Bitwarden, GitHub, Discord) i [wniosek] KB o podziale dom / chmura: [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2], opis w [plan/05](05-projekt.md); we wstępie najwyżej hasło „częściowa”;
   - repo pokazuje, że zamiennik działa, ale nie dowodzi abonamentu ani rezygnacji z niego [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4, akapit wstępny]; to pytanie 3 w „Od ciebie”.
5. Ręcznie stawiany serwer jako znany problem: Fowler, „SnowflakeServer” [link](https://martinfowler.com/bliki/SnowflakeServer.html); IaC jako odpowiedź: Morris, *Infrastructure as Code*, wyd. 3, O'Reilly 2025, ISBN 9781098150358 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Infrastructure as Code”]. Treści książki Morrisa nikt jeszcze nie sprawdził (rozdziały, strony) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, „Nie sprawdzono”]. Most do tematu 3: stan sprzed repo opisany przez autora to taki właśnie serwer [wniosek].

Pułapki:
- Liczby firmowe użyte jako argument za domem.
- Definicje w tym temacie: należą do [plan/03](03-przeglad-literatury.md).
- Trend „coraz więcej osób stawia homelab” bez źródła.
- Sonarr, Radarr i qBittorrent we wstępie bez decyzji, jak je przedstawić [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Najpierw: „Jak przedstawić w pracy Sonarr, Radarr…”]; mini PC z relacji autora też je miał.

Checklista:
- [ ] Każda liczba ma źródło z [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5 i dopisek, że dotyczy firm.
- [ ] Najwyżej kilka cytatów; reszta literatury w przeglądzie.

### Temat 2 — hasła: historia sprzed repo, motywacja autora, okresy E1–E5 jako tło

Punkty do napisania (chronologicznie):

1. Pendrive w porcie USB routera, wystawiony do internetu; FTP/SMB tylko dla autora, żeby mieć pliki z każdego miejsca (prace domowe, instalatory) [autor, 2026-12-08]. Kiedy: 2. klasa liceum, rok szkolny 2020/21 [wniosek, rachunek w KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Relacja autora”]; rok potwierdza autor (pytanie 1 w „Od ciebie”). Powód zmiany: pojemność [autor, 2026-12-08].
2. Dysk USB w routerze zamiast pendrive'a; kiedy: [nieznane]. Powód zmiany: pojemność i dobre praktyki; według autora wystawianie routera to „proszenie się o problem”; incydentu nie było [autor, 2026-12-08].
3. Mini PC w DMZ routera, bez firewalla, w poprzednim mieszkaniu z publicznym IP: Intel Core i3, 8 GB RAM, SSD 128 GB, HDD 512 GB na USB; pliki oraz Jellyfin, Sonarr, Radarr [autor, 2026-12-08]. Kiedy: przed przeprowadzką do Warszawy, czyli przed ok. 2023-10 [wniosek] [KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Relacja autora”].
4. Zdalny dostęp: WireGuard (autor nie znał wtedy Tailscale), potem ZeroTier, potem Tailscale, bo nie wymaga własnego serwera centralnego; Tailscale „na krótko przed compose” [autor, 2026-12-08]. W pierwszym commicie jest już `general/setup_tailscale.sh` [commit [`386f12a`](https://github.com/ThePhaseless/Interstellar/commit/386f12a)].
5. Zarządzanie: najpierw ręcznie, potem Portainer; według autora trudniejszy w utrzymaniu, bo konfiguracja przez UI, mniej wygodna i niedeklaratywna [autor, 2026-12-08]. Ślad w repo: `host/run_portainer.sh` w pierwszym commicie [commit [`386f12a`](https://github.com/ThePhaseless/Interstellar/commit/386f12a)]; Portainer znika z compose 2025-02-12 [commit [`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd)].
6. Przeprowadzka do Warszawy na studia, ok. 2023-10 [wniosek]; łącze w nowym mieszkaniu za CGNAT, więc VPS jako wejście z internetu [autor, 2026-12-08]. Zgodne z README z 2024-01-02: „to bypass CGNAT” [commit [`511a120`](https://github.com/ThePhaseless/Interstellar/commit/511a120)]. VPS był najpewniej w Oracle Cloud (komentarz o Oracle VCN) [commit [`b946160`](https://github.com/ThePhaseless/Interstellar/commit/b946160)], [wniosek]. Koniec CGNAT: najpóźniej 2026-08-21, kiedy porty 80/443 na domowym IP potwierdzono z zewnątrz [commit [`ca9a652`](https://github.com/ThePhaseless/Interstellar/commit/ca9a652)], [plik [`CLAUDE.md`](../../../../CLAUDE.md), gotcha o Orange]; data zmiany dostawcy: [nieznane]. VPS przestaje być wejściem 2026-08-20 [commit [`7158f21`](https://github.com/ThePhaseless/Interstellar/commit/7158f21)], publiczne rekordy A na domowe IP 2026-08-21 [commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e)].
7. Wielokrotne stawianie serwera od zera, bo błędy konfiguracji kończyły się utratą danych, a kopii zgodnej z regułą 3-2-1 nie było [autor, 2026-12-08]. Ile razy, kiedy, jakie dane: [nieznane] (pytanie 2 w „Od ciebie”). Rozwinięcie w temacie 3, punkt 1.
8. Ślady wcześniejszej wersji w repo: nazwy „litwave” (repo na GitHubie, merge [commit [`b24be4c`](https://github.com/ThePhaseless/Interstellar/commit/b24be4c), 2024-01-14]) i „Fireword”; domena `fireword.xyz` → `nerine.dev` 2024-02-11 [commit [`4488451`](https://github.com/ThePhaseless/Interstellar/commit/4488451)]; wpis `/general_old` w `.gitignore` pierwszego commita [KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Dowody”]. Przydaje się tylko jako dowód, że projekt istniał przed repo.
9. Motywacja według relacji autora (jedyne, co dziś jest): dostęp do własnych plików z każdego miejsca, potem rosnąca pojemność, potem media (Jellyfin, Sonarr, Radarr) [autor, 2026-12-08]. Kolejność ważności cech z 2026-12-08 (prywatność na pierwszym miejscu) jest w [plan/02](02-cel-i-zakres.md) „Ustalenia autora”. Ogólnego motywu („dlaczego własny serwer zamiast abonamentów”) autor jeszcze nie podał (pytanie 4 w „Od ciebie”).
10. Pierwszy commit 2024-01-01: 21 plików, 807 linii, katalogi `host/`, `proxy/`, `general/`; Traefik i Authelia na maszynie proxy [commit [`386f12a`](https://github.com/ThePhaseless/Interstellar/commit/386f12a)]. Usługi wchodzą do repo 2024-01-15 od razu jako gotowe pliki compose, 10 usług w stosie mediów [commit [`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5)]; działały więc wcześniej poza repo [wniosek] [KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Wnioski”].
11. Mini PC a serwer z repo: 2024-01-14 host ma już co najmniej 4 dyski pod RAID10 [commit [`814bff1`](https://github.com/ThePhaseless/Interstellar/commit/814bff1)]; mini PC w repo nie występuje. Kiedy i dlaczego go zastąpiono: [nieznane] (pytanie 5 w „Od ciebie”).
12. Okresy E1–E5, tylko tło: daty, charakter, gdzie działało, model wdrażania, liczba commitów na `main` [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Okresy]:
    - E1, 2024-01-01 → 2024-07-13: skrypty instalacyjne i Docker Compose; dom + VPS Oracle jako brama; wdrażanie ręczne [wniosek]; 199 commitów; od 2024-03-27 do 2024-07-13 brak commitów;
    - E2, 2024-07-14 → 2025-07-25: compose wdrażany z GitHub Actions przez Tailscale SSH; jeden host Dockera (według README z 2025-03 w VM na Proxmox VE 8); 290 commitów;
    - E3, 2025-07-26 → 2026-01-31: Terraform, Ansible, k3s w kontenerze LXC na Proxmoxie, koniec compose w domu 2025-09-01; 357 commitów;
    - E4, 2026-02-01 → 2026-07-31: przebudowa na Talos w trzech VM, Argo CD, Longhorn, Bitwarden + ESO; na `main` od merge'a 2026-02-26 [commit [`327eff3`](https://github.com/ThePhaseless/Interstellar/commit/327eff3)]; 812 commitów;
    - E5, 2026-08-01 → 2026-12-07: wystawienie publiczne na domowym IP, egzekwowane NetworkPolicy, Cilium, Pelican; 573 commity;
    - razem 2231 commitów na `main` do [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c), z tego 686 od Renovate [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Okresy] (sprawdzone `git rev-list --count e51499c`; na HEAD 2245);
    - co który okres poprawił, z commitami: [plan/06](06-implementacja.md) temat 4; tu bez tego.

Rysunki i tabele:
- Rys. osi czasu (jeden w całej pracy; [plan/06](06-implementacja.md) do niego odsyła): etapy sprzed repo (pendrive, dysk USB, mini PC w DMZ, VPS po przeprowadzce, kolejne VPN-y) i okresy E1–E5 z kilkoma kamieniami milowymi. Dane: [KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Relacja autora”], [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Okresy, §Kamienie milowe]. Etapy sprzed repo oznacz jako relację autora; daty bez dowodu jako przybliżone.
- Wykres aktywności commitów [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Wykres aktywności]: raczej nie we wstępie; jeśli w ogóle, to w [plan/06](06-implementacja.md) albo [plan/08](08-koszty.md) jako miara nakładu pracy.

Pułapki:
- WireGuard z relacji autora to VPN do zdalnego dostępu; tunel WireGuard VPS → dom z repo (2024-01-14 → 2024-07-14) to inne, późniejsze użycie [KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Co z tego wynika”].
- DMZ routera w poprzednim mieszkaniu to co innego niż katalog `DMZ/` w repo z 2024-01-14, założony już w Warszawie za CGNAT [wniosek]; co znaczyła nazwa w repo: [nieznane] [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Sieć i dostęp: „Co oznaczała nazwa „DMZ”…”].
- Sprzęt z README (i5-12600K, 32 GB) jako sprzęt z 2024 albo dzisiejszy: README jest sprzeczne z planem migracji i specyfikacją energii (Ryzen 9 3950X, 64 GB) [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Sprzęt w czasie]. Dzisiejszy sprzęt opisuje [plan/05](05-projekt.md); we wstępie tylko mini PC z relacji.
- Okresy z wyliczanką technologii i commitów: to [plan/06](06-implementacja.md) temat 4 [DOD, bez powtórzeń].
- Rok 2020/21 i 2023-10 podane jako pewne: to [wniosek] z założeniem, że nie było roku przerwy.

Checklista:
- [ ] Każdy etap sprzed repo oznaczony jako relacja autora.
- [ ] Okresy E1–E5: najwyżej jedno zdanie na okres.
- [ ] Liczby commitów z datą commita, na którym je policzono.

### Temat 3 — hasła: bolączki, utrata danych, konfiguracja niedeklaratywna, zależność od chmury (skąd problem)

Każda bolączka raz, z oznaczeniem źródła. Związek przyczynowy „bolączka → IaC” podaje autor (pytanie 6 w „Od ciebie”); w repo go nie ma.

Punkty do napisania:

1. Utrata danych przed repo i brak kopii 3-2-1: wielokrotne stawianie od zera po błędach konfiguracji [autor, 2026-12-08] (temat 2, punkt 7).
2. Konfiguracja, której nie da się odtworzyć: ręczna, potem przez UI Portainera, niedeklaratywna [autor, 2026-12-08]; w literaturze to „snowflake server” (temat 1, punkt 5) [wniosek].
3. Wystawienie do internetu bez ochrony: pendrive i dysk w routerze otwartym na internet, mini PC w DMZ bez firewalla [autor, 2026-12-08]; incydentu nie było.
4. Pierwsze miesiące repo:
   - konfiguracja trafia do gita, ale wdrażanie dalej ręczne (skrypty `install.sh` uruchamiane na maszynach) [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Okresy, E1, wniosek];
   - 2024-02-26 pliki `.env` z wypełnionymi wartościami leżą w repo przez kilka godzin, usunięte commitem „remove currently set envs” [commit [`d68685f`](https://github.com/ThePhaseless/Interstellar/commit/d68685f)], [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Kamienie milowe, 2024-02-26];
   - od 2024-02-26 (Immich i Duplicati usunięte [commit [`06b7e79`](https://github.com/ThePhaseless/Interstellar/commit/06b7e79)]) do 2026-02-24 (BorgBackup na Hetzner Storage Box [commit [`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f)]) w repo nie ma żadnej kopii zapasowej [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Kamienie milowe]; czy była kopia poza repo: [nieznane] (pytanie 7 w „Od ciebie”).
5. Słabe punkty ery compose widoczne w repo na koniec E2, wszystkie [wniosek] KB [KB [historia/02](../../knowledge-base/historia/02-rozwoj-compose.md) §5 „Co skłoniło do E3”]:
   - ręczne kroki w README (Authentik, outpost LDAP, klucze API *arr przepisywane do `.env`, drugie `docker compose up`);
   - dryf konfiguracji: od 2025-04-23 serwer sam commituje zmiany z powrotem do repo, „Synced latest changes” [commit [`a0ed77e`](https://github.com/ThePhaseless/Interstellar/commit/a0ed77e)];
   - host, VM i VPS stawiane ręcznie, bez IaC;
   - brak kopii i monitoringu: README z 2025-03-13 ma je w planach („Implement proper backup solution”, „Expand monitoring capabilities”) [commit [`84ea802`](https://github.com/ThePhaseless/Interstellar/commit/84ea802)];
   - jeden host jako pojedynczy punkt awarii.
   Które z nich autor odczuwał jako problem, a które dopisała KB: pytanie 6 w „Od ciebie”.
6. Zależność od chmury przy samym dostępie: po przeprowadzce (ok. 2023-10 [wniosek]) publiczne wejście szło przez VPS w chmurze, bo łącze domowe było za CGNAT [autor, 2026-12-08] (temat 2, punkt 6). Do pracy tylko wtedy, gdy autor uzna przeniesienie wejścia do domu za część repatriacji.
7. Druga strona: abonamenty. Które płatne usługi były, ile kosztowały, z których autor zrezygnował: [nieznane] (pytanie 3 w „Od ciebie”). Kryterium kosztu jest w [plan/02](02-cel-i-zakres.md), liczby w [plan/08](08-koszty.md).

Pułapki:
- Utrata danych sprzed repo (relacja autora) pomylona z utratą po odtworzeniu app-of-apps przed 2026-03-07 [commit [`4f47a7b`](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b)]: ta druga zdarzyła się już przy IaC i GitOps, więc nie jest źródłem problemu; opis w [plan/06](06-implementacja.md) temat 5.
- Lista słabych punktów z KB podana jako motyw autora [KB [README.md](../../knowledge-base/README.md) §Jak czytać oznaczenia].
- Ocena tych bolączek jako wynik: pomiary są w [plan/07](07-weryfikacja.md) i [plan/08](08-koszty.md).

Checklista:
- [ ] Każda bolączka ma źródło: relacja autora, commit albo [wniosek].
- [ ] Motyw przejścia na IaC potwierdzony przez autora, nie wyprowadzony z listy KB.

### Temat 4 — hasła: cel w skrócie, odesłanie do części 02

Punkty do napisania:

1. Co tu wolno: problem i cel formułujesz w [plan/02](02-cel-i-zakres.md); we wstępie wystarczy krótka zapowiedź i odesłanie. [DOD] wymaga, żeby praca rozwiązywała „problem postawiony we wstępie”, i zabrania powtórzeń [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3]; jak pogodzić jedno z drugim, rozstrzyga układ z promotorem (temat 5, punkt 1).
2. Materiał: wyłącznie [plan/02](02-cel-i-zakres.md) „Ustalenia autora (2026-12-08)”: temat zatwierdzony, oba człony tytułu (IaC i częściowa repatriacja), cel w słowach autora, kolejność cech, kryterium kosztu. Nie przepisywać ich tutaj.
3. Most z tematu 3: zapowiedź celu powinna wynikać z bolączek opisanych wyżej; związek podaje autor (pytanie 6 w „Od ciebie”).
4. W przykładach cel jest jawny w 7 z 8, a w 5 z nich zdanie zaczyna się od „Celem…”; miejsce bywa różne [[examples/README.md](../../examples/README.md), „Obserwacje z porównania”]; tu pełna wersja jest w 02.

Pułapki:
- Cel sformułowany dwa razy różnymi słowami: we wstępie i w 02.
- Cel jako opis zrobionej pracy zamiast zadania z potrzeby [U1] (zob. [plan/02](02-cel-i-zakres.md), „Pułapki”).

Checklista:
- [ ] Zapowiedź celu zgodna słowo w słowo z wersją w części 02 albo ograniczona do odesłania.

### Temat 5 — hasła: układ pracy, kolejność części

Punkty do napisania:

1. Układ: [Z100] §7 (przegląd literatury we wstępie) czy wzór [WII] (osobny przegląd, potem „materiał i metodyka”); decyzja promotora [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 1], [plan/README.md](../README.md) §1 pkt 2.
2. Części w kolejności ściąg: wstęp, cel i zakres, przegląd literatury, założenia metodyczne (wymagania, technologie, metoda weryfikacji), projekt, implementacja, weryfikacja odtwarzalności, awarii, kopii i bezpieczeństwa, weryfikacja kosztów, wnioski [plan/README.md](../README.md) §2. Rolę każdej części (hasła) podaje tabela „Granice części” w [plan/README.md](../README.md) §2. Pliki w [`chapters/`](../../chapters) nie mają jeszcze miejsca na cel i zakres ani na przegląd [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §9].
3. Wkład własny: opisany w [plan/06](06-implementacja.md) temat 6 (moduł `talos-node`, wtyczka `authentik-challenge`, skrypty, provider `ThePhaseless/jellyfin`, obrazy Pagewire, c-oop, Byparr). We wstępie najwyżej zapowiedź, gdzie jest ten opis; czy w ogóle, decyduje autor. Na liście w [plan/06](06-implementacja.md) brak Renamera (`ghcr.io/thephaseless/renamer`, od 2024-01-19 [commit [`2706f22`](https://github.com/ThePhaseless/Interstellar/commit/2706f22)]).
4. Piszesz po ustaleniu ostatecznego spisu treści.

Pułapki:
- Układ pracy dłuższy niż reszta wstępu (VUT: prawie połowa) [[examples/README.md](../../examples/README.md) §5].
- Opis układu niezgodny z ostatecznym spisem treści.

Checklista:
- [ ] Jedna fraza na część, zgodna ze spisem treści.

### Temat 6 — hasła: GSI, opis użycia, zasady (wymóg formalny)

Punkty do napisania:

1. Kiedy: jeśli GSI pomagało w planie pracy, wnioskowaniu lub analizie, opis trafia do wstępu ([PO9] §5); zasady użycia uzgadnia się z promotorem ([Z93] §4 ust. 3) [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §7].
2. Fakt: baza wiedzy, [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) i te ściągi powstały z pomocą GSI (agenci Claude) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §7, ostatni punkt]. Ile z tego wpłynęło na plan i analizę: pytanie 10 w „Od ciebie”.
3. Rozdzielić dwie rzeczy: GSI przy pisaniu pracy (ten temat) i agenci AI w samym projekcie, czyli trailery w commitach i pliki `AGENTS.md` ([plan/06](06-implementacja.md) temat 6, punkt 4). Ślady AI w projekcie, których [plan/06](06-implementacja.md) nie wymienia: workflowy Claude Code od 2025-10-31 [commit [`ae92196`](https://github.com/ThePhaseless/Interstellar/commit/ae92196)]; zamiana Dependabota na Renovate jako PR agenta Copilot [PR #311](https://github.com/ThePhaseless/Interstellar/pull/311) (commit [`bd423ac`](https://github.com/ThePhaseless/Interstellar/commit/bd423ac), 2026-04-06, scalony 2026-04-07); plan migracji k3s → Talos w `.github/prompts/` (2810 linii) [commit [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666), 2025-12-17], czy pisany z AI: [nieznane] [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Narzędzia].
4. Potrzebne dane: narzędzia, modele, wersje, daty; te same idą do osobnego wykazu GSI ([PO9] §6, [plan/10](10-streszczenie-i-elementy-formalne.md) temat 4).
5. Do publicznych narzędzi GSI nie wolno przekazywać danych osobowych ani tajemnic ([Z93] §3 ust. 2).

Checklista:
- [ ] Opis zgodny z [PO9] §5 i z ustaleniami z promotorem.

## Pułapki całej części

- Wstęp dłuższy niż budżet z [plan/README.md](../README.md) §2, gdy przegląd literatury jest osobną częścią [U17].
- Historia opowiedziana tu i powtórzona w [plan/06](06-implementacja.md) temat 4 [DOD].
- Motyw autora wyprowadzony z [wniosek] w KB.
- Brak opisu GSI mimo użycia ([PO9] §5, [Z93] §5).
- README repo jako źródło sprzętu [KB [README.md](../../knowledge-base/README.md) §Znane rozbieżności].

## Checklista przed oddaniem tej części

- [ ] Kontekst z literaturą (temat 1), historia jako tło (temat 2), skąd problem (temat 3), zapowiedź celu (temat 4), układ (temat 5), GSI (temat 6).
- [ ] Problem, który rozwiązuje praca, wynika z tematu 3 i zgadza się z częścią 02 [DOD].
- [ ] Relacja autora oddzielona od dowodów z repo.
- [ ] Wstęp zaczyna się na stronie nieparzystej (`\startchapterfromoddpage`) [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §9].
- [ ] Objętość w budżecie z [plan/README.md](../README.md) §2.

## Od ciebie

Tylko pytania, na które odpowiedź znasz ty. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md), jeśli pytanie tam jest.

1. W którym roku szkolnym był pendrive w routerze i kiedy dysk USB? Rok 2020/21 to rachunek z założeniem matury w 2023 i braku roku przerwy. *Sekcja „Stan sprzed repo i początki” (odpowiedź częściowa z 2026-12-08, rok startu otwarty).*
2. Ile razy stawiałeś serwer od zera po utracie danych, w przybliżeniu kiedy i co przepadło? *Brak w pytania-do-autora.md.*
3. Które płatne usługi miałeś, ile kosztowały, z których zrezygnowałeś i kiedy? *Sekcja „Najpierw”.*
4. Dlaczego w ogóle własny serwer zamiast abonamentów: prywatność, koszt, nauka, kontrola, coś innego? Który motyw był pierwszy? *Brak w pytania-do-autora.md (zauważone też w [plan/03](03-przeglad-literatury.md), „Czego brakuje”).*
5. Kiedy i dlaczego mini PC z i3 zastąpił serwer z kilkoma dyskami, i jaki to był sprzęt w 2024? *Sekcja „Najpierw”, pytanie o `carbon` (część o 2024).*
6. Co w lipcu 2025 przesądziło o przejściu na Terraform, Ansible i Kubernetes? Które bolączki z tematu 3 naprawdę odczuwałeś? *Sekcja „Platforma”.*
7. Czy między 2024-02-26 a 2026-02 była jakakolwiek kopia poza repo, i dokąd Duplicati robił kopie? *Sekcja „Dane i kopie”.*
8. Kiedy zmieniłeś dostawcę internetu i skończył się CGNAT? *Sekcja „Sieć i dostęp”, pytanie o CGNAT (nadal nieodhaczone, choć relacja z 2026-12-08 je w większości rozstrzyga).*
9. Ile osób poza tobą korzysta z homelabu? Przydaje się do kontekstu „dla kogo”. *Sekcja „Aplikacje i repatriacja”.*
10. Czy GSI pomagało ci w planie pracy, wnioskowaniu lub analizie, jakie narzędzia i modele, i jakie zasady ustaliłeś z promotorem? *Sekcja „Narzędzia” (pytania o projekt, nie o pracę pisemną).*
11. Do promotora: układ [Z100] czy [WII], czyli czy przegląd literatury idzie do wstępu [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 1].
