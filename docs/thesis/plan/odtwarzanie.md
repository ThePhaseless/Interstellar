# Przewodnik: chapters/odtwarzanie.md

Rola: weryfikacja minimum: inwentarz prywatności, dryf, test odbudowy od zera z RTO, dostępność z Mimira, awarie z historii; każdy wynik wraca do ID wymagania z [technologie.md](technologie.md) (tabela „Rysunki i tabele”). Poza minimum zostają: próbne odtworzenie z Borga poza testem odbudowy, RPO, bezpieczeństwo ([07-weryfikacja.md](07-weryfikacja.md), tematy 4, 5, 7).
Budżet: około 1500 słów (około 85 zdań) według decyzji autora 2026-12-11 ([README.md](README.md), §0): 100 + 250 + 230 + 400 + 280 + 240.
Zastępuje w wersji minimum: [07-weryfikacja.md](07-weryfikacja.md), tematy 0, 1, 2, 3, 6, 8; materiał z [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) B.2, B.6 i B.8.

Oznaczenia: [wniosek] to rozumowanie (bazy wiedzy albo tego przewodnika), nie fakt z repo; [nieznane] repo nie mówi; [pytanie do autora] wpisujesz Ty albo zdanie wypada; [pomiar 2026-12-11] to zapytanie wykonane przy pisaniu przewodnika, do powtórzenia przez Ciebie, nie wynik do pracy.

## Część 1: metoda (~100 słów)

### Akapit 1: co, kiedy, czym

- Długość: 6 zdań, ~100 słów
- Co powiedzieć: dwa nowe pomiary (test odbudowy od zera, inwentarz przepływu danych) + trzy źródła istniejące (dryf, dostępność z metryk ~2 miesięcy, awarie z historii); każdy test: wymaganie → procedura → wynik → interpretacja; testy na jednym commicie `main` z datą; zapis sesji terminala; kolejność wykonania inna niż kolejność w tekście
- Fakty:
  - cel obiecuje odtwarzalność od zera → test odbudowy w minimum, RTO to wartość zmierzona; prywatność to cel szczegółowy z miarą (decyzje autora 2026-12-11, [README.md](README.md), §0; [wstep.md](wstep.md), pytania 5–6)
  - dostępność z Grafany i Mimira zamiast osobnej sondy: decyzja autora 2026-12-08 ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8)
  - zapis sesji: `script -T timing.log sesja.log`, `date -Is` przed i po kroku, `git rev-parse HEAD` na początku ([07-weryfikacja.md](07-weryfikacja.md), temat 0 pkt 3); w logu nie wypisywać sekretów (`bws secret list`, `terraform state pull`) (tamże)
  - kolejność wykonania: eksport z Mimira i inwentarz → dryf → świeży `borg create` + `borg check` → odbudowa → odtworzenie danych → dryf drugi raz → ruch wychodzący 24 h ([07-weryfikacja.md](07-weryfikacja.md), temat 0 pkt 2)
  - eksport z Mimira przed odbudową: dane leżą na PVC `mimir-data` w Longhornie ([`Kubernetes/bootstrap/observability/mimir-pvc.yaml`](../../../Kubernetes/bootstrap/observability/mimir-pvc.yaml), l. 9), S2 niszczy wolumeny, wracają tylko z kopii Borga (`30 3 * * *`, [`Kubernetes/bootstrap/observability/backup-cronjob.yaml`](../../../Kubernetes/bootstrap/observability/backup-cronjob.yaml), l. 9, 35) [wniosek]
- Literatura: [do uzupełnienia] — testowanie niezawodności systemu (np. rozdział o testowaniu w podręczniku SRE)
- Nie pisz: wyników; RPO (poza minimum); „system jest odtwarzalny” przed wynikiem testu odbudowy

## Część 2: inwentarz prywatności (~250 słów + tabela)

Sprawdza: N1 (dane w domu, każdy przepływ na zewnątrz spisany) z [technologie.md](technologie.md). Źródło: [07-weryfikacja.md](07-weryfikacja.md), temat 1.

### Akapit 1: pytanie testu i procedura

