# Przewodnik: chapters/technologie.md

Rola: wymagania wyprowadzone z cech z celu (cel w `wstep.md`), założenia, wybór technologii z jedną alternatywą i powodem, tabela wymaganie → czym sprawdzone w `odtwarzanie.md` (N5 w `koszty.md`). Tylko „dlaczego to, a nie tamto”; bez opisu narzędzi jak w dokumentacji.
Budżet: około 1400 słów (75–80 zdań) według [minimum.md](minimum.md): 250 + 100 + 900 + 150.
Zastępuje w wersji minimum: [04-zalozenia-wymagania-technologie.md](04-zalozenia-wymagania-technologie.md) (tematy 2–4, 6–7, 9). Kryteria wyboru jako macierz, licencje, wybór aplikacji (temat 8) i drobne komponenty zostają tam jako dodatki.

Oznaczenia: [wniosek] to rozumowanie autora bazy wiedzy, nie Twój motyw; [nieznane] repo nie mówi; [pytanie do autora] wpisujesz Ty albo zdanie wypada.

## Część 1: wymagania (~250 słów)

### Akapit 1: skąd wymagania

- Długość: 2 zdania, ~35 słów
- Co powiedzieć: wymagania ← cechy z celu (prywatność, odtwarzalność, dostępność, trwałość danych, bezpieczeństwo dostępu) + kryterium kosztu; spisane po budowie (rekonstrukcja), nie przed
- Fakty:
  - kolejność cech według autora: prywatność → odtwarzalność → dostępność i trwałość danych; bezpieczeństwo dostępu „daje już podejście” ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora”)
  - repo bez dokumentu wymagań; jedyny zapisany cel przed budową: plan migracji „Manual configuration and deployments” → „immutable, API-driven”, „GitOps with ArgoCD” (plik `.github/prompts/plan-k3sToTalosOsMigration.prompt.md`, l. 129, 133, 136 w [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666))
- Nie pisz: definicji cech ani celu (są w `wstep.md`, tylko odesłanie)
- Decyzja: czy w tekście przyznajesz, że wymagania odtworzono po fakcie [pytanie do autora]

### Akapit 2: lista wymagań funkcjonalnych

- Długość: 1 zdanie wprowadzenia + 5 punktów po 1 zdaniu, ~105 słów
- Co powiedzieć (punkty, każdy z identyfikatorem F1–F5 do tabeli w części 4):
  - F1 zamienniki wybranych usług chmurowych działają w domu, pod jedną domeną
  - F2 usługi z internetu tylko po zalogowaniu, wyjątki jawne
  - F3 administracja (API klastra, Talos, Proxmox, SSH) tylko przez sieć prywatną
  - F4 stan infrastruktury i aplikacji opisany w repozytorium, odchylenie wykrywane i cofane
  - F5 codzienna kopia danych użytkowników poza domem
