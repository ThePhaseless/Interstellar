# Ściąga: omówienie wyników, część weryfikacyjna (bez kosztów)

- Rola tej części (hasła): zgodność z wymaganiami; metoda, wynik i interpretacja każdego testu; koszty osobno (08-koszty.md).
- Wymagania: element 12 „omówienie wyników” [Z100] §7; każdy test powiązany z wymaganiem [U1]; porównanie z innymi rozwiązaniami [U2]; opis pozwalający osobie spoza projektu odtworzyć system i wyniki [U12]; wyniki bez interpretacji i brak weryfikacji to typowy zarzut recenzentów [U12] [KB struktura-pracy.md §4]. Rozdział nie może mieć tylko jednego podrozdziału, a czwartego poziomu nagłówków lepiej unikać [DOD] [KB struktura-pracy.md §3].
- Orientacyjna objętość: patrz plan/README.md §2
- Uwaga do objętości: przegląd literatury nie dłuższy niż projekt i testy razem [U15] [KB struktura-pracy.md §4]. Pełne logi i surowe tabele idą do dodatku.

## Tematy, w kolejności

### Temat 0 — hasła: metoda, scenariusze, zapis sesji
Uwaga: wspólna dla testów.
- Pytania: które wymaganie sprawdza każdy test? Dlaczego te scenariusze (S1/S2), a nie S3/S4? Jak zapisano sesje (narzędzie, znaczniki czasu)? Na którym commicie `main` przeprowadzono testy?
- Fakty: scenariusze S1–S4 i rekomendacja „S1 i S2 naprawdę, S3 na zapasowych dyskach albo opisowo, S4 analitycznie” [KB odtwarzanie-i-koszty.md B.8]; mierzone wielkości: RTO, czas faz, RPO, kompletność, kroki ręczne, interwencje, przepustowość [KB odtwarzanie-i-koszty.md B.8]; zapis sesji `script -T` albo asciinema [KB struktura-pracy.md §6.1].
- Wymagania: KB nie ma numerowanych wymagań; są rozproszone w [KB technologie/03 §12] i [KB odtwarzanie-i-koszty.md B.1]. Identyfikatory wpisać według części „założenia metodyczne”.
- Cytować: Google SRE Book rozdz. 17 „Testing for Reliability” [KB struktura-pracy.md §5].

