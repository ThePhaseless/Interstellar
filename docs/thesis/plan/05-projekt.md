# Ściąga: Projekt (część „omówienie wyników”: projekt systemu)

- Rola tej części (hasła): składniki systemu; przepływ żądań, zmian i danych; granice zaufania; decyzje projektowe; podstawa do sprawdzenia zgodności z wymaganiami.
- Wymagania: [Z100] §7 ust. 1 pkt 1 (omówienie wyników); [U1, U6]: architektura, przepływ danych, granice zaufania, decyzje, możliwość sprawdzenia zgodności z wymaganiami; diagramy jako PNG/PDF w `images/` [struktura-pracy.md §4]; [DOD]: bez powtarzania części o technologiach, rozdział nie może mieć jednego podrozdziału, bez czwartego poziomu nagłówków [struktura-pracy.md §3].
- Orientacyjna objętość: patrz plan/README.md §2

## Tematy, w kolejności

### Temat 1 — hasła: stan, commit, granice systemu
- Pytania: na jaki dzień i commit opisany jest projekt? Co jest częścią systemu, a co tylko jego otoczeniem (router, VM Home Assistanta, SaaS)?
- Fakty: stan KB to `main` w `e51499c`, 2026-12-07 [KB README]; repo dziś na `20e95910` (sprawdzić różnice przed pisaniem). VM HA i router poza IaC, utrzymywane ręcznie [KB odtwarzanie-i-koszty.md §A.2, §A.3, §B.2].
- Brak w KB: decyzja, czy HA wchodzi w zakres pracy (granice zakresu zależą od odpowiedzi autora [struktura-pracy.md §4, wiersz „Cel i zakres”]); inne VM na `carbon` [pytania-do-autora.md „Platforma”: „Jakie VM poza trzema węzłami…”].

### Temat 2 — hasła: warstwy, sprzęt, Proxmox, Talos, Kubernetes
Uwaga: od sprzętu do aplikacji.
- Pytania: jakie są warstwy i co każda daje następnej? Dlaczego trzy węzły control-plane na jednym hoście? Co z tego wynika dla odporności (jedna maszyna fizyczna)?
- Fakty:
  - Host `carbon`, Proxmox VE, pule ZFS `rpool` (lustro NVMe: system, dyski VM, etcd, dyski Longhorna), `Storage` (RAIDZ1 5×3 TB), `SSDStage` (NVMe 238 GiB) [KB odtwarzanie-i-koszty.md §A.1], [KB historia/05 §9.1].
  - 3 VM Talos (talos-1/2/3, VMID 110–112, vCPU 4/6/6, po 16 GiB, każda control plane + worker), VIP API `192.168.1.100` [KB historia/05 §9.2], [plik `Terraform/variables.tf`].
  - Talos `v1.14.7`, Kubernetes `1.37.3`, Cilium 1.20.5 bez kube-proxy [KB historia/05 §9.2].
  - Urządzenia przypięte do węzłów: GPU Arc B580 → talos-1, drukarka USB → talos-2 (Ansible, nie Terraform) [KB odtwarzanie-i-koszty.md §A.2], [CLAUDE.md, gotcha Pagewire].
  - Namespace'y i aplikacje [KB historia/05 §9.10], [plik `Kubernetes/apps/namespaces.yaml`].
- Granica założenia: jeden host fizyczny, repliki Longhorna na tym samym `rpool` [KB odtwarzanie-i-koszty.md §B.1].
- Sprzeczność do rozstrzygnięcia przed opisem sprzętu: README (i5-12600K, 32 GB) a commit `bc91666` i spec energii (Ryzen 9 3950X, 64 GB) [KB odtwarzanie-i-koszty.md §A.1], [pytania-do-autora.md „Najpierw”: „Na jakim sprzęcie działa `carbon`?”].
- Brak w KB: motyw trzech węzłów CP [pytania-do-autora.md „Platforma”: „Dlaczego trzy węzły control-plane…”].