- Fakty:
  - F1: mapowanie usług chmurowych → zamienniki (Zdjęcia Google → Immich, VOD/Plex → Jellyfin, NextDNS → AdGuard Home, chmury producentów → Home Assistant, udostępnianie plików → copyparty) w [technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1; które z nich w zakresie: zakres w `wstep.md`
  - F2: od 2026-08-21 każda trasa za Authentikiem, bez ograniczeń po adresie IP ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6))
  - F3: porty administracyjne tylko w ACL tailnetu: właściciel `*:*` (l. 21–22), CI `tag:proxmox:22`, `:8006`, `tag:node:6443`, `:50000` (l. 40–45) ([`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)); panele WWW (Argo CD, Longhorn, Grafana) publicznie za Authentikiem ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6))
  - F4: `app-of-apps` z `prune: true`, `selfHeal: true` ([`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), l. 21–23); CI: `terraform plan -detailed-exitcode` ([`.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml), l. 204)
  - F5: CronJob `0 3 * * *` ([`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml), l. 7); alert po 36 h bez udanej kopii ([`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml), l. 336, 344)
- Nie pisz: jak to zrealizowano (to `projekt.md`); nazw narzędzi w samym wymaganiu
- Decyzja: lista usług w F1 (*arr, Pelican, Home Assistant, c-oop w zakresie czy nie) — z zakresu w `wstep.md`

### Akapit 3: lista wymagań niefunkcjonalnych

- Długość: 1 zdanie wprowadzenia + 5 punktów po 1 zdaniu, ~110 słów
- Co powiedzieć (N1–N5):
  - N1 prywatność: dane użytkowników w domu, każdy przepływ na zewnątrz spisany z tym, kto widzi dane jawnie
  - N2 sekrety poza repozytorium, jedno źródło
  - N3 odtwarzalność od zera: platforma z repozytorium, mierzona czasem odbudowy (RTO) i liczbą kroków ręcznych
  - N4 dostępność usług
  - N5 koszt utrzymania ≤ 2 × suma subskrypcji o podobnym efekcie
- Fakty:
  - N1: co zostaje w chmurze (Google jako tożsamość, OCI, Hetzner, Cloudflare, Tailscale, Bitwarden, GitHub, Discord) — [technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2; kopie szyfrowane `--encryption=repokey` ([`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh), l. 44)
  - N2: dwa magazyny `bitwarden-store` i `bitwarden-store-generated` ([`Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml))
  - N3: podział warstw automatycznie / półautomatycznie / ręcznie — [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.2
  - N4: metryki trzymane 90 dni (`compactor_blocks_retention_period: 90d`, [`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), l. 46)
  - N1: miara = inwentarz przepływu danych, kryterium zaliczenia otwarte ([07-weryfikacja.md](07-weryfikacja.md), temat 1 pkt 6)
  - N3: RTO i kroki ręczne mierzone testem odbudowy ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 3); cel obiecuje odbudowę od zera (decyzja autora 2026-12-11, [README.md](README.md), §0)
  - N5: kryterium autora z 2026-12-08 ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora”), zostaje w minimum 2026-12-11 ([README.md](README.md), §0)
- Literatura: [do uzupełnienia] — podział wymagań na funkcjonalne i niefunkcjonalne (podręcznik inżynierii oprogramowania)
- Nie pisz: wartości docelowych bez decyzji (RTO, liczba kroków ręcznych, SLO); liczb z ściągi jako Twoich decyzji; RTO to wynik pomiaru w `odtwarzanie.md`, nie liczba tutaj
- Decyzja: wartości docelowe N3 (RTO, liczba kroków ręcznych), N4 (SLO, okres) i kryterium N1 albo jawne „bez wartości docelowej” [pytanie do autora]

## Część 2: założenia i ograniczenia (~100 słów)

### Akapit 1: granice, w których działa projekt