### Temat 1 — hasła: odbudowa, S1/S2, RTO, kroki ręczne
Pomiar: struktura-pracy.md §6.1.
- Sprawdza: wymaganie odtwarzalności platformy z kodu (IaC + GitOps).
- Pytania: ile warstw z B.2 wstało automatycznie, ile półautomatycznie, ile ręcznie? Ile kroków spoza runbooka trzeba było zaimprowizować? Czy `terraform apply` przy zachowanym stanie sam powtórzył bootstrap etcd? (Otwarty punkt dla S2 [KB odtwarzanie-i-koszty.md B.8]).
- Procedura (S2; S1 analogicznie dla talos-3) [KB odtwarzanie-i-koszty.md B.4, B.8]:
  1. warunki wstępne z B.8: świeży `borg create` wszystkich rodzin, `borg check`, `borg list`; `BWS_ACCESS_TOKEN` i OCI sprawdzone z innej maszyny; spisane wartości kontrolne (temat 2);
  2. wstrzymać workflowy `terraform.yaml`, `terraform-apps.yaml`, `ansible.yaml` (ich pliki: [plik `.github/workflows/`]);
  3. stacja robocza: `mise install`, `mise run install`, `source scripts/setup-env.sh`; DNS bez AdGuarda (np. `tailscale up --accept-dns=false`) [B.4 krok 0, 6b];
     - skutek S2: AdGuard to resolwer LAN i jedyny resolwer tailnetu (`override_local_dns = true`) [plik `Terraform/tailscale.tf`], [KB technologie/05 §2.4]. Dopóki istnieje martwy rekord `adguard`, tailnet dostaje jako DNS martwy adres. Po jego usunięciu (krok 5a) `terraform apply` z kroku 6 ustawi `1.1.1.1` i wyłączy split DNS dla `nerine.dev` (`try(..., "1.1.1.1")`, `adguard_exists`) [plik `Terraform/tailscale.tf`]. Klienci LAN są bez DNS do startu AdGuarda; czy router podaje zapasowy DNS: brak w KB;
     - [wniosek] powrót DNS tailnetu na AdGuarda wymaga kolejnego `terraform apply` w `Terraform/` po ponownym zapisaniu proxy `adguard`; pytanie: co pokaże `terraform plan` po usunięciu rekordów, skoro `tailscale_device_key.infra` iteruje po tych samych urządzeniach?
     - przygotować: zapasowy resolwer (publiczny DNS) albo `--accept-dns=false` na stacji roboczej i na telefonach używanych w teście; uprzedzić domowników; po teście sprawdzić, czy DNS tailnetu wskazuje na nowy adres `adguard` (krok 5a).
  4. `terraform plan` przed zniszczeniem, żeby rozstrzygnąć, czy potrzebny jest `-replace` zasobów `talos_machine` [B.8];
  5. zniszczenie VM i ZVOL-i (S1: najpierw `kubectl drain`, usunięcie członka etcd) [B.8]; zaraz potem, przed krokiem 6, zwolnienie nazw w Tailscale według bloku niżej;
  5a. zwolnienie nazw w Tailscale (S1: `talos-3`; S2: `talos-1`, `talos-2`, `talos-3`):
     - OSTRZEŻENIE: `scripts/tailscale-release-hostname.sh <nazwa> [--yes] [--min-age-hours N]` (domyślnie 24 h) nigdy nie kasuje najnowszego rekordu (kasuje tylko `.[1:]`, starsze niż próg) [plik `scripts/tailscale-release-hostname.sh`]. Tuż po zniszczeniu VM rekord martwego węzła jest jedynym, więc najnowszym: skrypt nic nie usunie, nawet z `--min-age-hours 0 --yes`;
     - nie kasować niczego po ponownym zapisaniu węzła (gdy jest już `talos-3-1`): Tailscale może użyć ponownie ID węzła, więc kasowanie usuwa świeżo zapisany węzeł, a sufiks i tak zostaje [plik `CLAUDE.md`, gotcha Tailscale];
     - kolejność: (a) przed testem dry run skryptu, a stare duplikaty (`talos-3-N`) usunąć `--yes`; (b) zniszczenie VM; (c) ponowny dry run, który wypisuje `id=` rekordów martwego węzła; (d) usunięcie wszystkich wypisanych rekordów ręcznie, po `id`: konsola administracyjna Tailscale albo `DELETE https://api.tailscale.com/api/v2/device/<id>` z tokenem OAuth, czyli to samo wywołanie, którego używa skrypt [plik skryptu]; (e) dry run musi pokazać `No records claiming '<nazwa>'.`; dopiero wtedy krok 6; (f) po zapisaniu sprawdzić nazwę węzła; jeśli ma sufiks `-1`, niczego nie kasować, tylko zapisać interwencję;
     - S2: (c)–(e) dla trzech nazw. [wniosek] W S2 znikają też urządzenia z podów: operator (`talos-operator` [plik `Kubernetes/bootstrap/tailscale-operator/kustomization.yaml`]) i proxy `adguard` [plik `Kubernetes/apps/adguard/service-tailscale.yaml`], a `Terraform/tailscale.tf` bierze `adguard_devices[0]` spośród rekordów z `hostname == "adguard"`, więc martwy rekord może zostawić DNS tailnetu na starym adresie. Te dwie nazwy sprawdzić dry runem i usunąć tak samo przed fazami bootstrapu z operatorem Tailscale. To samo dotyczy `files` (sidecar Tailscale w clips-sftp, `TS_HOSTNAME=files`, `TS_AUTH_ONCE=true` [plik `Kubernetes/apps/clips-sftp/deployment.yaml`]): stan w `clips-sftp-state` nie ma kopii, `tag:files` jest w `infra_device_tags` [plik `Terraform/tailscale.tf`], więc martwy rekord sam nie zniknie, a nowy pod zapisze się jako `files-1`. Do sprawdzenia przed testem: czy klucz z sekretu `tailscale-files-auth-key` jest jeszcze ważny (90 dni, `ignore_changes = [value]`);
  6. `time terraform apply -var talos_upgrade_gates=false` [B.4 krok 6], [plik `Terraform/variables.tf`];
  7. `scripts/generate-bitwarden-tls.sh` [B.4 krok 7];
  8. bootstrap fazami 0–4 według [plik `SETUP.md`, krok E]; faza 0 (Cilium) tylko poleceniem ze stemplem z `SETUP.md`, z drugiej powłoki, jeśli `apply` czeka na zdrowy klaster;
  9. `apply-kubernetes.sh apps`, `scripts/port-forward-apps.sh` + `Terraform/apps`, ArgoCD (kroki F–H);
  10. odtworzenie danych (temat 2), potem walidacja: `kubectl get nodes`, `talosctl health`, `kubectl get clustersecretstore bitwarden-store bitwarden-store-generated`, `kubectl -n argocd get applications` [plik `SETUP.md`, „Validation”];
  11. przed i po każdym kroku `date -Is` w logu; licznik kroków ręcznych z podziałem „z runbooka” / „improwizacja” [B.8].