- Długość: 7 zdań, ~130 słów
- Co powiedzieć: pytanie: kto poza autorem i użytkownikami czyta każdą kategorię danych jawnie, kto widzi tylko szyfrogram albo metadane; punkt odniesienia: chmurowy odpowiednik usługi; inwentarz z repo, każdy wiersz potwierdzony poleceniem na commicie testu; do tego pomiar ruchu wychodzącego z podów przez 24 h
- Fakty (procedura, [07-weryfikacja.md](07-weryfikacja.md), temat 1 pkt 3):
  1. każdy wiersz inwentarza: `git grep` z kolumny „Dowód”
  2. szyfrowanie kopii: `borg info "$BORG_REPO"`, oczekiwane `repokey`; repo zakładane z `borg init --encryption=repokey` ([`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh), l. 44)
  3. liczba sekretów generowanych w stanie Terraformu (bez wartości): `terraform state list | grep -cE '^(random_password|random_bytes|tls_private_key)\.'` w obu rootach
  4. ruch wychodzący: `hubble observe --to-identity world -f -o json` w agencie Cilium na każdym węźle przez 24 h, zestawienie `jq … | sort | uniq -c`, właściciel adresu z `dig -x` albo whois
  5. CrowdSec: `cscli capi status` (czy silnik wysyła sygnały do Central API) [nieznane do pomiaru]
  6. logi Certificate Transparency (np. crt.sh): oczekiwane tylko `nerine.dev` i `*.nerine.dev` [wniosek]
- Literatura: [do uzupełnienia] — suwerenność danych, inwentarz przepływu danych (definicje we `wstep.md`, tu tylko cytat)
- Nie pisz: poleceń w treści akapitu (dodatek); wyniku przed pomiarem

### Akapit 2: wynik i kryterium

- Długość: 6 zdań, ~120 słów + tabela (skrót w tekście, pełna w dodatku)
- Co powiedzieć: kategorie danych, które wychodzą z domu jawnie, i do kogo; kategorie widziane tylko jako szyfrogram; ruch wychodzący spoza inwentarza; wynik wobec kryterium N1; ograniczenia pomiaru
- Fakty (z inwentarza, [07-weryfikacja.md](07-weryfikacja.md), temat 1 pkt 1; do potwierdzenia na commicie testu):
  - kopie na Hetznerze szyfrowane po stronie klienta (`repokey`); serwer widzi rozmiar i czasy [wniosek]
  - jawnie poza domem: Google (każde logowanie, jedyne źródło logowania), Gravatar (`avatars = "attributes.avatar,gravatar,initials"`, [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf), l. 110), Discord (zdarzenia kont, powiadomienia), Cloudflare (zapytania DNS domowników: `https://1.1.1.1/dns-query`, [`Terraform/apps/adguard.tf`](../../../Terraform/apps/adguard.tf), l. 4–5), relay poczty w OCI (`RELAYHOST`, [`Kubernetes/apps/postfix/deployment.yaml`](../../../Kubernetes/apps/postfix/deployment.yaml), l. 21)
  - repo publiczne (`gh repo view --json visibility` → `PUBLIC` [pomiar 2026-12-11]): nazwy hostów i układ LAN widzi każdy, sekretów w repo nie ma
  - przecięcie [wniosek]: hasło Borga w stanie Terraformu w OCI + klucz `repokey` w repozytorium u Hetznera → dostęp do obu wystarcza do odszyfrowania kopii ([07-weryfikacja.md](07-weryfikacja.md), temat 1 pkt 2); naprawa to dalsze prace (`podsumowanie.md`)
  - Traefik: telemetria wyłączona jawnie (`--global.sendAnonymousUsage=false`, [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml), l. 122–123); pozostałe aplikacje: ustawienia domyślne, odpowiedź daje pomiar ruchu [wniosek]
  - ograniczenia: Hubble widzi ruch podów, nie hosta Talosa ani `carbon`; bez polityk L7 tylko adresy IP; 24 h pomija zadania tygodniowe [wniosek] ([07-weryfikacja.md](07-weryfikacja.md), temat 1 pkt 4)
  - poza repo (telefony, urządzenia Tuya i Aqara, skrzynki pocztowe): [nieznane]
- Nie pisz: „dane nie opuszczają domu”; [wniosek] z inwentarza jako faktu bez polecenia, które go potwierdza; nazw hostów i adresu domowego z repo
- Decyzja: kryterium zaliczenia N1, np. które kategorie nie mogą być jawne dla nikogo poza domem [pytanie do autora] ([07-weryfikacja.md](07-weryfikacja.md), temat 1 pkt 6)

## Część 3: dryf (~230 słów)

Sprawdza: F4 (stan opisany w repo, odchylenie wykrywane), N3 (odtwarzalność platformy z repo) z [technologie.md](technologie.md). Dwa przebiegi: przed testem odbudowy i po nim ([07-weryfikacja.md](07-weryfikacja.md), temat 0 pkt 2, temat 3 pkt 2.6).

### Akapit 1: procedura

- Długość: 4–5 zdań, ~80 słów
- Co powiedzieć: dwa rooty Terraformu, plan bez zmian = kod wyjścia 0; Argo CD: jedna aplikacja `app-of-apps`, więc liczysz zasoby, nie aplikacje; ani jednego `apply` w teście
- Fakty (polecenia do uruchomienia, w tej kolejności):
  1. `git switch main && git pull`, `git status` czysty, zapisz `git rev-parse HEAD`
  2. `source scripts/setup-env.sh`; `export GITHUB_TOKEN="$(gh auth token)"` ([`SETUP.md`](../../../SETUP.md), l. 85)
  3. `cd Terraform && terraform init -backend-config=backend.auto.hcl && terraform plan -detailed-exitcode -lock-timeout=10m` — kod 0 brak zmian, 1 błąd, 2 zmiany; te same flagi co CI ([`.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml), l. 204); `backend.auto.hcl` poza gitem, zapisuje go krok C ([`SETUP.md`](../../../SETUP.md), l. 120)
  4. `./scripts/port-forward-apps.sh &`, sprawdź `ss -tlnp | grep -E "8989|7878|9696|8096|3000|9000"` ([`CLAUDE.md`](../../../CLAUDE.md), Workflow); `cd Terraform/apps && terraform init -backend-config=../backend.auto.hcl && terraform plan -detailed-exitcode` ([`SETUP.md`](../../../SETUP.md), l. 191)
  5. `kubectl -n argocd get application app-of-apps -o json | jq -r '.status.sync.status, .status.health.status'`
  6. `kubectl -n argocd get application app-of-apps -o json | jq -r '.status.resources[] | select(.status != "Synced") | [.kind, .namespace, .name, .status] | @tsv'` (oba polecenia działają, [pomiar 2026-12-11]; wynik z dnia testu zapisujesz sam)
- Fakty (tło):
  - jedna `Application` w repo, `prune: true`, `selfHeal: true` ([`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), l. 22–23)
  - reguła zdrowia w Lua: `app-of-apps` = Degraded, gdy któryś zasób nie jest Synced (poza czekającymi na prune) ([`Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml), l. 15–32)
- Literatura: [do uzupełnienia] — dryf konfiguracji w IaC; ciągłe uzgadnianie stanu w GitOps (definicje we `wstep.md`, tu tylko cytat)
- Nie pisz: poleceń w treści akapitu linijka po linijce (najwyżej jeden krótki listing albo dodatek); opisu kroków budowy (to `implementacja.md`)

### Akapit 2: wynik

- Długość: 4 zdania, ~80 słów + tabela
- Co powiedzieć: kod wyjścia per root i per przebieg (przed / po odbudowie); add/change/destroy; przyczyna każdej zmiany; Argo CD: zasoby ogółem / nie-Synced, stan `app-of-apps`; kryterium F4: kod 0 w obu rootach + Synced/Healthy, każde odstępstwo wyjaśnione
- Fakty:
  - kryterium to kandydat ze ściągi, nie Twoja decyzja ([07-weryfikacja.md](07-weryfikacja.md), temat 2 pkt 3)
  - Degraded przy wszystkich zasobach Synced = zwykle ostatni przebieg CronJoba nieudany, nie dryf; per-zasobowe `health` w `status.resources` puste ([`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md), l. 272, 284)
- Nie pisz: „brak dryfu” przed uruchomieniem planu; liczb z [pomiar 2026-12-11] jako wyniku
- Decyzja: patrz akapit 3

### Akapit 3: znane przyczyny dryfu i interpretacja

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: plan `Terraform/apps` prawdopodobnie nie będzie czysty; odstępstwo opisane z przyczyną to też wynik (dryf wykryty = F4 działa); świadome wyjątki od GitOps: router, VM Home Assistanta, host Proxmoxa poza kodem
- Fakty:
  - plan referencyjny `Terraform/apps` z 2026-12-11: błąd providera Authentika na tokenie `pelican-sync` (`date_joined`), po przypięciu providera w PR porządków stan [nieznane]; stała zmiana `adguard_config.main` (`allowed_clients`/`disallowed_clients`, blok `tls`) nienaprawiona ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 4)
  - CI na `main` pada na blokadzie stanu OCI (`412`/`404`), nic nie ponawia → zmiana scalona, niezastosowana ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis „Terraform CI on `main` can fail without applying anything”)
  - historia: „recovery” z usunięciem wiecznego dryfu 2026-06-23 ([`eefc9d7`](https://github.com/ThePhaseless/Interstellar/commit/eefc9d7)); CrowdSec bez zbieżności w Argo CD do 2026-08-08 ([`7c7a702`](https://github.com/ThePhaseless/Interstellar/commit/7c7a702))
  - warstwy poza kodem: tabela B.2, 6 z 17 wierszy „nie” [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.2; [07-weryfikacja.md](07-weryfikacja.md), temat 2 pkt 1.6)
- Nie pisz: ręcznego `apply` jako części testu; plan trzyma blokadę stanu, równoległe CI padnie na `412` → po teście sprawdź CI
- Decyzja: najpierw naprawić `pelican-sync` i `adguard_config.main`, potem mierzyć (wynik czysty) albo mierzyć teraz i raportować kod 2 z przyczynami [pytanie do autora]

## Część 4: test odbudowy od zera (~400 słów + tabela faz + oś czasu)

Sprawdza: N3 (odtwarzalność od zera: RTO i liczba kroków ręcznych) z [technologie.md](technologie.md); F5 tylko w wariancie z odtworzeniem danych z Borga; F4 przez drugi przebieg dryfu. Źródło: [07-weryfikacja.md](07-weryfikacja.md), temat 3; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8.

### Akapit 1: scenariusz i warunki wstępne

- Długość: 6 zdań, ~100 słów
- Co powiedzieć: który scenariusz (S1 utrata węzła, S2 utrata klastra przy zdrowym hoście) i dlaczego; co zostaje (pule `Storage`, `SSDStage`, stan w OCI, Bitwarden); warunki wstępne; uprzedzeni domownicy i okno przestoju
- Fakty:
  - S1: VM talos-3 + ZVOL-e; S2: wszystkie 3 VM i ZVOL-e, pule zostają; S3 (host) i S4 (dom) tylko opisowo; rekomendacja S1 i S2 naprawdę, S2 najlepiej odpowiada tematowi [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8, tabela scenariuszy)
  - warunki: świeży `borg create` wszystkich rodzin + `borg check`; `BWS_ACCESS_TOKEN` i dostęp do OCI sprawdzone z innej maszyny; wstrzymane workflowy `terraform.yaml`, `terraform-apps.yaml`, `ansible.yaml` (`gh workflow disable`); DNS stacji roboczej i telefonów bez AdGuarda (jedyny resolver tailnetu); `terraform plan` przed zniszczeniem ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 1)
  - S2: PVC bez kopii Borga przepadają (`clips-sftp-state`, `pagewire-data`, `crowdsec-web-ui-data`, serwery gier w `pelican-servers`) → ręczna kopia albo zgoda na utratę (tamże)
  - S2 obejmuje odtworzenie PVC z Borga; działającej procedury przywracania w repo nie ma, sekcja „Restore from Backups” ma tylko przygotowanie i listę archiwów ([`SETUP.md`](../../../SETUP.md), l. 213; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5, ostatni akapit) → w S2 procedurę trzeba najpierw napisać [wniosek]
  - otwarte przed S2: czy `apply` przy zachowanym stanie sam powtórzy bootstrap etcd, czy potrzebny `-replace`; od tego zależy flaga `-var talos_upgrade_gates=false` [nieznane] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8, „Otwarty punkt dla S2”)
