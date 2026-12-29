# Przewodnik: chapters/weryfikacja.md

Rola: ten rozdział sprawdza, czy zbudowany system ma cechy z celu pracy. Części idą w kolejności cech ze szkicu autora (decyzja 11): inwentarz prywatności (kto poza domem widzi dane), dostępność policzona z metryk w Mimirze wobec SLO 99%, dwie awarie z historii repozytorium, trwałość danych (inwentarz kopii według reguły 3-2-1 i próbne odtworzenie próbki z Borga, decyzja 10) i na końcu dwa przebiegi dryfu (czy żywy stan zgadza się z kodem, czyli sprawdzenie członu „Infrastructure as Code” z tytułu). Każdy wynik kończy się odwołaniem do ID wymagania z tabeli w `technologie.md` (F1, F4, F5, N1, N3, N4). Odbudowy od zera, RTO i liczenia kroków ręcznych tu nie ma: wypadły z celu decyzją autora z 2026-12-11 (decyzja 3). Próbne odtworzenie danych z Borga do katalogu tymczasowego to nie odbudowa i od 2026-12-12 jest w minimum.
Budżet: około 1170 słów (80 + 220 + 240 + 180 + 150 + 300), 65 zdań (5 + 11 + 14 + 10 + 9 + 16), plus tabele.
Kiedy: pomiary w trzech tygodniach harmonogramu: tydzień 1 (11–14.12) pierwszy przebieg dryfu; tydzień 2 (15–21.12) inwentarz prywatności, inwentarz kopii i próbne odtworzenie z Borga (w tygodniu 2, żeby nieudane odtworzenie zostawiło czas na naprawę); tydzień 5 (05–11.01) drugi przebieg dryfu, eksport z Mimira i pisanie całego rozdziału. Przed pisaniem muszą być gotowe wymagania F1–F5 i N1–N5 w `chapters/technologie.md` (tydzień 2), bo każdy wynik się do nich odwołuje. Twardy termin ma tylko eksport z Mimira: przed 2027-02-15.

## Część 1: przebieg pomiarów (~80 słów)

### Akapit 1: kiedy, na czym, w jakiej kolejności (5 zdań, ~80 słów)

**Po co:** czytelnik dowiaduje się, na jakim stanie systemu i w jakiej kolejności zrobiono pomiary, zanim zobaczy wyniki. Bez tego wyników nie da się powtórzyć ani porównać.

**Treść do przekazania:**
- Stan opisu całej pracy to jeden commit gałęzi `main`: ten, na którym robisz pierwszy przebieg dryfu. `191ce85f` z 2026-12-12 (przebieg 1: 2026-12-12, 00:44–00:47 CET).
- Kolejność w czasie: dryf 1 (tydzień 1, 11–14.12) → inwentarz prywatności, inwentarz kopii i próbne odtworzenie z Borga (tydzień 2, 15–21.12) → dryf 2 i eksport dostępności z Mimira (tydzień 5, 05–11.01). Awarie z historii: bez pomiaru, z commitów.
- Kolejność części rozdziału jest inna niż kolejność w czasie: idzie za cechami celu ze wstępu (prywatność, dostępność, awarie, trwałość, dryf; decyzja 11).
- Eksport z Mimira w tygodniu 5, bo Mimir trzyma dane 90 dni, a najstarsza próbka jest z 2026-11-17 (ok. 00:01 UTC) [pomiar 2026-12-11]; od ok. 2027-02-15 najstarsze próbki zaczną znikać [wniosek].
- Zapis sesji: każdy pomiar w terminalu nagrany (`script` albo asciinema), z `date -Is` przed i po kroku i `git rev-parse HEAD` na początku. Polecenia, które wypisują sekrety (`bws secret list`, `terraform state pull`), nie trafiają na ekran ani do logu.
- Surowe dane (JSON z Mimira i Hubble, wyjścia planów, logi sesji) idą poza tekst. [autor uzupełnia: dodatek czy katalog w repozytorium; zależy od pytania 6 do promotora w README §1].
- Układ każdej dalszej części: procedura → wynik → interpretacja z ID wymagania.

**Rozkład na zdania:**
1. Na jakim stanie: commit `main` z hashem i datą.
2. Kolejność pomiarów z tygodniami: dryf 1, inwentarze i próbne odtworzenie, dryf 2 z eksportem.
3. Dlaczego eksport w tygodniu 5: retencja 90 dni i data, od której giną najstarsze próbki.
4. Jak zapisano sesje: nagranie terminala, czasy kroków, gdzie leżą surowe dane.
5. Układ dalszych części: kolejność za cechami celu i w każdej procedura, wynik, interpretacja z odwołaniem do wymagania.

**Nie pisz:** mapy wymaganie → pomiar, bo to tabela w `technologie.md` część 4; wyników, bo przyjdą w częściach 2–6; poleceń, bo to materiał do dodatku; wersji narzędzi, bo w tekście pracy ich nie podajesz (decyzja 2026-12-08).

**Cytuj:** nic. Luka 6 w `literatura.md`: brak źródła o testowaniu niezawodności (z SRE Book przeczytano tylko rozdz. 3–4); jeśli dobierzesz źródło, tu jest jego miejsce.

**Dowody:** [plan/README.md](README.md) (harmonogram, §4 pomiary z terminem, §5 jeden commit), [mimir.yaml](../../../Kubernetes/bootstrap/observability/config/mimir.yaml) (`compactor_blocks_retention_period: 90d`), [ba035dc](https://github.com/ThePhaseless/Interstellar/commit/ba035dc) (retencja 90 dni od 2026-12-01), [142f214](https://github.com/ThePhaseless/Interstellar/commit/142f214) (wcześniej 14 dni), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 0: zapis sesji i sekrety w logu)

## Część 2: inwentarz prywatności (~220 słów + tabela)

Sprawdza N1 (dane w domu, każdy przepływ na zewnątrz spisany). Kryterium autora z 2026-12-11: żadne treści (pliki, zdjęcia, bazy) jawnie u podmiotów zewnętrznych; metadane (Google przy logowaniu, Cloudflare przy DNS) dozwolone, ale spisane i podane w ograniczeniach.

Pomiar (tydzień 2; polecenia nie trafiają do tekstu):
1. Każdy wiersz inwentarza potwierdzasz poleceniem `git grep` na commicie z części 1 (pliki w „Dowody” poniżej).
2. Szyfrowanie kopii: zmienne `BORG_*` jak w `SETUP.md`, „Restore from Backups”, Prerequisites, potem `borg info "$BORG_REPO"`; oczekiwane `Encrypted: Yes (repokey)`.
3. CrowdSec: `kubectl -n crowdsec exec deploy/crowdsec-lapi -- cscli capi status` (czy silnik wysyła dane do Central API).
4. Certyfikaty: wyszukiwarka logów Certificate Transparency (np. crt.sh) dla domeny; oczekiwane tylko `nerine.dev` i `*.nerine.dev`.
5. Ruch wychodzący z podów przez 24 h: w każdym agencie Cilium `hubble observe --to-identity world -f -o json` do pliku, potem zestawienie przestrzeń nazw, pod, adres docelowy, port; właściciel adresu z `dig -x` albo whois. Pełne polecenie: `zrodla/07-weryfikacja.md`, temat 1, pkt 3.4 (link w „Dowody” akapitu 1).

### Akapit 1: pytanie i procedura (6 zdań, ~115 słów)

**Po co:** czytelnik dowiaduje się, jak sprawdzono prywatność, czyli główny motyw pracy, pomiarem zamiast deklaracji „dane są w domu”. Inwentarz przepływu danych to tabela: każda kategoria danych i każdy podmiot poza domem, który ją widzi, z rodzajem dostępu.

**Treść do przekazania:**
- Pytanie testu: kto poza autorem i użytkownikami może przeczytać każdą kategorię danych jawnie, kto widzi tylko szyfrogram, a kto tylko metadane.
- Punkt odniesienia: chmurowy odpowiednik usługi czyta treść jawnie (np. Zdjęcia Google czytają zdjęcia).
- Trzy rodzaje dostępu w tabeli: jawnie (treść), szyfrogram (dostawca przechowuje, ale nie odczyta), metadane (kto, kiedy, jaka domena, bez treści).
- Źródło wierszy: konfiguracja w repozytorium; każdy wiersz potwierdzony poleceniem na commicie testu, nie z pamięci.
- Dodatkowe sprawdzenia: szyfrowanie kopii w Borgu (tryb `repokey`, szyfrowanie po stronie klienta, serwer Hetznera nie zna hasła), zgłaszanie do Central API CrowdSec [nieznane do pomiaru], logi Certificate Transparency (oczekiwane tylko `nerine.dev` i `*.nerine.dev`, bo wszystkie trasy proszą o ten sam certyfikat wildcard [wniosek]).
- Pomiar ruchu: 24 h ruchu wychodzącego z podów z Hubble (narzędzie Cilium do podglądu przepływów sieciowych), zestawione z inwentarzem: każdy cel spoza tabeli to znalezisko.
- Granice pomiaru ruchu [wniosek]: Hubble widzi ruch podów, nie widzi hosta `carbon` ani usług systemowych Talosa (np. rozszerzenia Tailscale); bez polityk L7 podaje adresy IP, nie nazwy domen; 24 h pomija zadania tygodniowe (odświeżanie huba CrowdSec we wtorek o 02:15).

**Rozkład na zdania:**
1. Pytanie testu: kto widzi każdą kategorię danych jawnie, kto szyfrogram, kto metadane.
2. Punkt odniesienia: chmurowy odpowiednik czyta treść jawnie.
3. Skąd tabela: konfiguracja w repo, każdy wiersz potwierdzony poleceniem na commicie testu.
4. Sprawdzenia dodatkowe: szyfrowanie kopii, Central API CrowdSec, logi CT (wyliczenie trzech).
5. Pomiar ruchu: 24 h z Hubble, porównanie z tabelą.
6. Czego pomiar ruchu nie widzi: host, adresy zamiast nazw, zadania tygodniowe.

**Nie pisz:** poleceń w akapicie, bo to dodatek; wyniku przed pomiarem; motywów prywatności z literatury, bo to `wstep.md` część 1.

**Cytuj:** nic z listy. Luka 6 w `literatura.md`: brak źródła o suwerenności danych i inwentarzu przepływu; kandydaci (RODO, `nist-privacy-framework`) w `zrodla/03-przeglad-literatury.md`, temat 12, niesprawdzeni.

**Dowody:** [borg-backup.sh](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh) (`borg init --encryption=repokey`), [crowdsec values.yaml](../../../Kubernetes/bootstrap/crowdsec/values.yaml), [hub-refresh-cronjob.yaml](../../../Kubernetes/bootstrap/crowdsec/hub-refresh-cronjob.yaml) (`15 2 * * 2`), [traefik kustomization.yaml](../../../Kubernetes/bootstrap/traefik/kustomization.yaml), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 1, pkt 3 i 4)