- Tabela wyników (do wypełnienia):

  | Faza | Start (ISO 8601) | Koniec | Czas [min] | Kroki ręczne [szt.] | Interwencje [szt.] + przyczyna |
  |---|---|---|---|---|---|
  | `terraform apply` (VM + Talos) | | | | | |
  | faza 0 Cilium → węzły `Ready` | | | | | |
  | fazy 1–4 | | | | | |
  | ArgoCD → wszystkie aplikacje Synced/Healthy | | | | | |
  | `Terraform/apps` | | | | | |
  | odtworzenie danych | | | | | |
  | RTO całkowite (do walidacji i działania usług kontrolnych przez `https://*.nerine.dev`) | | | | | |

- Interpretacja: czy RTO mieści się w docelowym? (Wartości docelowej brak w KB.) Które interwencje wynikają z braków runbooka z B.7 (wariant „stan w OCI istnieje”, `talos_upgrade_gates=false`, DNS bez AdGuarda)? Jak wynik ma się do porównania z GitOps-owym homelabem [khuedoan/homelab] [KB struktura-pracy.md §5]?

### Temat 2 — hasła: Borg, odtworzenie, przepustowość, wartości kontrolne
Pomiar: struktura-pracy.md §6.2.
- OSTRZEŻENIE: skalowanie do zera i `pg_restore --clean` z `SETUP.md` wykonywać wyłącznie na odbudowanym klastrze (po S2) albo do osobnej, tymczasowej bazy, nigdy na produkcyjnym Authentiku ani Immichu: `--clean` usuwa obiekty bazy przed odtworzeniem, więc zły dump albo przerwanie kasuje dane produkcyjne [plik `SETUP.md`, „Restore from Backups”].
- Wariant bezpieczny (propozycja ściągi, nie ma go w `SETUP.md`): `borg extract` do katalogu tymczasowego, `pg_restore` do jednorazowej instancji Postgresa (osobny pod albo kontener poza klastrem), potem te same zapytania o wartości kontrolne (liczba zdjęć, liczba użytkowników) w bazie produkcyjnej i odtworzonej; pliki zdjęć porównać liczbą i rozmiarem. Wymagania dla instancji: dla Immicha ten sam obraz co produkcja (`ghcr.io/immich-app/postgres:17-vectorchord0.3.0-pgvectors0.3.0` [plik `Kubernetes/apps/immich/deployment.yaml`]), bo zwykły Postgres nie ma rozszerzeń wektorowych; `pg_restore` nie starszy niż `pg_dump`, który zrobił dump (`postgres:19-alpine`, format `-Fc` [plik `Kubernetes/apps/borgbackup/cronjob.yaml`]); `pg_restore --exit-on-error` i sprawdzenie kodu wyjścia, bo domyślnie idzie dalej po błędach, a wartości kontrolne mogą się zgadzać mimo częściowego odtworzenia. Pytanie: czy wynik takiego testu wystarczy jako pomiar §6.2, czy potrzebny jest test na odbudowanym klastrze?
- Sprawdza: wymaganie odtwarzalności danych aplikacji z kopii off-site.
- Pytania: czy procedura z `SETUP.md` działa bez poprawek? Ile GB i w jakim czasie przyszło z Hetznera? Czy wartości kontrolne zgadzają się przed i po? Czy bazy SQLite *arr (kopiowane na żywo) wymagały naprawy [KB technologie/04 §7]?
- Znane usterki procedury (sprawdzić w teście, opisać jako wynik):
  - `kubectl -n media cp ... sonarr-0:/config`: Sonarr jest Deploymentem, a polecenie kopiuje do poda skalowanego do zera [KB odtwarzanie-i-koszty.md B.5], [plik `Kubernetes/apps/sonarr/deployment.yaml`];
  - `immich-postgres-0` nie istnieje: Postgres Immicha to kontener `postgres` w Deploymencie Immicha (`DB_HOSTNAME: localhost`) [plik `Kubernetes/apps/immich/deployment.yaml`], [plik `SETUP.md`, „Restore a database”]; `pg_restore` czyta `/tmp/*.dump` w podzie, a `SETUP.md` nie kopiuje tam pliku;
  - kolejność `pg_restore` Authentika względem `Terraform/apps` nieopisana [KB pytania-do-autora.md „Dane i kopie”, pytanie o `pg_restore` przed/po `terraform apply`].