- Literatura: [do uzupełnienia] — definicja RTO (np. wytyczne planowania ciągłości działania); scenariusze testu odtworzenia
- Nie pisz: listy warunków jako procedury krok po kroku (dodatek); nazw kont innych użytkowników
- Decyzja: wariant S1 czy S2 (rekomendacja S2) i okno przestoju [pytanie do autora]

### Akapit 2: przebieg

- Długość: 6 zdań, ~110 słów
- Co powiedzieć: fazy w kolejności: zniszczenie → zwolnienie nazw w Tailscale → `terraform apply` (VM + Talos) → faza 0 Cilium → fazy 1–4 → `Terraform/apps` → Argo CD do Synced/Healthy → (S2) odtworzenie danych → walidacja; każdy krok ręczny i każda interwencja zapisane w chwili wykonania
- Fakty:
  - polecenia budowy: kroki A–H z [06-implementacja.md](06-implementacja.md), temat 2, w wariancie „stan w OCI istnieje” ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 2)
  - nazwy w Tailscale: rekord martwego węzła usunąć ręcznie po `id` między zniszczeniem a `apply`; [`scripts/tailscale-release-hostname.sh`](../../../scripts/tailscale-release-hostname.sh) zawsze zostawia najnowszy rekord, więc tu nic nie usunie; po zapisaniu węzła niczego nie kasować ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8, „Nazwy w Tailscale”; [`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis o sufiksie `-1`)
  - S2: po usunięciu rekordu `adguard` `apply` ustawia w tailnecie `1.1.1.1`, powrót na AdGuarda wymaga kolejnego `apply` [wniosek] ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 2.3)
  - faza 0 Cilium tylko poleceniem ze stemplem ([`SETUP.md`](../../../SETUP.md), krok E); przy instalacji Cilium nie wszystkie węzły w cordon ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas)
  - walidacja: [`SETUP.md`](../../../SETUP.md), „3. Validation” (l. 203) + usługi kontrolne przez `https://*.nerine.dev` (np. Jellyfin, Immich, Authentik) ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8, tabela wielkości)
  - po teście: `gh workflow enable`, dryf drugi raz, `kubectl uncordon` ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 2.6)