### Akapit 2: wynik i kryterium (5 zdań, ~105 słów + tabela)

**Po co:** czytelnik widzi, co faktycznie wychodzi z domu i do kogo, oraz czy N1 jest spełnione. To główny wynik dla motywu prywatności.

**Treść do przekazania:**
- Jawnie u podmiotów zewnętrznych (stan repo, do potwierdzenia pomiarem):
  - Google: każde logowanie (jedyne źródło logowania w Authentiku) → metadane;
  - Gravatar: skrót adresu e-mail użytkowników bez zdjęcia z Google (`avatars = "attributes.avatar,gravatar,initials"`) → metadane; pobiera go serwer Authentika (`secure.gravatar.com`, 230 połączeń w 24 h [pomiar 2026-12-13]), nie przeglądarka;
  - Discord: zdarzenia kont Authentika (utworzenie, usunięcie, zmiana hasła, nieudane logowanie) z nazwą konta i błędy systemowe Authentika, powiadomienia Sonarra i Radarra z tytułami pobranych pozycji, stan zdrowia Prowlarra, alerty Grafany, komunikaty smartd i ZED z hosta;
  - Cloudflare: każda domena odpytywana przez domowników (AdGuard pyta `https://1.1.1.1/dns-query` i `https://1.0.0.1/dns-query`), a pody pytają 1.1.1.1 i 8.8.8.8 (Google) → metadane;
  - Oracle: treść maili wychodzących (Grafana, Immich, Authentik; wszystkie przez Postfix w `utilities`) przechodzi przez relay OCI Email Delivery [wniosek];
  - Oracle: stan Terraformu w buckecie OCI zawiera jawnie wygenerowane sekrety, w tym hasło repozytorium Borg; runnery GitHuba czytają go przy `plan` w CI [wniosek];
  - Tailscale: lista urządzeń, nazwy, tagi, adresy; logi klientów idą domyślnie do `log.tailscale.com`, repo tego nie wyłącza [wniosek]; treść ruchu szyfrowana WireGuardem;
  - wszyscy: publiczne repozytorium (nazwy hostów, układ sieci, schemat kopii; bez sekretów, te są w Bitwardenie) i publiczne rekordy A z domowym IP.
- Tylko szyfrogram: Hetzner Storage Box trzyma archiwa Borg (repozytorium zaszyfrowane, `borg info`: „Encrypted: Yes (repokey)” [pomiar 2026-12-12]; jedno repozytorium dla wszystkich zadań kopii, klucze `borg-repo-url` i `borg-passphrase` w Bitwardenie) (zdjęcia, pliki osobiste z `personal-pvc`, zrzuty baz Authentika i Immicha, wolumeny aplikacji, Traefika, CrowdSec i obserwowalności, w tym Lokiego z logami); widzi rozmiar, czasy i adres źródła [wniosek].
- Przecięcie dwóch wierszy [wniosek]: hasło Borga leży w stanie Terraformu w OCI, a klucz `repokey` w repozytorium u Hetznera; kto ma dostęp do obu, odszyfruje kopie.
- Telemetria: Traefik ma ją wyłączoną jawnie (`--global.sendAnonymousUsage=false`). Pomiar 24 h: Loki, Mimir i Alloy wysyłają statystyki do `stats.grafana.org`, Grafana sprawdza `grafana.com`, Longhorn `longhorn-upgrade-responder.rancher.io`, Authentik `version.goauthentik.io` → metadane o instalacji. Wyłączone 2026-12-14 (commit 2c718ca5, decyzja autora): flagi w konfiguracji sprawdzone na klastrze, 3 min obserwacji Hubble bez ruchu do tych adresów; potwierdzi to ponowny pomiar 24 h. Gravatar wyłączony tego samego dnia (commit 82a2a560).
- Poza repo: telefony (kopie zdjęć do Google lub iCloud?), urządzenia Tuya i Aqara, skrzynki pocztowe [autor uzupełnia: pytanie 7].
- Ruch spoza inwentarza z pomiaru 24 h (2026-12-12/13, 301 589 przepływów): telemetria i sprawdzanie wersji (wyżej), CrowdSec CAPI (adresy atakujących), serwer Valheim do Microsoft PlayFab i Steam, Immich do Cloudflare (cel nieustalony), aplikacje mediów do indekserów i serwisów metadanych. Żaden pod nie wysyła jawnie plików, zdjęć ani baz; treść wychodzi tylko pocztą przez OCI (zmierzone: Postfix → `147.154.153.19:25`). Granice: bez qBittorrenta, bez hosta i DNS węzłów, adresy IP zamiast domen, przerwa 19 s.
- Wynik wobec N1 [autor uzupełnia po pomiarze i po decyzji niżej]: spełnione, gdy żadne treści nie są jawnie u obcych; metadane spisane trafiają do ograniczeń w `podsumowanie.md`.

**Rozkład na zdania:**
1. Co jest jawnie i u kogo: wyliczenie podmiotów z rodzajem danych.
2. Co jest tylko szyfrogramem i u kogo.
3. Słaby punkt: hasło Borga w stanie Terraformu razem z kluczem u Hetznera.
4. Ruch spoza inwentarza z pomiaru albo stwierdzenie, że go nie było.
5. Wynik wobec N1: spełnione albo nie, z tym, co przesądza.

**Nie pisz:** „dane nie opuszczają domu”, bo inwentarz pokazuje, że część wychodzi; nazw hostów ani domowego adresu IP (w `Terraform/cloudflare.tf` jest adres z dnia zapisu), bo to dane wrażliwe; rozwiązania problemu hasła Borga (wartości ulotne Terraformu), bo to dalsze prace w `podsumowanie.md`.

**Cytuj:** nic.

**Decyzja przed pisaniem:** czy powiadomienia na Discordzie (nazwy kont, tytuły mediów) i maile przez relay Oracle to „treści” w sensie N1 (wtedy N1 niespełnione albo wymaga zmiany), czy metadane (wtedy tylko spisane). Pytanie 5.