- Procedura: zmienne `BORG_*` z `bws secret get`, `borg list`, `borg extract --progress`, skalowanie do zera, kopia do PVC, `pg_restore --clean` [plik `SETUP.md`, „Restore from Backups”]; przepustowość z `borg extract --progress` albo liczników interfejsu [KB odtwarzanie-i-koszty.md B.8].
- Tabela wyników:

  | Aplikacja | Archiwum (nazwa) | Rozmiar [GB] | Czas extract [min] | Przepustowość [MB/s] | Wartość kontrolna przed | po | Poprawki procedury |
  |---|---|---|---|---|---|---|---|
  | Immich (zdjęcia + DB) | | | | | liczba zdjęć | | |
  | Authentik (DB) | | | | | liczba użytkowników | | |
  | Sonarr | | | | | liczba seriali | | |

- Interpretacja: czy brak udokumentowanego wcześniej testu odtworzenia [KB odtwarzanie-i-koszty.md B.5] zmienia się w dowód? Jak wypada względem Google SRE rozdz. 26 „Data Integrity” [KB struktura-pracy.md §5]?

### Temat 3 — hasła: RPO, archiwa, 3-2-1
Pomiar: struktura-pracy.md §6.3.
- Sprawdza: wymaganie kopii poza domem i ograniczonej utraty danych.
- Pytania: jaki wiek miało najnowsze archiwum każdej rodziny w chwili testu? Które dane nie mają kopii i czy to decyzja, czy luka? Ile kopii, nośników i lokalizacji naprawdę jest?
- Fakty: harmonogram 03:00–04:45, retencja 7/4/6, migawki Storage Boxa co niedzielę, maks. 10 [KB odtwarzanie-i-koszty.md B.5]; strefa CronJobów niepewna [B.5, pytanie 12] vs „UTC [wniosek]” [KB technologie/04 §7]; RPO „do ~24 h” to [wniosek] [B.5]; ocena „raczej 2-2-1” to [wniosek] [KB technologie/04 §7, „Ocena względem 3-2-1”]; dane bez kopii: `/Storage/Media`, `clips-sftp-state`, `pagewire-data`, `crowdsec-web-ui-data`, PVC serwerów gier, VM HA, `/etc/pve`, router [B.5]; zależność cykliczna: passphrase i klucz SSH tylko w Bitwardenie i stanie Terraform [KB technologie/04 §7]; wszystkie 9 CronJobów objęte alertem „Backup Not Succeeding” [KB technologie/04 §7].
- Procedura: `borg list --last 1 --format '{time}'` per prefiks (listę prefiksów wziąć z [KB technologie/04 §7], tabela); porównać z `date -Is` w chwili testu.
- Tabela wyników:

  | Rodzina archiwów | Ostatnie archiwum (czas) | Wiek w chwili testu [h] | Liczba archiwów | Objęte alertem? |
  |---|---|---|---|---|

  oraz tabela 3-2-1: kryterium, stan zmierzony, uzasadnienie.
- Interpretacja: czy zmierzone RPO zgadza się z wnioskiem ~24 h? Czy snapshoty Hetznera to trzecia kopia, czy tylko wersje tego samego repo [KB technologie/04 §7]? Dlaczego biblioteka mediów jest bez kopii (BX11 1 TB wobec ok. 10,77 TiB puli) [B.5]?
- Cytować: Ruggiero, Heckathorn, US-CERT 2012 (reguła 3-2-1, za Kroghiem); NIST SP 800-34 Rev. 1 §3.2.1 s. 17 (definicje RTO/RPO) [KB struktura-pracy.md §5].