- Nie pisz: poleceń linijka po linijce (dodatek z zapisem sesji); opisu kroków budowy (to `implementacja.md`, tu odesłanie)

### Akapit 3: wynik: RTO, fazy, kroki ręczne

- Długość: 6 zdań, ~110 słów + tabela faz + oś czasu
- Co powiedzieć: RTO całkowite (od zniszczenia do walidacji i działania usług kontrolnych); czas każdej fazy, najdłuższa faza; liczba kroków ręcznych z podziałem „z runbooka” / „improwizacja”; liczba interwencji z przyczyną; (S2) kompletność danych na próbkach; wynik wobec N3
- Fakty:
  - definicje RTO, czasu faz, kroków ręcznych, interwencji i kompletności danych oraz sposób pomiaru (`date -Is`, `time terraform apply`, `kubectl wait`) ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8, tabela „Mierzone wielkości”)
  - kolumny tabeli: faza / start (ISO 8601) / koniec / czas [min] / kroki ręczne (runbook / improwizacja) / interwencje + przyczyna; wiersz „odtworzenie danych” tylko w S2 ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 3)
  - do tego tabela B.2 z wynikiem zmierzonym zamiast deklarowanego (tamże; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.2)
  - zmierzonej odbudowy w repo brak; to pierwszy taki pomiar ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.7, ostatnie zdanie)