- Długość: 6 zdań, ~100 słów
- Co powiedzieć: jeden host fizyczny; jedno łącze domowe z dynamicznym publicznym IP; router konsumencki poza kodem; zaufani użytkownicy; korzenie zaufania u dostawców chmurowych; budżet = kryterium N5
- Fakty:
  - jeden host: trzy węzły Talosa, etcd i dyski Longhorna jako zvol na jednym lustrze NVMe `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)); repliki chronią przed utratą VM, nie hosta [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.1)
  - łącze: dynamiczny adres, rekordy A aktualizuje `cloudflare-ddns`; brak split-horizon DNS, LAN też przez hairpin NAT ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpisy o Orange i o split-horizon DNS)
  - router Mercusys, przekierowania i pula DHCP tylko w opisie, nie w kodzie ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas, wpisy o routerze i puli DHCP)
  - zaufani użytkownicy: „One node and trusted users” przy serwerach gier ([`cb3c984`](https://github.com/ThePhaseless/Interstellar/commit/cb3c984))
  - korzenie zaufania: token Bitwardena, bucket stanu w OCI, passphrase Borga, GitHub ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.3)
- Literatura: [do uzupełnienia] — założenia jako granica zakresu (opcjonalnie; można bez cytatu)
- Nie pisz: historii CGNAT (tło we `wstep.md`); szczegółów sieci (to `projekt.md`)
- Decyzja: liczba użytkowników poza Tobą [pytanie do autora]

## Część 3: wybór technologii (~900 słów)

Schemat każdego akapitu: warstwa → wybrane → jedna alternatywa → powód (zapisany w repo albo Twój motyw). Gdzie motywu brak w repo: [pytanie do autora]; [wniosek] wolno użyć tylko po Twoim potwierdzeniu.

### Akapit 1: kryteria wyboru

- Długość: 3–4 zdania, ~60 słów
- Co powiedzieć: kryteria wynikają z wymagań: deklaratywność (N3, F4), koszt i licencja (N5), nakład utrzymania przy jednej osobie, prywatność (N1); część narzędzi odziedziczona, nie wybierana na nowo
- Fakty: zestaw kryteriów L/D/K/U/P to propozycja ściągi [wniosek] ([04-zalozenia-wymagania-technologie.md](04-zalozenia-wymagania-technologie.md), temat 5)
- Nie pisz: macierzy komponent × kryterium (dodatek, poza minimum)
- Decyzja: które kryteria naprawdę rozstrzygały [pytanie do autora]

### Akapit 2: hypervisor — Proxmox VE

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: rola (VM Talosa, VM Home Assistanta, serwer NFS na ZFS na tym samym hoście) → alternatywa: Talos bezpośrednio na sprzęcie → powód
- Fakty:
  - VM zakładane Terraformem ([`Terraform/proxmox.tf`](../../../Terraform/proxmox.tf)); host konfigurowany Ansiblem ([`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml))
  - serwer NFS na hoście startuje przed VM (`Before=pve-guests.service`, [`CLAUDE.md`](../../../CLAUDE.md), l. 105)
  - powód odrzucenia „bez hypervisora”: trzy węzły control-plane = trzy maszyny; NFS, ZFS i HA i tak potrzebują hosta [wniosek] ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.1)
- Literatura: [do uzupełnienia] — wirtualizacja / hypervisor typu 1 (jeśli w ogóle definiujesz)
- Nie pisz: licencji Broadcomu/ESXi jako faktu (strony nie pobrano, [technologie/01](../knowledge-base/technologie/01-platforma-i-orkiestracja.md) §3); historii przejścia na Proxmoxa
- Decyzja: alternatywa „bez hypervisora” czy ESXi; motyw wyboru Proxmoxa [pytanie do autora]

### Akapit 3: system węzłów — Talos Linux

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: system tylko pod Kubernetesa, konfiguracja przez API z Terraformu → alternatywa: k3s w kontenerach LXC (stan poprzedni) → powód: ręczna konfiguracja vs niezmienny system sterowany API
- Fakty:
  - plan migracji: stan „K3s running on Proxmox LXC containers; Manual configuration and deployments”, cel „TalosOS on Proxmox VMs (immutable, API-driven Kubernetes OS)” ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666), plik promptu l. 129, 133)
  - konfiguracja i aktualizacje węzłów z Terraformu ([`Terraform/talos.tf`](../../../Terraform/talos.tf), [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf))
  - słaba izolacja uprzywilejowanego LXC [wniosek] ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.6)
- Literatura: [do uzupełnienia] — niezmienna infrastruktura (immutable infrastructure)
- Nie pisz: rozszerzeń obrazów, wersji, VIP API (to `implementacja.md`)