### Temat 4 — hasła: dryf, terraform plan, ArgoCD
Pomiar: struktura-pracy.md §6.4.
- Sprawdza: wymaganie zgodności stanu rzeczywistego z repo (GitOps, IaC).
- Pytania: czy plan na czystym `main` jest pusty? Ile aplikacji ArgoCD jest Synced/Healthy? Jakie obiekty żyją poza gitem?
- Procedura: `terraform plan -detailed-exitcode` w `Terraform/` i w `Terraform/apps/` (z `scripts/port-forward-apps.sh`; kod 0 = brak zmian, 2 = zmiany) [KB struktura-pracy.md §6.4], [KB technologie/02 §11 B]; `kubectl -n argocd get applications`; udział warstw z B.2 według automatyzacji.
- Tabela: korzeń Terraform, kod wyjścia, liczba zmian (add/change/destroy), przyczyna każdej zmiany; osobno ArgoCD: liczba aplikacji ogółem / Synced / Healthy / OutOfSync z przyczyną.
- Fakty do interpretacji: „recovery” z 2026-06-23 usunął wieczny dryf [KB odtwarzanie-i-koszty.md B.6]; CrowdSec chart losował sekret przy każdym renderze, więc ArgoCD nie konwergował [KB technologie/03 §9]; odstępstwa od GitOps: ręczna faza 0 Cilium, Terraform w CI w modelu push [KB struktura-pracy.md §5]; VM HA i router poza kodem [B.2].
- Cytować: OpenGitOps Principles v1.0.0; Morris, *Infrastructure as Code* (dryf); Fowler „SnowflakeServer” [KB struktura-pracy.md §5].

### Temat 5 — hasła: porty, żądania bez sesji, NetworkPolicy, NIST SP 800-207
Pomiar: struktura-pracy.md §6.7.
- Sprawdza: wymaganie dostępu tylko po tożsamości i segmentacji wewnątrz klastra.
- Pytania: które porty są otwarte z internetu? Czy każdy host bez sesji dostaje oczekiwaną odpowiedź? Czy pod z obcej przestrzeni nazw dociera do aplikacji? Które zasady zero trust model spełnia, a które nie (materiał: LAN i pody w `clientTrustedIPs` [KB technologie/03 §12.2])?
- Procedura:
  1. skan portów z `compute` (spoza sieci Orange) na domowe IP publiczne; narzędzie i zakres portów wybiera autor (KB nie podaje);
  2. dla każdego hosta `*.nerine.dev`: żądanie bez sesji w dwóch wariantach, `curl -sI https://<host>/` (klient spoza przeglądarki) i to samo z `-H 'Sec-Fetch-Mode: navigate'` (jak przeglądarka); zapis kodu oraz nagłówków `Location` i `WWW-Authenticate` [plik `Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go`, funkcja `isBrowser`];
  3. `scripts/netpol-matrix.sh --list` (wiersze i oczekiwany wynik), potem `scripts/netpol-matrix.sh` > TSV; wynik OK/REFUSED/TIMEOUT/NODNS/MISSING [plik `scripts/netpol-matrix.sh`]; odrzucone pakiety: `hubble observe --verdict DROPPED` w agencie [KB technologie/03 §10.1].
