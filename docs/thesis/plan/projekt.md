# Przewodnik: chapters/projekt.md

Rola: rozdział pokazuje, jak system wygląda dziś, w stanie jednego commita `main` (tego z pierwszego przebiegu dryfu): z czego się składa od hosta `carbon` po aplikacje, jak zmiana z gita trafia do systemu, jak ruch z internetu dochodzi do usług i gdzie leżą dane, kopie i sekrety. Tylko tutaj opisujesz trzy wymagania, które w minimum nie mają pomiaru (`technologie.md`, część 4, akapit 2): F2 (usługi z internetu tylko po zalogowaniu, wyjątki jawne), F3 (administracja tylko przez sieć prywatną), N2 (sekrety poza repo, jedno źródło), oraz podział dom / chmura; F4 (dryf wykrywany i cofany), N3 (zmiany tylko przez repo) i F5 (codzienna kopia poza domem) pokazujesz tylko jako mechanizm, wyniki są w `weryfikacja.md` (F5: część 5, decyzja 10). Dlaczego wybrano dane narzędzie jest w `technologie.md`, jak system zbudowano w `implementacja.md`, pomiary w `weryfikacja.md`.
Budżet: około 1750 słów (podniesiony 2026-12-22 do stanu tekstu; budżety części i akapitów niżej bez zmian, razem 980 słów i 53 zdania), plus 3 rysunki. Ścieżki plików tylko dla ciebie, nie w tekście pracy.
Kiedy: tydzień 3, 22–28.12 („Architektura z dwoma rysunkami”). Wcześniej gotowe: `technologie.md` z tygodnia 2 (numery F1–F5 i N1–N5 oraz definicja zero trust, do których tu odsyłasz; tam też pytanie 4: czy F2, F3, N2 nazywasz wymaganiami bez testu, czy cechami projektu) i hash commita z pierwszego przebiegu dryfu z tygodnia 1 (ten stan opisujesz). Pytania 1–5 z końca pliku rozstrzygnij przed tygodniem 3.
Literatura: tylko klucze z `plan/literatura.md`, cytujesz dopiero po przeczytaniu źródła.

## Część 1: warstwy od sprzętu do aplikacji (~250 słów + rysunek 1)

### Akapit 1: układ warstw (3 zdania, ~55 słów)

**Po co:** czytelnik dostaje mapę całego systemu, zanim przeczyta szczegóły w akapitach 2–4; akapit jest zarazem opisem rysunku 1. Warstwa = poziom, który korzysta tylko z tego, co daje poziom pod nim.

**Treść do przekazania:**
- Pięć warstw od dołu: host `carbon` z Proxmox VE → pamięć hosta (pule ZFS, udziały NFS) → trzy maszyny wirtualne z Talos Linux → Kubernetes z komponentami platformy → aplikacje w przestrzeniach nazw.
- Co niższe warstwy dają wyższym: host → maszyny wirtualne (KVM) i przekazane urządzenia (GPU, USB); pamięć hosta → dyski VM (na puli `rpool`) i udziały plikowe NFS dla podów; VM → węzły klastra.
- Co platforma daje aplikacjom: sieć, wolumeny, sekrety, wejście z internetu z logowaniem, metryki i logi.
- Metryki i logi to usługa platformy (warstwa 4) dla aplikacji, a zbierane są tylko z klastra: node-exporter działa jako DaemonSet na węzłach Talosa; z hosta `carbon` i pul ZFS nic dziś nie trafia do Grafany, więc nie ma zależności host/pamięć → metryki.

**Rozkład na zdania:**
1. Wyliczenie pięciu warstw od dołu, z odesłaniem do rysunku 1.
2. Co host, pamięć hosta i VM dają warstwom wyżej.
3. Co platforma daje aplikacjom.

**Nie pisz:** historii dojścia do tego układu (Docker Compose, k3s w LXC), bo to `implementacja.md`, część 7; wersji narzędzi, bo decyzja 8 w README planu; szczegółów warstw, bo to akapity 2–4; nazw wszystkich bloków z rysunku 1 (komponenty, przestrzenie nazw), bo czytelnik widzi je na rysunku, a tekst nazywa warstwy i mówi to, czego rysunek nie pokazuje (co która warstwa daje wyższej; rysunek nie ma strzałek); jednego hosta i skutku jego awarii, bo stoi już w `technologie.md` (założenia, „Jeden host fizyczny”).

**Cytuj:** nic.

**Dowody:** [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) (sekcja 1.1, szkic Mermaid), [node-exporter-values.yaml](../../../Kubernetes/bootstrap/observability/config/node-exporter-values.yaml) (tylko węzły klastra), [proxmox.tf](../../../Terraform/proxmox.tf), [talos.tf](../../../Terraform/talos.tf), [bootstrap/kustomization.yaml](../../../Kubernetes/bootstrap/kustomization.yaml), [namespaces.yaml](../../../Kubernetes/apps/namespaces.yaml)

### Akapit 2: host, pule ZFS, NFS (4 zdania, ~70 słów)

**Po co:** czytelnik wie, na czym fizycznie wszystko działa i gdzie leżą duże dane, zanim zobaczy klaster. To jedyne miejsce w pracy z opisem sprzętu. NFS = udostępnianie katalogu po sieci; statyczny PV = wolumen Kubernetesa wpisany ręcznie w manifest i wskazujący stały katalog na hoście (zamiast tworzonego automatycznie).

**Treść do przekazania:**
- Host `carbon`, hypervisor Proxmox VE; konfiguracja hosta: Ansible (NFS, mergerfs, strojenie ZFS); instalacja Proxmoxa i założenie pul: ręcznie, poza repo.
- Sprzęt: pewne w obu źródłach → karta graficzna Intel Arc B580 (przekazana do VM talos-1), 5 dysków HDD po 3 TB. Do tego (pomiar na hoście 2026-12-12): procesor AMD Ryzen 9 3950X, 64 GB RAM.
- Trzy pule ZFS:
  - `Storage`: RAIDZ1 z 5 HDD (znosi awarię jednego dysku [wniosek]), ok. 10,77 TiB; media, zdjęcia, pobrane pliki.
  - `rpool`: lustro z 2 dysków NVMe; system Proxmoxa, dyski wszystkich VM (więc też etcd i dane Longhorna), katalog `/SSDStorage` z plikami osobistymi.
  - `SSDStage`: osobny NVMe 238 GiB, pierwsze miejsce zapisu pobieranych plików.
- Serwer NFS na hoście, montowany w wersji 4.2: dostęp tylko dla trzech węzłów Talosa (192.168.1.110–112) i samego hosta (testowe montowanie przy konfiguracji). Statyczne wolumeny w klastrze, główne: `media-pvc` → `/Storage/Media` (8 Ti), `immich-upload` → `/Storage/Photos` (500 Gi), `personal-pvc` → `/SSDStorage` (256 Gi), `downloads-pool-pvc` → `/srv/downloads` (4 Ti); poza nimi `pagewire-scans` (skany, w katalogu mediów).
- `/srv/downloads` = mergerfs, czyli jeden katalog z dwóch dysków: zapis najpierw na NVMe (`/SSDStage/Downloads`), przy braku miejsca na HDD (`/Storage/Downloads`); plik raz przeniesiony na HDD nie wraca na NVMe.

**Rozkład na zdania:**
1. Host i hypervisor, sprzęt jednym wyliczeniem: AMD Ryzen 9 3950X, 64 GB RAM, Intel Arc B580, NVMe, 5 × HDD 3 TB.
2. Trzy pule: nazwa → nośnik → co trzyma.
3. NFS z hosta i statyczne wolumeny: jakie katalogi dostają pody.
4. Katalog pobierania jako połączenie NVMe i HDD, kolejność zapisu.

**Nie pisz:** parametrów ZFS (`zfs_txg_timeout`, `atime`, `compression`) ani oszczędzania prądu (hd-idle, odpinanie urządzeń), bo to szczegół implementacji, nie architektura; wersji Proxmoxa (decyzja 8) ani sprzętu z `README.md` repo (Intel i5-12600K, 32 GB): jest nieaktualny.

**Cytuj:** nic.