### Temat 3 — hasła: sieć, żądanie, Traefik, DNS, ruch gier
- Pytania: którędy idzie żądanie HTTP od klienta do poda i co je filtruje na każdym kroku? Czym różni się druga droga (ruch gier)? Jak klienci z LAN docierają do usług bez split-horizon? Gdzie zachowany jest prawdziwy IP klienta i po co?
- Fakty (droga HTTP, 9 kroków): Cloudflare DNS bez proxy + `cloudflare-ddns` → router Mercusys (80/443 → `192.168.1.11`) → Cilium LB-IPAM + L2 (`externalTrafficPolicy: Local`) → Traefik `web`/`websecure` (TLS, `security-headers`) → `public-chain` (bouncer CrowdSec + AppSec) → middleware `authentik` lub OIDC aplikacji → NetworkPolicy → aplikacja po HTTP [KB technologie/03 §12.1], [plik `Kubernetes/apps/sonarr/ingress.yaml`].
- Fakty (ruch gier): porty `25565-25600` TCP/UDP → `192.168.1.13` (`games-pool`), `externalTrafficPolicy: Cluster`, DSR, omija Traefika/CrowdSec/Authentika [KB technologie/03 §12.1], [KB historia/05 §9.3].
- Fakty (DNS): brak split-horizon od 2026-12-02, LAN przez hairpin NAT; pody przez CoreDNS i resolwery węzłów, nie przez AdGuarda [KB historia/05 §3.6, §9.3], [CLAUDE.md, gotchas DNS].
- Fakty (Tailscale): tylko administracja (API K8s przez proxy operatora, Talos 50000, Proxmox 22/8006, SSH) i DNS; CI jako `tag:ci` [KB technologie/03 §12.3], [plik `Tailscale/policy.hujson`].
- Pule adresów: `cluster-pool` `.11-.12`, `.14-.20`; `games-pool` `.13`; L2 tylko `ens18`; DHCP routera `.180-.253` [plik `Kubernetes/bootstrap/cilium-lb/pools.yaml`], [KB historia/05 §9.3].
- Cytować: NIST SP 800-207 §2.1 przy modelu dostępu [struktura-pracy.md §5].