- Oczekiwane odpowiedzi (kolumna „oczekiwane” per host; kod zależy od hosta i od nagłówków żądania) [KB technologie/03 §12.1–12.2], [pliki `Kubernetes/**/ingress.yaml`, `Kubernetes/bootstrap/observability/grafana.yaml`]:
  - hosty z middleware `authentik` (forward-auth): `add`, `argocd`, `bans`, `bazarr`, `dns`, `files`, `games`, `grafana`, `longhorn`, `print`, `prowlarr`, `qbittorrent`, `radarr`, `sonarr`, `traefik`. Bez nagłówków przeglądarki: `401` z `WWW-Authenticate: Basic realm="authentik"` (od 2026-12-06); z `Sec-Fetch-Mode` albo `Accept: text/html`: `302` do `auth.nerine.dev` [plik `Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go`];
  - `watch` (Jellyfin) i `photos` (Immich): bez forward-auth, tylko własne OIDC; kod daje aplikacja, nie Authentik; do ustalenia w teście;
  - `c-oop`: publiczny bez logowania z założenia [plik `Kubernetes/apps/c-oop/ingress.yaml`], [KB technologie/05 §2.8]; KB §12.2 go nie wymienia;
  - `auth.nerine.dev`: strona logowania Authentika, bez forward-auth; apeks `nerine.dev`: `302` do biblioteki aplikacji [plik `Kubernetes/bootstrap/authentik/ingress.yaml`];
  - `scan`: stary host, tylko przekierowanie na `print` (`scan-to-print`, usługa `noop@internal`, bez Authentika); oczekiwane przekierowanie, potem odpowiedź `print` [plik `Kubernetes/apps/pagewire/ingress.yaml`];
  - `files.nerine.dev`: anonimowy odczyt ścieżek z `skip_path_regex`: `/public`, `/personal/public` i `/.cpr/…` [plik `Terraform/apps/authentik.tf`];
  - `games.nerine.dev`: trasy bez Authentika tylko dla `ClientIP(10.244.0.0/16)`, więc z `compute` cały host jest za forward-auth [plik `Kubernetes/apps/pelican-panel/ingress.yaml`];
  - porty gier `25565-25600` omijają Traefika, CrowdSec i Authentika: należą do skanu portów, nie do tabeli HTTP.