**Dowody:** [authentik.tf](../../../Terraform/apps/authentik.tf) (`avatars`, `authentik_event_transport.discord`), [2b33dec](https://github.com/ThePhaseless/Interstellar/commit/2b33dec) (logowanie tylko przez Google), [servarr.tf](../../../Terraform/apps/servarr.tf), [grafana-alerting.yaml](../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml) (`contactPoints`), [setup-proxmox.yaml](../../../Ansible/setup-proxmox.yaml) (smartd, ZED), [adguard.tf](../../../Terraform/apps/adguard.tf) (`upstream_dns`), [postfix deployment.yaml](../../../Kubernetes/apps/postfix/deployment.yaml) (`RELAYHOST`), [immich deployment.yaml](../../../Kubernetes/apps/immich/deployment.yaml) i [authentik kustomization.yaml](../../../Kubernetes/bootstrap/authentik/kustomization.yaml) (SMTP przez `postfix.utilities`), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.5: zakres archiwów Borg), [email.tf](../../../Terraform/email.tf), [hetzner.tf](../../../Terraform/hetzner.tf) (`random_password.borg_passphrase`), [oracle.tf](../../../Terraform/oracle.tf) (bucket stanu), [terraform.yaml](../../../.github/workflows/terraform.yaml), [tailscale.tf](../../../Terraform/tailscale.tf), [cloudflare.tf](../../../Terraform/cloudflare.tf) (`proxied = false`), [traefik kustomization.yaml](../../../Kubernetes/bootstrap/traefik/kustomization.yaml) (`sendAnonymousUsage=false`), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 1, tabela i pkt 2), [pomiar ruchu 24 h](../knowledge-base/dane/ruch-wychodzacy-24h.md)

## Część 3: dostępność (~240 słów + tabela albo wykres)

Sprawdza N4 (dostępność, SLO 99%; próg autora z 2026-12-11) i F1 (zamienniki usług chmurowych działają w domu pod jedną domeną).

Pomiar (tydzień 5, przed 2027-02-15; polecenia nie trafiają do tekstu):
1. `kubectl -n observability port-forward svc/mimir 9009:9009` (dostęp sprawdzony 2026-12-11).
2. Zapytania `query_range` do `http://localhost:9009/prometheus/api/v1/query_range`, krok 60 s, paczki po 7 dni (10 080 punktów, poniżej limitu 11 000 na serię [wniosek]): SLI żądań `sum(increase(traefik_service_requests_total{service=~"<usługi>", code!~"5.."}[1d])) / sum(increase(traefik_service_requests_total{service=~"<usługi>"}[1d]))`; minuty z próbkami `count_over_time(count(kube_node_status_condition)[1d:1m])` (oczekiwane 1440 na dobę); gotowość `avg_over_time(kube_pod_status_ready{namespace="<ns>", condition="true"}[1d])`.
3. Albo Grafana, Explore → Inspect → Data → CSV.

### Akapit 1: źródło i miara (4 zdania, ~70 słów)

**Po co:** czytelnik dowiaduje się, skąd pochodzą liczby dostępności i co dokładnie znaczy „dostępny”. SLI (service level indicator) to zmierzona wielkość, np. udział udanych żądań; SLO (service level objective) to jej cel, tu 99%.

**Treść do przekazania:**
- Źródło: Mimir (baza metryk) w tym samym klastrze; Alloy zbiera metryki co 60 s (repo nie ustawia `scrape_interval`, więc obowiązuje domyślna wartość); Mimir trzyma dane 90 dni.
- Okres: od pierwszej próbki (2026-11-17, ok. 00:01 UTC [pomiar 2026-12-11]) do eksportu w tygodniu 5 [autor uzupełnia: data eksportu].
- SLI 1: udział żądań na Traefiku bez błędu 5xx (`traefik_service_requests_total`, per usługa).
- SLI 2: gotowość podów aplikacji (`kube_pod_status_ready`) i węzłów (`kube_node_status_condition`, Ready).
- Metryka `up` odpada: Alloy przepuszcza do Mimira tylko metryki z listy, a `up` na niej nie ma; w Mimirze brak jej serii [pomiar 2026-12-11].

**Rozkład na zdania:**
1. Skąd dane: Mimir w klastrze, interwał zbierania, retencja.
2. Okres pomiaru z datami.
3. Definicja SLI z żądań na Traefiku.
4. Drugi SLI: gotowość podów i węzłów.

**Nie pisz:** `up` jako miary, bo jej nie ma w Mimirze; nazw paneli Grafany ani zapytań PromQL w tekście, bo to dodatek.

**Cytuj:** `sre-workbook` (rozdz. 2, „What to Measure: Using SLIs”): SLI jako stosunek dobrych zdarzeń do wszystkich; `sre-book` (rozdz. 4): definicje SLI i SLO.

**Dowody:** [mimir.yaml](../../../Kubernetes/bootstrap/observability/config/mimir.yaml) (`90d`), [alloy.alloy](../../../Kubernetes/bootstrap/observability/config/alloy.alloy) (reguła `keep_dashboard_and_alert_metrics`, lista metryk bez `up`), [grafana-datasources.yaml](../../../Kubernetes/bootstrap/observability/config/grafana-datasources.yaml) (adres Mimira), [ba035dc](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 6, pkt 1–3)

### Akapit 2: luki i okna wyłączone (4 zdania, ~70 słów)

**Po co:** czytelnik dowiaduje się, jak potraktowano chwile, w których brak danych, i przerwy planowe. Bez tego wynik byłby albo zawyżony (luki pominięte), albo niejasny.

**Treść do przekazania:**
- Luka = brak próbki dłużej niż dwa interwały zbierania, czyli ponad 2 min [wniosek]; przyczyny: awaria klastra, restart Mimira albo Alloya, pełny wolumen.
- Dwa wyniki: dolny (luka liczona jako niedostępność) i górny (luka wyłączona z okresu).
- Każda luka dłuższa niż 15 min wyjaśniona z logów jądra w Lokim (`{app="talos-kmsg-shipper"}`, Loki trzyma 720 h) albo z historii awarii.
- Okna planowe: cotygodniowy restart routera w poniedziałek o 03:00; codzienne zatrzymanie AdGuarda od 04:30 na czas kopii `home-backup` (wolumen RWO, kopia nie zamontuje go przy działającym AdGuardzie). Traefik tego drugiego nie widzi, bo DNS w LAN idzie poza nim.

**Rozkład na zdania:**
1. Definicja luki (próg 2 min) i jej przyczyny.
2. Dwa wyniki: dolny i górny.
3. Wyjaśnianie luk powyżej 15 min i skąd.
4. Okna planowe: router i AdGuard, i jak je potraktowano.

**Nie pisz:** luk pominiętych bez słowa; modelu routera, bo to nieistotne dla wyniku.

**Cytuj:** nic.

**Decyzja przed pisaniem:** czy restart routera i nocne zatrzymanie AdGuarda liczysz jako przestój planowy wyłączony z dostępności, czy jako niedostępność. Pytanie 6.

**Dowody:** [CLAUDE.md](../../../CLAUDE.md) (restart routera, poniedziałek 03:00; Loki `talos-kmsg-shipper`), [home-backup cronjob.yaml](../../../Kubernetes/apps/home-backup/cronjob.yaml) (`30 4 * * *`), [home-backup.sh](../../../Kubernetes/apps/home-backup/scripts/home-backup.sh) (skalowanie AdGuarda do 0), [loki.yaml](../../../Kubernetes/bootstrap/observability/config/loki.yaml) (`720h`), [6046838](https://github.com/ThePhaseless/Interstellar/commit/6046838) (Mimir zabijający się sam)

### Akapit 3: wynik (4 zdania, ~65 słów + tabela albo wykres dzienny)

**Po co:** czytelnik widzi dostępność per usługa wobec SLO 99% i najdłuższą przerwę z przyczyną. To wynik dla N4 i F1.

**Treść do przekazania:**
- Dostępność dolna i górna per usługa [autor uzupełnia po eksporcie].
- Najdłuższa przerwa z czasem i przyczyną [autor uzupełnia].
- SLO 99% oznacza dopuszczalne 1% czasu bez usługi, ok. 7,2 h na 30 dni [wniosek: rachunek].
- Usługi z metrykami Traefika w Mimirze (24 dni wstecz od 2026-12-11) [pomiar 2026-12-11]: Authentik (i jego outpost), AdGuard, Bazarr, Jellyfin, qBittorrent, Radarr, Seerr, Sonarr, Pelican (4 trasy), Pagewire, c-oop, copyparty, Immich.
- Dla AdGuarda i Pelicana Traefik widzi tylko panel: zapytania DNS i ruch serwerów gier (UDP na osobnym adresie `192.168.1.13`) idą obok Traefika, więc dla nich liczy się gotowość podów [wniosek].
- SLA usługi chmurowej tylko jako tło, jeśli w ogóle.

**Rozkład na zdania:**
1. Wynik dla wybranych usług: zakres dolny–górny (odesłanie do tabeli).
2. Najdłuższa przerwa: kiedy, ile, dlaczego.
3. Wynik wobec SLO 99% (N4) i co to mówi o F1.
4. Zastrzeżenie dla usług, których ruch omija Traefika, albo tło SLA.

**Nie pisz:** „wysoka dostępność” bez liczby; porównania z SLA bez źródła.

**Cytuj:** nic z listy. Luka 6 w `literatura.md`: SLA porównywalnej usługi niepobrane; potrzebne tylko, jeśli porównujesz.

**Decyzja przed pisaniem:** które usługi idą do tabeli. Propozycja [wniosek]: te, które zastępują usługi chmurowe z tytułu (Immich, copyparty, AdGuard, Pelican) plus Authentik, bo bez niego nie działa żadna. Pytanie 3.

**Dowody:** [plan/technologie.md](technologie.md) (N4, SLO 99%), [adguard.tf](../../../Terraform/apps/adguard.tf), [pelican-panel ingress.yaml](../../../Kubernetes/apps/pelican-panel/ingress.yaml), [CLAUDE.md](../../../CLAUDE.md) (`games.nerine.dev`: panel na Traefiku, gry UDP na `192.168.1.13`)

### Akapit 4: czego pomiar nie widzi (2 zdania, ~35 słów)

**Po co:** czytelnik dowiaduje się o granicach pomiaru, zanim przeczyta wnioski. Krótko, bo pełne ograniczenia są w podsumowaniu.

**Treść do przekazania:**
- Monitoring w tym samym klastrze → awaria klastra = luka w danych, brak zapisu niedostępności.
- Poza zasięgiem Traefika: awarie przed nim (łącze, router, rekord A, `cloudflare-ddns`).
- Brak żądań w danej godzinie ≠ dowód dostępności.
- Okres to ok. 2 miesiące (od 2026-11-17 do eksportu w styczniu) [wniosek].

**Rozkład na zdania:**
1. Ślepe miejsca: monitoring w monitorowanym klastrze i wszystko przed Traefikiem.
2. Brak ruchu i krótki okres.

**Nie pisz:** tego jako wniosku całej pracy, bo to `podsumowanie.md` część 2.

**Cytuj:** nic.

**Dowody:** [CLAUDE.md](../../../CLAUDE.md) (brak split-horizon, rekordy A z `cloudflare-ddns`), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 6, tabela kandydatów: kolumna „Czego nie widzi”)

## Część 4: awarie z historii (~180 słów)

Sprawdza N3 (naprawy przez repo czy ręcznie) i N4. F5 sprawdza część 5; z historii wynika tylko tyle, że żadna awaria nie zapisuje odtworzenia danych z kopii [wniosek z tabeli B.6].

### Akapit 1: zasada doboru (2 zdania, ~30 słów)

**Po co:** czytelnik dowiaduje się, dlaczego te dwie awarie i jak je opisano. Rola wobec części 3: uzupełnienie pomiaru dostępności, obie sprzed okresu Mimira.

**Treść do przekazania:**
- Dwie awarie, każda w tym samym układzie: objaw → przyczyna → naprawa (w kodzie czy ręcznie) → czas → wymaganie.
- Czas ze znaczników commitów: górna granica, nie pomiar [wniosek]; obie awarie sprzed 2026-11-17 → brak metryk.
- Dobór: jedna pokazuje słabość IaC (zmiana trafia wszędzie naraz), druga jego granicę (przyczyna poza kodem) [wniosek].

**Rozkład na zdania:**
1. Ile awarii, po co i czym się różnią.
2. Układ opisu i zastrzeżenie o czasie z commitów.

**Nie pisz:** historii zmian i pozostałych awarii, bo to `implementacja.md` część 7.

**Cytuj:** nic.

**Decyzja przed pisaniem:** trzecia awaria tylko kosztem innej części (ustalenie planu z 2026-12-11). Pytanie 2.

**Dowody:** [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (tabela B.6), [plan/README.md](README.md) (§0, ustalenia planu)

### Akapit 2: kubelet na wszystkich węzłach, 2026-08-19 (4 zdania, ~75 słów)

**Po co:** czytelnik widzi na przykładzie, że IaC rozsyła błąd na wszystkie węzły naraz, ale też naprawia go jedną zmianą w kodzie. Znaczenie: dowód dla N3, lekcja o ryzyku.

**Treść do przekazania:**
- Zmiana: dodanie do konfiguracji kubeleta pasm `shutdownGracePeriodByPodPriority` (kolejność zamykania podów, żeby magazyn danych wyłączał się po swoich klientach).
- Przyczyna: domyślnie w Talosie `shutdownGracePeriod` 30 s i `shutdownGracePeriodCriticalPods` 10 s; kubelet odrzuca konfigurację z pasmami, gdy któraś z tych wartości > 0.
- Objaw: kubelet w pętli restartów na wszystkich trzech węzłach; klaster w dół, z nim AdGuard → `terraform apply` bez rozwiązywania nazw backendu stanu w OCI i hosta `carbon`.
- Naprawa w kodzie: obie wartości na `0s`, potem `apply` z obejściem niedostępnego providera Proxmoxa (`-refresh=false -target=talos_machine_configuration_apply.controlplane`, stan z tamtego dnia; dzisiejszy wpis w `CLAUDE.md` podaje wariant dla modułów per węzeł, wprowadzonych dopiero 2026-10-02).
- Czas: od commita zmiany 15:21 do commita poprawki 17:10, ok. 1 h 50 min górnej granicy [wniosek].
- Wniosek: ani `-parallelism=1` (wtedy), ani dzisiejszy łańcuch modułów per węzeł nie rozkłada w czasie zmiany konfiguracji (`apply` kończy się przed restartem kubeleta) → jedna wartość kładzie wszystkie węzły naraz; bezpieczniej `-target` na jeden węzeł [wniosek z wpisów `40f9ca2` i `CLAUDE.md`].

**Rozkład na zdania:**
1. Jaka zmiana i po co.
2. Co się stało: kubelet na trzech węzłach, klaster i DNS w dół.
3. Naprawa: w kodzie, plus `apply` z obejściami; czas jako górna granica.
4. Co to mówi o IaC i o N3: błąd wszędzie naraz, naprawa przez repo.

**Nie pisz:** „przestój 1 h 50 min” jako pomiaru, bo to odstęp między commitami; pełnych poleceń `apply`.

**Cytuj:** nic.

**Dowody:** [ed3641f](https://github.com/ThePhaseless/Interstellar/commit/ed3641f) (2026-08-19 15:21, pasma), [59abe12](https://github.com/ThePhaseless/Interstellar/commit/59abe12) (17:10, wartości na zero), [40f9ca2](https://github.com/ThePhaseless/Interstellar/commit/40f9ca2) (zapis wpisu: `-parallelism=1`, `-target=talos_machine_configuration_apply.controlplane`), [feb2ee9](https://github.com/ThePhaseless/Interstellar/commit/feb2ee9) (2026-10-02, łańcuch modułów per węzeł), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.6, wiersz 2026-08-19), [CLAUDE.md](../../../CLAUDE.md) (wpis o `shutdownGracePeriodByPodPriority` i obejściach), [talos.tf](../../../Terraform/talos.tf)

### Akapit 3: konflikt IP z DHCP, 2026-09-21/22 (4 zdania, ~75 słów)

**Po co:** czytelnik widzi awarię, której przyczyna leżała poza kodem, więc IaC jej nie wykrył ani nie naprawił. Znaczenie: granica podejścia; router poza repo jako realne ryzyko.

**Treść do przekazania:**
- Objawy na węźle talos-3: znikanie stanu Ready mniej więcej co godzinę, timeouty etcd, nieudane odnowienia dzierżaw kubeleta, burze odbudów replik Longhorna; wyglądało na awarię węzła albo hypervisora.
- Przyczyna: pula DHCP routera obejmowała prawie całą podsieć (`192.168.1.2-253`); po zaplanowanym restarcie routera w poniedziałek 2026-09-21 o 03:00 dekoder TV dostał ten sam adres co talos-3. Ruch powrotny z internetu → dekoder: 100% utraty odpowiedzi DNS na talos-3, brak wychodzącego TCP, sieć lokalna sprawna.
- Doraźne gaszenie skutków (noc z 21 na 22 września): pauza odbudów Longhorna.
- Osobny problem z tego samego dnia, nie skutek DHCP: zbyt duży bufor zapisu ZFS na hoście blokował etcd i zawiesił klienta NFSv4 na talos-3 (poprawka w Ansible, commit `34899c2e`). Nie mieszać z tą awarią.
- Naprawa ręczna na routerze, poza kodem: zawężenie puli DHCP do `192.168.1.180-253` i drugi restart routera, bo zmiana puli nie odbiera wydanej dzierżawy. Potwierdzenie 2026-09-22 11:21: jedna odpowiedź ARP, utrata DNS 100% → 0%, TCP 0/5 → 5/5.
- Czas: od restartu routera (poniedziałek 03:00) do potwierdzenia (wtorek 11:21), ok. 32 h górnej granicy [wniosek]; przed okresem Mimira.
- Wniosek dla N3: router jest jedną z 6 warstw poza kodem; krok ręczny jest spisany: pula DHCP w wymaganiach wstępnych (`implementacja.md` w. 53) i we wpisie w `CLAUDE.md`.

**Rozkład na zdania:**
1. Objawy na węźle i dlaczego myliły.
2. Przyczyna: ten sam adres u dekodera po restarcie routera.
3. Naprawa ręczna na routerze i czas jako górna granica.
4. Co to mówi o granicy IaC i o N3.

**Nie pisz:** modelu routera, adresów MAC ani diagnostyki krok po kroku, bo to szczegóły bez wpływu na wynik; czasu jako zmierzonego przestoju.

**Cytuj:** nic.

**Dowody:** [9903e08](https://github.com/ThePhaseless/Interstellar/commit/9903e08) (przyczyna, start o 03:00 w poniedziałek), [67466a5](https://github.com/ThePhaseless/Interstellar/commit/67466a5) (potwierdzenie po drugim restarcie), [34899c2](https://github.com/ThePhaseless/Interstellar/commit/34899c2) i [034599f](https://github.com/ThePhaseless/Interstellar/commit/034599f) (osobny problem: ZFS i klient NFSv4), [f75a932](https://github.com/ThePhaseless/Interstellar/commit/f75a932) (pauza odbudów Longhorna), [CLAUDE.md](../../../CLAUDE.md) (wpis o puli DHCP), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.2: router „nie”; B.6)

## Część 5: trwałość (~150 słów + tabela)

Sprawdza F5 (codzienna kopia danych poza domem) według decyzji 10 z 2026-12-12. Próg: dane osobiste spełniają regułę 3-2-1 albo luka jest nazwana, a próbka odtworzona z Borga zgadza się z oryginałem bajt w bajt. Bez odbudowy, RTO i odtwarzania do PVC i baz (decyzja 3).

Pomiar (tydzień 2, 15–21.12, obok inwentarza prywatności; polecenia nie trafiają do tekstu):
1. Inwentarz kopii: dla każdej kategorii danych z tabeli 3 liczysz kopie, różne nośniki i kopie poza domem. Każdy wiersz potwierdzasz `git grep` na commicie z części 1 (pliki w „Dowody” akapitu 1) i listą archiwów z kroku 5.
2. Termin próby: poza oknem kopii. CronJoby z Borgiem mają godziny 03:00–05:00 bez `timeZone`, a kontroler liczy je w UTC: 2026-12-11 `borgbackup` ruszył o 03:00:00Z i skończył o 03:20:52Z, ostatni (`pelican-backup`) skończył o 04:45:58Z [pomiar 2026-12-12, `kubectl get cronjobs -A`, pola `lastScheduleTime` i `lastSuccessfulTime`]. Od 2026-12-12 o 05:00 UTC rusza jeszcze `games-backup` (ręczny przebieg trwał ok. 3 min [pomiar 2026-12-12]), więc start po 05:30 UTC, w dzień. `borg check` i `borg create` biorą blokadę repozytorium na wyłączność, `borg extract`, `list` i `info` współdzieloną [kod Borga 1.4.3, `archiver.py`]; nocne zadania czekają na blokadę najwyżej godzinę (`--lock-wait 3600` w `borg-backup.sh`), potem padają. Przed startem `kubectl get jobs,pods -A | grep backup` nie pokazuje nic, co działa.
3. Gdzie: jednorazowy Pod `borg-restore-test` w `utilities`. Nie Job z CronJoba: `kubectl create job --from=cronjob/borgbackup` uruchomiłby `borg-backup.sh`, czyli `create`, `prune` i `compact`, a `ttlSecondsAfterFinished: 120` skasowałby logi. Pod to wycinek `Kubernetes/apps/borgbackup/cronjob.yaml`:
   - obraz jak w `pg-dump-immich` (`postgres:19-alpine` z tym samym skrótem): ma `pg_restore`, a `apk add --no-cache borgbackup openssh-client` doinstaluje Borga tak jak skrypt kopii;
   - `BORG_PASSPHRASE` i `BORG_REPO` z sekretu `borg-secrets` (klucze `passphrase`, `repo-url`), klucz SSH `ssh-private-key` jako `/secrets/ssh/id_ed25519` z trybem 0600; sekret tworzy ESO z magazynu `bitwarden-store-generated` (w Bitwardenie `borg-passphrase`, `borg-repo-url`, `borg-ssh-private-key`);
   - `immich-upload` tylko do odczytu w `/photos` (opcjonalnie `personal-pvc` tylko do odczytu w `/external`), odtwarzanie do `emptyDir` w `/restore` z `sizeLimit` na próbkę i zrzut (zadanie kopii daje zrzutowi Immicha 5Gi);
   - `requests` i `limits` jak kontener `borgbackup`, bo pod bez nich jest BestEffort, a takie zabija najpierw OOM-kontroler Talosa (`CLAUDE.md`); `restartPolicy: Never`; bez etykiety `app.kubernetes.io/name: borgbackup`;
   - cały przebieg jako skrypt w `args` poda, wynik czytasz z `kubectl logs -f`, więc zerwana sesja `kubectl` nie przerwie Borga.
   Sprawdzone 2026-12-12: taki pod przechodzi `kubectl apply --dry-run=server` (przestrzeń `utilities` wymusza profil `baseline`, profil `restricted` daje tylko ostrzeżenie, tak jak dla podów kopii). Descheduler (co 4 h) nie usuwa podów bez kontrolera ani podów z `emptyDir`. Argo CD go nie śledzi, bo nie ma go w gicie. Odszyfrowane dane leżą na dysku węzła w domu i znikają razem z podem. Tej próby nie robisz na VPS w Oracle Cloud ani na innym komputerze poza domem, bo jawna kopia zdjęć leżałaby u obcego (N1) [wniosek]. Wariant lokalny z tymi samymi zmiennymi (`SETUP.md`, „Restore from Backups”, Prerequisites) tylko na komputerze w domu.
4. Skrypt w podzie, z `date -Is` przed każdym krokiem: `export BORG_RSH='ssh -i /secrets/ssh/id_ed25519 -o StrictHostKeyChecking=accept-new'` (port 23 jest w `BORG_REPO`); `borg --lock-wait 600 info` (rozmiar repozytorium, z niego szacunek czasu); `borg --lock-wait 600 check -v`. Kontrola segmentów idzie po stronie Hetznera, kontrola archiwów czyta tylko metadane; `--verify-data` czytałoby i odszyfrowywało wszystkie dane, więc go nie dajesz.
5. Próbka: `A=$(borg list --glob-archives 'utilities-*' --last 1 --short)`; archiwum `utilities-*` ma `photos/`, `external/`, `db-dump/immich.dump` i `authentik-dump/authentik.dump`. Immich nie układa zdjęć po miesiącach: katalog `library` jest pusty, zdjęcia leżą w `upload/<uuid użytkownika>/<00–ff>/<00–ff>/`, jeden użytkownik, 256 katalogów pierwszego poziomu, `00` ma 91 MB [pomiar 2026-12-12, `ls` i `du` w podzie Immicha]. Próbka to jeden katalog pierwszego poziomu (ok. 1/256 zdjęć) i `db-dump/immich.dump`: `U=$(ls /photos/upload)`, katalog `S` wybierasz, potem `cd /restore && borg --lock-wait 600 extract ::"$A" "photos/upload/$U/$S" db-dump/immich.dump`.
6. Porównanie plików: `cd /restore && find photos -type f -exec sha256sum {} + > /tmp/sums`, potem `cd / && sha256sum -c /tmp/sums` (każdy odtworzony plik wobec oryginału pod `/photos`); zapisujesz liczby plików, `OK` i `FAILED`. Kompletność: `comm -23` posortowanych list plików z oryginału i z próbki pokazuje pliki, których nie ma w archiwum; każdy taki plik musi mieć czas zmiany (`stat -c %z`) późniejszy niż archiwum.
7. Zrzut bazy: oryginału do porównania nie ma (zrzut powstaje w `emptyDir` zadania i znika z nim, a własne zrzuty Immicha w `backups/` są wyłączone z kopii), więc sprawdzasz czytelność: `pg_restore --list /restore/db-dump/immich.dump` kończy się kodem 0 i daje niepusty spis.
8. Koniec: `kubectl -n utilities delete pod borg-restore-test` dopiero, gdy pod ma stan `Completed` albo `Error`. Borga nie przerywasz (Ctrl-C, usunięcie poda w trakcie): na Hetznerze zostaje blokada i nocne kopie padają na `Failed to create/acquire the lock` (`CLAUDE.md`). Gdy to się stanie: najpierw `kubectl get jobs,pods -A | grep backup` (nic nie działa), dopiero potem `borg break-lock` z takiego samego poda. Listy sum mają ścieżki plików, więc zostają w podzie; do repozytorium i dodatku idą tylko liczby.

### Akapit 1: inwentarz kopii (4 zdania, ~70 słów + tabela)

**Po co:** czytelnik widzi dla każdej kategorii danych, ile ma kopii, na ilu nośnikach i czy któraś leży poza domem, czyli ocenę wobec reguły 3-2-1 (definicja we wstępie, część 3, akapit 4). Nadmiarowość, czyli RAIDZ1 i repliki Longhorna, kopią nie jest: przepada razem z oryginałem przy skasowaniu, błędzie konfiguracji albo utracie hosta [wniosek].

**Treść do przekazania:**
- Reguła 3-2-1: trzy kopie (oryginał i dwie zapasowe), dwa różne nośniki, jedna kopia poza domem (wstęp, część 3, akapit 4).
- Zdjęcia Immicha (`/Storage/Photos` na puli `Storage`, RAIDZ1 z 5 HDD) i pliki osobiste (`personal-pvc`, `/SSDStorage` na `rpool`, lustro NVMe): oryginał na ZFS i codzienna kopia Borg o 03:00 w Hetzner Storage Box BX11 (1 TB, lokalizacja `fsn1`). Wynik: 2 kopie, 1 poza domem; liczba nośników zależy od decyzji niżej. Ocena bazy wiedzy: „raczej 2-2-1” [wniosek]. Trzecia kopia, np. na telefonach: [autor uzupełnia: pytania 7 i 11].
- Bazy Immicha i Authentika: żywe bazy na wolumenach Longhorna i zrzut `pg_dump` w Borgu; zrzut ma tylko Borg. Wynik: 2 kopie, 1 poza domem.
- Konfiguracje aplikacji (PVC mediów z etykietą `backup.interstellar/enabled=true`, AdGuard, Grafana, Loki, Mimir, Traefik, CrowdSec, panel Pelicana): wolumeny Longhorna i Borg między 03:30 a 04:45. Wynik: 2 kopie, 1 poza domem.
- Biblioteka mediów `/Storage/Media` (pula ok. 10,77 TiB wobec skrzynki 1 TB): 1 kopia, nic poza domem; odtworzenie to ponowne pobranie. Celowo [autor, 2026-12-12; potwierdź w `projekt.md`, pytanie 4].
- Światy gier (wolumeny w `pelican-servers`) i skany Pagewire: oryginał w domu (Longhorn, ZFS) i codzienna kopia Borg od 2026-12-12 (`gs-<uuid>-*` o 05:00, `scans-*` o 03:00). Wynik: 2 kopie, 1 poza domem. Świat jest kopiowany na żywo; gra trzyma też własne automatyczne kopie zapisu, które trafiają do archiwum [pomiar 2026-12-12].
- Bez żadnej kopii, tylko oryginał: VM Home Assistanta, `/etc/pve`, małe PVC (`pagewire-data`, którego konfiguracja wraca z szablonu w repo, i `crowdsec-web-ui-data`).
- Co nie jest kopią [wniosek]: RAIDZ1 i repliki Longhorna (inne VM, to samo lustro NVMe `rpool`) to nadmiarowość w tym samym miejscu; migawki Storage Boxa (niedziela 06:00, najwyżej 10) to wersje tego samego repozytorium u tego samego dostawcy, więc nie druga kopia poza domem.
- Brak trzeciej kopii to świadome odstępstwo, nie przeoczenie (decyzja 13, 2026-12-12): system zostaje przy 2 kopiach, powód to koszt i skala domowa; w tabeli 3 stoi jako odstępstwo z uzasadnieniem.
- Wynik: [autor uzupełnia po pomiarze: tabela 3 i to, czy dane osobiste spełniają 3-2-1, a jeśli nie, której kopii brak].

**Rozkład na zdania:**
1. Jak liczysz (kopie, nośniki, poza domem, dla każdej kategorii) i co kopią nie jest.
2. Dane osobiste (zdjęcia, pliki, zrzuty baz): liczby i ocena wobec 3-2-1, z nazwaną luką, jeśli jest.
3. Konfiguracje aplikacji: liczby.
4. Dane bez kopii poza domem: ich wynik w tabeli (1 kopia, nic poza domem) z odesłaniem do projektu, gdzie stoi lista i powód.

**Nie pisz:** RAIDZ1 ani replik jako kopii, bo giną razem z oryginałem; „3-2-1 spełnione” bez trzeciej kopii; nazw PVC, bo wystarczą klasy danych; pór każdego CronJoba ani listy danych bez kopii z powodem, bo to `projekt.md`, część 4, akapit 2.

**Cytuj:** `krogh-dpbestflow` tylko jako odesłanie do definicji we wstępie.

**Decyzja przed pisaniem:** które brzmienie punktu „2” liczysz (luka 1 w `literatura.md`, decyzja we wstępie, część 3, akapit 4): dwa typy nośników (Krogh, US-CERT; dysk w domu i dysk u Hetznera to ten sam typ [wniosek]) czy dwa urządzenia albo „hard drive and the cloud” (NCSC, CISA). Od tego zależy, czy dane osobiste mają 2-2-1, czy 2-1-1 [wniosek].

**Dowody:** [borgbackup cronjob.yaml](../../../Kubernetes/apps/borgbackup/cronjob.yaml) (cele i wyłączenia), [media-pv.yaml](../../../Kubernetes/apps/common/media-pv.yaml) (`/Storage/Photos`, `/SSDStorage`, `/Storage/Media`), [observability backup-cronjob.yaml](../../../Kubernetes/bootstrap/observability/backup-cronjob.yaml), [media-backup cronjob.yaml](../../../Kubernetes/apps/media-backup/cronjob.yaml), [home-backup cronjob.yaml](../../../Kubernetes/apps/home-backup/cronjob.yaml), [pelican-backup cronjob.yaml](../../../Kubernetes/apps/pelican-backup/cronjob.yaml), [hetzner.tf](../../../Terraform/hetzner.tf) (`snapshot_plan`), [variables.tf](../../../Terraform/variables.tf) (`bx11`, `fsn1`), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.5: zakres i dane bez kopii), [CLAUDE.md](../../../CLAUDE.md) (RAIDZ1 puli `Storage`), [projekt.md](projekt.md) (część 4, akapit 2; pytanie 4)

### Akapit 2: próbne odtworzenie z Borga (5 zdań, ~80 słów)

**Po co:** czytelnik widzi, czy z nocnej kopii da się odzyskać dane. Do 2026-12-12 repozytorium nie miało śladu takiej próby, a procedurę przywracania usunięto z `SETUP.md` 2026-12-11 jako niewykonalną (baza wiedzy, B.5).

**Treść do przekazania:**
- Gdzie i kiedy: jednorazowy pod w klastrze, w domu, poza oknem kopii (03:00–04:46 UTC); odszyfrowane dane tylko w katalogu tymczasowym, nigdy w żywym systemie ani poza domem.
- Kroki: `borg check` całego repozytorium, odtworzenie próbki z ostatniego archiwum `utilities-*`, porównanie skrótów SHA-256 z oryginałami, sprawdzenie, czy zrzut bazy da się odczytać.
- Próbka: jeden katalog zdjęć Immicha (ok. 1/256 biblioteki, rzędu 100 MB [wniosek z katalogu `00`: 91 MB]) i ostatni zrzut bazy Immicha. [autor uzupełnia: który katalog, ile plików, rozmiar].
- Kryterium: każdy plik próbki `OK` w `sha256sum -c`; pliki z oryginału, których nie ma w archiwum, są nowsze niż archiwum; `pg_restore --list` kończy się kodem 0.
- Wynik [pomiar 2026-12-12, [proba-odtworzenia-borg.md](../knowledge-base/dane/proba-odtworzenia-borg.md)]: archiwum `utilities-2026-12-12T12:48:57`; `borg check` bez błędów w 419 s; próbka 120 plików (katalog `8a`, 288 MB), 120 zgodnych, 0 niezgodnych, 0 brakujących; `pg_restore --list` kod 0 (655 wpisów); cała próba 9 min 35 s.
- Granica [wniosek]: próbka pokazuje, że archiwum da się odszyfrować i że dla tych plików wraca to samo, co jest w domu. Nie pokazuje odtworzenia całych danych do PVC i baz ani działania usługi po odtworzeniu (dalsze prace, `podsumowanie.md`, część 3, akapit 1). Zrzut bazy sprawdzony tylko co do czytelności, bo nie ma oryginału do porównania.

**Rozkład na zdania:**
1. Gdzie i kiedy: w domu, poza oknem kopii, do katalogu tymczasowego.
2. Kroki: kontrola repozytorium, odtworzenie próbki, porównanie skrótów.
3. Co weszło do próbki i ile.
4. Wynik wobec progu F5, razem z wynikiem inwentarza z akapitu 1.
5. Czego próbka nie dowodzi.

**Nie pisz:** poleceń, bo to dodatek; „kopie działają” bez zastrzeżenia, że to próbka; czasu próby jako RTO ani RPO, bo ich nie mierzysz (decyzja 3); ścieżek i nazw plików z próbki, bo to dane osobiste.

**Cytuj:** nic. Jeśli opisujesz, co sprawdza `borg check`, potrzebny jest rozdział „borg check” dokumentacji Borga; klucz `borg-docs` w `literatura.md` ma dziś tylko § „What is BorgBackup?”.

**Decyzja przed pisaniem:** czy dla zrzutu bazy wystarczy czytelność (`pg_restore --list`), czy odtwarzasz go do tymczasowej bazy i porównujesz liczby wierszy (więcej pracy, mocniejszy wynik). Pytanie 12.

**Dowody:** [borgbackup cronjob.yaml](../../../Kubernetes/apps/borgbackup/cronjob.yaml) (obraz, sekret, zasoby, `ttlSecondsAfterFinished`), [borg-backup.sh](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh) (`--lock-wait 3600`, nazwy archiwów), [borgbackup externalsecret.yaml](../../../Kubernetes/apps/borgbackup/externalsecret.yaml), [hetzner.tf](../../../Terraform/hetzner.tf) (`borg-repo-url` z portem 23), [SETUP.md](../../../SETUP.md) („Restore from Backups”), [namespaces.yaml](../../../Kubernetes/apps/namespaces.yaml) (`utilities`: `baseline`), [descheduler policy-configmap.yaml](../../../Kubernetes/apps/descheduler/policy-configmap.yaml), [CLAUDE.md](../../../CLAUDE.md) (blokada po przerwanym Borgu, `borg break-lock`; OOM-kontroler Talosa), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.5: brak próby odtworzenia, usunięta procedura)

## Część 6: dryf (~300 słów + tabela)

Sprawdza F4 (stan w repo, dryf wykrywany i cofany), N3 (zmiany i naprawy tylko przez repo, kroki poza kodem spisane) i człon „Infrastructure as Code” z tytułu. Dwa przebiegi: tydzień 1 i tydzień 5.

Pomiar (w obu przebiegach tak samo, bez `apply`; polecenia nie trafiają do tekstu):
1. `git switch main && git pull`, czysty `git status`, `git rev-parse HEAD`.
2. `source scripts/setup-env.sh`, `export GITHUB_TOKEN="$(gh auth token)"`; w `Terraform/`: `terraform init -backend-config=backend.auto.hcl`, potem `terraform plan -detailed-exitcode -lock-timeout=10m`.
3. `./scripts/port-forward-apps.sh &`, sprawdzenie `ss -tlnp | grep -E "8989|7878|9696|8096|3000|9000"`; w `Terraform/apps/`: `terraform init -backend-config=../backend.auto.hcl`, potem ten sam `plan`.
4. Argo CD: `kubectl -n argocd get application app-of-apps -o json | jq -r '.status.sync.status, .status.health.status'` i lista zasobów z `.status.resources[]`, których `status` nie jest `Synced`.
5. Po pomiarze sprawdzić, czy równoległy job CI nie padł na blokadzie stanu (`plan` ją trzyma).

### Akapit 1: procedura (4 zdania, ~80 słów)

**Po co:** czytelnik dowiaduje się, co znaczy „dryf” i jak go zmierzono. Dryf to różnica między stanem opisanym w kodzie a stanem, który faktycznie działa (ktoś zmienił coś ręcznie albo zmiana z kodu nie weszła).

**Treść do przekazania:**
- Porównanie kodu w repo z żywym stanem w dwóch miejscach: Terraform (infrastruktura) i Argo CD (aplikacje w Kubernetesie).
- Dwa rooty Terraformu (root = osobny katalog z własnym stanem): `Terraform/` (maszyny wirtualne i Talos, Tailscale, Cloudflare, Oracle, Hetzner, GitHub, sekrety generowane) i `Terraform/apps/` (konfiguracja aplikacji: Authentik, Sonarr, Radarr, Prowlarr, Jellyfin, AdGuard, CrowdSec).
- `terraform plan -detailed-exitcode`: kod 0 = brak zmian, 1 = błąd, 2 = plan ma zmiany; te same flagi co CI (`-detailed-exitcode -lock-timeout=10m`).
- Argo CD: w repo jest jedna aplikacja, `app-of-apps`, która wdraża resztę; mierzysz jej stan (Synced/Healthy) i listę zasobów poza Synced. Cilium i Argo CD nie należą do `app-of-apps`: instaluje je Terraform, więc ich dryf pokazuje `terraform plan` z punktu wyżej, nie Argo CD.
- Pomiar tylko czyta: żadnego `apply`, oba przebiegi tą samą procedurą.

**Rozkład na zdania:**
1. Co to dryf i jakie dwa miejsca porównujesz (Terraform, Argo CD).
2. Terraform: dwa rooty, `plan` z kodem wyjścia i znaczenie kodów 0/1/2.
3. Argo CD: jedna aplikacja nadrzędna, jej stan i zasoby poza Synced.
4. Zastrzeżenie: pomiar tylko czyta, bez `apply`, dwa przebiegi tak samo.

**Nie pisz:** poleceń linijka po linijce, bo to dodatek; liczby „aplikacji Synced”, bo aplikacja jest jedna, liczy się zasoby.

**Cytuj:** `zajaczkowska-2025` (s. 37): definicja dryfu konfiguracji w IaC, gdy stan rzeczywisty odbiega od kodu przez ręczne zmiany albo aktualizacje z zewnątrz; `opengitops-v1` (zasada 4): agenty stale obserwują stan i próbują doprowadzić go do pożądanego, czyli to, co robi Argo CD.

**Dowody:** [terraform.yaml](../../../.github/workflows/terraform.yaml) (`-detailed-exitcode -lock-timeout=10m`), [terraform-apps.yaml](../../../.github/workflows/terraform-apps.yaml), [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [argocd-cm.yaml](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 2, pkt 1)

### Akapit 2: wynik (5 zdań, ~90 słów + tabela)

**Po co:** czytelnik widzi liczby z obu przebiegów: czy kod i rzeczywistość się zgadzały i co się zmieniło między tygodniem 1 a 5.

**Treść do przekazania:**
- Kod wyjścia `plan` dla każdego rootu w każdym przebiegu. Przebieg 1 (2026-12-12, `191ce85f`): `Terraform/` 0 (brak zmian), `Terraform/apps/` 2. Przebieg 2: [autor uzupełnia po pomiarze].
- Dla kodu 2: liczby dodanych, zmienionych i usuniętych zasobów z `plan` i przyczyna każdej zmiany. Przebieg 1: 0 dodanych, 1 zmieniony, 0 usuniętych: `adguard_config.main`; Terraform chce wyczyścić ustawienia DHCP AdGuarda (zakres 192.168.1.2–254, brama 192.168.1.1, dzierżawa 86400 s) i zamienić puste listy `dns.allowed_clients`/`disallowed_clients` na `null`; `adguard.tf` nie deklaruje bloków `dhcp` ani `tls` [pomiar 2026-12-12: błąd providera, nie ręczna zmiana; różnica wraca przy każdym planie; przyczyna w [dryf-przebieg-1.md](../knowledge-base/dane/dryf-przebieg-1.md)]. Przebieg 2: [autor uzupełnia].
- Argo CD: stan `app-of-apps` i zasoby poza Synced albo poza Healthy, z nazwą i przyczyną. Przebieg 1: `app-of-apps` Synced i Healthy na rewizji `191ce85f`. Przebieg 2: [autor uzupełnia].
- Różnica między przebiegami: co doszło, co zniknęło [autor uzupełnia].
- Pułapka przy odczycie: `app-of-apps` Degraded przy wszystkich zasobach Synced → zwykle nieudany CronJob (Argo CD ocenia CronJob jako niezdrowy, gdy ostatnie uruchomienie się nie udało); nieudany Job znika po 120 s, stan czyści dopiero udane uruchomienie; → nie dryf.

**Rozkład na zdania:**
1. Kody wyjścia w pierwszym przebiegu, per root.
2. Zmiany z planu z liczbami i przyczynami (albo brak zmian).
3. Stan Argo CD i zasoby poza Synced/Healthy.
4. Drugi przebieg: kody i stan Argo CD.
5. Co zmieniło się między przebiegami.

**Nie pisz:** „brak dryfu” przed wykonaniem planu; Degraded od CronJoba jako dryfu, bo to wynik kopii, nie rozjazd kodu ze stanem.

**Cytuj:** nic.

**Dowody:** [Kubernetes/AGENTS.md](../../../Kubernetes/AGENTS.md) (Degraded przez CronJob, `ttlSecondsAfterFinished: 120`), [argocd-cm.yaml](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml), [dryf-przebieg-1.md](../knowledge-base/dane/dryf-przebieg-1.md) (wynik przebiegu 1)

### Akapit 3: przyczyny i interpretacja (3 zdania, ~60 słów)

**Po co:** czytelnik dowiaduje się, skąd brały się znalezione różnice i czego dryf w ogóle nie widzi. Sens dla oceny: wykryty i wyjaśniony dryf = F4 działa, nie porażka.

**Treść do przekazania:**
- Znane przyczyny w `Terraform/apps` (stan z 2026-12-11, przed PR porządków #820): `plan` kończył się błędem providera Authentika na tokenie konta `pelican-sync` (`no value given for required property date_joined`) i pokazywał stałą zmianę `adguard_config.main` (`dns.allowed_clients`/`disallowed_clients` `[] -> null` oraz blok `tls`). PR #820 przypiął provider Authentika do wersji serwera; w przebiegu 1 błąd `date_joined` się nie pojawił [pomiar 2026-12-12]. Stała zmiana AdGuarda to błąd providera, którego aktualizacja nie usuwa (przyczyna w [dryf-przebieg-1.md](../knowledge-base/dane/dryf-przebieg-1.md)).
- Inne znane źródła dryfu: CI na `main` pada na blokadzie stanu w OCI (`412`/`404`) i nic go nie ponawia, więc scalona zmiana może zostać niezastosowana (tak było 2026-12-01 z podbiciem Talosa, #788); po aktualizacji Talosa przerwanej przez timeout providera następny `plan` pokazuje zmianę `talos_machine` w miejscu.
- Interpretacja: dryf wykryty i wyjaśniony przyczyną = F4 działa [wniosek].
- Czego dryf nie widzi: warstw poza kodem. Z 17 warstw systemu 10 odtwarza się z kodu automatycznie, 1 półautomatycznie (fundament klastra), 6 wcale: instalacja Proxmoxa i pule ZFS, sekrety ręczne w Bitwardenie, dane aplikacji, biblioteka mediów, VM Home Assistanta, router [wniosek: policzone z tabeli B.2].

**Rozkład na zdania:**
1. Przyczyny znalezionych różnic, nazwane (pelican-sync, AdGuard, CI albo to, co wyjdzie).
2. Co to mówi o F4: wykryty i wyjaśniony dryf.
3. Czego dryf nie obejmuje: liczba warstw poza kodem i ich nazwy.

**Nie pisz:** `apply` jako części pomiaru, bo pomiar tylko czyta; historii dawnych dryfów (np. „recovery” z 2026-06-23), bo to `implementacja.md` część 7.

**Cytuj:** nic.

**Decyzja (2026-12-12):** `pelican-sync` nie wymaga naprawy (błąd nie wystąpił w przebiegu 1). Stałą zmianę `adguard_config.main` autor przyjmuje jako znany błąd providera, nie błąd projektu: nie naprawia jej przed przebiegiem 2 i opisuje kod 2 z tą przyczyną.

**Dowody:** [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (§6 pkt 4: błąd `date_joined` i stała zmiana AdGuarda), [459b17a](https://github.com/ThePhaseless/Interstellar/commit/459b17a) (PR #820, przypięcie providera), [Terraform/apps/.terraform.lock.hcl](../../../Terraform/apps/.terraform.lock.hcl), [CLAUDE.md](../../../CLAUDE.md) (CI na blokadzie stanu), [10dc12a](https://github.com/ThePhaseless/Interstellar/commit/10dc12a) (#788), [Terraform/AGENTS.md](../../../Terraform/AGENTS.md) (`talos_machine` i timeout), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (tabela B.2)

### Akapit 4: co dryf mówi o IaC z tytułu (4 zdania, ~70 słów)

**Po co:** czytelnik dowiaduje się, w jakim zakresie praca sprawdziła drugi człon tytułu. To jedyne sprawdzenie IaC w pracy, więc trzeba uczciwie powiedzieć, co dowodzi, a czego nie.

**Treść do przekazania:**
- Kod 0 w obu rootach i `app-of-apps` Synced/Healthy w obu przebiegach = żywy stan w tych dwóch chwilach jest opisany w repozytorium.
- To jedyne sprawdzenie IaC w pracy: odbudowa od zera wypadła z celu (decyzja autora 2026-12-11).
- Granica: zgodność stanu z kodem ≠ dowód, że kod zbuduje system od nowa (`plan` porównuje z istniejącym stanem, nic nie buduje).
- Warstw poza kodem (6 z 17, akapit 3) dryf nie sprawdza [wniosek]; dane aplikacji sprawdza tylko próbka z części 5.

**Rozkład na zdania:**
1. Co znaczy wynik zgodny w obu przebiegach.
2. Że to jedyne sprawdzenie IaC i dlaczego (odbudowa poza celem).
3. Czego zgodność nie dowodzi: odbudowy od zera.
4. Czego dryf nie obejmuje: warstwy poza kodem.

**Nie pisz:** dryfu jako dowodu odtwarzalności; czasu odbudowy ani RTO, bo tego nie mierzysz (decyzja 2026-12-11); oceny całego celu, bo to `podsumowanie.md`.

**Cytuj:** `opengitops-v1` (zasada 4), tylko odesłanie do akapitu 1, bez nowego cytatu.

**Dowody:** [plan/README.md](README.md) (§0, decyzja 3), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.2, kolumna „Automatycznie?”)

## Pytania do autora

1. Dryf: czy przed pierwszym przebiegiem naprawiasz `pelican-sync` (błąd `date_joined`) i stałą zmianę `adguard_config.main`, czy mierzysz stan obecny i opisujesz kod 2 z przyczyną? Rozstrzygnięte 2026-12-12: `pelican-sync` nie wystąpił; AdGuard to znany błąd providera, opisany, nie naprawiany.
2. Czy dodajesz trzecią awarię (kosztem innej części)? Kandydaci: CrowdSec 2026-12-02 → 12-06 (po rotacji logu Traefika agent przestał go czytać, przez 3,5 dnia nie zadziałał żaden scenariusz oparty na logach; naprawa `poll_without_inotify`, [f2d78ea](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea)); CI 2026-12-01 (podbicie Talosa #788 scalone, `apply` padł na blokadzie stanu i nikt go nie ponowił, [10dc12a](https://github.com/ThePhaseless/Interstellar/commit/10dc12a)). Otwarte.
3. Które usługi pokazujesz w tabeli dostępności? Metryki Traefika są dla 13 aplikacji, czyli 17 usług Traefika (Authentik 2, Pelican 4) [pomiar 2026-12-11]; lista w części 3, akapit 3. Otwarte.
4. Co przepadło przy odtworzeniu `app-of-apps` przed 2026-03-07 i kiedy ([4f47a7b](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b) zapisuje tylko regułę „nigdy nie odtwarzaj zasobów Argo CD”)? Otwarte; potrzebne tylko, jeśli to ma być trzecia awaria.
5. Czy powiadomienia na Discordzie (nazwy kont, tytuły mediów) i maile przez relay Oracle to „treści” w sensie N1, czy metadane? Otwarte.
6. Czy restart routera (poniedziałek 03:00) i nocne zatrzymanie AdGuarda (od 04:30) to przestój planowy wyłączony z dostępności? Otwarte.
7. Poza repo: czy telefony domowników robią kopie zdjęć do Google lub iCloud, czy urządzenia Tuya i Aqara są nadal połączone z chmurą producentów, u kogo są skrzynki pocztowe z domeną? Otwarte; bez odpowiedzi wiersz inwentarza zostaje „[nieznane]”.
8. ~~Kryterium N1~~ ustalone 2026-12-11: żadne treści jawnie u obcych; metadane (Google przy logowaniu, Cloudflare przy DNS) dozwolone, spisane, w ograniczeniach.
9. ~~Próg N4~~ ustalony 2026-12-11: SLO 99%.
10. ~~Wariant testu odbudowy (S1, S2) i RTO~~ rozstrzygnięte 2026-12-11: odbudowa, RTO i kroki ręczne wypadają z pracy. Próbne odtworzenie próbki danych z Borga wróciło do minimum 2026-12-12 (decyzja 10, część 5).
11. Czy zdjęcia i pliki osobiste mają trzecią kopię poza Borgiem (telefony, dysk zewnętrzny, komputer)? Kopia telefonów w Zdjęciach Google albo iCloud dałaby 3-2-1, ale treść leżałaby jawnie u obcego (N1); to ta sama odpowiedź co w pytaniu 7. Otwarte; bez odpowiedzi wynik to 2 kopie z nazwaną luką.
12. Zrzut bazy w próbce: wystarczy, że `pg_restore --list` go odczyta, czy odtwarzasz go do tymczasowej bazy i porównujesz liczby wierszy? Bajt w bajt porównasz tylko pliki, bo zrzut nie ma oryginału. Otwarte.
13. Próbka zdjęć: jeden katalog pierwszego poziomu (ok. 1/256 zdjęć) zamiast miesiąca, bo Immich nie układa plików po datach; dokładasz katalog z `personal-pvc`? Otwarte.

## Rysunki i tabele

1. Inwentarz prywatności (część 2, akapit 2). Kolumny: kategoria danych | gdzie leży | kto poza domem czyta jawnie | kto widzi szyfrogram albo metadane | potwierdzone poleceniem (tak/nie). Wiersze znane dziś:
   - zdjęcia (Immich) | dom, NFS | nikt | Hetzner: szyfrogram Borg;
   - bazy aplikacji (Authentik, Immich, *arr) | dom, Longhorn | nikt | Hetzner: szyfrogram;
   - hasło Borga i klucz SSH do Storage Boxa | Bitwarden, stan Terraformu w OCI | Oracle, runnery GitHuba [wniosek] | Bitwarden: szyfrowanie end-to-end;
   - logowanie | Authentik w domu | Google (metadane), Gravatar (skrót e-maila) | brak;
   - zdarzenia kont i powiadomienia | dom | Discord | brak;
   - poczta wychodząca | Postfix w domu | Oracle (relay) [wniosek] | brak;
   - zapytania DNS | AdGuard, CoreDNS | Cloudflare, Google (metadane) | brak;
   - logi dostępu i przepływy | Loki w domu | nikt | Hetzner: szyfrogram;
   - dane CrowdSec | dom | Central API [nieznane do pomiaru] | brak;
   - sieć administracyjna | Tailscale | Tailscale: lista urządzeń, logi klientów [wniosek] | treść ruchu: WireGuard;
   - nazwy usług i domowe IP | Cloudflare DNS, logi CT, repo publiczne | każdy | brak;
   - poza repo (telefony, Tuya, Aqara, poczta) | [nieznane] | [autor uzupełnia] | [autor uzupełnia].
   Obok druga, mniejsza tabela z pomiaru 24 h: źródło (przestrzeń nazw, pod) | cel (IP, właściciel) | port | liczba przepływów | jest w inwentarzu?
2. Dostępność (część 3, akapit 3). Kolumny: usługa | SLI (żądania bez 5xx albo gotowość podów) | okres | dostępność dolna [%] | górna [%] | luki [min] | najdłuższa przerwa [min] | przyczyna. Zamiast tabeli albo obok: wykres dzienny SLI z linią 99%.
3. Kopie (część 5, akapit 1), mała. Kolumny: kategoria danych | gdzie oryginał | liczba kopii | różne nośniki | poza domem | ocena 3-2-1. Wiersze znane dziś:
   - dane osobiste (zdjęcia, pliki, zrzuty baz) | ZFS i Longhorn w domu | 2 | [zależnie od brzmienia punktu „2”] | 1 (Hetzner) | [autor uzupełnia po pytaniu 11];
   - konfiguracje aplikacji | Longhorn w domu | 2 | jak wyżej | 1 (Hetzner) | jak wyżej;
   - biblioteka mediów | ZFS w domu | 1 | 1 | 0 | celowo bez kopii;
   - światy gier i skany Pagewire | Longhorn i ZFS w domu | 2 | jak wyżej | 1 (Hetzner) | jak wyżej;
   - VM Home Assistanta, `/etc/pve` | dom | 1 | 1 | 0 | bez kopii.
   Pod tabelą: dlaczego RAIDZ1, repliki Longhorna i migawki Storage Boxa nie są kopiami (z akapitu 1). Wynik próbnego odtworzenia idzie do tekstu akapitu 2, bez osobnej tabeli.
4. Dryf (część 6, akapit 2). Kolumny: przebieg (tydzień 1 / tydzień 5, data, commit) | root (`Terraform/`, `Terraform/apps/`) | kod wyjścia | dodane / zmienione / usunięte | przyczyna każdej zmiany. Pod nią albo w tej samej tabeli dwa wiersze Argo CD: przebieg | `app-of-apps` sync | health | zasoby poza Synced (rodzaj, nazwa, przyczyna).