### Temat 4 — hasła: tożsamość, Authentik, granice zaufania
- Pytania: gdzie kończy się zaufanie do sieci, a zaczyna do tożsamości? Które wyjątki są świadome i dlaczego (Jellyfin/Immich na własnym OIDC, `/public` w Copyparty, trasy serwer-serwer Pelicana, apeks i `auth`)? Jak model ma się do zasad zero trust i czego mu brakuje (egress, panele w innych namespace'ach)?
- Fakty: Authentik jedyną bramą (forward-auth `forward_domain`/`forward_single` albo OIDC), logowanie Google, grupy i polityki [KB historia/05 §9.4], [plik `Terraform/apps/authentik.tf`]; usunięcie `private-chain`/`tailscale-only` 2026-08-21 [KB technologie/03 §12.2]; NetworkPolicy default-deny ingress w namespace'ach aplikacji, egress tylko dla Pelicana [KB historia/05 §4.3, §9.4]; PSS `baseline`, `privileged` tylko `printing` [KB technologie/03 §12.4].
- Ewolucja modelu (krótko, odesłanie do historii): VPS + WireGuard → HAProxy na Oracle → bezpośrednie wystawienie [KB technologie/03 §12.5].
- Cytować: NIST SP 800-207, CISA ZTMM v2.0 [struktura-pracy.md §5].

### Temat 5 — hasła: dane, ZFS, Longhorn, kopie
- Pytania: które klasy danych trafiają do NFS, które do Longhorna, a które nigdzie nie mają kopii? Dlaczego media bez kopii? Ile kopii daje układ według 3-2-1?
- Fakty: mapa warstwy danych [KB technologie/04 „Mapa warstwy danych”]; PV NFS `media-pvc`, `downloads-pool-pvc` (mergerfs NVMe → HDD), `personal-pvc`, `immich-upload` [KB historia/05 §9.5], [plik `Kubernetes/apps/common/media-pv.yaml`]; klasy Longhorna [KB historia/05 §9.5].
- Kopie: Borg → Hetzner BX11, CronJoby 03:00–04:45, retencja 7/4/6, snapshoty Hetznera co tydzień, maks. 10 [KB technologie/04 §7], [plik `Terraform/hetzner.tf`]; lista danych bez kopii [KB technologie/04 §7 „Czego nie ma w kopii”]; ocena „raczej 2-2-1” to [wniosek] KB, do sprawdzenia pomiarem 3 [KB technologie/04 §7 „Ocena względem 3-2-1”].
- Cytować: Ruggiero, Heckathorn 2012 (3-2-1) [struktura-pracy.md §5].
- Uwaga: szczegóły RPO/RTO należą do części o odtwarzaniu; tu tylko przepływ danych.

### Temat 6 — hasła: sekrety, Bitwarden, korzenie zaufania
- Pytania: skąd klaster i CI biorą sekrety? Czego nie da się odtworzyć z gita i gdzie to leży? Jaka jest zależność cykliczna przy odtwarzaniu?
- Fakty: Bitwarden SM + ESO, magazyny `bitwarden-store` i `bitwarden-store-generated`; `random_password` → Bitwarden z `ignore_changes` [KB historia/05 §9.7], [CLAUDE.md, Conventions]; `BWS_ACCESS_TOKEN`, stan w OCI, passphrase Borga [KB odtwarzanie-i-koszty.md §B.3]; Terraform zapisuje ID sekretów jako zmienne repo `BWS_ID_*` [KB technologie/02 §3].
- Brak w KB: gdzie leży kopia offline korzeni zaufania [pytania-do-autora.md „Najpierw”: „Na wypadek utraty domu…”].

### Temat 7 — hasła: zmiana, GitOps, IaC, CI
- Pytania: jaką drogą trafia na produkcję zmiana w Kubernetesie, w infrastrukturze, w konfiguracji aplikacji, na hoście i w zależnościach? Gdzie model jest pull (ArgoCD), a gdzie push (Terraform i Ansible z CI)? Kto ma poświadczenia do czego? Gdzie projekt odstępuje od zasad OpenGitOps?
- Fakty: ścieżki A–E [KB technologie/02 §11]; mapa narzędzie → warstwa [KB technologie/02 §1]; `app-of-apps` z `prune`, `selfHeal`, `PruneLast`, jedna `Application` na całe `Kubernetes/` [KB technologie/02 §6]; auto-apply Terraform na `main` przy niepustym planie i reguła lokalnego planu przed pushem [KB technologie/02 §11 B], [CLAUDE.md, Workflow]; Renovate z automerge poza K8s/Cilium/wtyczką Traefika [KB technologie/02 §11 E].
- Porównanie modeli E1–E5 (poświadczenia, dryf) [KB technologie/02 §11 „Porównanie z wcześniejszymi okresami”].
- Cytować: OpenGitOps v1.0.0; Beetz, Harrer 2022; Morris (IaC) [struktura-pracy.md §5].

### Temat 8 — hasła: chmura, dostawcy, zasoby poza domem
- Pytania: co działa poza domem i dlaczego nie da się/nie warto tego repatriować? Co się stanie, gdy dany dostawca zniknie?
- Fakty: Oracle `compute` (A1.Flex 4 OCPU/24 GB, urządzenie osobiste w tailnecie), bucket `tf-state`, Email Delivery, budżet `free_tier_guard`; Hetzner Storage Box; SaaS: Cloudflare, Tailscale, Bitwarden, GitHub, Google OAuth, Discord, Let's Encrypt [KB odtwarzanie-i-koszty.md §A.4]; poczta zostaje w chmurze [KB technologie/05 „Skrzynki zostają w chmurze”].
- Brak w KB: tryb konta OCI (Free Tier czy PAYG) [pytania-do-autora.md „Najpierw”: „Czy konto Oracle Cloud jest w trybie Free Tier, czy Pay As You Go?”].

### Temat 9 — hasła: decyzje, alternatywy, dowody
Uwaga: forma tabeli: decyzja, alternatywa, powód, dowód.
- Kandydaci z dowodem w repo:
  - Brak split-horizon (jeden adres `games.nerine.dev` dla TCP i UDP) [KB historia/05 §3.6].
  - Cilium LB-IPAM/L2 + DSR zamiast MetalLB (prawdziwe IP dla UDP) [KB historia/05 §4.5], [CLAUDE.md, gotcha „Cilium assigns…”].
  - Tożsamość zamiast allowlist adresów [KB technologie/03 §12.2].
  - Jedna `Application` zamiast ApplicationSets (odstępstwo od planu) [KB historia/04 §10].
  - Dwa rooty Terraform, stan w OCI [KB technologie/02 §3].
  - Prune wyłączony dla Cilium i `pelican-servers` [KB technologie/02 §6].
  - Media bez kopii (do ponownego pobrania) [KB technologie/04 §7].
- Decyzje bez motywu w KB (nie wpisywać powodu bez odpowiedzi autora): ArgoCD zamiast Flux, Talos zamiast k3s/RKE2, Cilium [pytania-do-autora.md „IaC i CI”, „Platforma”], [KB historia/05, pyt. 15].
- Uwaga [DOD]: uzasadnienie wyboru narzędzia należy do założeń metodycznych; tu tylko decyzje o złożeniu systemu.

## Rysunki i tabele do przygotowania

1. Rys. warstw platformy: sprzęt → Proxmox/ZFS (3 pule) → 3 VM Talos (role, urządzenia) → Kubernetes (Cilium, Longhorn, ArgoCD) → namespace'y aplikacji. Dane: `Terraform/variables.tf`, `Terraform/proxmox.tf`, `Kubernetes/apps/namespaces.yaml`, `Kubernetes/bootstrap/kustomization.yaml`, [KB historia/05 §9.1–9.2, §9.10].
2. Rys. sieci i drogi żądania: internet → Cloudflare DNS → router → VIP `.11` (L2) → Traefik → łańcuchy middleware → Authentik → NetworkPolicy → pod; obok druga droga UDP/TCP na `.13` z DSR; osobno Tailscale (admin, DNS, CI). Dane: `Kubernetes/bootstrap/cilium-lb/pools.yaml`, `Kubernetes/bootstrap/traefik/middlewares.yaml`, `Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml`, `Tailscale/policy.hujson`, [KB technologie/03 §12.1].
3. Rys. granic zaufania: strefy internet / LAN / tailnet / sieć podów / SaaS, zaznaczone wyjątki z [KB technologie/03 §12.2]. Może być połączony z rys. 2, jeśli zostanie czytelny.
4. Rys. przepływu zmiany GitOps: commit → pre-commit/CI lint → (a) ArgoCD pull → klaster; (b) Terraform plan/apply → Proxmox, Talos, OCI, Cloudflare, Tailscale, Bitwarden, Hetzner; (c) `Terraform/apps` przez port-forward; (d) Ansible → `carbon`; Renovate jako źródło PR. Dane: `.github/workflows/`, `Kubernetes/bootstrap/argocd/app-of-apps.yaml`, `renovate.json5`, [KB technologie/02 §1, §11].
5. Rys. danych i kopii: pule ZFS → NFS/mergerfs → PV; Longhorn na `rpool`; CronJoby Borg (godziny) → Hetzner + snapshoty; zaznaczone dane bez kopii. Dane: `Kubernetes/apps/common/media-pv.yaml`, `Kubernetes/apps/borgbackup/cronjob.yaml`, `Terraform/hetzner.tf`, [KB technologie/04 „Mapa”, §7].
6. Tab. zasobów poza domem i skutków ich utraty [KB odtwarzanie-i-koszty.md §A.4, §B.3].
7. Tab. decyzji projektowych (temat 9).
8. Opcjonalnie tab. mapowania wymaganie → element projektu (jeśli część o założeniach ma numerowane wymagania).

## Czego brakuje (pomiary, odpowiedzi autora)

- Aktualny sprzęt `carbon` [pytania-do-autora.md „Najpierw”: „Na jakim sprzęcie działa `carbon`?”].
- Motywy: trzy węzły CP, Talos, ArgoCD, Cilium [pytania-do-autora.md „Platforma”, „IaC i CI”], [KB historia/05, pyt. 15].
- Zakres: *arr w pracy czy poza nią [pytania-do-autora.md „Najpierw”: „Jak przedstawić w pracy Sonarr, Radarr, Prowlarr i qBittorrent…”]; HA w zakresie czy nie: brak osobnego pytania (najbliższe: „Dane i kopie”: „Jak robiona jest kopia VM Home Assistanta…”, „Aplikacje i repatriacja”: „Czy VM Home Assistanta to HA OS…”); decyzja autora.
- Kopia offline korzeni zaufania [pytania-do-autora.md „Najpierw”: „Na wypadek utraty domu: gdzie poza infrastrukturą leżą `BWS_ACCESS_TOKEN`…”].
- Numerowana lista wymagań z części o założeniach (brak w KB; rozproszone w KB technologie/03 i odtwarzanie-i-koszty.md §B.1 [struktura-pracy.md §4]).

## Pułapki

- Powtarzanie opisu narzędzi z części o technologiach [DOD], „jak w dokumentacji” [U1, U2].
- Diagram bez źródła w repo; każdy element musi mieć plik, z którego go narysowano.
- Opis stanu z innego dnia niż reszta pracy (KB: 2026-12-07; repo idzie dalej).
- Mieszanie projektu z historią: ewolucja należy do implementacji lub wstępu, tu najwyżej odesłanie.
- Podawanie motywów decyzji, których KB nie zna, jako faktów.
- Rozdział z jednym podrozdziałem albo nagłówki czwartego poziomu [DOD].
- Liczba vCPU z README (8/8/8) zamiast z `Terraform/variables.tf` (4/6/6) [KB historia/05 §9.1].

## Checklista przed oddaniem tej części

- [ ] Każdy diagram ma plik w `images/` i podpis ze źródłem w repo.
- [ ] Każdy element projektu da się odnieść do wymagania z części o założeniach.
- [ ] Granice zaufania i świadome wyjątki są nazwane wprost.
- [ ] Podział pull/push i odstępstwa od OpenGitOps są pokazane, z cytatem.
- [ ] Dane bez kopii i granica „jeden host” są nazwane.
- [ ] Sprzęt i rozmiary VM sprawdzone z autorem i z `Terraform/variables.tf`.
- [ ] Żaden opis narzędzia nie powtarza części o technologiach.
- [ ] Data i commit opisywanego stanu podane raz, na początku.