- Tabele: (a) port, protokół, stan, usługa, oczekiwany?; (b) host, oczekiwany kod, otrzymany kod, `Location`, zgodne?; (c) wiersze netpol-matrix: źródło, cel, port, oczekiwane, wynik; (d) zestawienie z zasadami NIST SP 800-207: zasada (brzmienie z §2.1 s. 6–7, przepisać ze źródła), mechanizm w projekcie, test, wynik, odstępstwo.
- Materiał dowodowy z historii: weryfikacja z `compute` 2026-08-21 (`:80` → 301, `:443` ważny certyfikat, aplikacje 302) [KB historia/05 §3.2]; test A/B egzekwowania NetworkPolicy [commit `930e1e8`, 2026-08-19], [PR #563]; przegląd z PR #563 (qBittorrent `0.0.0.0/0`, *arr `External`) [KB technologie/03 §10]; CrowdSec ślepy do 2026-07-24 [KB technologie/03 §9]; 3,5 dnia bez odczytu logów Traefika [KB odtwarzanie-i-koszty.md B.6].
- Cytować: NIST SP 800-207 §2.1; CISA Zero Trust Maturity Model v2.0 [KB struktura-pracy.md §5].

### Temat 6 — hasła: dostępność, sonda, SLO
Pomiar: struktura-pracy.md §6.8 (opcjonalny).
- Pytania: czy sonda spoza klastra działała wystarczająco długo? Jakie SLI i SLO przyjęto? Jak potraktować przerwy planowe (testy z tematów 1–2, cotygodniowy restart routera w poniedziałki o 03:00 [KB odtwarzanie-i-koszty.md A.3])?
- Fakty: brak sondy zewnętrznej w repo; wewnętrzna metryka `up` pada razem z klastrem [KB struktura-pracy.md §6.8]; monitoring działa w klastrze, który monitoruje; niezależne są tylko smartd/ZED [KB technologie/04 §9].
- Tabela: usługa, okres [dni], liczba prób, udane, dostępność [%], najdłuższa przerwa [min], przyczyna.
- Cytować: Google SRE Book rozdz. 4 [KB struktura-pracy.md §5].

### Temat 7 — hasła: awarie, historia, B.6
- Pytania: co każda awaria mówi o odtwarzalności z gita? Które naprawiono kodem, a które ręcznie? Którą tezę o systemie każda potwierdza albo podważa?
- Materiał: tabela B.6 (przeinstalowanie hosta 2025-12 → 2026-02, odtworzenie ZVOL 2026-06, kubelet na trzech węzłach 2026-08-19, start po IOMMU 2026-08-31, konflikt DHCP 2026-09-21/22, apply bez łańcucha 2026-10-02, CI na blokadzie stanu 2026-12-01, Valheim 2026-12-02, CrowdSec 2026-12-02 → 12-06) [KB odtwarzanie-i-koszty.md B.6].
- Zastrzeżenie: czas przestoju podaje tylko wiersz CrowdSec (3,5 dnia); znaczniki commitów go nie mierzą [B.6]; czasy pozostałych awarii są pytaniem do autora [KB pytania-do-autora.md „Najpierw”, pytanie o test odtworzenia z Borga i długość przestojów].

## Ryzyka testów i jak ich uniknąć

| Ryzyko | Skutek | Jak uniknąć | Źródło |
|---|---|---|---|
| auto-apply Terraform/Ansible w CI na `main` | równoległy apply na częściowo odtworzonej infrastrukturze | wstrzymać workflowy albo nie pushować; nie ruszać `terraform-destroy.yaml` | [KB odtwarzanie-i-koszty.md B.4], [plik `CLAUDE.md`] |
| CI pada na blokadzie stanu OCI i nikt go nie ponawia | zmiana niezastosowana | po teście sprawdzić, czy apply w CI przeszedł | [plik `CLAUDE.md`] |
| restart VM bez drenażu | zawieszenie ok. 12 min na każde montowanie RWX (pomiar sprzed Cilium) | `kubectl drain <node> --ignore-daemonsets --delete-emptydir-data`, uncordon po starcie | [plik `CLAUDE.md`, Workflow] |
| Cilium przy wszystkich węzłach w cordon | zakleszczenie operatora | zostawić jeden węzeł bez cordonu | [KB odtwarzanie-i-koszty.md B.4] |
| ArgoCD usuwa obiekty Cilium spoza rewizji | brak sieci na wszystkich węzłach | `argocd-application-controller` na 0 do czasu commita na `origin/main`; faza 0 tylko poleceniem ze stemplem | [plik `CLAUDE.md`], [plik `SETUP.md`, krok E] |
| `kubectl` na `compute` przez proxy Tailscale | utrata dostępu przy pracy nad CNI | osobny kubeconfig z `talosctl kubeconfig`, adres węzła z LAN | [plik `CLAUDE.md`] |
| zmiana konfiguracji kubeleta | wszystkie węzły naraz w dół | `-target=module.talos_1` na jeden węzeł | [plik `CLAUDE.md`] |
| nazwa w Tailscale z sufiksem `-1`; skasowanie świeżo zapisanego węzła przy naprawie po fakcie | węzeł pod inną nazwą albo odcięty od tailnetu | rekord martwego węzła usunąć ręcznie po `id` między zniszczeniem VM a `terraform apply` (krok 5a); skrypt tylko listuje, bo najnowszego rekordu nie kasuje; po ponownym zapisaniu niczego nie kasować | [plik `CLAUDE.md`], [plik `scripts/tailscale-release-hostname.sh`] |
| masowa odbudowa replik Longhorna | pętla timeoutów, `emergency_ro` | pauza odbudów (`concurrent-replica-rebuild-per-node-limit=0`) | [KB odtwarzanie-i-koszty.md B.4] |
| usuwanie i ponowne tworzenie zasobów ArgoCD | utrata danych (już raz się zdarzyła) | tylko patch w miejscu | [plik `CLAUDE.md`, „Critical incident history”] |
| PVC bez kopii (Pagewire, clips-sftp, serwery gier) | trwała utrata w S2 | ręczna kopia przed testem albo zgoda na utratę | [KB odtwarzanie-i-koszty.md B.8] |
| ponowne wydawanie certyfikatów Let's Encrypt | limity wydawania | odtworzyć `acme.json` przed startem Traefika [wniosek] | [KB odtwarzanie-i-koszty.md B.8] |
| `pg_restore --clean` albo skalowanie do zera na produkcyjnym Authentiku lub Immichu | utrata danych produkcyjnych, przestój logowania dla wszystkich | test §6.2 tylko po S2 na odbudowanym klastrze albo do tymczasowej bazy (temat 2, wariant bezpieczny) | [plik `SETUP.md`, „Restore from Backups”] |
| przerwany `borg` | repo zablokowane, nocne kopie padają | sprawdzić, że żaden job nie działa, potem `borg break-lock`; testowe archiwa `verifytest-*` usunąć (`borg delete` + `borg compact`) | [plik `CLAUDE.md`] |
| skan z `compute` wyzwala scenariusze CrowdSec | ban adresu `compute`, rosnący z każdą decyzją | uwzględnić w planie skanu; sprawdzić decyzje po teście | [KB technologie/03 §9] |
| przestój dla innych użytkowników (`vips`, `photos`, `gamers`) | | uzgodnić okno | [KB odtwarzanie-i-koszty.md B.8], [KB pytania-do-autora.md „Najpierw”, pytanie o wariant testu] |

## Rysunki i tabele do przygotowania
- Oś czasu testu S2 (fazy z tematu 1, wykres Gantta albo słupki).
- Tabele wyników z tematów 1–6 (kolumny jak wyżej, surowe dane w dodatku).
- Tabela „warstwa B.2 → automatycznie / półautomatycznie / ręcznie” z wynikiem zmierzonym.
- Tabela 3-2-1 i tabela RPO per rodzina archiwów.
- Macierz netpol-matrix i zestawienie z NIST SP 800-207.
- Tabela awarii z historii (skrót B.6) z kolumną „co pokazuje”.

## Czego brakuje (pomiary, odpowiedzi autora)
- Wszystkie pomiary 1–4, 7, 8 [KB struktura-pracy.md §6].
- Wartości docelowe RTO/RPO dla klas danych: brak w KB i brak osobnego pytania w pytania-do-autora.md (do ustalenia przez autora przed testem).
- Wybór wariantu testu i dopuszczalny przestój [KB pytania-do-autora.md „Najpierw”, pytanie S1/S2/S3].
- Czasy dawnych awarii i ewentualne wcześniejsze testy Borga [KB pytania-do-autora.md „Najpierw”].
- Kolejność `pg_restore` Authentika a `Terraform/apps`; strefa czasowa CronJobów; kopia VM HA [KB pytania-do-autora.md „Dane i kopie”].
- Przechowywanie `BWS_ACCESS_TOKEN` i passphrase borg poza infrastrukturą [KB pytania-do-autora.md „Najpierw”].
- Incydent z utratą danych po odtworzeniu app-of-apps [KB pytania-do-autora.md „Incydenty”].
- Czy dopuszczalny jest brak alertów przy awarii klastra albo zewnętrzna sonda [KB pytania-do-autora.md „Dane i kopie”].
- Identyfikatory wymagań z części założeń metodycznych.
- Brzmienie zasad NIST SP 800-207 (KB podaje tylko lokalizację §2.1 s. 6–7).

## Pułapki
- Wynik bez interpretacji albo bez wymagania, które sprawdza [U1], [U12].
- Liczby z [wniosek] w KB (RPO ~24 h, „2-2-1”, ok. 4 GiB zapasu RAM) podane jako zmierzone.
- Jedno oczekiwane „302 albo 401” dla wszystkich hostów: kod zależy od hosta (forward-auth, własne OIDC, publiczny) i od nagłówków (`curl` bez nagłówków przeglądarki dostaje 401, nie 302); lista w temacie 5.
- Procedura odtwarzania przepisana z `SETUP.md` bez poprawek (Sonarr, Immich).
- Czas zawieszenia RWX (12 min) zmierzony przed Cilium.
- Czas awarii odczytany ze znaczników commitów.
- Opis narzędzi „jak w dokumentacji” zamiast wyników [U1], [U2].
- Rysunki i listingi powyżej ok. 25% pracy [U13]; pełne logi do dodatku.

## Checklista przed oddaniem tej części
- [ ] Każdy test ma wymaganie, procedurę, tabelę z jednostkami i interpretację.
- [ ] Testy przeprowadzone na wskazanym commicie `main`, z datą; logi sesji w dodatku.
- [ ] Odstępstwa od `SETUP.md` w trakcie testu opisane jako wyniki.
- [ ] RPO zmierzone dla każdej rodziny archiwów, lista danych bez kopii z decyzją autora.
- [ ] Tabela bezpieczeństwa ma kolumnę „oczekiwane” per host i odniesienie do NIST SP 800-207.
- [ ] Wartości z [wniosek] w KB albo zmierzone, albo oznaczone jako szacunek.
- [ ] CI wznowione, plan na `main` pusty, ArgoCD Synced/Healthy po teście.
- [ ] Ograniczenia (jeden host, monitoring w monitorowanym klastrze) przeniesione do wniosków.