- Nie pisz: RTO z innego scenariusza niż wykonany; RTO bez podziału na fazy; liczby kroków bez definicji kroku ręcznego
- Decyzja: wartości docelowe N3 (RTO, liczba kroków ręcznych) albo jawnie „bez wartości docelowej, tylko pomiar” [pytanie do autora] ([technologie.md](technologie.md), pytania do autora pkt 2)

### Akapit 4: interpretacja

- Długość: 4 zdania, ~80 słów
- Co powiedzieć: które interwencje wynikają z luk runbooka, a które z kodu; co wróciło samo z gita, co wymagało ręki; okno testu jako planowy przestój (wyłączony w części o dostępności); porównanie z innym homelabem GitOps tylko jako tło
- Fakty:
  - znane luki runbooka przed testem: wariant „stan w OCI istnieje”, flaga `talos_upgrade_gates=false` przy zachowanym stanie, DNS bez AdGuarda ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 5; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.7)
  - S1: wolumeny z repliką na talos-3 zostają z jedną kopią do końca odbudowy replik ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8, wiersz S1)
- Nie pisz: „odbudowa w pełni automatyczna”, jeśli był choć jeden krok ręczny; uogólnienia z jednego przebiegu bez zastrzeżenia

## Część 5: dostępność (~280 słów + tabela albo wykres)

Sprawdza: N4 (dostępność usług), F1 (usługi działają) z [technologie.md](technologie.md).

### Akapit 1: źródło danych i miara