**Dowody:** [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (A.1), [bc91666](https://github.com/ThePhaseless/Interstellar/commit/bc91666), [4367315](https://github.com/ThePhaseless/Interstellar/commit/4367315), [0258e6e](https://github.com/ThePhaseless/Interstellar/commit/0258e6e) (NVMe 238 GiB), [README.md](../../../README.md), [media-pv.yaml](../../../Kubernetes/apps/common/media-pv.yaml), [pagewire/pvc.yaml](../../../Kubernetes/apps/pagewire/pvc.yaml), [vars/proxmox.yaml](../../../Ansible/vars/proxmox.yaml), [setup-proxmox.yaml](../../../Ansible/setup-proxmox.yaml), [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) (2.2–2.4)

### Akapit 3: VM, Talos, sieć klastra (4 zdania, ~70 słów)

**Po co:** czytelnik wie, z jakich węzłów składa się klaster i skąd bierze się w nim sieć. Control plane = węzeł, który zarządza klastrem i trzyma kopię etcd (bazy stanu klastra); worker = węzeł, który uruchamia aplikacje. CNI = wtyczka, która daje podom sieć; kube-proxy = domyślny składnik kierujący ruch do usług.

**Treść do przekazania:**
- 3 VM: talos-1 (VMID 110, 192.168.1.110), talos-2 (111, .111), talos-3 (112, .112); każda jest jednocześnie control plane i workerem (`allowSchedulingOnControlPlanes = true`); wspólny adres API Kubernetesa (VIP) 192.168.1.100.
- Przypięte urządzenia: GPU Arc B580 tylko na talos-1 (Jellyfin, Immich ML), drukarka USB Samsung SCX-4300 tylko na talos-2 (Pagewire); drukarkę przekazuje Ansible, nie Terraform.
- Talos: bez CNI i bez kube-proxy (`cni.name = "none"`, `proxy.disabled = true`); sieć podów i usług: dopiero Cilium → bez Ciliuma nic w klastrze, łącznie z Argo CD.
- Co daje Cilium: sieć podów 10.244.0.0/16 z routingiem natywnym, zastępstwo kube-proxy, egzekwowanie NetworkPolicy, adresy LoadBalancer z LAN ogłaszane przez ARP (pula ogólna 192.168.1.11–12 i .14–20, osobna pula z jednym adresem .13 tylko dla serwerów gier).
- etcd i dyski danych Longhorna: to samo lustro `rpool` (zapisane w commicie `a3383c1`).
- 3 członki etcd → kworum przeżywa utratę jednej VM, ale nie hosta [wniosek].

**Rozkład na zdania:**
1. Trzy VM, każda w obu rolach, jeden wspólny adres API.
2. Urządzenia przypięte do węzłów i skutek: aplikacje z GPU działają tylko na talos-1.
3. Talos bez własnej sieci podów, sieć daje Cilium; co dokładnie daje.
4. etcd i Longhorn na jednym lustrze, kworum przeżywa VM, nie hosta.

**Nie pisz:** wersji Talosa, Kubernetesa, Ciliuma (decyzja 8); liczby vCPU (4/6/6) i RAM węzłów; instalacji Ciliuma przez Terraform, bo to `implementacja.md`, część 5; powodów wyboru Talosa i Ciliuma, bo to `technologie.md`, część 3, akapity 3–4.

**Cytuj:** nic.

**Decyzja przed pisaniem:** rozstrzygnięte 2026-12-12 (pytanie 2): trzy węzły control plane dla aktualizacji węzeł po węźle bez przerwy i dla nauki HA.

**Dowody:** [variables.tf](../../../Terraform/variables.tf), [talos.tf](../../../Terraform/talos.tf), [proxmox.tf](../../../Terraform/proxmox.tf), [cilium/kustomization.yaml](../../../Kubernetes/bootstrap/cilium/kustomization.yaml), [pools.yaml](../../../Kubernetes/bootstrap/cilium-lb/pools.yaml), [a3383c1](https://github.com/ThePhaseless/Interstellar/commit/a3383c1), [1b214f1](https://github.com/ThePhaseless/Interstellar/commit/1b214f1), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: drukarka Pagewire), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (A.2)

### Akapit 4: platforma i aplikacje (3 zdania, ~55 słów)

**Po co:** czytelnik widzi, co klaster daje aplikacjom i gdzie te aplikacje mieszkają. Przestrzeń nazw = wydzielona część klastra z własnymi regułami dostępu i ruchu.

**Treść do przekazania:**
- 15 komponentów platformy według tego, co dają:
  - sieć: Cilium, `cilium-lb` (adresy LoadBalancer); `coredns-override` nie daje żadnej funkcji (trzyma w Argo CD domyślny Corefile, żeby Argo CD nie usunął żywej ConfigMapy CoreDNS; po usunięciu nadpisania hairpin NAT 2026-05-14), więc w tekście go nie nazywaj;
  - dane: Longhorn (wolumeny replikowane między VM);
  - sekrety: External Secrets Operator (pobiera sekrety z Bitwardena);
  - wejście: Traefik (proxy i TLS), CrowdSec (bany, WAF), Authentik (logowanie);
  - administracja: operator Tailscale, Argo CD;
  - urządzenia: `intel-gpu-operator` (GPU), `generic-device-plugin` (USB);
  - utrzymanie: Reloader (restart po zmianie sekretu), metrics-server; poza tą piętnastką descheduler (w `kube-system`, wdrażany z katalogu aplikacji);
  - obserwowalność: Grafana, Loki (logi), Mimir (metryki), Alloy, Promtail, kube-state-metrics, node-exporter, `talos-kmsg-shipper` (log jądra).
- Aplikacje w 6 przestrzeniach nazw: `media` (Jellyfin, Seerr, Sonarr, Radarr, Prowlarr, Bazarr, qBittorrent i pomocnicze), `utilities` (Immich, copyparty, Postfix, cloudflare-ddns, borgbackup), `home` (AdGuard Home), `printing` (Pagewire), `pelican` (panel gier Pelican i pelican-k8s), `pelican-servers` (serwery gier tworzone przez panel).
- Pod Security w przestrzeniach aplikacji: `baseline` poza `printing` (`privileged`); przestrzenie infrastruktury (np. `traefik`, `crowdsec`, `longhorn-system`, `observability`) też `privileged`, więc nie pisz „privileged tylko w `printing`” bez dopowiedzenia „wśród aplikacji”.
- Co aplikacja bierze od platformy: wolumen Longhorna albo udział NFS, sekret przez ESO, trasę przez Traefika z logowaniem, w dwóch przypadkach GPU albo USB.

**Rozkład na zdania:**
1. Komponenty platformy jako wyliczenie grup (sieć, dane, sekrety, wejście, administracja, urządzenia, obserwowalność) z nazwami najważniejszych.
2. Przestrzenie nazw aplikacji z przykładami.
3. Co typowa aplikacja bierze od platformy.

**Nie pisz:** opisu narzędzi i powodów ich wyboru, bo to `technologie.md`, część 3; stosu mediów (*arr, qBittorrent) i usług pobocznych (Pagewire) szerzej niż nazwa, dopóki promotor nie rozstrzygnie zakresu (`wstep.md`, pytanie 5, i `technologie.md`, pytanie 7; Pelican jest w koszyku kosztu jako para z G-Portal, więc go to nie dotyczy [wniosek z decyzji 9]); MetalLB, bo nie jest wdrożony; pełnej listy 15 komponentów ani wszystkich aplikacji w przestrzeniach, bo bloki są na rysunku 1 (w tekście grupy i najważniejsze nazwy).

**Cytuj:** nic.

**Dowody:** [bootstrap/kustomization.yaml](../../../Kubernetes/bootstrap/kustomization.yaml), [observability/kustomization.yaml](../../../Kubernetes/bootstrap/observability/kustomization.yaml), [apps/kustomization.yaml](../../../Kubernetes/apps/kustomization.yaml), [namespaces.yaml](../../../Kubernetes/apps/namespaces.yaml), [descheduler](../../../Kubernetes/apps/descheduler/kustomization.yaml), [traefik/namespace.yaml](../../../Kubernetes/bootstrap/traefik/namespace.yaml) (przykład przestrzeni infrastruktury z `privileged`), [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) (sekcja 2)

## Część 2: przepływ zmiany git → CI / Argo CD → klaster (~250 słów + rysunek 2)

### Akapit 1: jedno źródło, dwa modele (3 zdania, ~55 słów)

**Po co:** czytelnik wie, skąd system bierze konfigurację i że zmiana ma dwie drogi; to opis rysunku 2. Pull = agent w klastrze sam pobiera stan z gita i go stosuje; push = proces z zewnątrz (CI) wysyła zmianę do systemu.

**Treść do przekazania:**
- Jedno źródło stanu: publiczne repozytorium na GitHubie, gałąź `main` (widoczność PUBLIC, `gh repo view`, 2026-12-11).
- Kubernetes w modelu pull: Argo CD w klastrze śledzi katalog `Kubernetes/` na `main`, poza katalogami Ciliuma i samego Argo CD.
- Terraform (VM, Talos, Cloudflare, Tailscale, Bitwarden, Oracle Cloud, Hetzner, GitHub, a w klastrze Cilium i Argo CD) i Ansible (host) w modelu push: zmianę stosuje GitHub Actions po pushu.
- Skutek [wniosek]: przy pull klaster nie wystawia nikomu poświadczeń do wdrażania aplikacji; przy push CI potrzebuje dostępu do tailnetu i sekretów.

**Rozkład na zdania:**
1. Jedno publiczne repozytorium i jedna gałąź jako źródło stanu.
2. Dwa modele: pull dla Kubernetesa (kto pobiera), push dla Terraformu i Ansible (kto wysyła), z cytatem OpenGitOps przy pull.
3. Odesłanie do rysunku 2 i co na nim widać (dwie gałęzie przepływu).

**Nie pisz:** definicji GitOps i IaC, bo to `wstep.md`, część 3; kroków CI i linterów, bo to `implementacja.md`.

**Cytuj:** `opengitops-v1`, zasada 3 („Software agents automatically pull the desired state declarations from the source.”): model pull; definicja jest we wstępie, tu tylko odesłanie.

**Dowody:** [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [terraform.yaml](../../../.github/workflows/terraform.yaml), [ansible.yaml](../../../.github/workflows/ansible.yaml), [kubernetes.tf](../../../Terraform/kubernetes.tf) (Cilium i Argo CD), [02-iac-gitops-ci.md](../knowledge-base/technologie/02-iac-gitops-ci.md) (sekcja 11), [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) (1.3)

### Akapit 2: pull, Argo CD (4 zdania, ~70 słów)

**Po co:** pokazuje mechanizm F4 (stan w repo, dryf wykrywany i cofany) dla Kubernetesa i celowe wyjątki. Prune = usuwanie z klastra obiektów, których nie ma już w gicie; selfHeal = cofanie ręcznej zmiany w klastrze do stanu z gita.

**Treść do przekazania:**
- Jedna aplikacja Argo CD `app-of-apps` → katalog `Kubernetes/` (platforma i aplikacje) poza `bootstrap/cilium` i `bootstrap/argocd`, które instaluje i aktualizuje Terraform; renderowanie: Kustomize z Helmem.
- `prune: true`, `selfHeal: true`, `PruneLast`; nieudana synchronizacja ponawiana bez limitu, najwyżej co 3 minuty, zawsze na najnowszym commicie (`retry: {limit: -1, refresh: true}`).
- Odpytywanie repo: domyślny cykl Argo CD, bez webhooka GitHuba i bez własnego odstępu w repo [wniosek].
- Wyjątek sieć: Cilium jest poza Argo CD (Terraform, DaemonSet z `prevent_destroy`), a pule adresów `cilium-lb` mają `Prune=false,Delete=false`; usunięcie DaemonSetu Ciliuma wyłącza sieć na każdym węźle.
- Wyjątek dane: przestrzeń `pelican-servers` i definicje zasobów (CRD) pelican-k8s z `Prune=false`, CRD ESO z `Prune=false,Delete=false`; usunięcie przestrzeni kasuje każdy wolumen gry, usunięcie CRD pelican-k8s kasuje każdy serwer gry, usunięcie CRD ESO kasuje każdy ExternalSecret i każdy Secret, który ESO utworzył.

**Rozkład na zdania:**
1. Jedna aplikacja nadrzędna obejmuje katalog klastra, poza siecią i samym Argo CD, które instaluje Terraform.
2. Usuwanie obiektów spoza gita i cofanie ręcznych zmian (F4), odpytywanie repo.
3. Wyjątek sieć: Cilium poza Argo CD, pule adresów nigdy nie są usuwane, z powodem.
4. Wyjątek dane: przestrzeń serwerów gier, ich definicje i definicje ESO nie są usuwane, z powodem.

**Nie pisz:** kolejności budowy (Terraform wgrywa Cilium i Argo CD, Argo CD resztę), bo to `implementacja.md`, części 5 i 6; stanu Synced/Healthy jako wyniku, bo to `weryfikacja.md`, część 6.

**Cytuj:** nic.

**Dowody:** [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [kubernetes.tf](../../../Terraform/kubernetes.tf) (`prevent_destroy`), [cilium-lb/kustomization.yaml](../../../Kubernetes/bootstrap/cilium-lb/kustomization.yaml), [external-secrets/kustomization.yaml](../../../Kubernetes/bootstrap/external-secrets/kustomization.yaml) (łata CRD), [namespaces.yaml](../../../Kubernetes/apps/namespaces.yaml), [pelican-k8s/kustomization.yaml](../../../Kubernetes/apps/pelican-k8s/kustomization.yaml), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: Terraform instaluje Cilium i Argo CD), [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) (1.3, 2.12)

### Akapit 3: push, Terraform i Ansible (3 zdania, ~55 słów)

**Po co:** druga droga zmiany, dla wszystkiego poza klastrem; czytelnik widzi, że tu dryf nie jest pilnowany ciągle. Root Terraformu = osobny katalog z własnym stanem i własnym planem.

**Treść do przekazania:**
- Root `Terraform/`: workflow `terraform.yaml`; na PR tylko plan, na `main` (push albo ręczne uruchomienie) `apply -auto-approve`, i to tylko gdy plan ma zmiany (`has_changes`); uruchamia go też zmiana w `Kubernetes/bootstrap/cilium` albo `Kubernetes/bootstrap/argocd`, bo te dwa katalogi wgrywa Terraform.
- Drugi root `Terraform/apps/`: konfiguruje działające już aplikacje przez ich API (Authentik, Sonarr/Radarr/Prowlarr, Jellyfin, AdGuard, CrowdSec); osobny workflow `terraform-apps.yaml`, który najpierw otwiera połączenia do aplikacji (`scripts/port-forward-apps.sh`). Stan obu rootów w Oracle Cloud Object Storage.
- Ansible: workflow `ansible.yaml` po pushu w plikach playbooka hosta (albo ręcznie), łączy się z `carbon` przez tailnet (SSH).
- Dryf Terraformu i Ansible widać tylko przy uruchomieniu planu; nic go nie sprawdza ciągle [wniosek].

**Rozkład na zdania:**
1. Infrastruktura: plan w PR, apply na `main` tylko przy zmianach.
2. Osobny root dla konfiguracji aplikacji przez API i host przez Ansible po tailnecie.
3. Granica modelu push: dryf widać tylko przy planie.

**Nie pisz:** kroków CI (lint, token GitHub App, pobieranie sekretów), bo to `implementacja.md`; wyników planu, bo to `weryfikacja.md`, część 6; reguły lokalnego planu przed pushem, bo to zasada pracy agentów w repo, nie cecha systemu (decyzja autora 2026-12-17).

**Cytuj:** nic.

**Dowody:** [terraform.yaml](../../../.github/workflows/terraform.yaml), [terraform-apps.yaml](../../../.github/workflows/terraform-apps.yaml), [ansible.yaml](../../../.github/workflows/ansible.yaml), [Terraform/apps](../../../Terraform/apps/backend.tf), [backend.tf](../../../Terraform/backend.tf)

### Akapit 4: aktualizacje i słabe miejsce (3 zdania, ~50 słów)

**Po co:** czytelnik wie, kto proponuje aktualizacje, które wchodzą bez człowieka i gdzie łańcuch może stanąć po cichu. Automerge = PR scalany bez zatwierdzenia człowieka.

**Treść do przekazania:**
- Renovate: PR z aktualizacjami obrazów, chartów Helm, providerów Terraform i akcji GitHub.
- Wspólny preset autora poza tym repo (`ThePhaseless/renovate-config`): aktualizacje non-major w jednej grupie z automerge, najwcześniej 3 dni po wydaniu (baza wiedzy, odczyt presetu 2026-11-27).
- Na człowieka czekają (`automerge: false` w repo): minor i major Kubernetesa (każdy minor Talosa ogranicza wersję Kubernetesa), minor i major Ciliuma (CNI przetacza się po każdym węźle), wtyczka bouncera CrowdSec dla Traefika (gdy się nie załaduje, padają wszystkie trasy).
- Słabe miejsce: gdy przebieg Terraformu na `main` się nie uda (np. przerwane pobieranie narzędzia w CI albo blokada stanu trzymana ponad 10 minut przez lokalne uruchomienie), kończy się bez apply i nic go nie ponawia, więc scalona zmiana zostaje niezastosowana, dopóki ktoś nie uruchomi go ponownie. Przebiegi CI nie ścigają się już o blokadę: każdy stan Terraformu ma jedną kolejkę (`concurrency` z `queue: max`, od 2026-12-17).

**Rozkład na zdania:**
1. Kto proponuje aktualizacje i które scalają się same.
2. Trzy rodzaje aktualizacji, które czekają na człowieka, każdy z powodem w kilku słowach.
3. Nieudany apply na `main` bez ponowienia.

**Nie pisz:** konkretnej aktualizacji z datą (np. Talos i Kubernetes z 2026-12-01, PR #788), bo to historia, nie stan; reguł Pagewire i chartów OCI, bo to szczegół; liczby PR Renovate, bo to historia.

**Cytuj:** nic.

**Dowody:** [renovate.json5](../../../renovate.json5), [02-iac-gitops-ci.md](../knowledge-base/technologie/02-iac-gitops-ci.md) (sekcja 8), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: Terraform CI na `main`)

## Część 3: sieć i dostęp (~250 słów)

### Akapit 1: z internetu do Traefika (4 zdania, ~70 słów)

**Po co:** czytelnik zna drogę żądania od nazwy domeny do bramy usług w klastrze. Hairpin NAT = router zawraca do LAN ruch z LAN skierowany na własny publiczny adres; split-horizon = osobna odpowiedź DNS dla klientów w domu.

**Treść do przekazania:**
- DNS: strefa `nerine.dev` w Cloudflare; rekordy A dla domeny głównej i `*.nerine.dev` → domowe publiczne IP, które jest dynamiczne; aktualny adres wpisuje Deployment `cloudflare-ddns` w klastrze, Terraform tylko zakłada rekordy (`ignore_changes = [content]`).
- `proxied = false`: ruch nie idzie przez proxy Cloudflare, bo proxy podmieniłoby IP klienta, na którym działa CrowdSec (powód zapisany w commicie `5d7f26e`).
- Router (Mercusys, 192.168.1.1): TCP 80 i 443 → 192.168.1.11; ta konfiguracja tylko w dokumentacji repo, nie w kodzie.
- 192.168.1.11 = adres LoadBalancer Traefika; przydziela go Cilium i ogłasza w LAN przez ARP; `externalTrafficPolicy: Local` zachowuje prawdziwe IP klienta.
- TLS kończy się na Traefiku: jeden certyfikat Let's Encrypt dla `nerine.dev` i `*.nerine.dev`, wydany przez DNS-01 w Cloudflare (rekord CAA w strefie pozwala wydawać tylko Let's Encrypt); port 80 tylko przekierowuje na HTTPS; dalej w klastrze zwykły HTTP.
- LAN tą samą drogą: brak split-horizon, więc klient w domu dostaje publiczne IP i wraca przez hairpin NAT routera (działa dla TCP i UDP, pomiar 2026-12-02). Skutki: aplikacje widzą klientów z LAN jako domowe IP publiczne; bez łącza internetowego LAN nie dojdzie do usług po nazwie.

**Rozkład na zdania:**
1. Nazwa → dynamiczne domowe IP, kto je aktualizuje, bez proxy Cloudflare z powodem.
2. Router → adres Traefika ogłaszany przez Cilium; konfiguracja routera poza kodem.
3. Gdzie kończy się szyfrowanie i czym idzie ruch dalej.
4. Klienci z LAN tą samą drogą (hairpin) i skutek przy braku łącza.

**Nie pisz:** ruchu gier (192.168.1.13, porty 25565–25600, DSR), bo to dodatek poza minimum; HTTP/3 (wyłączone z powodu wolniejszego uploadu), bo to szczegół; historii split-horizon, bo to `implementacja.md`, część 7; publicznego adresu IP.

**Cytuj:** nic.

**Dowody:** [cloudflare.tf](../../../Terraform/cloudflare.tf), [5d7f26e](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), [cloudflare-ddns](../../../Kubernetes/apps/cloudflare-ddns/deployment.yaml), [traefik/kustomization.yaml](../../../Kubernetes/bootstrap/traefik/kustomization.yaml), [pools.yaml](../../../Kubernetes/bootstrap/cilium-lb/pools.yaml), [5765f4f](https://github.com/ThePhaseless/Interstellar/commit/5765f4f), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: porty 80/443, brak split-horizon, Cilium LB, TLS)

### Akapit 2: filtr i tożsamość, F2 (5 zdań, ~90 słów)

**Po co:** tu pokazujesz, jak system spełnia F2 (usługi z internetu tylko po zalogowaniu, wyjątki jawne). Bouncer CrowdSec = wtyczka Traefika, która odrzuca adresy z banem; forward-auth = Traefik przed przepuszczeniem żądania pyta Authentika, czy użytkownik ma sesję.

**Treść do przekazania:**
- Filtr na każdej trasie HTTPS: łańcuch `public-chain` (Jellyfin: `streaming-chain`, ten sam skład) = bouncer CrowdSec (bany z LAPI) z AppSec (WAF, sprawdza treść żądania) + `inFlightReq` 500 (limit jednoczesnych żądań, nie limit częstotliwości; liczony na nazwę hosta, czyli na usługę, nie na klienta, bo middleware nie ustawia `sourceCriterion`, a domyślne w Traefiku to `requestHost`).
- Logowanie: osobny middleware `authentik` (forward-auth do Authentika), dokładany do trasy obok filtra; bez sesji przeglądarka → `auth.nerine.dev`.
- Jedyna metoda logowania: konto Google (przepływ `google-only-authentication`, bez pól na login i hasło).
- Dostęp według grup: `admins`, `vips`, `watchers`, `writers`, `photos`, `gamers`; polityki typu `vips-or-admins`.
- Aplikacja bez przypisanej polityki → zamknięta dla wszystkich, adminów też (`core_default_app_access = False`); jedyna aplikacja otwarta dla każdego konta: copyparty (polityka `any-user`).
- Rejestracja: przepływ `google-source-enrollment` tworzy konto typu `internal` dla każdego, kto zaloguje się kontem Google, ale **nieaktywne**: etap `google-enrollment-user-write` ma `create_users_as_inactive = true` [pomiar 2026-12-12, Authentik `ak shell`; w `authentik.tf` pola nie ma, więc to wartość domyślna providera, wniosek]. Konto zaczyna działać dopiero, gdy aktywujesz je ręcznie w panelu Authentika [autor, 2026-12-12]; 2026-12-12 jedno konto czekało na aktywację. Admini dostają powiadomienie na Discordzie.
- Wyjątki bez forward-auth: Jellyfin (`watch.nerine.dev`) i Immich (`photos.nerine.dev`) logują własnym OIDC przez Authentika (Jellyfin zostawia też logowanie hasłem jako drogę awaryjną, gdy Authentik nie działa).
- Wyjątek w ramach forward-auth: copyparty (`files.nerine.dev`) wpuszcza bez logowania do odczytu katalogu `/public` (`skip_path_regex` dostawcy `public-proxy`); reszta tej usługi za logowaniem. Pozostałe wyjątki F2 z `technologie.md`: strona logowania (`auth.nerine.dev`) i domena główna (przekierowanie do listy aplikacji).
- Bouncer i WAF omija tylko sieć podów (`10.244.0.0/16`, `clientTrustedIPs`), i to bez pominięcia logowania. Klienci z LAN wchodzą przez hairpin NAT jako domowy adres publiczny, więc przechodzą przez bany, WAF i limit; whitelista agenta `local/home-ip` tylko chroni ten adres przed banem. `192.168.1.0/24` w `clientTrustedIPs` działa tylko przy bezpośrednim połączeniu z `192.168.1.11`, którego repo nie ustawia [logi Traefika 6 h, 2026-12-19: 333 żądania z adresu publicznego, 57 z podów, 0 z LAN].

**Rozkład na zdania:**
1. Filtr na każdej trasie: bany, WAF, limit jednoczesnych żądań.
2. Logowanie przez Authentika, tylko kontem Google.
3. Dostęp według grup i zasada „bez polityki = zamknięte”.
4. Wyjątki od forward-auth z powodem: dwie aplikacje z własnym logowaniem, publiczny katalog w usłudze plików.
5. Kto omija filtr (LAN, pody), z odesłaniem do definicji zero trust w `technologie.md`.

**Nie pisz:** tabeli wszystkich tras i trybów dostępu, bo to dodatek; rejestracji jako otwartej dla każdego, bo konto bez ręcznej aktywacji nie działa; definicji zero trust, bo to `technologie.md`, część 3, akapit 9.

**Dowody:** [middlewares.yaml](../../../Kubernetes/bootstrap/traefik/middlewares.yaml), [crowdsec-middleware.yaml](../../../Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml), [authentik.tf](../../../Terraform/apps/authentik.tf), [Terraform/AGENTS.md](../../../Terraform/AGENTS.md) (aplikacja bez polityki), [jellyfin/ingress.yaml](../../../Kubernetes/apps/jellyfin/ingress.yaml), [immich/ingress.yaml](../../../Kubernetes/apps/immich/ingress.yaml), [immich/deployment.yaml](../../../Kubernetes/apps/immich/deployment.yaml), [jellyfin.tf](../../../Terraform/apps/jellyfin.tf), [cf4cbd6](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)

### Akapit 3: administracja i ruch w klastrze, F3 (5 zdań, ~90 słów)

**Po co:** tu pokazujesz, jak system spełnia F3 (API klastra, Proxmox i SSH tylko przez sieć prywatną; panele WWW należą do F2, decyzja autora 2026-12-12) i jak ogranicza ruch wewnątrz klastra. Tailnet = prywatna sieć Tailscale z urządzeniami autora i infrastrukturą; ACL = reguły, kto z kim może się łączyć; NetworkPolicy = reguły ruchu między podami.

**Treść do przekazania:**
- Porty administracyjne spoza domu tylko przez tailnet: SSH i panel Proxmoxa (22, 8006), API Kubernetesa (6443), API Talosa (50000); w LAN API Kubernetesa dostępne też pod VIP 192.168.1.100. Przekierowania routera z internetu: tylko 80/443 i porty gier [wniosek: konfiguracja routera tylko opisana].
- Reguły tailnetu jako kod (`Tailscale/policy.hujson`, wgrywa Terraform):
  - właściciel (`autogroup:owner`) → wszystko;
  - CI (`tag:ci`) → Proxmox 22 i 8006, węzły 6443 i 50000, DNS (53);
  - goście z udostępnionym dostępem (`autogroup:shared`) → w praktyce tylko DNS (53): reguła do serwera Minecraft (25565, 8100) celuje w `tag:minecraft`, którego nie ma żadne urządzenie (`tailscale status`, 2026-12-18), więc nic nie otwiera [wniosek];
  - funnel (publikacja urządzenia w internecie przez Tailscale) zablokowany dla infrastruktury.
- `kubectl` przez proxy API operatora Tailscale: właściciel tailnetu dostaje w klastrze grupę `system:masters` (pełne uprawnienia), bez wpisywania adresów e-mail w klaster.
- Panele WWW (Argo CD, Longhorn, Grafana, panel Traefika, qBittorrent) nie są w tailnecie: idą publiczną drogą za Authentikiem; dostęp zależy od tożsamości, nie od adresu źródłowego.
- W klastrze domyślna odmowa ruchu przychodzącego (`default-deny-ingress`) w `media`, `utilities`, `home`, `printing`, `pelican`, a w `pelican-servers` z charta pelican-k8s; potem tylko zezwolenia (Traefik do interfejsów WWW, pary aplikacji *arr, DNS do AdGuarda, nadawcy do Postfixa).
- Powód (commit `a7d5281`): płaska sieć podów; API qBittorrenta było otwarte dla każdego poda (da się w nim ustawić program uruchamiany po pobraniu), a Sonarr, Radarr i Prowlarr ufają nagłówkowi z proxy (`AuthenticationMethod=External`), więc żądanie wprost z innego poda nie potrzebowało hasła.
- Ruch wychodzący ograniczony tylko w `pelican` i dla podów gier; przestrzenie infrastruktury bez domyślnej odmowy.

**Rozkład na zdania:**
1. Administracja tylko przez tailnet: które porty i usługi.
2. Reguły tailnetu jako kod: trzy grupy (właściciel, CI, goście) i co każda może.
3. Dostęp do API klastra przez operatora Tailscale z uprawnieniami właściciela.
4. Panele WWW za logowaniem, nie w tailnecie.
5. Domyślna odmowa ruchu w przestrzeniach aplikacji i jej powód.

**Nie pisz:** macierzy NetworkPolicy i skanu portów, bo to dodatek; motywu „tożsamość zamiast IP”, bo to `technologie.md`, część 3, akapit 9; historii ograniczeń po adresie IP, bo to `implementacja.md`, część 7.

**Cytuj:** nic.

**Dowody:** [policy.hujson](../../../Tailscale/policy.hujson), [tailscale.tf](../../../Terraform/tailscale.tf), [tailscale-operator/kustomization.yaml](../../../Kubernetes/bootstrap/tailscale-operator/kustomization.yaml), [networkpolicies](../../../Kubernetes/apps/networkpolicies/kustomization.yaml), [media.yaml](../../../Kubernetes/apps/networkpolicies/media.yaml), [pelican.yaml](../../../Kubernetes/apps/networkpolicies/pelican.yaml), [pelican-k8s/values.yaml](../../../Kubernetes/apps/pelican-k8s/values.yaml), [a7d5281](https://github.com/ThePhaseless/Interstellar/commit/a7d5281), [cf4cbd6](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: porty 80/443)

## Część 4: dane, kopie i sekrety (~230 słów)

### Akapit 1: zasada N1 (2 zdania, ~40 słów)

**Po co:** każdy akapit rozdziału pokazuje mechanizm jednego wymagania; ten daje go dla N1 (dane w domu, każdy przepływ na zewnątrz spisany). Zastępuje dawny akapit o miejscach danych i podziale dom/chmura (decyzja autora 2026-12-18): miejsca danych są w części 1, a usługi w chmurze z tym, co widzą, w `technologie.md` (lista N1).

**Treść do przekazania:**
- Zasada [wniosek z repo, wpisz tylko jako swoją]: treści (pliki, zdjęcia, bazy) leżą fizycznie w domu; z domu wychodzą tylko zaszyfrowane po stronie klienta: kopie Borga na Hetznerze (tryb `repokey`, Hetzner widzi szyfrogram) i sekrety w Bitwarden Secrets Manager; poza tym na zewnątrz trafiają tylko metadane (logowanie Google, zapytania DNS, powiadomienia).
- Wyjątek: stan Terraformu w Oracle Cloud Object Storage zawiera sekrety generowane przez Terraform (m.in. hasło Borga) bez szyfrowania po stronie klienta; szyfruje go tylko Oracle po swojej stronie.

**Rozkład na zdania:**
1. Zasada: treści w domu, na zewnątrz tylko szyfrogram (kopie, sekrety) i metadane.
2. Wyjątek (stan Terraformu) i odesłania: lista N1 w rozdziale Technologie, inwentarz w rozdziale Weryfikacja.

**Nie pisz:** listy usług w chmurze ani miejsc danych, bo są w `technologie.md` (lista N1) i w części 1; par usług z cenami, bo to `koszty.md`, część 4; oceny prywatności, bo to `weryfikacja.md`, część 2.

**Cytuj:** nic.

**Dowody:** [borg-backup.sh](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh) (`repokey`), [backend.tf](../../../Terraform/backend.tf), [secrets.tf](../../../Terraform/secrets.tf), [hetzner.tf](../../../Terraform/hetzner.tf)

### Akapit 2: co jest kopiowane, F5 (6 zdań, ~105 słów)

**Po co:** pokazuje mechanizm F5 (codzienna kopia danych poza domem), bez wyników: inwentarz kopii według 3-2-1 i próbne odtworzenie z Borga są w `weryfikacja.md`, część 5 (decyzja 10). Reguła 3-2-1 = trzy kopie, na dwóch rodzajach nośników, jedna poza domem; definicja jest we wstępie.

**Treść do przekazania:**
- Punkt wyjścia: repliki Longhorna to nie kopia. Są 3, po jednej na każdej VM (domyślna klasa `longhorn` ma `numberOfReplicas: 3`, wszystkie 20 wolumenów ma 3 repliki; pomiar `kubectl` 2026-12-18), ale leżą na tym samym lustrze NVMe, więc chronią przed utratą jednej VM, nie hosta ani `rpool` [wniosek]; stąd kopia poza domem.
- Borg (deduplikacja, kompresja zstd, szyfrowanie po stronie klienta w trybie `repokey`, więc Hetzner widzi tylko szyfrogram) → jedno repozytorium na Hetzner Storage Box BX11 (1 TB), lokalizacja `fsn1` (Niemcy), przez SSH.
- 10 CronJobów co noc, 03:00–05:00 UTC (bez ustawionej strefy czasowej; kontroler liczy je w UTC, `lastScheduleTime` 2026-12-11T03:00:00Z [pomiar 2026-12-12]):
  - 03:00: zdjęcia Immich (bez miniatur i transkodów), pliki osobiste (bez historii `.hist` i katalogu `public/` poza `public/safe`), zrzuty `pg_dump` baz Immich i Authentik, skany Pagewire (`/Storage/Media/Scans`, od 2026-12-12);
  - 03:30–03:50: Mimir, Grafana, Loki, Traefik (certyfikaty), CrowdSec;
  - 04:00: konfiguracje aplikacji mediów (PVC z etykietą `backup.interstellar/enabled=true`);
  - 04:30: AdGuard (zatrzymywany na czas kopii); 04:45: panel Pelican;
  - 05:00: światy gier, czyli wolumeny serwerów w `pelican-servers` (`games-backup`, od 2026-12-12; pierwszy przebieg: świat Valheima 2,7 GB, 3144 pliki, w tym automatyczne kopie zapisu gry [pomiar 2026-12-12]).
- Spójność: Postgres przez zrzut logiczny, AdGuard zatrzymany, reszta kopiowana na żywo (stan jak po nagłym wyłączeniu).
- Retencja: 7 dziennych, 4 tygodniowe, 6 miesięcznych archiwów, potem `borg compact`.
- Migawki Storage Boxa co tydzień (niedziela 06:00, najwyżej 10, okno ok. 10 tygodni); powód (commit `b6b0e81`): klucz SSH poda ma prawo zapisu do repozytorium, ale migawek nim nie usunie, więc chronią przed przejętym klientem. Skrzynka ma `delete_protection` i `prevent_destroy`.
- Alert Grafany „Backup Not Succeeding”: każdy z 9 CronJobów bez udanego przebiegu przez ponad 36 h.
- Bez kopii poza domem: biblioteka mediów (`/Storage/Media`; pula ok. 10,77 TiB wobec 1 TB skrzynki), pobierane pliki (w repo opisane jako „re-downloadable”), dane Pagewire (konfiguracja wraca z szablonu w repo, skany mają kopię), panel CrowdSec; brak migawek ZFS na hoście i kopii Longhorna.
- Ocena 3-2-1 nie tutaj: liczenie kopii, nośników i kopii poza domem dla każdej kategorii danych jest w `weryfikacja.md`, część 5, akapit 1; tu tylko odesłanie.

**Rozkład na zdania:**
1. Repliki Longhorna chronią przed utratą VM, nie hosta, więc potrzebna jest kopia poza domem.
2. Co noc, jakie narzędzie i dokąd, z trzema cechami (deduplikacja, kompresja, szyfrowanie po stronie klienta).
3. Co wchodzi do kopii: zdjęcia, pliki, bazy jako zrzut, konfiguracje aplikacji.
4. Retencja oraz migawki po stronie Hetznera z powodem.
5. Co celowo bez kopii i dlaczego (wersja z odpowiedzi na pytanie 4).
6. Odesłanie: ocena względem 3-2-1 i próbne odtworzenie w rozdziale o weryfikacji, definicja reguły we wstępie.

**Nie pisz:** czasu odbudowy ani RTO, bo odtwarzalność wypadła z pracy (decyzja 3 w README planu); RPO, bo go nie mierzysz; oceny 3-2-1 i wyniku próbnego odtworzenia, bo to `weryfikacja.md`, część 5; godzin każdego CronJoba, wystarczy „co noc”.

**Cytuj:** `krogh-dpbestflow`: reguła 3-2-1 („1 copy should be stored offsite (or at least offline).”); definicja jest we wstępie, tu odesłanie.

**Decyzja przed pisaniem:** pytanie 4, które dane są celowo bez kopii poza domem. Bez odpowiedzi zdanie 5 wymienia brak kopii jako fakt, bez „celowo”.

**Dowody:** [borgbackup/cronjob.yaml](../../../Kubernetes/apps/borgbackup/cronjob.yaml), [borg-backup.sh](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh), [observability/backup-cronjob.yaml](../../../Kubernetes/bootstrap/observability/backup-cronjob.yaml), [media-backup](../../../Kubernetes/apps/media-backup/cronjob.yaml), [home-backup](../../../Kubernetes/apps/home-backup/cronjob.yaml), [pelican-backup](../../../Kubernetes/apps/pelican-backup/cronjob.yaml), [hetzner.tf](../../../Terraform/hetzner.tf), [variables.tf](../../../Terraform/variables.tf), [b6b0e81](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81), [grafana-alerting.yaml](../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml), [ssd-download-pool.md](../../ssd-download-pool.md), [04-dane-kopie-sekrety-monitoring.md](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) (sekcja 7)

### Akapit 3: sekrety, N2 (3 zdania, ~55 słów)

**Po co:** tu pokazujesz, jak system spełnia N2 (sekrety poza repo, jedno źródło). Repo jest publiczne, więc żadna wartość sekretu nie może trafić do gita.

**Treść do przekazania:**
- Jedno źródło dla sekretów, które ustala człowiek albo generuje Terraform: Bitwarden Secrets Manager, dwa projekty: `interstellar` (sekrety wpisywane ręcznie przed pierwszym `terraform apply`, np. klucz API Oracle Cloud, klient OAuth Google) i `interstellar-generated` (sekrety tworzone przez Terraform: hasła, klucze SSH, klucze API).
- Trzech odbiorców: klaster (External Secrets Operator), CI (GitHub Actions), stacja robocza; każdy ma własny token dostępu, więc jeden można unieważnić bez ruszania pozostałych (rotacja 2026-12-18/19). Wszystkie tokeny należą do jednego konta maszynowego `interstellar` z odczytem i zapisem w obu projektach, także token klastra; osobnego konta tylko do odczytu dla klastra nie ma. ESO w praktyce tylko czyta: w klastrze nie ma żadnego `PushSecret` [pomiar 2026-12-19].
- Nie wszystkie sekrety w klastrze pochodzą z Bitwardena [pomiar `kubectl get secrets -A`, 2026-12-18: 48 obiektów, 27 z ESO]: komponenty same tworzą swoje certyfikaty, tokeny i stan (CA Ciliuma i Hubble, certyfikaty webhooków Longhorna i ESO, sekrety Argo CD, stan urządzeń Tailscale, sekrety serwerów gier od operatora pelican-k8s) i po odbudowie tworzą je od nowa, więc nie potrzebują źródła ani kopii; token klastra do Bitwardena i certyfikat `bitwarden-sdk-server` wpisuje do klastra bezpośrednio Terraform, bo muszą istnieć, zanim ESO pobierze cokolwiek.
- Publiczne repo: bez wartości sekretów; hook pre-commit `detect-private-key` blokuje commit z kluczem prywatnym, ale tylko na maszynie, na której ktoś uruchomił `pre-commit install` (na compute hooków nie ma), a CI go nie uruchamia. Blokada wypchnięcia jest: GitHub secret scanning i push protection włączone w repo [`gh api repos/ThePhaseless/Interstellar`, 2026-12-19]; rozpoznaje znane formaty tokenów dostawców, nie każdy sekret (wzorce ogólne, `non_provider_patterns`, wyłączone). Nic nie usuwa sekretów z historii: `gitleaks` znalazł w niej 7 dawnych sekretów, wszystkie unieważnione, i one tam zostają ([wymagania-f2-f3-n2.md](../knowledge-base/dane/wymagania-f2-f3-n2.md)).

**Rozkład na zdania** (skrócony do 3 zdań, decyzja 2026-12-18; powód wyboru Bitwardena i rola ESO są już w `technologie.md`, więc tu tylko odesłanie):
1. Jedno źródło (Bitwarden) dla sekretów ustalanych przez człowieka albo Terraform, dwa projekty; sekrety, które komponenty klastra tworzą same, odtwarzają się bez źródła.
2. Trzech odbiorców (klaster przez ESO, CI, stacja robocza), każdy z własnym tokenem.
3. Publiczne repo bez wartości sekretów, hook, który to pilnuje, i odesłanie: wybór narzędzia do `technologie.md`, sprawdzenie `gitleaks` (N2) do `weryfikacja.md`.

**Nie pisz:** listy sekretów, bo to `implementacja.md`, część 3, akapit 4; powodu wyboru Bitwardena i roli ESO, bo to `technologie.md`, część 3, akapit 7; wzorców Terraformu (`precondition`, `random_bytes`), bo to „jak zbudowane”; szczegółów dostępu (konto maszynowe i nazwy tokenów, token klastra zakładany przez Terraform, `bitwarden-sdk-server`, nazwy magazynów, zmienne `BWS_ID_*`, Reloader), bo to `implementacja.md`; sekretów w stanie Terraformu, bo to wyjątek z akapitu 1 tej części.

**Cytuj:** nic.

**Decyzja przed pisaniem:** pytanie 5, gdzie poza infrastrukturą leżą `BWS_ACCESS_TOKEN` i hasło Borga i czy w ogóle o tym piszesz. A: piszesz o tym jednym członem w zdaniu 3 (gdzie leży kopia poza infrastrukturą albo że jej nie ma). B: pomijasz w pracy. Jeśli kopii nie ma i chcesz to pokazać jako ograniczenie w `podsumowanie.md`, wybierz A, bo podsumowanie bierze tylko ograniczenia opisane wcześniej.

**Dowody:** [bitwarden.tf](../../../Terraform/bitwarden.tf), [secrets.tf](../../../Terraform/secrets.tf), [hetzner.tf](../../../Terraform/hetzner.tf), [kubernetes.tf](../../../Terraform/kubernetes.tf), [github.tf](../../../Terraform/github.tf), [bitwarden-store.yaml](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml), [bitwarden-store-generated.yaml](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store-generated.yaml), [SETUP.md](../../../SETUP.md) (Bitwarden projects and machine accounts), [setup-env.sh](../../../scripts/setup-env.sh), [.pre-commit-config.yaml](../../../.pre-commit-config.yaml), [c7e08a1](https://github.com/ThePhaseless/Interstellar/commit/c7e08a1)

## Pytania do autora

Stan na 2026-12-11: żadne nie ma odpowiedzi.

1. Rozstrzygnięte 2026-12-12 pomiarem na hoście (`lscpu`, `free -g` na `carbon`): AMD Ryzen 9 3950X, 62 GiB widocznej pamięci (64 GB). README repo jest nieaktualne. Pierwotne pytanie: jaki sprzęt ma dziś `carbon`? README podaje Intel Core i5-12600K, 32 GB DDR4, „1TB NVMe”; plan migracji (commit `bc91666`: AMD Ryzen 9 3950X, płyta MS-7C37, ok. 63 GiB RAM) i specyfikacja zasilania (commit `4367315`: Ryzen 9 3950X, 64 GB DDR4, 2 × NVMe 1 TB w lustrze) podają AMD; osobny NVMe 238 GiB opisuje commit `0258e6e`. Za AMD przemawia też dzisiejsze repo: `Ansible/setup-proxmox.yaml` ustawia w jądrze `amd_iommu=on`. Wspólne: Intel Arc B580, 5 × HDD 3 TB.
2. Rozstrzygnięte 2026-12-12: aktualizacje węzeł po węźle bez przerwy i nauka HA.
3. Rozstrzygnięte 2026-12-12: zamierzona z ręczną aktywacją; nowe konto jest nieaktywne, dopóki go nie aktywujesz w panelu.
4. Rozstrzygnięte 2026-12-12: celowo bez kopii tylko biblioteka mediów i dane Pagewire (konfiguracja ma trafić do repo jako szablon); skany Pagewire i światy gier dostaną kopię, clips-sftp znika z repo. Zrobione 2026-12-12 (commity `38eeb89f`, `a21392fc`); lista danych bez kopii wyżej już to uwzględnia.
5. Gdzie leżą `BWS_ACCESS_TOKEN` i hasło Borga, czy klucz Borga jest wyeksportowany, i czy wspominasz o tym w pracy? Repo pokazuje: token w `.env` stacji roboczej i w sekrecie GitHub `BW_ACCESS_TOKEN`; hasło Borga generuje Terraform (`random_password`), leży w Bitwardenie i w stanie Terraformu w Oracle Cloud; `borg key export` w repo nie ma, a przy `repokey` klucz leży w samym repozytorium na Hetznerze. [autor uzupełnia: kopia poza infrastrukturą, jeśli jest]

## Rysunki i tabele

Wszystkie trzy rysunki w TikZ (decyzja autora 2026-12-16; rysunek 3 do części 3 dodany decyzją autora 2026-12-17), każdy w osobnym pliku `docs/thesis/chapters/figures/<nazwa>.tex`, wstawione do rozdziału zwykłą składnią obrazu Markdown, `![Podpis](figures/warstwy.tex){#fig:warstwy}` (filtr `figures.lua` rozpoznaje `.tex`; sposób: `README.md`, sekcja „Rysunki”). Na rysunkach nie ma modelu CPU, wersji narzędzi ani ścieżek plików; zamiast nazw plików workflow opisy („Terraform: infrastruktura”, „Terraform: konfiguracja aplikacji”, „Ansible: host”).

**Co na rysunku, a co w tekście.** Rysunek pokazuje, co jest i jak jest ułożone lub połączone (nazwy, warstwy, kierunki). Tekst mówi to, czego rysunek nie pokaże: po co, liczby, wyjątki, skutki i wnioski. Tekst odsyła do rysunku i nie przepisuje jego bloków; wspólne są tylko nazwy głównych elementów.

Część 1 (rysunek 1):

| Tylko na rysunku | Na rysunku i w tekście | Tylko w tekście |
|---|---|---|
| nazwy 6 przestrzeni nazw | 5 warstw od dołu | sprzęt: CPU, RAM, B580, 5 × HDD 3 TB |
| rozmieszczenie komponentów platformy w 6 grupach | 3 pule ZFS (nazwa, nośnik) | rozmiary: 10,77 TiB, rozmiary wolumenów NFS |
| | 3 VM w obu rolach, GPU na talos-1, USB na talos-2 | adresy IP, VIP 192.168.1.100 |
| | grupy komponentów (sieć, dane, sekrety, wejście, administracja, obserwowalność) | co która warstwa daje wyższej (rysunek nie ma strzałek) |
| | | Talos bez CNI, więc bez Ciliuma nie działa nic; co daje Cilium |
| | | kolejność zapisu w mergerfs, Pod Security, 4 statyczne wolumeny |
| | | wniosek: kworum przeżywa utratę VM, nie hosta |

Część 2 (rysunek 2):

| Tylko na rysunku | Na rysunku i w tekście | Tylko w tekście |
|---|---|---|
| autor → `main` (push, PR opcjonalny); Renovate → PR → `main` | dwie gałęzie: pull (Argo CD) i push (GitHub Actions) | dlaczego pull: klaster nie wystawia poświadczeń; push potrzebuje tailnetu i sekretów |
| trzy przebiegi CI i ich cele | | prune i selfHeal, wyjątki (Cilium i Argo CD poza Argo CD, pule `cilium-lb`, dane gier, CRD ESO) z powodami |
| Bitwarden z boku: do CI odczyt i zapis, do ESO odczyt | | plan w PR, apply na `main` tylko przy zmianach |
| stan Terraformu w Oracle Cloud Object Storage | | dryf Terraformu i Ansible widać tylko przy planie |
| | | Renovate: co scala się samo, co czeka na człowieka i dlaczego |
| | | słabe miejsce: blokada stanu, apply bez ponowienia |

Część 3 (rysunek 3, `chapters/figures/dostep.tex`, „Droga żądania do usług: publiczna i administracyjna”, `{#fig:dostep}`):

| Tylko na rysunku | Na rysunku i w tekście | Tylko w tekście |
|---|---|---|
| kolejność kroków drogi publicznej: klient → DNS → router → Traefik → filtr → forward-auth albo logowanie OIDC aplikacji | F2 i F3 jako dwie osobne drogi | dlaczego bez proxy Cloudflare (IP klienta dla CrowdSec); IP domu dynamiczne, aktualizuje `cloudflare-ddns` |
| tor administracyjny: właściciel i CI → tailnet → porty 22, 8006, 6443, 50000, `kubectl` przez operator Tailscale | Google jako jedyna metoda logowania | grupy dostępu, „bez polityki = zamknięte”, ręczna aktywacja kont |
| | wyjątki: Jellyfin i Immich (własne OIDC), `/public` copyparty | brak split-horizon i skutek: bez łącza LAN nie dojdzie do usług po nazwie |
| | pody omijają filtr | reguły tailnetu (trzy grupy), panele WWW za Authentikiem zamiast w tailnecie |
| | | domyślna odmowa ruchu między podami i jej powód (commit `a7d5281`) |

Rysunek 3 stoi pod nagłówkiem części 3; akapity 3.1–3.3 odsyłają do niego („rysunek \ref{fig:dostep}”) i nie przepisują kolejności kroków. Wstawiony 2026-12-17 bez dopisku GSI na tej samej zasadzie co rysunki 1 i 2 (do potwierdzenia przez autora i promotora, zadanie z rozmowy o GSI).

**Dlaczego TikZ.** TikZ jest już w TinyTeX, więc budowanie nie potrzebuje nowych narzędzi; rysunek jest wektorowy i ma czcionkę pracy. Mermaid odpadł (sprawdzone 2026-12-16): `mermaid-cli` potrzebuje Node i Chromium, a `mmdr` przez `uv` ucina litery w rysunku 1 (`block-beta`). Rysunek 1 nie ma strzałek: relacje (GPU, USB, dyski VM, wolumeny dla podów) są w etykietach bloków i w tekście.

**Szkice** (GSI: Claude Code, 2026-12-16). Użyte w pracy bez zmian albo po przeróbce wymagają odnośnika z [PO9] §3 w podpisie; narysowane od nowa przez autora nie wymagają. Treść zgodna z listami w przewodniku (pasy z części 1, przepływ z części 2). Oba skompilowane w szablonie pracy 2026-12-16: mieszczą się w 15 cm kolumny, bez nachodzących bloków. Wstawione do pracy 2026-12-16 (decyzja autora): `chapters/figures/warstwy.tex` i `chapters/figures/przeplyw.tex`, w `chapters/projekt.md` z podpisem bez odnośnika GSI: decyzja autora 2026-12-16, „takie same zrobiłbym sam” (ta sama zasada co przy zakresie ujawniania GSI). Do potwierdzenia z promotorem razem z formą oznaczeń GSI, bo [Z93] §4 ust. 4 każe oznaczać obiekty wygenerowane przez GSI bez wyjątku na rzeczy, które autor zrobiłby tak samo.

Rysunek 1, warstwy (`chapters/figures/warstwy.tex`):

```latex
\begin{tikzpicture}[
  x=2.35cm, y=1.85cm,
  box/.style={draw, align=center, font=\footnotesize, inner sep=1pt,
              minimum height=1.75cm, anchor=south west},
  lab/.style={rotate=90, font=\scriptsize\bfseries, align=center}]
  % \blk{kolumna}{wiersz}{liczba kolumn}{treść}
  \newcommand{\blk}[4]{\node[box, minimum width=#3*2.35cm-0.1cm,
    text width=#3*2.35cm-0.1cm-2pt] at (#1,#2) {#4};}
  \node[lab] at (-0.2,4.47) {Aplikacje};
  \blk{0}{4}{1}{media}\blk{1}{4}{1}{utilities}\blk{2}{4}{1}{home}
  \blk{3}{4}{1}{printing}\blk{4}{4}{1}{pelican}\blk{5}{4}{1}{pelican-servers}
  \node[lab] at (-0.2,3.47) {Platforma};
  \blk{0}{3}{1}{Sieć\\Cilium}\blk{1}{3}{1}{Dane\\Longhorn}\blk{2}{3}{1}{Sekrety\\External Secrets}
  \blk{3}{3}{1}{Wejście\\Traefik, CrowdSec, Authentik}\blk{4}{3}{1}{Administracja\\Argo CD, operator Tailscale}
  \blk{5}{3}{1}{Metryki i logi\\Grafana, Loki, Mimir}
  \node[lab] at (-0.2,2.47) {VM (Talos)};
  \blk{0}{2}{2}{talos-1\\control plane + worker\\GPU z hosta}
  \blk{2}{2}{2}{talos-2\\control plane + worker\\drukarka USB z hosta}
  \blk{4}{2}{2}{talos-3\\control plane + worker}
  \node[lab] at (-0.2,1.47) {Pamięć};
  \blk{0}{1}{2}{Storage\\RAIDZ1, 5 $\times$ HDD\\media, zdjęcia, pobrane}
  \blk{2}{1}{2}{rpool\\lustro NVMe\\system, dyski VM}
  \blk{4}{1}{1}{SSDStage\\NVMe\\pobierane}
  \blk{5}{1}{1}{serwer NFS + mergerfs\\wolumeny dla podów}
  \node[lab] at (-0.2,0.47) {Host};
  \blk{0}{0}{6}{carbon: Proxmox VE}
\end{tikzpicture}%
```

Rysunek 2, przepływ zmiany (`chapters/figures/przeplyw.tex`):

```latex
\begin{tikzpicture}[
  font=\footnotesize, >=Stealth,
  box/.style={draw, align=center, inner sep=3pt, minimum height=0.9cm, minimum width=2.4cm},
  db/.style={box, cylinder, shape border rotate=90, aspect=0.15},
  grp/.style={draw, dashed, inner sep=6pt, rounded corners},
  ttl/.style={font=\scriptsize\itshape, align=left, anchor=north west, inner sep=0pt},
  lbl/.style={font=\scriptsize, inner sep=2pt, align=left},
  every node/.append style={execute at begin node=\hyphenpenalty10000\relax}]
  % źródło zmiany
  \node[box] (autor) at (3.4,0) {Autor\\commit};
  \node[box] (renov) at (7.0,0) {Renovate};
  \node[box] (pr)    at (5.2,-1.6) {Pull request};
  \node[box] (main)  at (5.2,-3.1) {Gałąź main\\na GitHubie};
  \draw[->] (autor) -- (pr);
  \draw[->] (autor.south) |- node[lbl, pos=0.25, left] {push} ([yshift=0.2cm]main.west);
  \draw[->] (renov) -- (pr);
  \draw[->] (pr) -- (main);
  % pull
  \node[ttl] (pt)    at (1.15,-4.25) {Pull,\\w sposób ciągły};
  \node[box] (argo)  at (1.0,-5.3) {Argo CD\\w klastrze};
  \node[box] (k8s)   at (1.0,-7.3) {Klaster\\Kubernetes};
  \draw[->] (argo) -- node[lbl, right] (ps) {prune,\\selfHeal} (k8s);
  \node[grp, fit=(pt)(argo)(k8s)(ps)] {};
  \draw[->] (main.west) -| node[lbl, pos=0.3, above] {odpytywanie} (argo);
  % push
  \node[ttl] (ut)    at (5.35,-4.25) {Push,\\po zdarzeniu};
  \node[box] (gha)   at (5.2,-7.0) {GitHub\\Actions};
  \node[box] (ans)   at (8.2,-5.3) {Ansible\\host};
  \node[box] (tfi)   at (8.2,-7.0) {Terraform\\infrastruktura};
  \node[box] (tfa)   at (8.2,-8.9) {Terraform\\konfiguracja\\aplikacji};
  \draw[->] (gha.east) -- ++(0.3,0) |- (ans);
  \draw[->] (gha) -- (tfi);
  \draw[->] (gha.east) -- ++(0.3,0) |- (tfa);
  \fill (gha.east) ++(0.3,0) circle (1.5pt); % kropka: rozgałęzienie jednej strzałki
  \node[grp, fit=(ut)(gha)(ans)(tfa)] {};
  \draw[->] (main) -- (gha);
  % cele
  \node[box, text width=4.1cm] (carbon) at (12.4,-5.3) {carbon\\(SSH przez tailnet)};
  \node[box, text width=4.1cm] (infra) at (12.4,-7.0) {Proxmox, Talos, Cilium, Argo CD, Cloudflare, Tailscale, Bitwarden, Oracle Cloud, Hetzner, GitHub};
  \node[box, text width=4.1cm] (apps) at (12.4,-8.9) {Authentik, *arr, Jellyfin, AdGuard, CrowdSec};
  \draw[->] (ans) -- (carbon);
  \draw[->] (tfi) -- (infra);
  \draw[->] (tfa) -- (apps);
  % stan i sekrety
  \node[db] (state) at (8.2,-11.3) {Stan Terraformu\\Oracle Cloud\\Object Storage};
  \draw[->] (tfa) -- (state);
  % biała obwódka przerywa linie pod spodem: skrzyżowanie bez połączenia
  \draw[->, preaction={draw, white, line width=4pt}] ([yshift=-0.25cm]tfi.east) -- ++(0.5,0) |- (state.east);
  \node[db] (bw)  at (5.2,-11.8) {Bitwarden};
  \node[box] (eso) at (1.0,-10.6) {External Secrets\\w klastrze};
  \draw[->] (bw) -- node[lbl, left, pos=0.2] {odczyt\\i zapis} (gha);
  \draw[->] (bw.west) -| node[lbl, pos=0.3, below] {odczyt} (eso);
\end{tikzpicture}%
```