### Akapit 4: sieć klastra — Cilium

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: CNI + zastąpienie kube-proxy + egzekwowanie NetworkPolicy → alternatywa: stan poprzedni Flannel + kube-proxy + kube-network-policies → powód z tabeli „Before/After”
- Fakty:
  - PR [#791](https://github.com/ThePhaseless/Interstellar/pull/791) (scalony 2026-12-01): SNAT i utrata IP klienta → DSR z prawdziwym IP dla TCP i UDP; zalew logów `--v=2` → egzekwowanie według tożsamości; brak widoczności ruchu → Hubble
  - kube-network-policies: dwie linie logu na pakiet, ok. 8,4 GiB/dzień, 97% danych w Loki (`Kubernetes/AGENTS.md`, l. 239 w [`e7ae5da`](https://github.com/ThePhaseless/Interstellar/commit/e7ae5da))
  - prawdziwe IP gracza po UDP dla serwerów gier, które weszły tego samego dnia [wniosek] ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.8)
- Literatura: [do uzupełnienia] — eBPF albo model sieci Kubernetesa (CNI), jeśli wprowadzasz pojęcie
- Nie pisz: przebiegu migracji, fazy 0, adnotacji Argo CD (to `implementacja.md`)
- Decyzja: dlaczego zmiana akurat w 2026-12 [pytanie do autora] (repo: [nieznane])

### Akapit 5: infrastruktura jako kod — Terraform

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: jedno narzędzie dla VM, Talosa, chmur, sekretów i konfiguracji aplikacji → alternatywa: OpenTofu → dwa podejścia, dwa powroty tego samego dnia; licencja nie przeważyła
- Fakty:
  - epizod 1: [`6930efc`](https://github.com/ThePhaseless/Interstellar/commit/6930efc) (lockfile `tofu init`, 2025-07-26) → „migrate back to terraform” [`75e604b`](https://github.com/ThePhaseless/Interstellar/commit/75e604b) (ten sam dzień)
  - epizod 2: „migrate to opentofu” [`afad10b`](https://github.com/ThePhaseless/Interstellar/commit/afad10b) → „migrate to terraform” [`06e540f`](https://github.com/ThePhaseless/Interstellar/commit/06e540f) (oba 2026-02-01)
  - stan w backendzie `oci` ([`Terraform/backend.tf`](../../../Terraform/backend.tf), l. 7); brak tego backendu w OpenTofu jako powód drugiego powrotu: [wniosek] ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.31)
- Literatura: [do uzupełnienia] — zmiana licencji Terraformu i fork OpenTofu (komunikat HashiCorp / OpenTofu)
- Nie pisz: dwóch rootów i kolejności apply (to `implementacja.md`)
- Decyzja: powód powrotów [pytanie do autora] (commity go nie podają)

### Akapit 6: dostarczanie zmian do klastra — Argo CD

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: klaster sam pobiera stan z gita (pull) → alternatywa: push z CI (`kubectl apply`, stan k3s) → powód: zapisany cel GitOps, ciągłe wykrywanie dryfu
- Fakty:
  - plan migracji: workflow `kubectl apply` „Will eventually be automated by ArgoCD on Git push” ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666), plik promptu l. 2742); ten sam commit usuwa `.github/workflows/kubernetes.yaml`
  - `prune: true`, `selfHeal: true` ([`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), l. 21–23)
  - CI bez kubeconfigu [wniosek] ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.12)
- Literatura: [do uzupełnienia] — zasady GitOps (pull, ciągłe uzgadnianie); definicja już we `wstep.md`, tu tylko odesłanie z cytatem
- Nie pisz: definicji GitOps (jest we `wstep.md`); Fluxa jako drugiej alternatywy (minimum: jedna)

### Akapit 7: sekrety — Bitwarden Secrets Manager + External Secrets Operator

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: jedno źródło sekretów poza repo dla trzech konsumentów (Terraform, CI, klaster) → alternatywa: SOPS (zaszyfrowane pliki w repo) → powód [pytanie do autora]
- Fakty:
  - CI czyta przez `bitwarden/sm-action` ([`.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml), l. 38)
  - klaster: ESO, magazyny `bitwarden-store`, `bitwarden-store-generated` ([`Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml))
  - Terraform losuje hasła i zapisuje je do Bitwardena ([`Terraform/secrets.tf`](../../../Terraform/secrets.tf))
  - brak zaszyfrowanych blobów w publicznym repo, jedno źródło dla trzech konsumentów: [wniosek] ([04-zalozenia-wymagania-technologie.md](04-zalozenia-wymagania-technologie.md), temat 7)
- Nie pisz: listy 17 sekretów i kont maszynowych (to `implementacja.md`)
- Decyzja: motyw wyboru Bitwardena zamiast SOPS [pytanie do autora] (repo: [nieznane])

### Akapit 8: kopie zapasowe — Borg + Hetzner Storage Box

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: kopia plikowa z deduplikacją i szyfrowaniem do magazynu poza domem → alternatywa: natywne kopie Longhorna (próba z MinIO cofnięta) → powód zapisany w commicie: rozmiar kopii
- Fakty:
  - „chunk-level deduplication and zstd compression keep backup sizes small compared to Longhorn native snapshots, which store full volume data per backup” ([`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), 2026-06-03)
  - cel: Storage Box bx11 dodany w [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec) (2026-02-24); konfiguracja [`Terraform/hetzner.tf`](../../../Terraform/hetzner.tf)
  - szyfrowanie `repokey` ([`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh), l. 44)
- Literatura: [do uzupełnienia] — reguła 3-2-1 (definicja we `wstep.md`, tu tylko odesłanie)
- Nie pisz: listy archiwów, retencji, ocenę 3-2-1 (to `projekt.md`, część o danych)
- Decyzja: dlaczego Hetzner, a nie magazyn S3 [pytanie do autora] (repo: [nieznane])

### Akapit 9: dostęp — Tailscale (administracja) + Authentik (usługi)

- Długość: 5–6 zdań, ~105 słów
- Co powiedzieć: podział: administracja przez tailnet, usługi publicznie za logowaniem → alternatywa: usługi tylko z LAN/tailnetu (ograniczenie po IP, stan do 2026-08) → zmiana na dostęp według tożsamości
- Fakty:
  - „Every route that was limited to the LAN/Tailscale source ranges is now on public-chain … Access is enforced by Authentik alone” ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6), 2026-08-21); koszt zapisany w tym commicie: `argocd login` z CLI tylko przez port-forward
  - logowanie wyłącznie kontem Google ([`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec)); konfiguracja Authentika w [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf)
  - ACL tailnetu jako kod ([`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson))
- Literatura: [do uzupełnienia] — zero trust (dostęp według tożsamości, nie lokalizacji w sieci)
- Nie pisz: drogi żądania przez Traefika i middleware (to `projekt.md`); Authelii i WireGuarda jako alternatyw (motywy [nieznane])
- Decyzja: motyw przejścia na dostęp według tożsamości i motyw logowania tylko Google [pytanie do autora]

## Część 4: metoda weryfikacji (~150 słów + tabela)

### Akapit 1: zasada metody

- Długość: 5 zdań, ~80 słów
- Co powiedzieć: dwa nowe pomiary + dane istniejące; test odbudowy (S1 albo S2) z RTO i krokami ręcznymi; inwentarz przepływu danych; dryf, dostępność z metryk, awarie z historii; kryterium kosztu sprawdzone w `koszty.md`; każdy wynik wraca do ID wymagania
- Fakty:
  - test odbudowy i inwentarz prywatności w minimum, kryterium kosztu zostaje: decyzje autora 2026-12-11 ([README.md](README.md), §0)
  - scenariusze S1 (jeden węzeł) i S2 (cały klaster) ([07-weryfikacja.md](07-weryfikacja.md), temat 3); wariant i okno przestoju: [pytanie do autora]; baza wiedzy zaleca S1 i S2 naprawdę, S2 jako najbliższy tematowi [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.8)
  - koszt: moc, usługi zewnętrzne, koszyk subskrypcji, kryterium ≤ 2 × ([08-koszty.md](08-koszty.md), tematy 1–3, 6, 7)
  - dostępność z Grafany/Mimira zamiast osobnej sondy: decyzja autora 2026-12-08 ([struktura-pracy.md](../knowledge-base/struktura-pracy.md) §6 pkt 8)
- Literatura: [do uzupełnienia] — SLI/dostępność mierzona z żądań (opcjonalnie)
- Nie pisz: poleceń, zapytań PromQL, wyników (to `odtwarzanie.md`)

### Akapit 2: czego metoda nie sprawdza

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: luki: F2, F3, N2 bez pomiaru w minimum (tylko opis w `projekt.md`); F5 bez próbnego odtworzenia z kopii, chyba że wchodzi do testu odbudowy; kryterium N1 jeszcze otwarte; metryki nie widzą łącza i routera; dane metryk tylko 90 dni wstecz
- Fakty:
  - retencja 90 dni ([`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), l. 46)
  - metryki Traefika nie widzą łącza, routera, DNS ([07-weryfikacja.md](07-weryfikacja.md), temat 6 pkt 3)
  - brak śladu próbnego odtworzenia z kopii w repo ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.5); odtworzenie z Borga to faza „odtworzenie danych” testu odbudowy, ale temat 4 nie jest na liście minimum ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 3; [README.md](README.md), §0)