- Długość: 4–5 zdań, ~80 słów
- Co powiedzieć: Mimir w tym samym klastrze; okres pomiaru = od pierwszej próbki do eksportu; SLI oparty na żądaniach (udział odpowiedzi bez 5xx na Traefiku) + gotowość podów/węzłów; `up` niedostępne
- Fakty:
  - retencja `compactor_blocks_retention_period: 90d` ([`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), l. 46) od 2026-12-01 ([`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc)); wcześniej 14 dni od 2026-03-06 ([`142f214`](https://github.com/ThePhaseless/Interstellar/commit/142f214))
  - pierwsza próbka: 2026-11-17 ok. 00:10 UTC [pomiar 2026-12-11: `count(kube_node_status_condition)` pusty 2026-11-16 12:00, niepusty od 2026-11-17 00:10]; zgodne z wnioskiem 2026-12-01 − 14 dni ([07-weryfikacja.md](07-weryfikacja.md), temat 6 pkt 1)
  - termin eksportu: najstarszy dzień wygasa ok. 2027-02-15 (2026-11-17 + 90 dni) [wniosek]; praktycznie eksport w tygodniu 5, 05–11.01, przed testem odbudowy ([README.md](README.md), §0; część 1)
  - `up` nie trafia do Mimira: lista `keep_dashboard_and_alert_metrics` jej nie ma; są `traefik_service_requests_total`, `traefik_entrypoint_requests_total`, `kube_pod_status_ready`, `kube_node_status_condition` ([`Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy), l. 179–186)
- Zapytania (działają, [pomiar 2026-12-11]; adres jak w [`Kubernetes/bootstrap/observability/config/grafana-datasources.yaml`](../../../Kubernetes/bootstrap/observability/config/grafana-datasources.yaml), l. 11):
  - nazwy usług za cały okres: `count by (service) (count_over_time(traefik_service_requests_total[90d]))`; nazwy z hashem (`media-jellyfin-<hash>@kubernetescrd`), więc filtr przez prefiks, np. `service=~"media-jellyfin-.*"`; za cały okres 16 serii (13 usług; pelican ma 4 hashe) (m.in. authentik, immich, jellyfin, copyparty, adguard, sonarr, radarr, bazarr, qbittorrent, pagewire, c-oop, pelican), w jednej chwili 8–9 → zapytanie chwilowe gubi usługi bez ruchu
  - SLI na dobę per usługa: `sum by (service) (increase(traefik_service_requests_total{code!~"5.."}[1d])) / sum by (service) (increase(traefik_service_requests_total[1d]))`
  - minuty z próbkami na dobę (luki): `count_over_time(count(kube_node_status_condition)[1d:1m])`, oczekiwane 1440
  - eksport: Grafana Explore → Inspect → Data → CSV, albo `kubectl -n observability port-forward svc/mimir 9009:9009` + `curl -G http://localhost:9009/prometheus/api/v1/query_range --data-urlencode 'query=…' --data-urlencode start=2026-11-17T00:00:00Z --data-urlencode end=… --data-urlencode step=86400 > wynik.json`; przy `step=86400` cały okres w jednym zapytaniu (ok. 50–55 punktów przy eksporcie w tygodniu 5) [wniosek]
- Literatura: [do uzupełnienia] — SLI/SLO, dostępność liczona z żądań (rozdział o SLO w podręczniku SRE)
- Nie pisz: `up` jako miary; wartości z [pomiar 2026-12-11] jako wyniku pracy

### Akapit 2: luki i okna wyłączone

- Długość: 4–5 zdań, ~80 słów
- Co powiedzieć: luka = brak próbki > 2 min [wniosek]; dwa wyniki: dolny (luka = niedostępność), górny (luka poza okresem); każdą lukę > 15 min wyjaśnić (awaria, restart Mimira, pełny PVC); okna planowe osobno, w tym okno testu odbudowy
- Fakty:
  - reguła luk i dwie granice: propozycja ściągi [wniosek] ([07-weryfikacja.md](07-weryfikacja.md), temat 6 pkt 4)
  - Mimir „zabijał się sam” do 2026-09-21 ([`6046838`](https://github.com/ThePhaseless/Interstellar/commit/6046838)) — przed okresem, ale przyczyna luk do sprawdzenia
  - cotygodniowy restart routera, poniedziałek 03:00 ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis o puli DHCP)
  - nocne zatrzymanie AdGuarda na czas kopii: CronJob `30 4 * * *` ([`Kubernetes/apps/home-backup/cronjob.yaml`](../../../Kubernetes/apps/home-backup/cronjob.yaml), l. 7), skalowanie do 0 ([`Kubernetes/apps/home-backup/scripts/home-backup.sh`](../../../Kubernetes/apps/home-backup/scripts/home-backup.sh), l. 2–3, 27); metryki Traefika tego nie widzą (DNS w LAN)
  - okno testu odbudowy: planowy przestój; po S2 metryki z tego okna nie istnieją (Mimir leży razem z klastrem) [wniosek]
  - logi jądra do wyjaśniania luk: Loki `{app="talos-kmsg-shipper"}`, retencja 720 h ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas; [`Kubernetes/bootstrap/observability/config/loki.yaml`](../../../Kubernetes/bootstrap/observability/config/loki.yaml), l. 29)
- Nie pisz: luk pominiętych bez słowa

### Akapit 3: wynik wobec wymagania

- Długość: 4 zdania, ~75 słów + tabela albo wykres dzienny
- Co powiedzieć: dostępność dolna/górna per usługa; najdłuższa przerwa z przyczyną; zestawienie z N4; odniesienie do SLA chmurowego odpowiednika tylko jako tło
- Fakty: kolumny tabeli: usługa, okres, SLI, dostępność dolna [%], górna [%], luki [min], najdłuższa przerwa [min], przyczyna ([07-weryfikacja.md](07-weryfikacja.md), temat 6 pkt 9)
- Literatura: [do uzupełnienia] — SLA usługi chmurowej porównywalnej (tylko jeśli porównujesz)
- Nie pisz: „wysoka dostępność” bez liczby i bez wartości docelowej
- Decyzja: wartość docelowa N4 (SLO) albo jawnie „bez wartości docelowej, tylko pomiar” [pytanie do autora]; które usługi w tabeli (zakres F1 z `wstep.md`)

### Akapit 4: czego pomiar nie widzi

- Długość: 2–3 zdania, ~45 słów
- Co powiedzieć: monitoring w monitorowanym klastrze → awaria klastra = luka; Traefik nie widzi łącza, routera, rekordu A, hairpin NAT; godzina bez ruchu ≠ dostępność; okres krótki (~2 miesiące)
- Fakty: ograniczenia metody ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8); „czego nie widzi” per metryka ([07-weryfikacja.md](07-weryfikacja.md), temat 6 pkt 3)
- Nie pisz: tych ograniczeń jako wniosku całej pracy (to `podsumowanie.md`, tu tylko jedno zdanie odesłania)

## Część 6: awarie z historii jako dowód (~240 słów)

Sprawdza: N3 (co wróciło z kodu, co ręcznie), N4 (przestoje przed okresem Mimira); F5 tylko negatywnie: żadna awaria z B.6 nie zapisuje odtworzenia z kopii; utrata danych przed 2026-03-07 [nieznane] (pytanie 4) [wniosek z [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.6].

### Akapit 1: zasada doboru

- Długość: 2 zdania, ~40 słów
- Co powiedzieć: 2–3 awarie z repo; dla każdej: objaw i wykrycie → przyczyna → naprawa (kod czy ręcznie) → czas → które wymaganie potwierdza albo podważa; czas z commitów to górna granica, nie pomiar
- Fakty: tylko wpis CrowdSec ma zapisany czas trwania; znaczniki commitów przestoju nie mierzą ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.6, zdanie pod tabelą)
- Nie pisz: przebiegu incydentów jako historii zmian (to `implementacja.md`)

### Akapit 2: kubelet na wszystkich węzłach, 2026-08-19

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: jedna wartość w konfiguracji węzłów → kubelet w pętli restartów na trzech węzłach → cały klaster w dół, z nim AdGuard (DNS) → Terraform nie rozwiązuje backendu stanu ani hosta → naprawa w kodzie + ręczny `apply` z obejściami; wniosek: IaC = szybki powrót, ale też awaria wszędzie naraz
- Fakty:
  - wprowadzenie pasm `shutdownGracePeriodByPodPriority` 2026-08-19 15:21 ([`ed3641f`](https://github.com/ThePhaseless/Interstellar/commit/ed3641f)); poprawka 17:10 ([`59abe12`](https://github.com/ThePhaseless/Interstellar/commit/59abe12)); zapis w dokumentacji 17:33 ([`40f9ca2`](https://github.com/ThePhaseless/Interstellar/commit/40f9ca2))
  - odstęp commitów ok. 1 h 50 min = górna granica okna awarii [wniosek]
  - obejścia: `-refresh=false`, `-target` modułów węzłów, `-var talos_upgrade_gates=false`; zmiana na jednym węźle przez `-target=module.talos_1` ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis o `shutdownGracePeriodByPodPriority`)
  - obecny stan konfiguracji: [`Terraform/talos.tf`](../../../Terraform/talos.tf), l. 119–127
- Nie pisz: „przestój 1 h 50 min” jako pomiaru

### Akapit 3: konflikt adresu IP z DHCP, 2026-09-21/22

- Długość: 4 zdania, ~65 słów
- Co powiedzieć: objawy wskazywały na węzeł (flapowanie `Ready`, timeouty etcd, burze odbudów Longhorna); przyczyna poza kodem: dekoder TV z tym samym IP z puli routera; wykrycie: dwie odpowiedzi ARP w `tcpdump`; naprawa ręczna na routerze + drugi restart routera; wniosek: granica IaC = urządzenia poza repo
- Fakty:
  - przyczyna i objawy, start po zaplanowanym restarcie routera w poniedziałek 03:00 ([`9903e08`](https://github.com/ThePhaseless/Interstellar/commit/9903e08), 2026-09-22 11:04); 2026-09-21 to poniedziałek, więc start 2026-09-21 03:00 [wniosek]
  - potwierdzenie po drugim restarcie: jedna odpowiedź ARP, utrata odpowiedzi DNS 100% → 0%, TCP z talos-3 0/5 → 5/5 ([`67466a5`](https://github.com/ThePhaseless/Interstellar/commit/67466a5), 2026-09-22 11:21)
  - pauza odbudów Longhorna w trakcie ([`f75a932`](https://github.com/ThePhaseless/Interstellar/commit/f75a932)); wygaszenie klienta NFSv4 zamiast resetu ([`1b7ad54`](https://github.com/ThePhaseless/Interstellar/commit/1b7ad54))
  - pula DHCP `192.168.1.180-253`, poza wszystkimi stałymi IP; ustawiona na routerze, nie w repo ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis o puli DHCP)
  - czas ok. 32 h (poniedziałek 03:00 → wtorek 11:21) [wniosek]; przed okresem Mimira, więc bez pomiaru
- Nie pisz: modelu routera i diagnostyki krok po kroku (szczegół, nie dowód)

### Akapit 4: trzecia awaria

- Długość: 4 zdania, ~65 słów
- Co powiedzieć (wariant A, CrowdSec 2026-12-02 → 12-06): usługi działały, ale ochrona oparta na logach milczała 3,5 dnia; wykrycie z logu agenta; naprawa w kodzie; wniosek: monitoring musi widzieć też same mechanizmy ochrony
- Co powiedzieć (wariant B, CI 2026-12-01): zmiana scalona do `main`, Terraform w CI padł na blokadzie stanu, nikt nie ponowił → dryf między gitem a infrastrukturą; wniosek: auto-apply bez ponawiania; dryf wykrywa dopiero kolejny plan (F4)
- Fakty:
  - A: agent czyta logi przez inotify; po rotacji ponowne otwarcie zawisło 2026-12-02, przez 3,5 dnia nie zadziałał żaden scenariusz oparty na logach; poprawka: odpytywanie plików ([`f2d78ea`](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea), 2026-12-06)
  - A: metryki `cs_alerts`, `cs_active_decisions` na liście Alloya ([`Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy), l. 182); `cs_alerts` w Mimirze za 2026-12-01 → 12-07 [pomiar 2026-12-11]; czy przerwę widać na wykresie [wniosek]
  - B: automatyczne scalenie aktualizacji Talosa i Kubernetesa przez Renovate ([`10dc12a`](https://github.com/ThePhaseless/Interstellar/commit/10dc12a), PR #788, 2026-12-01); CI padł na `412`/`404`; kiedy zmianę zastosowano: [nieznane] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.6; [`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis o Terraform CI na `main`)
- Nie pisz: numerów wersji z tytułu PR; „CrowdSec nie działał” (działał LAPI i bouncer, nie działały scenariusze z logów)
- Decyzja: A (jedyny zapisany czas trwania, ale wymaganie bezpieczeństwa poza tabelą minimum) czy B (wiąże się z F4, czas [nieznane]) [pytanie do autora]

## Pytania do autora

1. Dryf: naprawiasz najpierw `pelican-sync` i `adguard_config.main` (czysty wynik), czy mierzysz teraz i opisujesz kod 2 z przyczynami?
2. N4: wartość docelowa dostępności (SLO) albo jawnie „tylko pomiar, bez celu”? Które usługi idą do tabeli dostępności?
3. Trzecia awaria: CrowdSec (czas 3,5 dnia, ale bezpieczeństwo) czy CI na blokadzie stanu (F4, czas nieznany)?
4. Utrata danych po odtworzeniu `app-of-apps` przed 2026-03-07 ([`4f47a7b`](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b) zapisuje tylko regułę, nie przebieg; [`wstep.md`](wstep.md) odsyła ją tutaj): pamiętasz, co i ile danych zginęło i kiedy? Bez tego zostaje najwyżej jedno zdanie z [nieznane] albo wypada.
5. ~~Test odbudowy od zera: na pewno poza pracą?~~ Odpowiedź 2026-12-11: test wchodzi do minimum, RTO jest wartością zmierzoną ([README.md](README.md), §0).
6. Test odbudowy: wariant S1 czy S2 (rekomendacja S2) i okno przestoju uzgodnione z domownikami? W S2 dochodzi napisanie procedury odtworzenia danych z Borga (dziś jej nie ma); bez niej S2 kończy się na platformie, a F5 zostaje bez testu.
7. N3: wartości docelowe RTO i liczby kroków ręcznych, albo jawnie „tylko pomiar”?
8. N1: kryterium zaliczenia inwentarza prywatności (np. które kategorie nie mogą być jawne dla nikogo poza domem)?

## Rysunki i tabele

- Tabela inwentarza przepływu danych: kategoria / gdzie leży / kto czyta jawnie / kto widzi szyfrogram lub metadane / potwierdzone poleceniem (część 2; skrót w tekście, pełna w dodatku) + tabela ruchu wychodzącego: źródło / cel (IP, właściciel) / port / liczba przepływów / jest w inwentarzu?
- Tabela dryfu: root Terraformu / przebieg (przed / po odbudowie) / kod wyjścia / add-change-destroy / przyczyna; wiersz Argo CD: zasoby ogółem / nie-Synced / stan `app-of-apps` (część 3).
- Tabela faz testu odbudowy z RTO, krokami ręcznymi i interwencjami + oś czasu faz (wykres Gantta albo słupki) (część 4); zapis sesji do dodatku.
- Tabela dostępności z dolną i górną granicą + wykres dzienny SLI za okres od 2026-11-17 (część 5); surowy JSON/CSV z eksportu do dodatku.
- Tabela awarii: data / objaw i wykrycie / naprawa (kod / ręcznie) / czas (z oznaczeniem: zapisany czy górna granica z commitów) / wymaganie (część 6).
