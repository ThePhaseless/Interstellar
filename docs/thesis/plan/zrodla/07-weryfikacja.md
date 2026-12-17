# Ściąga: Weryfikacja (część „omówienie wyników”: testy i pomiary, bez kosztów)

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [weryfikacja.md](../weryfikacja.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): czy system ma cechy z celu pracy; każdy test: cecha i wymaganie, metoda, wynik, interpretacja; kolejność tematów według ważności cech u autora: prywatność, odtwarzalność, trwałość danych, dostępność, na końcu bezpieczeństwo dostępu.
- Granice z innymi częściami:
  - cechy, ich kolejność i kryterium kosztu: opisane w [plan/02](02-cel-i-zakres.md), „Ustalenia autora”; tu tylko pomiar;
  - wymagania F1–F9, N1–N10 i wybór metody weryfikacji: opisane w [plan/04](04-zalozenia-wymagania-technologie.md), tematy 2–3 i 9; tu wykonanie i wynik;
  - architektura (droga żądania, podział dom / chmura, sekrety): opisane w [plan/05](05-projekt.md); tu tylko to, co test sprawdza;
  - kroki budowy A–E, polecenia bootstrapu i rozbieżności `SETUP.md`: opisane w [plan/06](06-implementacja.md), temat 2; tu tylko to, co dochodzi przy teście (przygotowanie, niszczenie, nazwy w Tailscale, pomiar czasu);
  - problemy i poprawki jako historia zmian: [plan/06](06-implementacja.md), temat 5; tu awarie z historii tylko jako dowód o odtwarzalności (temat 8);
  - pobór mocy, energia, CSV w [`dane/`](../../knowledge-base/dane), wszystkie koszty: [plan/08](08-koszty.md);
  - ocena celu, ograniczenia, dalsze prace: [plan/09](09-wnioski.md).
- Stan repo, na którym sprawdzono fakty: `main` na [`cf37e429`](https://github.com/ThePhaseless/Interstellar/commit/cf37e429) (2026-12-08); poza `docs/` identyczny z [`20e95910`](https://github.com/ThePhaseless/Interstellar/commit/20e95910) [wniosek: `git diff --stat 20e95910 HEAD -- . ':!docs'` jest pusty]. Testy wykonuje się na commicie z dnia testu; zapisać go. Ściąga opisuje już stan po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)): sekrety ręczne tylko czytane przez Terraform, krok A z `backend_override.tf`, bramka Longhorna tylko przed aktualizacją węzła w miejscu, `SETUP.md` bez poleceń odtwarzania aplikacji; fakty zmienione przez ten PR sprawdzono w plikach 2026-12-11.
- Wymagania: element 12 „omówienie wyników” [Z100] §7; każdy test powiązany z wymaganiem [U1]; porównanie z innymi rozwiązaniami [U2]; opis, z którego osoba spoza projektu odtworzy system i wynik [U12]; wynik bez interpretacji i brak weryfikacji to typowe zarzuty recenzentów [U12]; rozdział bez pojedynczego podrozdziału, bez czwartego poziomu nagłówków [DOD] [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3, §4]. Przegląd literatury nie dłuższy niż projekt i testy razem [U15]. Pełne logi i surowe tabele do dodatku.
- Objętość: patrz [plan/README.md](../README.md) §2.
- Oznaczenia jak w KB: [plik], [commit], [PR] sprawdzone w repo; [źródło] strona zewnętrzna z datą dostępu; [wniosek] rozumowanie; [nieznane] repo nie mówi.

## Tematy, w kolejności w tekście

### Temat 0 — hasła: metoda wspólna, kolejność testów, zapis sesji

Punkty do napisania:

1. Mapa: cecha z [plan/02](02-cel-i-zakres.md) → wymaganie z [plan/04](04-zalozenia-wymagania-technologie.md) → pomiar z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6] → temat tutaj:

   | Cecha (kolejność autora) | Wymagania (ID z plan/04) | Pomiar §6 | Temat |
   | --- | --- | --- | --- |
   | prywatność | N1, N2 (sekrety w stanie Terraformu) | brak w §6, nowy | 1 |
   | odtwarzalność | F6, N4 (N10 pośrednio); F5, N3, N4 | 4, 1 | 2, 3 |
   | trwałość danych | F8; F7, N5, N6 (alert kopii: F9) | 2, 3 | 4, 5 |
   | dostępność | N7 | 8 | 6 |
   | bezpieczeństwo dostępu (autor: „daje już podejście”, test i tak potrzebny) | F2, F3, F4, N8; F1 (hosty odpowiadają) | 7 | 7 |

   Identyfikatory w plan/04 to kandydaci; brzmienie wymagań ustala autor.
2. Kolejność wykonania różni się od kolejności w tekście:
   1. bez ingerencji, od razu: eksport danych dostępności z Mimira (temat 6), inwentarz prywatności (temat 1), historyczne RPO z Mimira (temat 5, punkt 3);
   2. dryf na obecnym klastrze, przed odbudową (temat 2), bo odbudowa zmienia stan;
   3. `borg list` dla RPO, potem świeży `borg create` wszystkich rodzin i `borg check` jako warunek S2 (tematy 5, 3);
   4. odbudowa S2 albo S1 (temat 3);
   5. odtworzenie danych z Borga na odbudowanym klastrze (temat 4);
   6. dryf drugi raz, na odbudowanym klastrze (temat 2);
   7. bezpieczeństwo (temat 7), też na odbudowanym klastrze: sprawdza przy okazji, że model dostępu wraca z gita;
   8. ruch wychodzący z podów przez 24 h (temat 1).
   Tygodnie w harmonogramie: [plan/README.md](../README.md) §4.