- Nie pisz: obietnicy testu, którego nie zrobisz
- Decyzja: F2, F3, N2 jako wymagania bez testu (jawnie) czy jako cechy projektu przeniesione do `projekt.md`; czy test odbudowy obejmuje odtworzenie danych z Borga (F5) [pytanie do autora]

## Pytania do autora

1. Wymagania spisane po budowie: zaznaczasz to w tekście?
2. Wartości docelowe: RTO i liczba kroków ręcznych (N3), SLO i okres pomiaru (N4), kryterium zaliczenia inwentarza prywatności (N1); albo „bez wartości docelowej”.
3. Lista usług w F1 (*arr, Pelican, Home Assistant, c-oop).
4. Motywy: Proxmox (i którą alternatywę opisać), powrót z OpenTofu, moment przejścia na Cilium, Bitwarden zamiast SOPS, Hetzner zamiast S3, dostęp według tożsamości zamiast ograniczeń po IP, logowanie tylko Google.
5. Wymagania bez pomiaru (F2, F3, N2): wymaganie bez testu czy cecha projektu.
6. Test odbudowy: wariant (S1 albo S2; baza wiedzy zaleca oba, S2 jako najbliższy tematowi [wniosek]), okno przestoju, czy obejmuje odtworzenie z Borga (F5).
7. Liczba użytkowników poza Tobą (założenia).

