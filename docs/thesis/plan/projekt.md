# Przewodnik: chapters/projekt.md

Rola: architektura stanu obecnego (`main`): warstwy od sprzętu do aplikacji, przepływ zmiany, droga żądania i dostęp, dane, kopie i sekrety. Tylko „co i jak połączone”; „dlaczego to narzędzie” jest w `technologie.md`, „jak zbudowane krok po kroku” w `implementacja.md`. Tu jedyny opis wymagań F2, F3, N2 (z `technologie.md` bez pomiaru w minimum) i podziału dom / chmura, na którym opiera się N1 (miara N1, inwentarz przepływu danych, w `odtwarzanie.md`); F4, F5 i odtwarzalność od zera (N3) tylko jako mechanizm, test odbudowy z RTO w `odtwarzanie.md`.
Budżet: około 1000 słów (55–60 zdań) + 2 rysunki według [minimum.md](minimum.md): 250 + 250 + 250 + 250.
Zastępuje w wersji minimum: [05-projekt.md](05-projekt.md) tematy 2–7. Tematy 1 (kontekst, otoczenie ręczne), 8 (pełna tabela dom / chmura i skutki utraty dostawcy; tu tylko jedno zdanie listy w Części 4 akapit 1), 9 (tabela decyzji), droga ruchu gier (DSR), semantyka NetworkPolicy w Cilium, zestawienia z zero trust i OpenGitOps, tabela VM i model sprzętu zostają tam jako dodatki.

Oznaczenia: [wniosek] to rozumowanie autora bazy wiedzy, nie Twój motyw; [nieznane] repo nie mówi; [pytanie do autora] wpisujesz Ty albo zdanie wypada. Ścieżki plików w nawiasach to źródła dla Ciebie; w tekście pracy bez nazw plików, chyba że w podpisie rysunku.

## Część 1: warstwy od sprzętu do aplikacji (~250 słów + rysunek 1)

### Akapit 1: układ warstw jako całość

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: pięć warstw: host fizyczny → pamięć masowa hosta → maszyny wirtualne z Talosem → Kubernetes z komponentami platformy → aplikacje w przestrzeniach nazw; każda warstwa: co daje następnej; odesłanie do rysunku 1
- Fakty:
  - mapa warstwy danych i zależności platformy: [technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) „Mapa warstwy danych”; [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.1 (diagram Mermaid jako szkic rysunku 1)
- Nie pisz: historii dojścia do tego układu (wstęp, `implementacja.md`); dat „od 2026-…”

### Akapit 2: host, pule ZFS, udziały NFS

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: jeden host `carbon` z Proxmoxem; trzy pule ZFS z różnymi rolami (HDD na dane masowe, lustro NVMe na system i dyski VM, osobny NVMe na pobieranie); host sam serwuje NFS do klastra; statyczne PV na media, zdjęcia, pliki osobiste, pobieranie
- Fakty:
  - pule: `Storage` RAIDZ1 z 5 HDD, `rpool` lustro 2 × NVMe (system + `local-zfs` z dyskami VM), `SSDStage` NVMe na pobieranie ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §A.1; [technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) „Mapa warstwy danych”)
  - PV NFS: `/Storage/Media` 8Ti, `/SSDStorage` 256Gi, `/srv/downloads` 4Ti, `/Storage/Photos` 500Gi ([`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml), l. 8, 18, 72, 82, 107, 117, 173, 183)
  - `/srv/downloads` = unia mergerfs NVMe + HDD ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.4)
  - serwer NFS przed VM (`Before=pve-guests.service`) ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis „NFS server must start before VMs”)
- Nie pisz: modelu CPU, RAM, dysków hosta (sprzeczność README z commitami, patrz Pytania); parametrów ZFS i oszczędzania prądu (dodatek)
- Decyzja: czy podajesz sprzęt w tym akapicie, czy w `implementacja.md` [pytanie do autora]

### Akapit 3: maszyny wirtualne, Talos, sieć klastra

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: trzy VM Talosa, każda control plane + worker; wspólny adres API (VIP); urządzenia przypięte do węzłów (GPU, drukarka USB); Talos bez CNI i bez kube-proxy → sieć daje dopiero Cilium, warunek wszystkiego w klastrze; etcd i dyski Longhorna na tym samym `rpool`
- Fakty:
  - węzły `talos-1..3`, VMID 110–112, po 16 GiB RAM, dysk danych 120 GB; GPU na talos-1, drukarka na talos-2 ([`Terraform/variables.tf`](../../../Terraform/variables.tf), l. 45–66)
  - adres węzła = `192.168.1.<vmid>` ([`Terraform/proxmox.tf`](../../../Terraform/proxmox.tf), l. 9); VIP API `192.168.1.100` ([`Terraform/variables.tf`](../../../Terraform/variables.tf), l. 19–22)
  - `cni.name = "none"`, `proxy.disabled = true` ([`Terraform/talos.tf`](../../../Terraform/talos.tf), l. 230–237)
  - WAL etcd i dyski Longhorna jako zvol na lustrze NVMe `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1))
  - trzy członki etcd → kworum przeżywa utratę jednej VM, nie hosta [wniosek] ([05-projekt.md](05-projekt.md) temat 2 pkt 5)