3. Zapis sesji: `script -T timing.log sesja.log` albo asciinema; `date -Is` przed i po każdym kroku; na początku `git rev-parse HEAD` i `mise ls` (wersje narzędzi) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6.1]. Zapis terminala łapie każdy wypisany sekret (`bws secret list --output json` zwraca wartości wszystkich sekretów, a funkcja `bws_get` z [`SETUP.md`](../../../../SETUP.md), „Restore from Backups”, tylko filtruje ten wynik; `terraform state pull`), więc takich poleceń nie wypisywać na ekran albo wyciąć z logu przed dodatkiem.
4. Liczniki przy każdym teście: kroki ręczne z podziałem „z runbooka” / „improwizacja”, interwencje naprawcze z przyczyną [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8].
5. Kryteria zaliczenia ustala autor przed testem; dziś w [plan/04](04-zalozenia-wymagania-technologie.md) tematy 2–3 wartości docelowe N1, N3, N4, N5, N7 i składniki N9 to [od autora].
6. Status: z pomiarów §6 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6] istnieje tylko pomiar 5 (pobór mocy, 2026-11-07 → 2026-12-08, [plan/08](08-koszty.md) temat 2); pomiarów tej części brak. Dostępne już dziś: metryki w Mimirze od ok. 2026-11-17 [wniosek, temat 6], logi Lokiego z 30 dni, tabela awarii [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.6].
7. Cytować: Google SRE Book rozdz. 17 „Testing for Reliability” [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 1 — hasła: prywatność, przepływ danych, kto widzi co

Sprawdza: cecha nr 1 autora; N1, częściowo N2. Pytanie testu: kto poza autorem i użytkownikami może odczytać każdą kategorię danych w postaci jawnej, a kto widzi tylko szyfrogram albo metadane. Punkt odniesienia: chmurowy odpowiednik usługi (np. Zdjęcia Google czytają zdjęcia jawnie); wybór odniesienia otwarty w [plan/02](02-cel-i-zakres.md).

Punkty do napisania:

1. Inwentarz przepływu danych (stan `main`, do sprawdzenia wiersz po wierszu):

   | Kategoria danych | Gdzie leży | Kto poza autorem czyta jawnie | Kto widzi tylko szyfrogram lub metadane | Dowód |
   | --- | --- | --- | --- | --- |
   | zdjęcia (Immich), biblioteka osobista | dom: NFS `/Storage/Photos`, `/SSDStorage` | nikt [wniosek z tabeli] | Hetzner: archiwa Borg szyfrowane po stronie klienta (`borg init --encryption=repokey`); serwer nie widzi hasła, klucza ani plików [źródło: https://borgbackup.readthedocs.io/en/stable/usage/init.html, dostęp 2026-12-08]; widzi rozmiar, czasy i adres źródła [wniosek] | [`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh) (`borg init --encryption=repokey`), [`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../../Kubernetes/apps/borgbackup/cronjob.yaml) (`utilities:/photos /external /db-dump /authentik-dump`) |
   | bazy aplikacji (konta Authentika, baza Immicha, SQLite *arr) | dom: Longhorn na `rpool` | nikt [wniosek] | Hetzner jak wyżej (zrzuty `pg_dump -Fc` w archiwum `utilities-`) | [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7] |
   | hasło repozytorium Borg i klucz SSH do Storage Boxa | Bitwarden SM; stan Terraformu w OCI; Secret w klastrze | Oracle (stan w buckecie `tf-state`, bez `kms_key_id`, czyli klucze zarządzane przez OCI [wniosek]); GitHub (runnery `ubuntu-latest` czytają stan przy `plan` w CI [wniosek]) | Bitwarden: szyfrowanie end-to-end, „Bitwarden team members can't see your secrets” [źródło: https://bitwarden.com/help/secrets-manager-overview/, dostęp 2026-12-08] | `random_password.borg_passphrase`, `tls_private_key.borg_ssh_key` w [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf); Terraform trzyma takie wartości w stanie jawnie: „Terraform stores those secrets in its state and plan files” [źródło: https://developer.hashicorp.com/terraform/language/manage-sensitive-data, dostęp 2026-12-08]; bucket w [`Terraform/oracle.tf`](../../../../Terraform/oracle.tf); plan w CI szyfrowany `gpg --symmetric` [`.github/workflows/terraform.yaml`](../../../../.github/workflows/terraform.yaml) |
   | pozostałe sekrety generowane (hasła baz, tokeny; od PR porządków z 2026-12-11 także klucze API Sonarra, Radarra i Prowlarra, `random_bytes.<app>_api_key`) | jak wyżej | jak wyżej | jak wyżej | [`Terraform/secrets.tf`](../../../../Terraform/secrets.tf) |
   | tożsamość i logowanie | Authentik w domu | Google: każde logowanie (jedyne źródło logowania, „Google-only authentication flow” [commit [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec)]); Gravatar: skrót adresu e-mail użytkowników bez zdjęcia z Google (`avatars = "attributes.avatar,gravatar,initials"`) [wniosek: obrazek pobiera przeglądarka z serwera Gravatara] | brak | [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf), `authentik_system_settings.default` |
   | zdarzenia kont i powiadomienia | dom | Discord: zdarzenia Authentika (utworzenie i usunięcie konta, zmiana hasła, nieudane logowanie) z nazwą konta; powiadomienia Sonarra i Radarra (tytuły pobranych pozycji); alerty Grafany; smartd i ZED z hosta | brak | [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf) (`authentik_event_transport.discord`, `discord_event_rules`), [`Terraform/apps/servarr.tf`](../../../../Terraform/apps/servarr.tf), [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml) (`contactPoints`), [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml) |
   | poczta wychodząca (alerty Grafany, Immich) | dom: Postfix w `utilities` | Oracle: OCI Email Delivery jako relay (adres relaya w sekrecie `smtp-credentials`; dostawcę podaje KB) [wniosek: treść maili przechodzi przez relay] | brak | [`Kubernetes/apps/postfix/deployment.yaml`](../../../../Kubernetes/apps/postfix/deployment.yaml) (`RELAYHOST`), [`Terraform/email.tf`](../../../../Terraform/email.tf), [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2] |
   | zapytania DNS domowników | AdGuard w klastrze; dziennik zapytań lokalnie, poza kopią (`querylog.json*` wykluczony) | Cloudflare: resolver nadrzędny `https://1.1.1.1/dns-query`, `https://1.0.0.1/dns-query` widzi każdą domenę [wniosek] | brak | [`Terraform/apps/adguard.tf`](../../../../Terraform/apps/adguard.tf), [`Kubernetes/apps/home-backup/scripts/home-backup.sh`](../../../../Kubernetes/apps/home-backup/scripts/home-backup.sh) |
   | zapytania DNS podów | CoreDNS | Cloudflare (1.1.1.1) i Google (8.8.8.8) jako resolvery węzłów | brak | [`CLAUDE.md`](../../../../CLAUDE.md), gotcha „Pods resolve `*.nerine.dev`…” |
   | logi dostępu (IP, User-Agent, GeoIP), przepływy Hubble | Loki w domu: 720 h, przepływy Hubble 168 h; kopia `observability-loki-` | nikt [wniosek] | Hetzner (szyfrogram) | [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §9], [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../../Kubernetes/bootstrap/traefik/kustomization.yaml) (`accessLog`, `User-Agent: keep`) |
   | adresy atakujących i scenariusze CrowdSec | LAPI w domu | CrowdSec (Central API), jeśli silnik jest zapisany do CAPI; repo niczego tu nie wyłącza [wniosek: `git grep -i 'capi\|online_api'` pusty w `Kubernetes/bootstrap/crowdsec`]; do sprawdzenia `cscli capi status` | brak | [`Kubernetes/bootstrap/crowdsec/values.yaml`](../../../../Kubernetes/bootstrap/crowdsec/values.yaml), [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §9] |
   | sieć administracyjna | Tailscale | serwer koordynacyjny Tailscale: lista urządzeń, nazwy, tagi, adresy; logi klientów idą domyślnie do `log.tailscale.com`, wyłącza je `--no-logs-no-support` / `TS_NO_LOGS_NO_SUPPORT` [źródło: https://tailscale.com/kb/1011/log-mesh-traffic, dostęp 2026-12-08]; repo tego nie ustawia [wniosek: `git grep -i 'no-logs\|NO_LOGS'` pusty] | treść ruchu: szyfrowana WireGuardem [wniosek] | [`Tailscale/policy.hujson`](../../../../Tailscale/policy.hujson), [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf) |
   | publiczny adres domu i nazwy usług | Cloudflare DNS | każdy: rekordy A apeksu i wildcard z `proxied = false` podają domowe IP | brak | [`Terraform/cloudflare.tf`](../../../../Terraform/cloudflare.tf) l. 33, 48; [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §5.1] |
   | certyfikaty TLS | Traefik (`acme.json`) | każdy w logach Certificate Transparency; wszystkie 22 bloki `tls` w IngressRoute i entrypoint `websecure` proszą o ten sam certyfikat `nerine.dev` + `*.nerine.dev`, więc nazwy pojedynczych hostów do logów CT nie trafiają [wniosek] | brak | [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../../Kubernetes/bootstrap/traefik/kustomization.yaml), [`Kubernetes/apps/sonarr/ingress.yaml`](../../../../Kubernetes/apps/sonarr/ingress.yaml) (wzór) |
   | konfiguracja infrastruktury | GitHub, repo publiczne (`gh repo view --json visibility` → `PUBLIC`) | każdy: nazwy hostów, układ LAN, grupy, schemat kopii; sekretów w repo nie ma (Bitwarden) | brak | [`Terraform/cloudflare.tf`](../../../../Terraform/cloudflare.tf) (komentarz „`content` is only a seed”: w pliku jest adres domowy z dnia zapisu; w pracy go nie podawać) |
   | telemetria aplikacji | brak | Traefik: wyłączona jawnie (`--global.checkNewVersion=false`, `--global.sendAnonymousUsage=false`); pozostałe aplikacje: repo nie zmienia domyślnych ustawień [wniosek: `git grep -i 'telemetry\|analytics\|reporting'` bez ustawień], więc odpowiedź daje pomiar z punktu 3 | brak | [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../../Kubernetes/bootstrap/traefik/kustomization.yaml) |
   | poza repo: telefony (kopie do Google/iCloud?), urządzenia Tuya i Aqara, skrzynki pocztowe | brak | [nieznane] | brak | pytania w „Od ciebie” |

2. Przecięcie dwóch wierszy tabeli [wniosek]: hasło Borga jest w stanie Terraformu (OCI), a klucz `repokey` w repozytorium u Hetznera, więc dostęp do obu wystarcza do odszyfrowania kopii. Szyfrowanie end-to-end Bitwardena tego nie zmienia. Zmniejszyć to mogłyby wartości ulotne Terraformu (`ephemeral`, write-only), które „Terraform omits … from state and plan files entirely” [źródło: https://developer.hashicorp.com/terraform/language/manage-sensitive-data, dostęp 2026-12-08]; to materiał do [plan/09](09-wnioski.md) (dalsze prace), nie do tej części.
3. Procedura:
   1. inwentarz: każdy wiersz tabeli potwierdzić poleceniem `git grep` z kolumny „Dowód” na commicie testu;
   2. szyfrowanie kopii: zmienne z [`SETUP.md`](../../../../SETUP.md), „Restore from Backups”, Prerequisites, potem `borg info "$BORG_REPO"`; oczekiwane `Encrypted: Yes (repokey)` [wniosek: format wyjścia Borga 1.4];
   3. sekrety w stanie (bez wartości): `cd Terraform && terraform state list | grep -cE '^(random_password|random_bytes|tls_private_key)\.'` oraz to samo w `Terraform/apps` (`random_bytes` od PR porządków z 2026-12-11: trzy klucze API *arr w [`Terraform/secrets.tf`](../../../../Terraform/secrets.tf));
   4. ruch wychodzący z podów przez 24 h, Hubble w agencie na każdym węźle (lokalny socket, bez certyfikatu [`CLAUDE.md`](../../../../CLAUDE.md), gotcha Hubble TLS): `for p in $(kubectl -n kube-system get pods -l k8s-app=cilium -o name); do kubectl -n kube-system exec "$p" -c cilium-agent -- hubble observe --to-identity world -f -o json > "egress-${p##*/}.json" & done`; zestawienie `jq -r '.flow | [.source.namespace, .source.pod_name, .IP.destination, (.l4.TCP.destination_port // .l4.UDP.destination_port)] | @tsv' egress-*.json | sort | uniq -c` [wniosek: sprawdzić ścieżki pól na jednej linii]; właściciel adresu z `dig -x` albo whois;
   5. CrowdSec: `kubectl -n crowdsec exec deploy/crowdsec-lapi -- cscli capi status` (nazwa Deploymentu z `releaseName: crowdsec` [wniosek]);
   6. certyfikaty: wyszukiwarka logów CT (np. crt.sh) dla domeny; oczekiwane tylko `nerine.dev` i `*.nerine.dev`.
4. Ograniczenia pomiaru z punktu 3.4 [wniosek]: Hubble widzi ruch podów; ruchu usług hosta Talosa (np. rozszerzenie Tailscale) i hosta `carbon` nie widzi albo widzi jako `host`; bez polityk L7 nie ma nazw DNS, tylko adresy IP; 24 h pomija zadania tygodniowe (np. odświeżanie huba CrowdSec we wtorek 02:15 [`Kubernetes/bootstrap/crowdsec/hub-refresh-cronjob.yaml`](../../../../Kubernetes/bootstrap/crowdsec/hub-refresh-cronjob.yaml)).
5. Co zapisać: tabela z punktu 1 z kolumną „potwierdzone poleceniem”; tabela ruchu wychodzącego: źródło (przestrzeń nazw, pod), cel (IP, właściciel), port, liczba przepływów, jest w inwentarzu?
6. Kryterium: brak (N1: kryterium [od autora] w [plan/04](04-zalozenia-wymagania-technologie.md) temat 3). Do ustalenia przez autora przed testem, np. które kategorie nie mogą być jawne dla nikogo poza domem.
7. Status: inwentarz z repo gotowy (ta ściąga, 2026-12-08); punkty 3.2–3.6 nie wykonane.
8. Ryzyka: `terraform state pull` i `bws secret list` wypisują sekrety, a `script` je zapisze (temat 0, punkt 3); plik z ruchem wychodzącym zawiera adresy, nie treść.
9. Motywy prywatności i suwerenności danych z literatury: [plan/03](03-przeglad-literatury.md); tu tylko wynik.

Tabele: inwentarz (punkt 1, skrót w tekście, pełny w dodatku); ruch wychodzący (punkt 5); ewentualnie rysunek przepływu danych dom → strony trzecie z rodzajem dostępu (jawnie / szyfrogram / metadane).

### Temat 2 — hasła: dryf, terraform plan, Argo CD

Sprawdza: odtwarzalność, czyli zgodność stanu rzeczywistego z repo; F6, N4; N10 pośrednio. Pomiar §6.4 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6].

Punkty do napisania:

1. Procedura (dwa razy: przed odbudową i po niej, temat 0):
   1. `git switch main && git pull`, `git status` czysty, `git rev-parse HEAD`;
   2. `source scripts/setup-env.sh` i `export GITHUB_TOKEN="$(gh auth token)"` (provider GitHuba; [`SETUP.md`](../../../../SETUP.md) §1 od 2026-12-11); `cd Terraform && terraform init -backend-config=backend.auto.hcl` (plik poza gitem, w [`Terraform/.gitignore`](../../../../Terraform/.gitignore); od 2026-12-11 zapisuje go krok C w `SETUP.md`, [plan/06](06-implementacja.md) temat 2 pkt 6); `terraform plan -detailed-exitcode -lock-timeout=10m` (kod 0: brak zmian, 1: błąd, 2: zmiany; te same flagi co CI [`.github/workflows/terraform.yaml`](../../../../.github/workflows/terraform.yaml));
   3. `./scripts/port-forward-apps.sh &`, sprawdzenie `ss -tlnp | grep -E "8989|7878|9696|8096|3000|9000"` [`CLAUDE.md`](../../../../CLAUDE.md), Workflow; `cd Terraform/apps && terraform init -backend-config=../backend.auto.hcl && terraform plan -detailed-exitcode` (stan w OCI, `bucket` i `namespace` z pliku nadpisują wartości z `apps/backend.tf` [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md), State Backends); na świeżym Jellyfinie już sam `plan` kończy kreator i zakłada użytkownika `admin` [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md), Provider Authentication, więc na odbudowanym klastrze ten krok nie jest czystym odczytem, jeśli krok E jeszcze nie przeszedł;
   4. Argo CD: w repo jest jedna `Application`, `app-of-apps` [`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), więc „liczba aplikacji Synced” z §6.4 to zawsze 1; liczyć zasoby: `kubectl -n argocd get application app-of-apps -o json | jq -r '.status.sync.status, .status.health.status'` i `… | jq -r '.status.resources[] | select(.status != "Synced") | [.kind, .namespace, .name, .status] | @tsv'`; Cilium i Argo CD nie należą do `app-of-apps`, tylko do Terraformu, więc ich dryf pokazuje `terraform plan` z punktu 2 (zasoby `kustomization_resource`), a ręczną zmianę w nich Terraform cofa dopiero przy `apply`, który zmienia ten obiekt [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)], [plik [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md)];
   5. opcjonalnie host: `cd Ansible && ansible-playbook setup-proxmox.yaml --check --diff` (propozycja z [plan/02](02-cel-i-zakres.md), tabela zakresu); zadania `shell`/`command` w trybie `--check` mogą się pomijać [wniosek];
   6. udział warstw z [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2]: 17 wierszy, z czego 10 „tak” (Oracle z wyjątkiem zapisu `compute` do Tailscale), 1 „półautomatycznie” (fundament klastra), 6 „nie” (Proxmox i pule, sekrety ręczne, dane aplikacji, biblioteka mediów, VM HA, router) [wniosek: policzone z tabeli B.2]; test S2 potwierdza albo zmienia te liczby.
2. Co zapisać: tabela „root Terraform → kod wyjścia → add/change/destroy → przyczyna każdej zmiany”; tabela Argo CD: zasoby ogółem / nie-Synced z przyczyną; stan `app-of-apps`.
3. Kryterium F6 z [plan/04](04-zalozenia-wymagania-technologie.md) (kandydat, autor go nie zatwierdził): kod 0 w obu rootach i `app-of-apps` Synced/Healthy, a każde odstępstwo opisane.
4. Znane przyczyny dryfu (do interpretacji wyniku):
   - po aktualizacji Talosa przerwanej przez timeout providera następny plan pokazuje zmianę w miejscu `talos_machine` (bez restartu) [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md), gotcha `talos_machine` i TCP keepalive;
   - CI na `main` potrafi paść na blokadzie stanu OCI (`412`/`404`) i nic go nie ponawia; tak zostało niezastosowane podbicie Talosa z [PR #788](https://github.com/ThePhaseless/Interstellar/pull/788) [`CLAUDE.md`](../../../../CLAUDE.md);
   - historia: „recovery” 2026-06-23 usunął wieczny dryf [commit [`eefc9d7`](https://github.com/ThePhaseless/Interstellar/commit/eefc9d7)]; sekret LAPI CrowdSec losowany przy każdym renderze, Argo CD bez zbieżności do [commit [`62687ef`](https://github.com/ThePhaseless/Interstellar/commit/62687ef)] (2026-08-08);
   - świadome odstępstwa od GitOps: Terraform w CI w modelu push, także dla Ciliuma i Argo CD, które instaluje i aktualizuje Terraform [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]; VM HA i router poza kodem [KB B.2](../../knowledge-base/odtwarzanie-i-koszty.md).
5. Status: nie wykonany.
6. Ryzyka: `plan` trzyma blokadę stanu, więc równoległy przebieg CI padnie na `412`; po teście sprawdzić CI. Żadnego `apply` w tym teście.
7. Cytować: OpenGitOps Principles v1.0.0; Morris, *Infrastructure as Code* (dryf); Fowler „SnowflakeServer” [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 3 — hasła: odbudowa S1/S2, RTO, kroki ręczne

Sprawdza: odtwarzalność platformy z kodu; F5, N3, N4. Pomiar §6.1. Scenariusze S1–S4 i rekomendacja „S1 i S2 naprawdę, S3 na zapasowych dyskach albo opisowo, S4 analitycznie” [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8]; wybór wariantu: „Od ciebie”.

Punkty do napisania:

1. Warunki wstępne [KB B.8](../../knowledge-base/odtwarzanie-i-koszty.md):
   - świeży `borg create` wszystkich rodzin, `borg check`, `borg list` (temat 5);
   - `BWS_ACCESS_TOKEN` i dostęp do OCI sprawdzone z innej maszyny;
   - spisane wartości kontrolne (temat 4, punkt 3);
   - ręczna kopia PVC bez kopii Borg albo zgoda na ich utratę: `clips-sftp-state`, `pagewire-data`, `crowdsec-web-ui-data`, PVC serwerów gier w `pelican-servers` [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7];
   - wstrzymane workflowy `terraform.yaml`, `terraform-apps.yaml`, `ansible.yaml` (`gh workflow disable <plik>`) albo zakaz pushowania [`.github/workflows/`](../../../../.github/workflows); `terraform-destroy.yaml` usunięto w PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)), więc workflowa niszczącego infrastrukturę w repo już nie ma;
   - DNS stacji roboczej i telefonów w teście bez AdGuarda (`tailscale up --accept-dns=false` albo publiczny resolver), bo AdGuard to jedyny resolver tailnetu (`override_local_dns = true`) [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf); uprzedzić domowników;
   - `terraform plan` przed zniszczeniem: czy przy zachowanym stanie i usuniętych VM `apply` sam powtórzy bootstrap etcd (`talos_cluster` w [`Terraform/talos.tf`](../../../../Terraform/talos.tf)), czy potrzebny `-replace` [nieznane, KB B.8]; ten sam plan pokaże, czy `module.talos_N.talos_machine.this` idzie jako utworzenie, czy jako zmiana w miejscu, i czy zapowiada akcję `longhorn_healthy` (od tego zależy flaga z punktu 2) [nieznane].
2. Przebieg: niszczenie, zwolnienie nazw w Tailscale, budowa i pomiar. Polecenia budowy: kroki A–E z [plan/06](06-implementacja.md) temat 2 pkt 3–9, w wariancie „stan w OCI istnieje” [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.4 kroki 6–11]:
   - krok A bez `backend_override.tf`: zamiast stanu lokalnego `terraform init -backend-config=backend.auto.hcl` bez `-migrate-state`; plik `backend.auto.hcl` (poza gitem) musi istnieć, a przy pierwszej budowie zapisuje go krok C, więc na nowej stacji trzeba go odtworzyć tym samym poleceniem; reszta kroku C odpada; `terraform import tailscale_acl.main acl` z kroku A jest zbędny, bo ACL jest już w stanie [wniosek: import przejmuje politykę tailnetu przy pierwszej budowie, [`SETUP.md`](../../../../SETUP.md) krok A];
   - flaga `-var talos_upgrade_gates=false`: od PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) bramka Longhorna to akcja `restful_action.longhorn_healthy` wywoływana `before_update` na `talos_machine.this`, nigdy przy tworzeniu [`Terraform/modules/talos-node/main.tf`](../../../../Terraform/modules/talos-node/main.tf), więc budowa od pustego stanu jej nie potrzebuje; komentarz przy zmiennej każe wyłączać bramkę tylko wtedy, gdy API Kubernetesa albo Longhorn nie odpowiada, np. przy odtwarzaniu leżącego klastra [`Terraform/variables.tf`](../../../../Terraform/variables.tf); provider `restful` ponawia zapytania ok. 10 min [`Terraform/talos.tf`](../../../../Terraform/talos.tf), komentarz przy `retry`; jeśli plan z punktu 1 zapowie zmianę `talos_machine` w miejscu, akcja odpyta API zniszczonego klastra, więc flaga jest nadal potrzebna [wniosek]; w S1 API odpowiada, ale wolumeny z repliką na talos-3 nie będą `healthy`, a akcja czeka, dopóki jakikolwiek podpięty wolumen nie jest `healthy` (`status_locator` w [`Terraform/modules/talos-node/main.tf`](../../../../Terraform/modules/talos-node/main.tf)), więc zmiana w miejscu też by stanęła [wniosek]; tak samo drugi `apply` ze zmianą węzła w miejscu przed fazą 2 (Longhorn jeszcze nie odpowiada) [wniosek z komentarza w [`Terraform/variables.tf`](../../../../Terraform/variables.tf)]; historia: do 2026-12-11 bramka była zasobem `restful_operation`, który odpytywał API już przy tworzeniu, więc każda budowa od zera wymagała `-var talos_upgrade_gates=false`;
   - sekrety ręczne: 17 kluczy w projekcie `interstellar` musi istnieć i mieć wartość, inaczej plan staje z błędem, który podaje nazwę klucza; od 2026-12-11 Terraform tylko je czyta [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf); przy zachowanym Bitwardenie warunek jest spełniony.

   Dodatki testowe:
   1. S1: `kubectl drain talos-3 --ignore-daemonsets --delete-emptydir-data`, usunięcie członka etcd (etcd leży w `EPHEMERAL`, partycji `ETCD` nie ma [`CLAUDE.md`](../../../../CLAUDE.md)); wolumeny `longhorn-cache` (1 replika) blokowałyby drain, ale żaden PVC ich dziś nie używa (cache Immich ML to od 2026-09-24 lokalny PV, [commit [`e690d6b`](https://github.com/ThePhaseless/Interstellar/commit/e690d6b)]) [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md);
   2. zniszczenie VM i ZVOL-i (S1: talos-3; S2: wszystkie trzy; pule `Storage` i `SSDStage` zostają);
   3. nazwy w Tailscale, zaraz po zniszczeniu, przed `terraform apply`:
      - [`scripts/tailscale-release-hostname.sh`](../../../../scripts/tailscale-release-hostname.sh) `<nazwa> [--yes] [--min-age-hours N]` (domyślnie 24 h) kasuje tylko `.[1:]` starsze niż próg, nigdy najnowszego rekordu; tuż po zniszczeniu VM rekord martwego węzła jest jedynym, więc skrypt nic nie usunie, także z `--min-age-hours 0 --yes` [plik skryptu];
      - kolejność: (a) przed testem dry run i usunięcie starych duplikatów (`talos-3-N`) z `--yes`; (b) zniszczenie VM; (c) dry run wypisuje `id=` rekordów; (d) usunięcie ręcznie po `id`, w konsoli Tailscale albo `DELETE https://api.tailscale.com/api/v2/device/<id>` (to samo wywołanie, którego używa skrypt); (e) dry run ma pokazać `No records claiming '<nazwa>'.`; dopiero wtedy `apply`; (f) po zapisaniu węzła sprawdzić nazwę; przy sufiksie `-1` niczego nie kasować, tylko zapisać interwencję, bo Tailscale używa ponownie ID węzła [`CLAUDE.md`](../../../../CLAUDE.md), gotcha `-1`;
      - S2: (c)–(e) dla `talos-1`, `talos-2`, `talos-3`, a przed `terraform apply` (operatora Tailscale wgrywa Argo CD zaraz po nim) także dla urządzeń z podów: `talos-operator` [`Kubernetes/bootstrap/tailscale-operator/kustomization.yaml`](../../../../Kubernetes/bootstrap/tailscale-operator/kustomization.yaml), `adguard` [`Kubernetes/apps/adguard/service-tailscale.yaml`](../../../../Kubernetes/apps/adguard/service-tailscale.yaml), `files` (sidecar w clips-sftp, `TS_AUTH_ONCE=true`, stan w `clips-sftp-state` bez kopii) [`Kubernetes/apps/clips-sftp/deployment.yaml`](../../../../Kubernetes/apps/clips-sftp/deployment.yaml); `tag:files` jest w `infra_device_tags`, więc martwy rekord sam nie zniknie [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf);
      - skutek DNS w S2: [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf) bierze `adguard_devices[0]` spośród rekordów `adguard`; po usunięciu rekordu `apply` ustawia w tailnecie `1.1.1.1` i wyłącza split DNS (`try(..., "1.1.1.1")`, `adguard_exists`); powrót na AdGuarda wymaga kolejnego `apply` po zapisaniu nowego proxy [wniosek]; po teście sprawdzić DNS tailnetu;
      - ważność klucza `tailscale-files-auth-key` (90 dni, `ignore_changes = [value]`) sprawdzić przed testem [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf);
   4. `time terraform apply` (z `-var talos_upgrade_gates=false` tylko wtedy, gdy plan z punktu 1 zapowie zmianę `talos_machine` w miejscu; zapisać, którą wersję uruchomiono); ten sam `apply` wgrywa Cilium i Argo CD, a Argo CD resztę klastra (krok D: `setup-kubeconfig.sh`, czekanie na Synced `app-of-apps`, potem na stan Available aplikacji, z którymi łączy się krok E; Healthy sprawdza dopiero walidacja po kroku E); AdGuard na pustym wolumenie pomija kreator instalacji (init container zapisuje minimalny config), a w kroku E provider Jellyfina kończy kreator i zakłada `admin` z hasłem `jellyfin-admin-password` [`SETUP.md`](../../../../SETUP.md) kroki D–E, [`Kubernetes/apps/adguard/scripts/disable-admin-auth.sh`](../../../../Kubernetes/apps/adguard/scripts/disable-admin-auth.sh); przy instalacji Ciliuma nie wszystkie węzły w cordon [`CLAUDE.md`](../../../../CLAUDE.md);
   5. walidacja z [`SETUP.md`](../../../../SETUP.md) §3 Validation (`kubectl get nodes -o wide`, `talosctl health`, `kubectl get pods --all-namespaces`, `kubectl get clustersecretstore bitwarden-store bitwarden-store-generated`, `kubectl -n argocd get applications`) i usługi kontrolne przez `https://*.nerine.dev` (np. Jellyfin, Immich, Authentik) [KB B.8](../../knowledge-base/odtwarzanie-i-koszty.md);
   6. po teście: workflowy włączone (`gh workflow enable`), temat 2 jeszcze raz, `kubectl uncordon`.
3. Co zapisać:

   | Faza | Start (ISO 8601) | Koniec | Czas [min] | Kroki ręczne [szt.] (runbook / improwizacja) | Interwencje [szt.] + przyczyna |
   |---|---|---|---|---|---|
   | zniszczenie + nazwy Tailscale | | | | | |
   | `terraform apply` (VM, Talos, Cilium, Argo CD) → węzły `Ready` | | | | | |
   | krok D: Argo CD → `app-of-apps` Synced, aplikacje kroku E Available | | | | | |
   | krok E: [`Terraform/apps`](../../../../Terraform/apps), walidacja → `app-of-apps` Healthy | | | | | |
   | odtworzenie danych (temat 4) | | | | | |
   | RTO całkowite (do walidacji i usług kontrolnych) | | | | | |

   Do tego tabela B.2 z wynikiem zmierzonym zamiast deklarowanego (temat 2, punkt 1.6).
4. Kryterium: RTO wobec N3, kroki ręczne wobec N4 (obie wartości nieustalone).
5. Interpretacja (hasła): które interwencje wynikają z luk runbooka z [KB B.7](../../knowledge-base/odtwarzanie-i-koszty.md) (wariant „stan w OCI istnieje”, flaga `talos_upgrade_gates=false` przy zachowanym stanie, DNS bez AdGuarda); które z rozbieżności `SETUP.md` otwartych po PR porządków z 2026-12-11 ([plan/06](06-implementacja.md) temat 2 pkt 11, lista „otwarte”; zamknięte tym PR wymienia ten sam punkt) wyszły w praktyce; porównanie z GitOps-owym homelabem [khuedoan/homelab] [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].
6. Status: nie wykonany; zmierzonej odbudowy w repo brak [KB B.7](../../knowledge-base/odtwarzanie-i-koszty.md).

Rysunek: oś czasu testu (fazy z punktu 3, wykres Gantta albo słupki).

### Temat 4 — hasła: odtworzenie z Borga, przepustowość, wartości kontrolne

Sprawdza: trwałość danych, odtwarzalność danych aplikacji z kopii poza domem; F8 (czas jako faza RTO, N3). Pomiar §6.2.

Punkty do napisania:

1. OSTRZEŻENIE: skalowanie do zera i `pg_restore --clean` wyłącznie na odbudowanym klastrze (po S2) albo do osobnej, tymczasowej bazy, nigdy na produkcyjnym Authentiku ani Immichu: `--clean` przed odtworzeniem wysyła `DROP` wszystkich odtwarzanych obiektów [źródło: https://www.postgresql.org/docs/current/app-pgrestore.html, dostęp 2026-12-11].
2. Co daje [`SETUP.md`](../../../../SETUP.md) po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)): w „Restore from Backups” zostały tylko Prerequisites (zmienne `BORG_*` przez funkcję `bws_get`, która filtruje `bws secret list`; klucz SSH; `BORG_RSH`), „List available archives” (`borg list`) i tabela „Archive families”. Polecenia odtworzenia aplikacji i bazy test układa więc sam (punkt 3); procedury sprawdzonej próbą w repo nie ma.
   - Historia (wynik przeglądu dokumentacji, nie testu): do 2026-12-11 Prerequisites pobierały sekrety przez `bws secret get <klucz>`, a polecenie przyjmuje `<SECRET_ID>`, nie klucz (`bws secret get --help`); PR zastąpił je funkcją `bws_get`. Usunął też jako błędne sekcje „Restore a single app” i „Restore a database (Immich/Authentik)”:
     - `kubectl -n media cp /tmp/restore/sonarr sonarr-0:/config`: Sonarr to Deployment, pod `sonarr-0` nie istnieje, a kopia szła do poda skalowanego do zera [`Kubernetes/apps/sonarr/deployment.yaml`](../../../../Kubernetes/apps/sonarr/deployment.yaml);
     - `immich-postgres-0` nie istnieje: Postgres Immicha to kontener `postgres` w Deploymencie Immicha w `utilities` [`Kubernetes/apps/immich/deployment.yaml`](../../../../Kubernetes/apps/immich/deployment.yaml);
     - `pg_restore` czytał `/tmp/*.dump` w podzie, a instrukcja nie kopiowała tam pliku (`borg extract` zapisuje lokalnie `db-dump/immich.dump`, `authentik-dump/authentik.dump`).
   - Uwagi, które zostają aktualne przy układaniu procedury:
     - zrzuty robi `pg_dump` z `postgres:19-alpine` (`-Fc`) [`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../../Kubernetes/apps/borgbackup/cronjob.yaml), a Immich działa na `ghcr.io/immich-app/postgres:17-…`; [wniosek] `pg_restore` w kontenerze 17 może nie przeczytać archiwum z nowszego `pg_dump`, więc użyć klienta 19 łączącego się z bazą po sieci;
     - tabela „Archive families” w `SETUP.md` ma od 2026-12-11 `pelican-*`, ale nadal pomija prefiksy `traefik-` i `crowdsec-` [`Kubernetes/bootstrap/traefik/backup-cronjob.yaml`](../../../../Kubernetes/bootstrap/traefik/backup-cronjob.yaml), [`Kubernetes/bootstrap/crowdsec/backup-cronjob.yaml`](../../../../Kubernetes/bootstrap/crowdsec/backup-cronjob.yaml), [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7];
     - kolejność `pg_restore` Authentika względem [`Terraform/apps`](../../../../Terraform/apps) nieopisana („Od ciebie”).
3. Procedura testu (propozycja ściągi; w `SETUP.md` żadnej nie ma): `borg extract` do katalogu tymczasowego, `pg_restore --exit-on-error` do jednorazowej instancji Postgresa (dla Immicha ten sam obraz co produkcja, bo zwykły Postgres nie ma rozszerzeń wektorowych), sprawdzenie kodu wyjścia, te same zapytania w bazie produkcyjnej i odtworzonej. Wartości kontrolne [wniosek: nazwy tabel sprawdzić `\dt` w danej wersji]: Authentik `SELECT count(*) FROM authentik_core_user;`; Immich: liczba zasobów w tabeli zdjęć; Sonarr: `sqlite3 sonarr.db 'SELECT count(*) FROM Series;'`; pliki zdjęć: liczba i suma rozmiarów (`find … -type f | wc -l`, `du -sb`).
4. Przepustowość: `borg info "$BORG_REPO::<archiwum>"` (rozmiar oryginalny i po deduplikacji), `time borg extract --progress …`, ewentualnie liczniki interfejsu [KB B.8](../../knowledge-base/odtwarzanie-i-koszty.md).
5. Co zapisać:

   | Aplikacja | Archiwum | Rozmiar [GB] | Czas extract [min] | Przepustowość [MB/s] | Wartość kontrolna przed | po | Poprawki procedury |
   |---|---|---|---|---|---|---|---|
   | Immich (zdjęcia + baza) | `utilities-…` | | | | liczba zdjęć | | |
   | Authentik (baza) | `utilities-…` | | | | liczba użytkowników | | |
   | Sonarr | `sonarr-…` | | | | liczba seriali | | |

6. Kryterium: wartości kontrolne równe, `pg_restore` z kodem 0, czas wobec N3. Bazy SQLite *arr kopiowane na żywo (crash-consistent) mogą wymagać naprawy [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7]: zapisać, czy była potrzebna.
7. Status: nie wykonany; w repo tylko testowe archiwa `verifytest-*` i `borg break-lock` [commit [`171f04b`](https://github.com/ThePhaseless/Interstellar/commit/171f04b)]; dowodu pełnego odtworzenia brak [KB B.5](../../knowledge-base/odtwarzanie-i-koszty.md).
8. Cytować: Google SRE rozdz. 26 „Data Integrity” [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 5 — hasła: RPO, archiwa, dane bez kopii, 3-2-1

Sprawdza: trwałość danych; F7, N5, N6. Pomiar §6.3.

Punkty do napisania:

1. Fakty o kopiach: jedno repozytorium Borg u Hetznera, zstd, `--keep-daily 7 --keep-weekly 4 --keep-monthly 6` per prefiks, potem `borg compact`; 9 CronJobów 03:00–04:45; migawki Storage Boxa co niedzielę, maks. 10 (okno ok. 10 tygodni) [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7], [commit [`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81)]. Prefiksy: `utilities-`, `observability-mimir-`, `observability-grafana-`, `observability-loki-`, `traefik-`, `crowdsec-`, nazwa PVC bez `-config` dla `media-backup` (bazarr, jellyfin, prowlarr, qbittorrent, radarr, seerr, sonarr), `home-`, `pelican-` [KB §7 tabela].
2. Odczyt RPO w chwili testu: `for p in utilities- observability-mimir- observability-grafana- observability-loki- traefik- crowdsec- bazarr- jellyfin- prowlarr- qbittorrent- radarr- seerr- sonarr- home- pelican-; do borg list --glob-archives "$p*" --last 1 --format '{archive} {time}{NL}' "$BORG_REPO"; done`, porównać z `date -Is`; nazwy z `media-backup` potwierdzić najpierw pełnym `borg list`.
3. RPO z historii (dane już są): metryka `kube_cronjob_status_last_successful_time` jest na liście Alloya i w Mimirze [`Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../../Kubernetes/bootstrap/observability/config/alloy.alloy); najgorszy wiek ostatniej udanej kopii per CronJob: `max_over_time((time() - kube_cronjob_status_last_successful_time{cronjob=~".*backup.*"})[30d:5m]) / 3600` [wniosek: zapytanie do sprawdzenia w Grafanie, Explore]. Sukces Joba to nie to samo co poprawne archiwum, więc porównać z punktem 2.
4. Strefa czasowa CronJobów: żaden nie ustawia `timeZone` [KB B.5](../../knowledge-base/odtwarzanie-i-koszty.md); rozstrzyga pomiar: `kubectl -n utilities get cronjob borgbackup -o jsonpath='{.status.lastScheduleTime}'` (np. `…T03:00:00Z` oznacza UTC).
5. Alert „Backup Not Succeeding”: `(time() - kube_cronjob_status_last_successful_time{cronjob=~".*backup.*"}) / 3600 > 36`, `for: 1h`, `noDataState: OK` [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml) l. 336–368, [commit [`c37bf8b`](https://github.com/ThePhaseless/Interstellar/commit/c37bf8b)]; [wniosek] brak metryki (np. kube-state-metrics nie działa) alert traktuje jako OK, a przy awarii całego klastra alert nie wyjdzie, bo Grafana działa w tym klastrze [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §9]. Dotyczy F9 (w [plan/04](04-zalozenia-wymagania-technologie.md) bez własnego testu).
6. Dane bez kopii poza domem [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7], [KB B.5](../../knowledge-base/odtwarzanie-i-koszty.md): `/Storage/Media` (z `Scans` Pagewire) i pobierane torrenty; `pagewire-data`, `clips-sftp-state`, `crowdsec-web-ui-data`, `immich-ml-local-cache` (cache); PVC serwerów gier w `pelican-servers`; VM HA; `/etc/pve`; router; snapshotów ZFS i backupów Longhorna brak; PVC z chartów Helm nie sprawdzone. Biblioteka mediów: BX11 ma 1 TB, pula ok. 10,77 TiB [KB B.5](../../knowledge-base/odtwarzanie-i-koszty.md). Które z tych braków są decyzją: „Od ciebie”.
7. 3-2-1 [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7, „Ocena względem 3-2-1”]: 2 kopie (dom, Hetzner), 2 rodzaje nośników, 1 poza domem, ocena „raczej 2-2-1” to [wniosek]; migawki Hetznera to wersje tego samego repo, nie trzecia kopia; repliki Longhorna leżą na tym samym `rpool` [KB B.1](../../knowledge-base/odtwarzanie-i-koszty.md). Zależność cykliczna: hasło i klucz tylko w Bitwardenie i stanie Terraformu [KB §7].
8. Co zapisać:

   | Rodzina archiwów | Ostatnie archiwum (czas) | Wiek w chwili testu [h] | Najgorszy wiek z Mimira [h] | Liczba archiwów | Objęte alertem? |
   |---|---|---|---|---|---|

   oraz tabela 3-2-1 (kryterium, stan zmierzony, uzasadnienie) i tabela danych bez kopii z decyzją autora.
9. Kryterium: N5 per klasa danych (nieustalone). RPO „do ~24 h” w KB to [wniosek], nie pomiar.
10. Status: nie wykonany; dane do punktu 3 dostępne.
11. Cytować: Ruggiero, Heckathorn, US-CERT 2012 (3-2-1); NIST SP 800-34 Rev. 1 §3.2.1 s. 17 (RTO, RPO) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 6 — hasła: dostępność z Grafany i Mimira, luki, eksport

Sprawdza: dostępność; N7 (SLO nieustalone). Pomiar §6.8; autor wybrał pomiar z Grafany zamiast osobnej sondy (2026-12-08) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8].

Punkty do napisania:

1. Skąd dane: Mimir, retencja `compactor_blocks_retention_period: 90d` [`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../../Kubernetes/bootstrap/observability/config/mimir.yaml) l. 46, od [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc)] (2026-12-01); wcześniej 14 dni od [commit [`142f214`](https://github.com/ThePhaseless/Interstellar/commit/142f214)] (2026-03-06), więc najstarsze próbki dziś to ok. 2026-11-17 [wniosek]. Loki: 720 h [`Kubernetes/bootstrap/observability/config/loki.yaml`](../../../../Kubernetes/bootstrap/observability/config/loki.yaml). Repo nie ustawia `scrape_interval`, więc Alloy zbiera co 60 s (domyślnie, timeout 10 s) [źródło: https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.scrape/, dostęp 2026-12-08].
2. Metryka `up` odpada: Alloy ją generuje [źródło j.w.], ale reguła `keep_dashboard_and_alert_metrics` przepuszcza do Mimira tylko metryki z listy, a `up` na niej nie ma [`Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../../Kubernetes/bootstrap/observability/config/alloy.alloy) l. 179–186.
3. Kandydaci na SLI (wszystkie na liście Alloya):

   | Metryka | Co mierzy | Czego nie widzi |
   | --- | --- | --- |
   | `traefik_service_requests_total{service, code}` | udział żądań bez 5xx (SLI oparty na żądaniach, SRE rozdz. 4) | żądań, które nie doszły do Traefika: łącze, router, rekord A i `cloudflare-ddns`, hairpin NAT, sam Traefik lub jego IP `192.168.1.11`; godzin bez ruchu (brak żądań ≠ dostępność) |
   | `traefik_entrypoint_requests_total` | to samo na wejściu `websecure` | j.w. |
   | `kube_pod_status_ready`, `kube_pod_status_phase` | gotowość podów aplikacji w czasie | trasy (Authentik, NetworkPolicy), sieci poza klastrem |
   | `kube_node_status_condition{condition="Ready", status="true"}` | węzły | aplikacji |
   | obecność próbek, np. `count(kube_node_status_condition)` | czy monitoring w ogóle działał (luki) | brak |

4. Reguła luk [wniosek]: luka to brak próbki dłużej niż dwa interwały zbierania (> 2 min); przyczyny: awaria klastra, restart Mimira lub Alloya (Mimir „zabijał się sam”, [commit [`6046838`](https://github.com/ThePhaseless/Interstellar/commit/6046838)]), pełny PVC. Podawać dwa wyniki: dolny (luka = niedostępność) i górny (luka wyłączona z okresu); każdą lukę dłuższą niż np. 15 min wyjaśnić z [KB B.6](../../knowledge-base/odtwarzanie-i-koszty.md) albo z logu jądra w Lokim (`{app="talos-kmsg-shipper"}`).
5. Zapytania (do sprawdzenia w Explore) [wniosek]:
   - SLI żądań na dobę: `sum(increase(traefik_service_requests_total{service=~"<usługi>", code!~"5.."}[1d])) / sum(increase(traefik_service_requests_total{service=~"<usługi>"}[1d]))`; nazwy usług: `count by (service) (traefik_service_requests_total)`;
   - minuty z próbkami na dobę: `count_over_time(count(kube_node_status_condition)[1d:1m])`, oczekiwane 1440;
   - gotowość: `avg_over_time(kube_pod_status_ready{namespace="<ns>", condition="true"}[1d])`.
6. Eksport przed wygaśnięciem danych: Grafana, Explore → Inspect → Data → CSV; albo `kubectl -n observability port-forward svc/mimir 9009:9009` i `curl -G http://localhost:9009/prometheus/api/v1/query_range --data-urlencode 'query=…' --data-urlencode start=… --data-urlencode end=… --data-urlencode step=60 > okres.json` (adres jak w [`Kubernetes/bootstrap/observability/config/grafana-datasources.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-datasources.yaml)); paczki po 7 dni (10 080 punktów przy kroku 60 s, poniżej limitu 11 000 punktów na serię w API Prometheusa [wniosek]). Termin 31.01: okres ok. 2026-11-17 → 2027-01, eksport w tygodniu 5; termin 30.06: eksport co miesiąc. Starsze bloki są też w archiwach `observability-mimir-` (miesięczne do 6) [wniosek: odtworzenie nie sprawdzone].
7. Okna do wyłączenia albo osobnego opisu: test S2 (temat 3); cotygodniowy restart routera w poniedziałek o 03:00 [`CLAUDE.md`](../../../../CLAUDE.md), gotcha DHCP; nocne zatrzymanie AdGuarda od 04:30 na czas `home-backup` (DNS w LAN, metryki Traefika tego nie widzą) [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7].
8. Kontrola zasilania hosta (dane z [`dane/`](../../knowledge-base/dane), szczegóły w [plan/08](08-koszty.md)): `sensor.gabinet_serwer_power` od 2026-11-07 do 2026-12-08 bez przerw w szeregu godzinowym, średnie godzinowe 89–162 W [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1]; [wniosek] w tym okresie host nie był wyłączony przez pełną godzinę; kolumna `min_W` ma 0 prawie co godzinę, więc do krótszych przerw się nie nadaje.
9. Co zapisać:

   | Usługa | Okres | SLI | Dostępność dolna [%] | górna [%] | Luki [min] | Najdłuższa przerwa [min] | Przyczyna |
   |---|---|---|---|---|---|---|---|

10. Kryterium: SLO wobec N7 (nieustalone); odniesienie: SLA chmurowego odpowiednika (wybór w [plan/02](02-cel-i-zakres.md)).
11. Status: dane dostępne od ok. 2026-11-17 [wniosek]; eksport nie zrobiony.
12. Cytować: Google SRE Book rozdz. 4 „Service Level Objectives” [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 7 — hasła: porty, żądania bez sesji, TLS, NetworkPolicy, NIST SP 800-207

Sprawdza: bezpieczeństwo dostępu; F2, F3, F4, N8; F1 (czy hosty odpowiadają). Pomiar §6.7. Autor uznaje tę cechę za daną przez architekturę [plan/02](02-cel-i-zakres.md), więc test sprawdza, czy działanie zgadza się z projektem.

Punkty do napisania:

1. Skan portów z `compute` (poza siecią Orange) na domowe IP publiczne, np. `nmap -Pn -p- <IP>` i `nmap -Pn -sU -p 25565-25600 <IP>` [wniosek: narzędzie wybiera autor]. Oczekiwane: TCP 80, 443 (Traefik) oraz porty gier `25565-25600` TCP/UDP na `192.168.1.13`, które omijają Traefika, CrowdSec i Authentika [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1, „Druga droga”].
2. TLS: TLS 1.2+ tylko szyfry AEAD, `sniStrict` [`Kubernetes/bootstrap/traefik/tls-options.yaml`](../../../../Kubernetes/bootstrap/traefik/tls-options.yaml); test np. `openssl s_client -connect <host>:443 -tls1_1` (oczekiwana odmowa) albo `nmap --script ssl-enum-ciphers -p 443`; nagłówki `security-headers` (HSTS) w `curl -sI` [`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../../Kubernetes/bootstrap/traefik/middlewares.yaml).
3. Żądanie bez sesji do każdego z 21 hostów (20 poddomen + apeks; lista z `git grep` po `Host(` w `Kubernetes/`), dwa warianty: `curl -sI https://<host>/` i `curl -sI -H 'Sec-Fetch-Mode: navigate' https://<host>/`; zapisać kod, `Location`, `WWW-Authenticate`. Oczekiwane [`Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go`](../../../../Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go) (`isBrowser`: `Sec-Fetch-Mode` albo `Accept` z `text/html`), [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1–12.2]:
   - 15 hostów za middleware `authentik`: `add`, `argocd`, `bans`, `bazarr`, `dns`, `files`, `games`, `grafana`, `longhorn`, `print`, `prowlarr`, `qbittorrent`, `radarr`, `sonarr`, `traefik`; bez nagłówków przeglądarki `401` z `WWW-Authenticate: Basic realm="authentik"` (od 2026-12-06), z nimi `302` do `auth.nerine.dev`;
   - `watch` (Jellyfin) i `photos` (Immich): bez forward-auth, tylko własne OIDC; kod daje aplikacja, ustalić w teście;
   - `c-oop`: publiczny z założenia [`Kubernetes/apps/c-oop/ingress.yaml`](../../../../Kubernetes/apps/c-oop/ingress.yaml);
   - `auth.nerine.dev`: strona logowania; apeks `nerine.dev`: `302` do biblioteki aplikacji [`Kubernetes/bootstrap/authentik/ingress.yaml`](../../../../Kubernetes/bootstrap/authentik/ingress.yaml);
   - `scan`: przekierowanie na `print` (`noop@internal`) [`Kubernetes/apps/pagewire/ingress.yaml`](../../../../Kubernetes/apps/pagewire/ingress.yaml);
   - `files`: anonimowy odczyt ścieżek `^/public…`, `^/personal/public…`, `^/\.cpr/…` (`skip_path_regex`) [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf); osobny wiersz testu;
   - `games`: trasy bez Authentika tylko dla `ClientIP(10.244.0.0/16)`, więc z `compute` cały host za forward-auth [`Kubernetes/apps/pelican-panel/ingress.yaml`](../../../../Kubernetes/apps/pelican-panel/ingress.yaml).
4. Segmentacja w klastrze: `scripts/netpol-matrix.sh --list` (wiersze i kolumna „expected”), potem [`scripts/netpol-matrix.sh`](../../../../scripts/netpol-matrix.sh) `> netpol.tsv`; wynik OK / REFUSED / TIMEOUT / NODNS / MISSING; skrypt nie ocenia, porównanie z „expected” robi autor [plik skryptu]; odrzucone pakiety `hubble observe --verdict DROPPED` w agencie [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §10.1]. Polityki według tożsamości Cilium (`ipBlock` nie pasuje do podów; ruch z węzła ma tożsamość `host` i jest zawsze dozwolony) [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md).
5. Grupy i uprawnienia (F3): jedno konto testowe spoza grup, potem w `watchers`; oczekiwane: widzi tylko copyparty, z `watchers` także Jellyfin [commit [`3fce217`](https://github.com/ThePhaseless/Interstellar/commit/3fce217)], [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §1.2]. Dostęp administracyjny (F4): API Kubernetesa, Talosa (50000) i Proxmoxa (22, 8006) tylko przez Tailscale [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.3]; skan z punktu 1 nie powinien ich pokazać.
6. Co zapisać: (a) port, protokół, stan, usługa, oczekiwany?; (b) host, wariant żądania, oczekiwany kod, otrzymany, `Location`, zgodne?; (c) wiersze netpol-matrix: źródło, cel, port, oczekiwane, wynik; (d) zasady NIST SP 800-207 §2.1 s. 6–7 (brzmienie przepisać ze źródła): zasada, mechanizm, test, wynik, odstępstwo (np. LAN i pody w `clientTrustedIPs` omijają CrowdSec i WAF [KB §12.2](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md)).
7. Kryterium: zgodność z kolumną „oczekiwane” w (b) i (c) (F2, N8 w [plan/04](04-zalozenia-wymagania-technologie.md)); każde odstępstwo opisane. Kryterium F3 to [wniosek] do zatwierdzenia.
8. Materiał z historii: weryfikacja z `compute` 2026-08-21 (`:80` → 301, `:443` ważny certyfikat, aplikacje 302) [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §3.2]; usunięcie `private-chain` i `tailscale-only` [commit [`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)]; test A/B egzekwowania NetworkPolicy [commit [`930e1e8`](https://github.com/ThePhaseless/Interstellar/commit/930e1e8)], przegląd w [PR #563](https://github.com/ThePhaseless/Interstellar/pull/563); 20 hostów z tym samym kodem przez hairpin i bezpośrednio [PR #807](https://github.com/ThePhaseless/Interstellar/pull/807); CrowdSec ślepy do 2026-07-24 [KB §9](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md); 3,5 dnia bez odczytu logów Traefika do [commit [`f2d78ea`](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea)].
9. Status: nie wykonany.
10. Ryzyka: skan z `compute` może wyzwolić scenariusze CrowdSec i ban, rosnący o 4 h z każdą decyzją (`duration_expr`) [`Kubernetes/bootstrap/crowdsec/values.yaml`](../../../../Kubernetes/bootstrap/crowdsec/values.yaml); po teście `cscli decisions list`.
11. Cytować: NIST SP 800-207 §2.1; CISA Zero Trust Maturity Model v2.0 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 8 — hasła: awarie z historii jako dowód

Uwaga: materiał uzupełniający; przebieg incydentów i poprawki opisuje [plan/06](06-implementacja.md) temat 5. Tu tylko: co dana awaria mówi o odtwarzalności z gita i o trwałości danych.

Punkty do napisania:

1. Tabela [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.6]: przeinstalowanie hosta 2025-12 → 2026-02; utrata danych po odtworzeniu app-of-apps przed 2026-03-07 [commit [`4f47a7b`](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b)]; odtworzenie ZVOL 2026-06; kubelet na trzech węzłach 2026-08-19; start po IOMMU 2026-08-31; konflikt DHCP 2026-09-21/22; apply bez łańcucha 2026-10-02 [commit [`feb2ee9`](https://github.com/ThePhaseless/Interstellar/commit/feb2ee9)]; CI na blokadzie stanu 2026-12-01; Valheim 2026-12-02; CrowdSec 2026-12-02 → 12-06.
2. Kolumny: odtworzone kodem / ręcznie; którą cechę potwierdza albo podważa.
3. Czas przestoju podaje tylko wiersz CrowdSec (3,5 dnia); znaczniki commitów go nie mierzą [KB B.6](../../knowledge-base/odtwarzanie-i-koszty.md); incydenty od ok. 2026-11-17 można zmierzyć z Mimira (temat 6).

## Ryzyka testów i jak ich uniknąć

| Ryzyko | Skutek | Jak uniknąć | Źródło |
|---|---|---|---|
| auto-apply Terraform i Ansible w CI na `main` | równoległy apply na częściowo odtworzonej infrastrukturze | wstrzymać workflowy albo nie pushować (workflow `terraform-destroy.yaml` usunięty 2026-12-11) | [KB B.4](../../knowledge-base/odtwarzanie-i-koszty.md), [`CLAUDE.md`](../../../../CLAUDE.md) |
| CI pada na blokadzie stanu OCI i nikt go nie ponawia | zmiana niezastosowana | po teście sprawdzić, czy apply w CI przeszedł | [`CLAUDE.md`](../../../../CLAUDE.md) |
| restart VM bez drenażu | zawieszenie ok. 12 min na każde montowanie RWX (pomiar sprzed Cilium) | `kubectl drain <node> --ignore-daemonsets --delete-emptydir-data`, uncordon po starcie | [`CLAUDE.md`](../../../../CLAUDE.md), Workflow |
| Cilium przy wszystkich węzłach w cordon | zakleszczenie operatora | jeden węzeł bez cordonu | [`CLAUDE.md`](../../../../CLAUDE.md) |
| plan Terraformu z gałęzi bez bloków `kustomization_resource` | plan zapowiada zniszczenie Ciliuma i Argo CD (brak sieci na wszystkich węzłach) | plan i apply tylko z gałęzi zawierającej `Terraform/kubernetes.tf` z tymi blokami; `prevent_destroy` chroni DaemonSet Ciliuma, przestrzeń i CRD Argo CD i `app-of-apps` tylko wtedy | [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md), [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf) |
| `kubectl` na `compute` przez proxy Tailscale | utrata dostępu przy pracy nad CNI | osobny kubeconfig z `talosctl kubeconfig`, węzeł po IP z LAN | [`CLAUDE.md`](../../../../CLAUDE.md) |
| zmiana konfiguracji kubeleta | wszystkie węzły naraz w dół | `-target=module.talos_1` na jeden węzeł | [`CLAUDE.md`](../../../../CLAUDE.md) |
| nazwa w Tailscale z sufiksem `-1`; skasowanie świeżo zapisanego węzła | węzeł pod inną nazwą albo odcięty od tailnetu | rekord usunąć ręcznie po `id` między zniszczeniem VM a `apply` (temat 3); po zapisaniu niczego nie kasować | [`CLAUDE.md`](../../../../CLAUDE.md), [`scripts/tailscale-release-hostname.sh`](../../../../scripts/tailscale-release-hostname.sh) |
| masowa odbudowa replik Longhorna | pętla timeoutów, `emergency_ro` | pauza odbudów (`concurrent-replica-rebuild-per-node-limit=0`) | [KB B.4](../../knowledge-base/odtwarzanie-i-koszty.md) |
| usuwanie i ponowne tworzenie zasobów Argo CD | utrata danych (już raz się zdarzyła) | tylko patch w miejscu | [`CLAUDE.md`](../../../../CLAUDE.md), gotcha „NEVER recreate/delete+recreate Kubernetes resources managed by ArgoCD” (wpis „Critical incident history” usunięty 2026-12-11) |
| PVC bez kopii (Pagewire, clips-sftp, serwery gier) | trwała utrata w S2 | ręczna kopia przed testem albo zgoda na utratę | [KB B.8](../../knowledge-base/odtwarzanie-i-koszty.md) |
| ponowne wydawanie certyfikatów Let's Encrypt | limity wydawania | odtworzyć `acme.json` (archiwum `traefik-`) przed startem Traefika [wniosek] | [KB B.8](../../knowledge-base/odtwarzanie-i-koszty.md) |
| `pg_restore --clean` albo skalowanie do zera na produkcyjnym Authentiku lub Immichu | utrata danych produkcyjnych, brak logowania dla wszystkich | tylko po S2 albo do tymczasowej bazy (temat 4) | [źródło: https://www.postgresql.org/docs/current/app-pgrestore.html, dostęp 2026-12-11], temat 4 punkt 1 |
| przerwany `borg` | repo zablokowane, nocne kopie padają | sprawdzić, że żaden job nie działa, potem `borg break-lock`; testowe archiwa (`verifytest-*`) usunąć `borg delete` + `borg compact` | [`CLAUDE.md`](../../../../CLAUDE.md) |
| skan z `compute` wyzwala CrowdSec | ban `compute`, rosnący z każdą decyzją | uwzględnić w planie skanu, sprawdzić decyzje po teście | [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §9] |
| sekrety w zapisie sesji | wyciek w dodatku pracy | nie wypisywać sekretów; przejrzeć log przed dodatkiem | temat 0 |
| przestój dla innych użytkowników (`vips`, `photos`, `gamers`) | usługi niedostępne dla tych grup w czasie testu | uzgodnić okno | [KB B.8](../../knowledge-base/odtwarzanie-i-koszty.md) |

## Rysunki i tabele do przygotowania

- Tabela „cecha → wymaganie → pomiar → wynik → kryterium spełnione?” (temat 0; ta sama macierz wraca w [plan/09](09-wnioski.md)).
- Inwentarz przepływu danych i tabela ruchu wychodzącego (temat 1); opcjonalnie rysunek przepływu dom → strony trzecie.
- Tabela dryfu i zasobów Argo CD (temat 2); tabela B.2 z wynikiem zmierzonym (tematy 2–3).
- Oś czasu testu S2 (temat 3).
- Tabela odtworzenia z Borga (temat 4); tabela RPO, tabela 3-2-1, tabela danych bez kopii (temat 5).
- Tabela dostępności z dolną i górną granicą; wykres dzienny SLI (temat 6).
- Tabele (a)–(d) bezpieczeństwa z zestawieniem NIST SP 800-207 (temat 7).
- Skrót B.6 z kolumną „co pokazuje” (temat 8).
- Surowe dane (TSV, JSON z Mimira i Hubble, logi sesji) do dodatku.

## Pułapki

- Wynik bez interpretacji albo bez wymagania, które sprawdza [U1], [U12].
- Liczby z [wniosek] w KB (RPO ~24 h, „2-2-1”, ok. 4 GiB zapasu RAM) podane jako zmierzone.
- Metryka `up` jako SLI: nie ma jej w Mimirze (temat 6, punkt 2).
- „Liczba aplikacji Argo CD”: jest jedna; liczyć zasoby `app-of-apps` (temat 2).
- Dostępność z metryk Traefika bez zastrzeżenia, że nie widzą awarii przed Traefikiem; luki w danych pominięte zamiast policzonych dwiema granicami.
- Dane z Mimira niewyeksportowane przed upływem 90 dni.
- Prywatność opisana deklaracją („dane są w domu”) zamiast inwentarza z dowodami i pomiarem ruchu; pominięcie hasła Borga w stanie Terraformu.
- Jedno oczekiwane „302 albo 401” dla wszystkich hostów: kod zależy od hosta i od nagłówków żądania (temat 7).
- Procedura odtwarzania odtworzona z sekcji `SETUP.md` usuniętych 2026-12-11, bez poprawek (Sonarr jako Deployment, kontener Postgresa Immicha, kopia zrzutu do poda, wersja `pg_restore`); albo opis testu tak, jakby `SETUP.md` miał sprawdzoną procedurę odtworzenia.
- Czas zawieszenia RWX (12 min) zmierzony przed Cilium; czas awarii odczytany ze znaczników commitów.
- Opis narzędzi „jak w dokumentacji” zamiast wyników [U1], [U2]; rysunki i listingi powyżej ok. 25% pracy [U13].

## Checklista przed oddaniem tej części

- [ ] Każdy test ma cechę, wymaganie, procedurę, tabelę z jednostkami, kryterium i interpretację.
- [ ] Testy na wskazanym commicie `main`, z datą; logi sesji (bez sekretów) w dodatku.
- [ ] Inwentarz prywatności potwierdzony poleceniami; pomiar ruchu wychodzącego wykonany i zestawiony z inwentarzem.
- [ ] Dryf zmierzony przed odbudową i po niej.
- [ ] Odstępstwa od `SETUP.md` w trakcie testu opisane jako wyniki.
- [ ] RPO zmierzone dla każdej rodziny archiwów (chwila testu i historia z Mimira); dane bez kopii z decyzją autora.
- [ ] Dostępność wyeksportowana z Mimira, z regułą luk i oknami wyłączonymi z wyniku.
- [ ] Tabela bezpieczeństwa ma kolumnę „oczekiwane” per host i odniesienie do NIST SP 800-207.
- [ ] Wartości z [wniosek] w KB albo zmierzone, albo oznaczone jako szacunek.
- [ ] Po testach: workflowy włączone, plan na `main` pusty, `app-of-apps` Synced/Healthy, DNS tailnetu na AdGuardzie, decyzje CrowdSec sprawdzone.
- [ ] Ograniczenia (jeden host, monitoring w monitorowanym klastrze, granice pomiaru ruchu) przeniesione do [plan/09](09-wnioski.md).

## Od ciebie

Tylko pytania, na które odpowiedź znasz ty. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md), jeśli pytanie tam jest.

1. Wartości docelowe przed testami: RTO (N3), RPO dla zdjęć, baz, konfiguracji i mediów (N5), dopuszczalne kroki ręczne (N4), SLO (N7). *Brak w pytania-do-autora.md; kolumna „Kryterium akceptacji” w [plan/04](04-zalozenia-wymagania-technologie.md) temat 3.*
2. Który wariant testu (S1, S2, S3) i jaki przestój dla innych użytkowników jest dopuszczalny, w jakich godzinach? *Sekcja „Najpierw”.*
3. Prywatność jako wymaganie: które kategorie z inwentarza (temat 1) nie mogą być jawne dla nikogo poza domem; czy przepływy do Google (logowanie), Discorda (zdarzenia kont, tytuły mediów), Cloudflare (DNS), Gravatara i Oracle (stan Terraformu z hasłem Borga) są świadome i akceptowalne? *Brak w pytania-do-autora.md; [plan/04](04-zalozenia-wymagania-technologie.md) N1.*
4. Czy telefony domowników robią kopię zdjęć także do Zdjęć Google lub iCloud? *Sekcja „Aplikacje i repatriacja”.*
5. Czy urządzenia Tuya i Aqara są nadal sparowane z chmurą producentów? *Sekcja „Aplikacje i repatriacja”.*
6. U którego dostawcy są skrzynki pocztowe z domeną? *Sekcja „Aplikacje i repatriacja”.*
7. Ile osób poza tobą korzysta z homelabu (czyje dane obejmuje inwentarz)? *Sekcja „Aplikacje i repatriacja”.*
8. Gdzie poza infrastrukturą leżą `BWS_ACCESS_TOKEN`, hasło Borga i klucz SSH do Storage Boxa? *Sekcja „Najpierw”.*
9. Które dane są bez kopii celowo (media, Pagewire, clips-sftp, serwery gier)? *Sekcja „Dane i kopie”, dwa pytania.*
10. Czy bazę Authentika odtwarza się przed czy po `terraform apply` w `Terraform/apps`? *Sekcja „Dane i kopie”.*
11. Czy był wcześniej pełny test odtworzenia z Borga i jak długo trwały dawne przestoje? *Sekcja „Najpierw”.*
12. Kiedy i co przepadło przy odtworzeniu app-of-apps? *Sekcja „Incydenty”.*
13. Czy cotygodniowy restart routera (poniedziałek 03:00) i nocne zatrzymanie AdGuarda liczysz jako przestój planowy, wyłączony z dostępności? *Częściowo: „Dane i kopie”, pytanie o zapasowy resolver; o routerze brak.*
14. Czy przy wyborze Grafany zamiast zewnętrznej sondy akceptujesz, że awaria całego klastra daje tylko lukę w danych, bez alertu? *Sekcja „Dane i kopie”, pytanie o alerty przy awarii klastra.*