## Rysunki i tabele

Tabela wymaganie → sprawdzenie (część 4); kolumny i wiersze do wypełnienia hasłami, nie zdaniami:

| ID | Sprawdzenie w `odtwarzanie.md` | Część `odtwarzanie.md` | Źródło danych |
| --- | --- | --- | --- |
| F1 | dostępność per usługa | dostępność | `traefik_service_requests_total` w Mimirze ([07-weryfikacja.md](07-weryfikacja.md), temat 6) |
| F2, F3 | brak w minimum | — | opis w `projekt.md` |
| F4 | `terraform plan` bez zmian; `app-of-apps` Synced/Healthy | dryf | [07-weryfikacja.md](07-weryfikacja.md), temat 2 |
| F5 | odtworzenie z Borga w teście odbudowy (jeśli wchodzi); inaczej awarie z historii | test odbudowy, awarie | [07-weryfikacja.md](07-weryfikacja.md), temat 3; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.6 |
| N1 | inwentarz przepływu danych: kto widzi jawnie, kto szyfrogram; kryterium otwarte | inwentarz prywatności | [07-weryfikacja.md](07-weryfikacja.md), temat 1 |
| N2 | brak w minimum | — | opis w `projekt.md` |
| N3 | test odbudowy S1/S2: RTO, kroki ręczne; dryf + awarie z historii | test odbudowy, dryf, awarie | [07-weryfikacja.md](07-weryfikacja.md), tematy 2, 3, 8 |
| N4 | dostępność i luki w danych | dostępność | Mimir, 90 dni |
| N5 | koszt roczny (moc, usługi zewnętrzne) wobec 2 × koszyk subskrypcji | `koszty.md` | [08-koszty.md](08-koszty.md), tematy 1–3, 6, 7 |