- Nie pisz: wersji Talosa, Kubernetesa, Ciliuma; rozszerzeń obrazu; liczby vCPU jako ważnej informacji (tabela VM to dodatek)
- Decyzja: motyw trzech węzłów control plane na jednym hoście [pytanie do autora]

### Akapit 4: komponenty platformy i aplikacje

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: komponenty pogrupowane według tego, co dają aplikacjom: sieć (Cilium, adresy LoadBalancer), dane (Longhorn), sekrety (ESO), wejście (Traefik, CrowdSec, Authentik), administracja (operator Tailscale, Argo CD), urządzenia (GPU, USB), obserwowalność; aplikacje w przestrzeniach `media`, `utilities`, `home`, `printing`, `pelican`, `pelican-servers`
- Fakty:
  - 15 katalogów komponentów ([`Kubernetes/bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml), l. 4–19)
  - przestrzenie nazw aplikacji ([`Kubernetes/apps/namespaces.yaml`](../../../Kubernetes/apps/namespaces.yaml))
  - Longhorn: 3 repliki na 3 węzłach, twarda antyafiniczność — tylko komentarz w [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../Kubernetes/bootstrap/longhorn/kustomization.yaml), l. 35; klasa `longhorn` z 3 replikami [wniosek], `defaultReplicaCount` i `longhorn-rwx` po 2 ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.1)
  - rola każdego komponentu w jednym zdaniu: [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2
- Nie pisz: opisu każdego narzędzia (to `technologie.md`); listy wszystkich aplikacji z opisem; ścieżki mediów *arr bez decyzji o zakresie
- Decyzja: które aplikacje w zakresie (zakres w `wstep.md`) [pytanie do autora]

## Część 2: przepływ zmiany git → CI / Argo CD → klaster (~250 słów + rysunek 2)

### Akapit 1: jedno źródło, dwa modele

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: źródło prawdy = publiczne repo, gałąź `main`; dwa modele: pull (klaster sam pobiera stan) dla Kubernetesa, push (CI stosuje) dla Terraformu i Ansible; odesłanie do rysunku 2
- Fakty:
  - `repoURL` repo GitHub, `targetRevision: main`, `path: Kubernetes` ([`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), l. 12–14)
  - repo publiczne (`gh repo view --json visibility` → `PUBLIC`, sprawdzone 2026-12-11)
  - podział pull/push: [technologie/02](../knowledge-base/technologie/02-iac-gitops-ci.md) §11; [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.3
- Literatura: [do uzupełnienia] — GitOps i model pull; definicja we `wstep.md`, tu odesłanie z cytatem
- Nie pisz: definicji GitOps i IaC (są we `wstep.md`)

### Akapit 2: droga pull — Argo CD

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: jedna aplikacja `app-of-apps` na cały katalog `Kubernetes/`; automatyczna synchronizacja z usuwaniem obiektów spoza gita i cofaniem ręcznych zmian (dryf cofany sam, F4); ponowienia; wyjątki od usuwania dla obiektów, których skasowanie wyłączyłoby sieć albo dane gier
- Fakty:
  - `prune: true`, `selfHeal: true`, `PruneLast=true`, `retry.limit: 5` ([`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), l. 20–27)
  - `Prune=false,Delete=false` na obiektach Ciliuma ([`Kubernetes/bootstrap/cilium/kustomization.yaml`](../../../Kubernetes/bootstrap/cilium/kustomization.yaml), l. 103; [`Kubernetes/bootstrap/cilium-lb/kustomization.yaml`](../../../Kubernetes/bootstrap/cilium-lb/kustomization.yaml), l. 12); `Prune=false` na `pelican-servers` ([`Kubernetes/apps/namespaces.yaml`](../../../Kubernetes/apps/namespaces.yaml), l. 64)
  - skutek usunięcia DaemonSetu Ciliuma: brak sieci na każdym węźle ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpis „A stamped object that is missing…”)
- Nie pisz: fazy 0 (ręczna instalacja Ciliuma i Argo CD) — to `implementacja.md`; adnotacji `tracking-id`

### Akapit 3: droga push — Terraform i Ansible

- Długość: 4 zdania, ~75 słów
- Co powiedzieć: Terraform: plan w PR, apply na `main` tylko przy niepustym planie; reguła: lokalny plan przed pushem jako kontrola dryfu, CI tylko potwierdza; osobny workflow dla konfiguracji aplikacji przez ich API; Ansible dla hosta przez SSH w tailnecie; dryf infrastruktury widoczny tylko przy uruchomieniu planu
- Fakty:
  - wyzwalacze push/PR na `main`, ścieżki `Terraform/**` bez `Terraform/apps/**` oraz `Tailscale/**` ([`.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml), l. 3–18)
  - `terraform plan -detailed-exitcode` (l. 204); apply tylko na `main` i przy `has_changes == 'true'` (l. 245–246); `terraform apply -auto-approve` (l. 428) (ten sam plik)
  - konfiguracja aplikacji: [`.github/workflows/terraform-apps.yaml`](../../../.github/workflows/terraform-apps.yaml), port-forward do usług (l. 206)
  - Ansible: Tailscale w CI (l. 64), uruchomienie tylko po zmianie plików playbooka (l. 112) ([`.github/workflows/ansible.yaml`](../../../.github/workflows/ansible.yaml))
  - reguła lokalnego planu ([`CLAUDE.md`](../../../CLAUDE.md), l. 140)
- Nie pisz: kroków CI, linterów, GitHub App (to `implementacja.md`); wyników `terraform plan` (to `odtwarzanie.md`)

### Akapit 4: aktualizacje zależności i słabe miejsce

- Długość: 3 zdania, ~50 słów
- Co powiedzieć: Renovate jako źródło PR z aktualizacjami; non-major scalane automatycznie, minor/major Ciliuma, Kubernetesa i wtyczki bouncera czeka na człowieka; nieudany przebieg CI na `main` bez ponowienia → scalona zmiana może zostać niezastosowana
- Fakty:
  - Cilium minor/major `automerge: false` ([`renovate.json5`](../../../renovate.json5), l. 72–85); non-major automerge po 3 dniach z presetu autora; Kubernetes i wtyczka bouncera bez automerge ([technologie/02](../knowledge-base/technologie/02-iac-gitops-ci.md) §8)
  - blokada stanu OCI (`412`/`404`), brak ponowień ([`CLAUDE.md`](../../../CLAUDE.md), l. 81)
- Nie pisz: przykładu z konkretną aktualizacją i datą (historia)

## Część 3: sieć i dostęp (~250 słów)

### Akapit 1: droga żądania z internetu do Traefika

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: publiczny DNS → domowe IP (dynamiczne, aktualizowane z klastra); router przekazuje 80/443 na adres LoadBalancer Traefika; Cilium ogłasza ten adres w LAN; Traefik: przekierowanie na HTTPS, TLS kończy się na Traefiku, wewnątrz zwykły HTTP; brak osobnego DNS dla LAN, ta sama droga dla wszystkich
- Fakty:
  - rekordy A apeksu i wildcard, `proxied = false`, `ignore_changes = [content]` ([`Terraform/cloudflare.tf`](../../../Terraform/cloudflare.tf), l. 33, 38, 48, 53); powód: proxy Cloudflare podmieniłoby IP klienta ([`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e))
  - przekierowania routera na `192.168.1.11` tylko w opisie, nie w kodzie ([`CLAUDE.md`](../../../CLAUDE.md), l. 66)
  - pula `cluster-pool` `.11`–`.12`, `.14`–`.20` ([`Kubernetes/bootstrap/cilium-lb/pools.yaml`](../../../Kubernetes/bootstrap/cilium-lb/pools.yaml), l. 4–10); Traefik `loadBalancerIP: 192.168.1.11`, `externalTrafficPolicy: Local` ([`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml), l. 95–96)
  - `web` → `websecure` stałe przekierowanie, nagłówki bezpieczeństwa na całym `websecure` (tamże, l. 64–74); TLS na Traefiku ([`CLAUDE.md`](../../../CLAUDE.md), l. 69)
  - brak split-horizon, LAN przez hairpin NAT routera ([`CLAUDE.md`](../../../CLAUDE.md), l. 71)
- Nie pisz: drogi ruchu gier na `.13` (dodatek, [05-projekt.md](05-projekt.md) temat 3 pkt 3); historii split-horizon; HTTP/3

### Akapit 2: filtr i tożsamość na wejściu (F2)

- Długość: 5 zdań, ~90 słów
- Co powiedzieć: każda trasa przez wspólny łańcuch: bouncer CrowdSec (decyzje + WAF) + limit równoległych żądań; trasy z logowaniem dodatkowo forward-auth do Authentika; logowanie tylko kontem Google; dostęp do aplikacji według grup; aplikacja bez przypisanej polityki zamknięta dla wszystkich; jawne wyjątki: Jellyfin i Immich z własnym OIDC, c-oop publiczny z limitem na adres; LAN i sieć podów omijają bouncer
- Fakty:
  - `public-chain` = `crowdsec-bouncer` + `timeout-standard` (`inFlightReq` 500) ([`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml), l. 20–27, 94–101); `authentik` = `authentik-challenge` + forwardAuth do outpostu (tamże, l. 43–49, 72–73)
  - tryb `stream`, AppSec włączony, `clientTrustedIPs` `192.168.1.0/24` i `10.244.0.0/16` ([`Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml`](../../../Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml), l. 11, 15–19)
  - przykład trasy z logowaniem: Sonarr `public-chain` + `authentik` ([`Kubernetes/apps/sonarr/ingress.yaml`](../../../Kubernetes/apps/sonarr/ingress.yaml), l. 14–18); wyjątki: Jellyfin `streaming-chain` ([`Kubernetes/apps/jellyfin/ingress.yaml`](../../../Kubernetes/apps/jellyfin/ingress.yaml), l. 15), Immich tylko `public-chain` ([`Kubernetes/apps/immich/ingress.yaml`](../../../Kubernetes/apps/immich/ingress.yaml), l. 15), c-oop `public-chain` + `c-oop-per-ip` ([`Kubernetes/apps/c-oop/ingress.yaml`](../../../Kubernetes/apps/c-oop/ingress.yaml), l. 17–19)
  - wszystkie trasy za Authentikiem, bez ograniczeń po IP ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6))
  - przepływ `google-only-authentication` ([`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf), l. 153); grupy `admins`, `vips`, `gamers`, `watchers`, `writers`, `photos` (tamże, l. 119, 132, 143, 599, 608, 617); polityki grup (tamże, l. 306–346)
  - aplikacja bez wiązania polityki odmawiana wszystkim ([`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md), l. 172)
- Literatura: [do uzupełnienia] — dostęp według tożsamości, nie lokalizacji w sieci (zero trust)
- Nie pisz: pełnej tabeli trybów dla każdego hosta (dodatek, [05-projekt.md](05-projekt.md) temat 4 pkt 3); otwartej rejestracji jako zamierzonej
- Decyzja: czy rejestracja nowego konta dowolnym kontem Google jest zamierzona [pytanie do autora]

### Akapit 3: płaszczyzna administracyjna i ruch wewnątrz klastra (F3)

- Długość: 5 zdań, ~90 słów
- Co powiedzieć: administracja (API klastra, API Talosa, Proxmox, SSH) tylko przez tailnet; reguły dostępu jako kod; właściciel: pełny dostęp; CI: wybrane porty i SSH do Proxmoxa; goście: Minecraft i DNS; `kubectl` przez proxy API operatora Tailscale; panele WWW (Argo CD, Grafana, Longhorn) nie przez tailnet, tylko publicznie za Authentikiem; w klastrze domyślne odrzucanie ruchu przychodzącego w przestrzeniach aplikacji
- Fakty:
  - `autogroup:owner` → `*:*` (l. 21–22); `tag:ci` → `tag:proxmox:22`, `:8006`, `tag:node:6443`, `:50000` (l. 40–45); `autogroup:shared` → Minecraft (l. 51–52) i DNS (l. 98–99); SSH Tailscale: właściciel (l. 104–109), CI do `tag:proxmox` (l. 117–121) ([`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson))
  - `apiServerProxyConfig.mode: "true"` ([`Kubernetes/bootstrap/tailscale-operator/kustomization.yaml`](../../../Kubernetes/bootstrap/tailscale-operator/kustomization.yaml), l. 20–21)
  - NetworkPolicy default-deny w `media`, `utilities`, `home`, `printing`, `pelican` ([`Kubernetes/apps/networkpolicies/`](../../../Kubernetes/apps/networkpolicies/kustomization.yaml)); powód: płaska sieć podów, qBittorrent i *arr bez własnego uwierzytelniania ([`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281))
- Nie pisz: macierzy NetworkPolicy, semantyki tożsamości Ciliuma, egressu Pelicana (dodatek); wyników skanu portów (nie ma w minimum)
- Decyzja: motyw dostępu według tożsamości zamiast ograniczeń po IP — jeśli już w `technologie.md`, tu tylko odesłanie

## Część 4: dane, kopie i sekrety (~250 słów)

### Akapit 1: gdzie leżą dane, co wychodzi poza dom (N1)

- Długość: 5 zdań, ~85 słów
- Co powiedzieć: dwa rodzaje miejsca: dane masowe (media, zdjęcia, pliki osobiste, pobieranie) na ZFS hosta przez NFS; stan aplikacji (konfiguracje, bazy, metryki, logi) na Longhornie, czyli na dyskach VM w `rpool`; repliki Longhorna chronią przed utratą VM, nie hosta; poza domem jednym zdaniem: tożsamość Google, stan Terraformu w OCI, kopie u Hetznera, DNS Cloudflare, tailnet, Bitwarden, GitHub, Discord; zasada podziału: w chmurze to, co musi przeżyć awarię domu albo potrzebuje adresu i reputacji [wniosek]; odesłanie do inwentarza przepływu danych w `odtwarzanie.md`
- Fakty:
  - ścieżki PV NFS: jak w Części 1 akapit 2 ([`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml))
  - Longhorn na dysku `scsi1` każdej VM, zvol na `local-zfs` ([technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) „Mapa warstwy danych”); wspólny `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1))
  - repliki nie chronią przed utratą hosta [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.1)
  - pełna tabela kategorii danych: [05-projekt.md](05-projekt.md) temat 5 pkt 1 (do ewentualnej tabeli)
  - usługi poza domem i zasada podziału [wniosek]: [technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2
- Nie pisz: replik Longhorna jako kopii zapasowej; co która usługa widzi i oceny prywatności (to inwentarz w `odtwarzanie.md`, [07-weryfikacja.md](07-weryfikacja.md) temat 1); skutków utraty dostawcy (dodatek)

### Akapit 2: co jest kopiowane, a co nie (F5)

- Długość: 5 zdań, ~90 słów
- Co powiedzieć: jedna kopia poza domem raz na dobę w nocy; Borg z deduplikacją i kompresją, szyfrowanie po stronie klienta, magazyn u Hetznera w Niemczech; bazy Postgres jako zrzut logiczny, reszta wolumenów aplikacji przez osobne zadania; retencja dzienna/tygodniowa/miesięczna; cotygodniowe migawki po stronie magazynu, których klucz klienta nie usunie; świadomie bez kopii: biblioteka mediów i pobierane pliki; ocena względem 3-2-1 krótko
- Fakty:
  - 9 CronJobów 03:00–04:45: `borgbackup` 03:00 ([`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml), l. 7), observability 03:30/03:35/03:40 ([`Kubernetes/bootstrap/observability/backup-cronjob.yaml`](../../../Kubernetes/bootstrap/observability/backup-cronjob.yaml), l. 9, 45, 81), Traefik 03:45, CrowdSec 03:50 ([`Kubernetes/bootstrap/traefik/backup-cronjob.yaml`](../../../Kubernetes/bootstrap/traefik/backup-cronjob.yaml), [`Kubernetes/bootstrap/crowdsec/backup-cronjob.yaml`](../../../Kubernetes/bootstrap/crowdsec/backup-cronjob.yaml), l. 9), media 04:00 ([`Kubernetes/apps/media-backup/cronjob.yaml`](../../../Kubernetes/apps/media-backup/cronjob.yaml), l. 7), home 04:30 ([`Kubernetes/apps/home-backup/cronjob.yaml`](../../../Kubernetes/apps/home-backup/cronjob.yaml), l. 7), Pelican 04:45 ([`Kubernetes/apps/pelican-backup/cronjob.yaml`](../../../Kubernetes/apps/pelican-backup/cronjob.yaml), l. 10)
  - `--encryption=repokey` (l. 44), `--compression zstd` (l. 86), `--keep-daily 7 --keep-weekly 4 --keep-monthly 6` (l. 114–116), `borg compact` (l. 147) ([`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh))
  - `pg_dump` Immich i Authentik (l. 26, 51); wolumeny w kopii: `immich-upload`, `personal-pvc` (l. 129, 132) ([`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml)); rodziny archiwów ([`SETUP.md`](../../../SETUP.md), l. 254–270)
  - konfiguracje aplikacji mediów wybierane etykietą `backup.interstellar/enabled=true` ([`Kubernetes/apps/media-backup/scripts/media-backup-orchestrator.sh`](../../../Kubernetes/apps/media-backup/scripts/media-backup-orchestrator.sh), l. 5)
  - Storage Box BX11 (1 TB), lokalizacja `fsn1` ([`Terraform/variables.tf`](../../../Terraform/variables.tf), l. 193–203); migawki: niedziela 06:00, maks. 10, `delete_protection`, `prevent_destroy` ([`Terraform/hetzner.tf`](../../../Terraform/hetzner.tf), l. 36–53); powód: klucz SSH klienta nie usunie migawek ([`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81))
  - żadne zadanie kopii nie montuje `media-pvc` ani puli pobierania (grep `claimName` w zadaniach kopii, 2026-12-11); pobierane pliki „re-downloadable” ([`docs/ssd-download-pool.md`](../../ssd-download-pool.md), l. 6); powód braku kopii biblioteki mediów [wniosek]: ponowne pobranie, BX11 1 TB wobec puli ok. 10,77 TiB
  - ocena „raczej 2-2-1” [wniosek] ([technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7, „Ocena względem 3-2-1”)
- Literatura: [do uzupełnienia] — reguła 3-2-1; definicja we `wstep.md`, tu odesłanie z cytatem
- Nie pisz: RTO (wynik testu odbudowy w `odtwarzanie.md`); RPO, próby odtworzenia z kopii, procedury odtworzenia (poza minimum; `SETUP.md` ma tylko przygotowanie i listę archiwów, l. 213–270; ograniczenie w `podsumowanie.md`)
- Decyzja: które dane są celowo bez kopii (media, światy gier, Pagewire) [pytanie do autora]

### Akapit 3: sekrety (N2)

- Długość: 4 zdania, ~75 słów
- Co powiedzieć: jedno źródło sekretów poza repo, dwa projekty: wpisywane ręcznie i generowane przez Terraform; trzech odbiorców: klaster (ESO, dwa magazyny), CI, stacja robocza; token dla klastra tylko do odczytu, oddzielny od tokenu Terraformu i CI; nic w klastrze nie pisze do Bitwardena; publiczne repo bez wartości sekretów, hook wykrywający klucze prywatne
- Fakty:
  - projekty `interstellar` i `interstellar-generated` ([`Terraform/bitwarden.tf`](../../../Terraform/bitwarden.tf), l. 12–13, 36)
  - `ClusterSecretStore` `bitwarden-store` ([`Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml), l. 4) i `bitwarden-store-generated` ([`Kubernetes/bootstrap/external-secrets/bitwarden-store-generated.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store-generated.yaml), l. 4)
  - token ESO zakłada w klastrze Terraform ([`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf), l. 22–29)
  - dwa konta maszynowe: Terraform + CI z zapisem, ESO tylko odczyt; „Nothing in the cluster writes to Bitwarden” ([`SETUP.md`](../../../SETUP.md), l. 13–17)
  - CI: `secrets.BW_ACCESS_TOKEN` ([`.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml), l. 40); stacja: `BWS_ACCESS_TOKEN` ([`scripts/setup-env.sh`](../../../scripts/setup-env.sh), l. 28)
  - `detect-private-key` w pre-commit ([`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml), l. 21)
- Nie pisz: listy 17 sekretów ręcznych, wzorców Terraformu (`random_password`, warunki) — to `implementacja.md`; motywu wyboru Bitwardena (to `technologie.md`)
- Decyzja: gdzie poza infrastrukturą leży `BWS_ACCESS_TOKEN` i hasło Borga (korzeń zaufania) — wspomnieć czy pominąć [pytanie do autora]

## Pytania do autora

1. Sprzęt `carbon`: README (i5-12600K, 32 GB) czy commity (Ryzen 9 3950X, 64 GB, Arc B580)? I czy model sprzętu idzie tu, czy do `implementacja.md` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §A.1).
2. Motyw trzech węzłów control plane na jednym hoście.
3. Zakres aplikacji (od tego zależy, czy *arr, Pelican, c-oop pojawiają się w Części 1 i w wyjątkach Części 3).
4. Otwarta rejestracja kontem Google: zamierzona czy luka.
5. Dane celowo bez kopii: biblioteka mediów, światy gier, Pagewire, clips-sftp.
6. Gdzie poza infrastrukturą leżą `BWS_ACCESS_TOKEN` i hasło Borga; czy klucz Borga jest wyeksportowany.

## Rysunki i tabele

Rysunek 1 — warstwy (Część 1). Szkic: Mermaid w [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.1. Każde pole ze źródłem:

- Pola, od dołu:
  - host `carbon` (Proxmox) — [`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml)
  - pule ZFS: `Storage` (HDD), `rpool` (NVMe, lustro), `SSDStage` (NVMe) — [technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) „Mapa warstwy danych”
  - serwer NFS + mergerfs na hoście — [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)
  - trzy VM `talos-1` (GPU), `talos-2` (USB), `talos-3`, każda CP + worker — [`Terraform/variables.tf`](../../../Terraform/variables.tf)
  - Kubernetes: Cilium, Longhorn, ESO, Traefik + CrowdSec + Authentik, operator Tailscale, Argo CD, obserwowalność — [`Kubernetes/bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml)
  - przestrzenie aplikacji `media`, `utilities`, `home`, `printing`, `pelican`, `pelican-servers` — [`Kubernetes/apps/namespaces.yaml`](../../../Kubernetes/apps/namespaces.yaml)
- Strzałki: `rpool` → dyski VM (system + Longhorn, etcd); `Storage`/`SSDStage` → NFS → PV w klastrze; GPU → talos-1; USB → talos-2; Cilium → wszystkie komponenty (sieć jako warunek)
- Nie rysuj: modeli sprzętu, wersji, liczby vCPU

Rysunek 2 — przepływ zmiany (Część 2). Mermaida w KB brak; lista kroków w [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.3.

- Pola:
  - autor + Renovate → PR
  - repo GitHub `main` (publiczne)
  - CI: workflow Terraform, Terraform-apps, Ansible — [`.github/workflows/`](../../../.github/workflows/terraform.yaml)
  - Argo CD w klastrze (`app-of-apps`) — [`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)
  - cele: klaster; Proxmox/Talos; usługi zewnętrzne (OCI stan, Cloudflare, Tailscale, Hetzner, Bitwarden, GitHub); aplikacje przez API; host `carbon`
  - Bitwarden jako źródło sekretów dla CI i ESO
- Strzałki: PR → `main`; `main` ← Argo CD (pull, ciągle) → klaster; `main` → CI (push przy zmianie) → Terraform → Proxmox/Talos i usługi zewnętrzne; CI → Terraform-apps → aplikacje; CI → Ansible przez tailnet → `carbon`; Bitwarden → CI, Bitwarden → ESO → Secret w klastrze
- Oznacz: pull (ciągłe uzgadnianie) vs push (tylko przy uruchomieniu)

Tabele: brak w minimum. Opcjonalnie tabela kategorii danych z [05-projekt.md](05-projekt.md) temat 5 pkt 1.
