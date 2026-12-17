# Ściąga: Projekt (część „omówienie wyników”: projekt systemu)

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [projekt.md](../projekt.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): architektura stanu obecnego; składniki i co każda warstwa daje następnej; droga żądania, zmiany i danych; granice zaufania; decyzje o złożeniu systemu; jak projekt realizuje cechy z [plan/02](02-cel-i-zakres.md) („Ustalenia autora”: prywatność, odtwarzalność, dostępność, trwałość danych, bezpieczeństwo dostępu) i gdzie ich nie spełnia; podstawa do sprawdzenia zgodności z wymaganiami.
- Granice z innymi częściami:
  - wybór narzędzi, alternatywy, powody odrzucenia: [plan/04](04-zalozenia-wymagania-technologie.md) tematy 6–7; tu tylko decyzje o złożeniu systemu (temat 9);
  - pliki, polecenia, kolejność budowy, listingi, układ repo, CI krok po kroku: [plan/06](06-implementacja.md) tematy 1–3;
  - ewolucja E1–E5 (VPS + WireGuard → HAProxy na Oracle → bezpośrednie wystawienie; push → pull; split-horizon do 2026-12-02): [plan/06](06-implementacja.md) temat 4 i [plan/01](01-wstep.md); tu najwyżej jedno odesłanie;
  - testy i pomiary (odbudowa, RTO/RPO, dryf, skan portów, macierz NetworkPolicy, dostępność z Grafany i Mimira): [plan/07](07-weryfikacja.md); koszty: [plan/08](08-koszty.md);
  - tylko stan `main` z commita niżej: bez „od 2026-…”, „do 2026-…”, „wcześniej”.
- Stan repo, na którym sprawdzono fakty: `main` na [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42) (2026-12-08); poza `docs/` identyczny z [`20e95910`](https://github.com/ThePhaseless/Interstellar/commit/20e95910) i z [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c), na którym stoi KB [wniosek: `git diff --stat <commit> HEAD -- . ':!docs'` pusty dla obu].
- Aktualizacja 2026-12-11: temat 5 (procedura odtworzenia) i temat 6 (sekrety) opisują stan po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)), sprawdzony na drzewie roboczym gałęzi `repo-cleanup` przed merge; historię zmiany opisuje [plan/06](06-implementacja.md) temat 5 pkt 9–10.
- Wymagania: [Z100] §7 ust. 1 pkt 1 (omówienie wyników); [U1, U6] architektura, przepływ danych, granice zaufania, decyzje, sprawdzalność względem wymagań; diagramy jako PNG/PDF w [`images/`](../../images); [DOD] bez powtarzania części o technologiach, rozdział nie z jednym podrozdziałem, bez `####` [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3, §4]; rysunki i listingi razem z implementacją najwyżej ok. 25% pracy [U13].
- Objętość: patrz [plan/README.md](../README.md) §2.
- Oznaczenia jak w KB: [plik], [commit], [PR] sprawdzone w repo; [wniosek] rozumowanie, nie motyw autora; [nieznane] repo nie mówi. Nazwy cech w hasłach „Cechy”: prywatność, odtwarzalność, dostępność, trwałość, bezpieczeństwo dostępu (kolejność ważności według autora: [plan/02](02-cel-i-zakres.md)).

## Tematy, w kolejności pisania

### Temat 1 — hasła: granice systemu, stan odniesienia, otoczenie

Punkty do napisania:

1. Stan odniesienia: data i commit podane raz, na początku części (punkt „Stan repo” wyżej). Liczby z tej ściągi przeliczyć na commicie, który praca opisuje.
2. W systemie (repo opisuje i odtwarza) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2]:
   - konfiguracja hosta `carbon`: NFS, mergerfs, datasety, parametry ZFS, oszczędzanie prądu, smartd/ZED → Discord, przekazanie drukarki (Ansible) [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)];
   - trzy VM Talosa, konfiguracja maszyn, bootstrap etcd [plik [`Terraform/proxmox.tf`](../../../../Terraform/proxmox.tf)], [plik [`Terraform/talos.tf`](../../../../Terraform/talos.tf)];
   - klaster: komponenty z [`Kubernetes/bootstrap/`](../../../../Kubernetes/bootstrap/kustomization.yaml) i aplikacje z [`Kubernetes/apps/`](../../../../Kubernetes/apps/kustomization.yaml);
   - zasoby poza domem zarządzane Terraformem: Oracle (bucket stanu, VPS, Email Delivery, budżet), Cloudflare DNS, Tailscale (ACL, klucze, DNS), sekrety w Bitwardenie, Hetzner Storage Box, zmienne GitHub Actions [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §1];
   - konfiguracja aplikacji przez ich API (Authentik, *arr, Jellyfin, AdGuard, CrowdSec) [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)], [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.12].
3. Otoczenie (poza IaC, utrzymywane ręcznie) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.2, A.3, B.2]:
   - instalacja Proxmoxa, pule ZFS, mapowania PCI `gpu` i USB `Zigbee`, token API Proxmoxa; mapowania PCI celowo nie ma w Terraformie, bo numer grupy IOMMU zmienia się ze sprzętem [plik [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md)];
   - router Mercusys `192.168.1.1`: przekierowania TCP 80/443 → `192.168.1.11`, porty gier `25565-25600` TCP/UDP → `192.168.1.13`, pula DHCP `.180-.253`, restart co poniedziałek 03:00; ustawienia opisane tylko w [`AGENTS.md`](../../../../AGENTS.md) i w PR #791, nie w kodzie;
   - VM Home Assistanta (VMID 102, `192.168.1.186`, koordynator Zigbee przez mapowanie USB): poza Terraformem i Ansible; jedyne odwołania to `tag:homeassistant` [plik [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf)] i komentarz w playbooku;
   - inni goście na `carbon`: zatrzymane kontenery `allofcreate` i `minecraft` [PR #805];
   - konta SaaS i 17 sekretów wpisywanych ręcznie (tabela „Bitwarden Secrets (Manual)”) [plik [`SETUP.md`](../../../../SETUP.md)].
4. Aktorzy:
   - właściciel (`autogroup:owner` w tailnecie, grupa `admins` w Authentiku);
   - użytkownicy w grupach `vips`, `watchers`, `writers`, `photos`, `gamers` [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)];
   - goście tailnetu (`autogroup:shared`: Minecraft i DNS);
   - CI jako `tag:ci`; Renovate jako źródło PR [plik [`Tailscale/policy.hujson`](../../../../Tailscale/policy.hujson)], [plik [`renovate.json5`](../../../../renovate.json5)].
   - Liczba użytkowników: [nieznane] (Od ciebie).
5. Zakres pracy a granice systemu: *arr, HA, Pelican, c-oop są w systemie, ale to, czy wchodzą do pracy, rozstrzyga tabela zakresu w [plan/02](02-cel-i-zakres.md) temat 3; tu tylko odesłanie.

Cechy (hasła):
- odtwarzalność: granica „z gita” / „ręcznie” to granica odtwarzalności; po stronie ręcznej: host bazowy, router, VM HA;
- prywatność: granica dom / SaaS wyznacza, co wychodzi poza dom (temat 8).

Ograniczenia (hasła):
- otoczenie ręczne (pkt 3) bez opisu w kodzie: router tylko w [`AGENTS.md`](../../../../AGENTS.md), VM HA tylko w tagu ACL i komentarzu;
- sprzęt i liczba użytkowników nieustalone z repo (Od ciebie 1, 11).

Rysunki i tabele:
- Rys. kontekstu: system, otoczenie ręczne, usługi zewnętrzne, aktorzy. Źródło: Mermaid w [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.1] (podgraf `EXT`) + tabela B.2 z [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md)].

Pułapki:
- Router i VM HA opisane jak część IaC: nie są.

Checklista:
- [ ] Data i commit stanu podane raz.
- [ ] Każdy element otoczenia ma zaznaczone „ręcznie”.

### Temat 2 — hasła: warstwy od sprzętu do aplikacji

Uwaga: dla każdej warstwy: co daje następnej i co od niej bierze.

Punkty do napisania:

1. Host `carbon`, Proxmox VE (sprzęt: [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.1]; sprzeczność z README: Od ciebie 1):
   - według commitów: Ryzen 9 3950X, 64 GB (system widzi 62,71 GiB), Intel Arc B580, 5 × HDD 3 TB, 2 × NVMe 1 TB [commit [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)], [commit [`4367315`](https://github.com/ThePhaseless/Interstellar/commit/4367315)]; trzeci NVMe 238 GiB [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.1]; UPS: [nieznane];
   - daje: VM na KVM, ZFS, serwer NFS dla podów, GPU dla talos-1 (mapowanie PCI `gpu`), USB drukarki dla talos-2 (`qm set usb0: host=04e8:342e`, Ansible) [plik [`Ansible/vars/proxmox.yaml`](../../../../Ansible/vars/proxmox.yaml)], alerty dysków smartd/ZED → Discord niezależne od klastra [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.9];
   - kolejność: NFS musi wstać przed VM (`Before=pve-guests.service`); override jest tylko opisany, playbook go nie ustawia [plik [`AGENTS.md`](../../../../AGENTS.md)], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2].
2. Pule ZFS [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) „Mapa warstwy danych”], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.1]:
   - `rpool`: lustro 2 × NVMe; system Proxmoxa, magazyn `local-zfs` z dyskami VM (etcd, dyski danych Longhorna), `/SSDStorage`;
   - `Storage`: RAIDZ1 z 5 HDD, ok. 10,77 TiB, `compression=zstd`, `atime=off`; `/Storage/Media`, `/Storage/Photos`, `/Storage/Downloads`;
   - `SSDStage`: NVMe 238 GiB, pierwsza gałąź puli pobierania;
   - parametry modułu globalne dla wszystkich pul: `zfs_txg_timeout=30`, `zfs_dirty_data_max=256 MiB`, `zfs_arc_max=4 GiB` [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)], [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.5]; strojenie pod usypianie HDD dotyka więc też puli z etcd [plik [`AGENTS.md`](../../../../AGENTS.md)].
3. Udziały plikowe: NFS v4.2 (`nfsvers=4.2,noatime`) i statyczne PV [plik [`Kubernetes/apps/common/media-pv.yaml`](../../../../Kubernetes/apps/common/media-pv.yaml)]:
   - `media-pvc` `/Storage/Media` 8Ti; `downloads-pool-pvc` `/srv/downloads` 4Ti; `personal-pvc` `/SSDStorage` 256Gi; `immich-upload` `/Storage/Photos` 500Gi;
   - adres serwera NFS wstawia Kustomize z ConfigMapy [plik [`Kubernetes/kustomization.yaml`](../../../../Kubernetes/kustomization.yaml)];
   - `/srv/downloads` to unia mergerfs: NVMe najpierw, HDD jako przelew, bez przenoszenia z powrotem [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.4].
4. Maszyny wirtualne [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)], [plik [`Terraform/proxmox.tf`](../../../../Terraform/proxmox.tf)]:

   | VM | VMID / IP | vCPU | RAM | Dyski na `local-zfs` | Urządzenie |
   | --- | --- | --- | --- | --- | --- |
   | talos-1 | 110 / `.110` | 4 (domyślne) | 16 GiB | OS 64 GB + Longhorn 120 GB | GPU Arc B580 |
   | talos-2 | 111 / `.111` | 6 | 16 GiB | 64 + 120 GB | drukarka USB (`usb_printer = true`) |
   | talos-3 | 112 / `.112` | 6 | 16 GiB | 64 + 120 GB | brak |

   - razem 16 vCPU, 48 GiB; q35, OVMF, CPU `host`; zapas RAM hosta ok. 4 GiB [wniosek, [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.2], PR #805].
5. Talos i Kubernetes:
   - wersje (tło dla ciebie, w tekście pracy bez wersji: [plan/README.md](../README.md) §5): Talos `v1.14.7`, Kubernetes `1.37.3`, kontrakt konfiguracji `v1.13.9`; VIP API `192.168.1.100` [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)]; Cilium `1.20.5` [plik [`Kubernetes/bootstrap/cilium/kustomization.yaml`](../../../../Kubernetes/bootstrap/cilium/kustomization.yaml)];
   - każdy węzeł control plane + worker; trzy członki etcd, więc kworum przeżywa utratę jednej VM [wniosek]; motyw trzech CP: Od ciebie;
   - Talos bez CNI i bez kube-proxy (`cni.name none`, `proxy.disabled true`); sieć daje dopiero Cilium, więc jest warunkiem wszystkiego w klastrze, łącznie z Argo CD; dlatego oba instaluje Terraform zaraz po utworzeniu klastra [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)], [commit [`1b214f1`](https://github.com/ThePhaseless/Interstellar/commit/1b214f1)], [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.1];
   - rozszerzenia `iscsi-tools` i `util-linux-tools` [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)] oraz dysk `scsi1` dla Longhorna [plik [`Terraform/talos.tf`](../../../../Terraform/talos.tf)].
6. Komponenty klastra według tego, co dają aplikacjom (14 katalogów w [`Kubernetes/bootstrap/kustomization.yaml`](../../../../Kubernetes/bootstrap/kustomization.yaml) oraz `bootstrap/cilium` i `bootstrap/argocd`, które wgrywa Terraform):
   - sieć: Cilium (CNI, zastąpienie kube-proxy, NetworkPolicy, Hubble), `cilium-lb` (adresy LoadBalancer, ARP), `coredns-override`;
   - dane: Longhorn;
   - sekrety: External Secrets Operator z `bitwarden-sdk-server`;
   - wejście: Traefik, CrowdSec, Authentik;
   - administracja: operator Tailscale, Argo CD;
   - urządzenia: `intel-gpu-operator` (GPU dla Jellyfina i Immich ML), `generic-device-plugin` (USB jako `devic.es/usb`);
   - utrzymanie: Reloader, metrics-server; w `apps/` także descheduler;
   - obserwowalność: Grafana, Loki, Mimir, Alloy, Promtail, kube-state-metrics, node-exporter, `talos-kmsg-shipper`.
   - Zależności między nimi: [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.1]. Rola każdego w jednym zdaniu: §3 tamże.
7. Klasy pamięci, z których repo naprawdę korzysta:
   - `longhorn`: wszystkie 21 odwołań w manifestach i wartościach chartów [wniosek: `grep storageClassName` poza `charts/`]; 3 repliki [wniosek: domyślne `defaultClassReplicaCount: 3` charta Longhorn 1.13.0, repo tego nie nadpisuje]; `defaultDataLocality: best-effort`, nadprzydział 200% [plik [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../../Kubernetes/bootstrap/longhorn/kustomization.yaml)];
   - `longhorn-rwx` (2 repliki) i `longhorn-cache` (1 replika) są zdefiniowane, ale żaden PVC w repo ich nie używa [plik [`Kubernetes/bootstrap/longhorn/storageclass.yaml`](../../../../Kubernetes/bootstrap/longhorn/storageclass.yaml)], [wniosek: grep];
   - statyczne PV NFS (`storageClassName: ""`);
   - lokalny PV na cache Immich ML na węźle GPU [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.5].
8. Przestrzenie nazw, aplikacje i Pod Security:
   - tabela namespace → aplikacje → host: [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.10];
   - `enforce: baseline`: `media`, `utilities`, `home`, `pelican`, `pelican-servers` [plik [`Kubernetes/apps/namespaces.yaml`](../../../../Kubernetes/apps/namespaces.yaml)] oraz `argocd`, `authentik`, `external-secrets`, `reloader` [pliki `Kubernetes/bootstrap/*/namespace.yaml`];
   - `enforce: privileged`: `printing` (tylko Pagewire) oraz infrastrukturalne `traefik`, `crowdsec`, `longhorn-system`, `observability`, `tailscale`, `intel-device-plugins`, `node-feature-discovery` [pliki, np. [`Kubernetes/bootstrap/crowdsec/namespace.yaml`](../../../../Kubernetes/bootstrap/crowdsec/namespace.yaml)];
   - konta `default` bez montowania tokenu w przestrzeniach aplikacji [plik [`Kubernetes/apps/common/default-serviceaccounts.yaml`](../../../../Kubernetes/apps/common/default-serviceaccounts.yaml)].
9. Warstwa aplikacji jako konsument platformy:
   - ścieżka mediów (prośba w Seerr → Sonarr/Radarr → Prowlarr → qBittorrent → import do `/media` → Jellyfin) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.1]; czy opisywać ją w pracy: decyzja w „Od ciebie”;
   - pozostałe ścieżki (zdjęcia, pliki, DNS, kopie, gry, druk, poczta, c-oop) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.2];
   - potrzeby od platformy (tryb dostępu, grupy, dane, GPU) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.3];
   - przypięcia do węzłów: GPU tylko na talos-1 (Jellyfin, Immich ML), USB tylko na talos-2 (`pagewire-device`).

Cechy (hasła):
- dostępność: trzy węzły CP i kworum etcd; Longhorn 3 repliki na 3 VM [wniosek, pkt 7]; descheduler wyrównuje obciążenie; jeden host fizyczny wyłącza wszystko naraz [plik [`AGENTS.md`](../../../../AGENTS.md)]; Jellyfin i Immich ML zależne od talos-1;
- trwałość: RAIDZ1 i lustro znoszą awarię jednego dysku w puli [wniosek]; wszystkie repliki Longhorna i etcd na jednym `rpool` [commit [`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)];
- odtwarzalność: wszystko od VM w górę opisane w repo; host bazowy nie.

Ograniczenia (hasła):
- jeden host, jedna wspólna pula dla etcd i Longhorna [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.1];
- globalne parametry ZFS;
- mały zapas RAM hosta;
- pody BestEffort giną pierwsze przy presji pamięci (OOMController Talosa) [plik [`AGENTS.md`](../../../../AGENTS.md)].

Rysunki i tabele:
- Rys. warstw: sprzęt → ZFS (3 pule) + NFS/mergerfs → 3 VM Talos (role, urządzenia) → Kubernetes (Cilium, Longhorn, ESO, Traefik, Authentik, Argo CD) → przestrzenie nazw aplikacji. Źródło: Mermaid w [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.1] + tabele z punktów 2–4.
- Tab. VM (punkt 4). Tab. aplikacja → dostęp → dane → GPU (z [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.3]).

Pułapki:
- vCPU 8/8/8 i sprzęt Intel z README zamiast [`Terraform/variables.tf`](../../../../Terraform/variables.tf) (4/6/6) i commitów [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.1].
- „Privileged tylko w `printing`” (KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.4): prawda tylko dla przestrzeni aplikacji.
- Wymienianie `longhorn-rwx`, `longhorn-cache`, `longhorn-static` jako używanych klas.

Checklista:
- [ ] Każda warstwa: co daje następnej.
- [ ] Sprzęt potwierdzony przez autora.

### Temat 3 — hasła: sieć, droga żądania, ruch gier, DNS, Tailscale, NetworkPolicy

Punkty do napisania:

1. Adresy w LAN `192.168.1.0/24`:
   - router `.1`; VIP API `.100`; węzły `.110`–`.112`; HA `.186`; DHCP routera `.180`–`.253`, statyczne adresy poniżej `.180` [plik [`AGENTS.md`](../../../../AGENTS.md)];
   - pule Cilium: `cluster-pool` `.11`–`.12`, `.14`–`.20` (wszystko poza `pelican-servers`), `games-pool` `.13` (tylko `pelican-servers`) [plik [`Kubernetes/bootstrap/cilium-lb/pools.yaml`](../../../../Kubernetes/bootstrap/cilium-lb/pools.yaml)];
   - Traefik `.11` [plik [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../../Kubernetes/bootstrap/traefik/kustomization.yaml)], DNS AdGuarda `.12` [plik [`Kubernetes/apps/adguard/service.yaml`](../../../../Kubernetes/apps/adguard/service.yaml)], gry `.13`;
   - ogłoszenia L2 tylko na `ens18`; sieć podów `10.244.0.0/16`, routing natywny [plik [`Kubernetes/bootstrap/cilium/kustomization.yaml`](../../../../Kubernetes/bootstrap/cilium/kustomization.yaml)].
2. Droga żądania HTTP z internetu, przykład `sonarr.nerine.dev` [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.2], [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1]:

   | Krok | Element | Co robi | Źródło |
   | --- | --- | --- | --- |
   | 1 | DNS Cloudflare | `*.nerine.dev` → domowe IP, `proxied = false`, wartość utrzymuje `cloudflare-ddns` | [`Terraform/cloudflare.tf`](../../../../Terraform/cloudflare.tf) |
   | 2 | router | TCP 80/443 → `.11` | opis w [`AGENTS.md`](../../../../AGENTS.md), nie kod |
   | 3 | Cilium LB-IPAM + L2 | ARP dla `.11` odpowiada węzeł z Lease, czyli z podem Traefika; `externalTrafficPolicy: Local` zachowuje IP klienta | [`pools.yaml`](../../../../Kubernetes/bootstrap/cilium-lb/pools.yaml), [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md) |
   | 4 | Traefik `web` | 301 na HTTPS | [`traefik/kustomization.yaml`](../../../../Kubernetes/bootstrap/traefik/kustomization.yaml) |
   | 5 | Traefik `websecure` | TLS (certyfikat wildcard Let's Encrypt, tylko AEAD, `sniStrict`), `security-headers` na całym entrypoincie | [`tls-options.yaml`](../../../../Kubernetes/bootstrap/traefik/tls-options.yaml) |
   | 6 | `public-chain` | bouncer CrowdSec (decyzje LAPI, tryb `stream`) + AppSec WAF + `inFlightReq` 500 | [`middlewares.yaml`](../../../../Kubernetes/bootstrap/traefik/middlewares.yaml), [`crowdsec-middleware.yaml`](../../../../Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml) |
   | 7 | `authentik` | `authentik-challenge` → forwardAuth do outpostu; bez sesji przekierowanie na `auth.nerine.dev` (przeglądarka) albo `401 Basic` (inny klient) | [`middlewares.yaml`](../../../../Kubernetes/bootstrap/traefik/middlewares.yaml) |
   | 8 | NetworkPolicy | do poda wpuszczany tylko Traefik i wymienione pody | [`networkpolicies/media.yaml`](../../../../Kubernetes/apps/networkpolicies/media.yaml) |
   | 9 | aplikacja | zwykły HTTP; konfiguracja na Longhornie, media z NFS | [`media-pv.yaml`](../../../../Kubernetes/apps/common/media-pv.yaml) |

   - po drodze: log dostępu Traefika → agent CrowdSec (z `/var/log/containers`) i Promtail → Loki; metryki → Alloy → Mimir; alerty Grafany na 5xx i p95 [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §9];
   - warianty łańcucha: `streaming-chain` (Jellyfin: bouncer + limity strumieniowe, bez forward-auth); c-oop: `public-chain` + `inFlightReq` 150 na adres [plik [`Kubernetes/apps/c-oop/ingress.yaml`](../../../../Kubernetes/apps/c-oop/ingress.yaml)];
   - `clientTrustedIPs`: `192.168.1.0/24` i `10.244.0.0/16` omijają bouncer i WAF [plik [`Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml`](../../../../Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml)].
3. Ruch gier, druga droga [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1]:
   - router `25565-25600` TCP/UDP → `.13`;
   - Service w `pelican-servers` dzielą `.13`, `externalTrafficPolicy: Cluster`, Cilium w trybie DSR (`loadBalancer.mode: dsr`, `dsrDispatch: opt`): prawdziwe IP gracza po TCP i UDP, odpowiedź wychodzi z węzła z podem gry [plik [`AGENTS.md`](../../../../AGENTS.md)];
   - do poda wpuszcza polityka operatora pelican-k8s tylko z tożsamości `world`; pody gier bez ruchu do innych podów (`inClusterEgress.gameServers: false`) [plik [`Kubernetes/apps/pelican-k8s/values.yaml`](../../../../Kubernetes/apps/pelican-k8s/values.yaml)];
   - omija Traefika, CrowdSec i Authentika [wniosek KB]; zalew połączeń wykrywa alert z metryk Hubble [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §10.2];
   - limit: ładunek UDP najwyżej 1464 B (opcja IP dla DSR dodaje 8 B) [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)].
4. DNS:
   - publiczny: strefa `nerine.dev` w Cloudflare, A dla apeksu i wildcard (`proxied = false`, `ignore_changes = [content]`), CAA tylko `letsencrypt.org`, SPF/DKIM [plik [`Terraform/cloudflare.tf`](../../../../Terraform/cloudflare.tf)]; `cloudflare-ddns` tylko IPv4 [plik [`Kubernetes/apps/cloudflare-ddns/deployment.yaml`](../../../../Kubernetes/apps/cloudflare-ddns/deployment.yaml)];
   - powód `proxied = false` zapisany: proxy Cloudflare podmieniłoby IP klienta, na którym działa CrowdSec [commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e)];
   - bez split-horizon: każdy klient, także w LAN, dostaje domowe IP publiczne i wraca przez hairpin NAT routera (TCP i UDP) [plik [`AGENTS.md`](../../../../AGENTS.md)];
   - powód zapisany: `games.nerine.dev` = panel (TCP, Traefik `.11`) + gry (UDP, `.13`); przepisanie DNS = jeden adres [commit [`5765f4f`](https://github.com/ThePhaseless/Interstellar/commit/5765f4f)], PR #807;
   - skutki: aplikacje widzą klientów z LAN jako domowe IP (CrowdSec: whitelist `local/home-ip`), Jellyfin traktuje odtwarzacze w LAN jak zdalne, bez łącza internetowego LAN nie dojdzie do usług po nazwie [plik [`AGENTS.md`](../../../../AGENTS.md)];
   - AdGuard: resolver LAN (`.12`) i jedyny resolver tailnetu (`override_local_dns`), upstream DoH `1.1.1.1` / `1.0.0.1` [plik [`Terraform/apps/adguard.tf`](../../../../Terraform/apps/adguard.tf)], [plik [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf)];
   - pody: CoreDNS → resolwery węzłów `1.1.1.1`, `8.8.8.8`, nigdy AdGuard [plik [`Terraform/talos.tf`](../../../../Terraform/talos.tf)]; jeden wyjątek `hostAliases` (Jellyfin → Authentik na `.11`) zamiast zmiany DNS całego klastra [plik [`AGENTS.md`](../../../../AGENTS.md)].
5. TLS: kończy się na Traefiku, w klastrze zwykły HTTP; jeden certyfikat wildcard przez DNS-01 w Cloudflare; HTTP/3 wyłączone (upload po QUIC 69–76 Mbit/s wobec 181 Mbit/s po HTTP/2) [commit [`6deeeaf`](https://github.com/ThePhaseless/Interstellar/commit/6deeeaf)].
6. Tailscale, płaszczyzna administracyjna [plik [`Tailscale/policy.hujson`](../../../../Tailscale/policy.hujson)], [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §7, §12.3]:
   - `autogroup:owner` → wszystko; `tag:ci` → Proxmox 22/8006 i węzły 6443/50000; `autogroup:shared` → Minecraft i DNS;
   - `kubectl` przez API-proxy operatora (podszycie pod `system:masters` dla właściciela), API Talosa 50000, SSH Tailscale na hosty;
   - exit node na Proxmoxie; wygasanie kluczy urządzeń infrastruktury wyłączone (`tailscale_device_key.infra`) [plik [`Terraform/tailscale.tf`](../../../../Terraform/tailscale.tf)];
   - aplikacje i panele WWW (Argo CD, Longhorn, Grafana, Traefik, AdGuard, panel banów) nie idą przez Tailscale, tylko publiczną drogą za Authentikiem [commit [`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)].
7. NetworkPolicy, egzekwowane przez Cilium [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.24], [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §10]:
   - domyślne odrzucanie ruchu przychodzącego w `media`, `utilities`, `home`, `printing`, `pelican`; zezwolenia: Traefik do interfejsów WWW, pary *arr, DNS do AdGuarda, nadawcy do Postfixa, agent do Pagewire [pliki [`Kubernetes/apps/networkpolicies/`](../../../../Kubernetes/apps/networkpolicies/kustomization.yaml)];
   - powód zapisany: płaska sieć podów pozwalała z dowolnego poda ustawić program w qBittorrencie i podszyć się pod `admins` w copyparty [commit [`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281)], [commit [`d390292`](https://github.com/ThePhaseless/Interstellar/commit/d390292)];
   - ruch wychodzący ograniczony tylko w `pelican` (panel: DNS, Traefik, internet bez adresów prywatnych) i dla podów gier [plik [`Kubernetes/apps/networkpolicies/pelican.yaml`](../../../../Kubernetes/apps/networkpolicies/pelican.yaml)];
   - semantyka Ciliuma: `ipBlock` nie pasuje do podów; ruch z węzła (tożsamość `host`) zawsze dozwolony; ruch LoadBalancer z zewnątrz jako `world` z prawdziwym IP [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)];
   - przestrzenie infrastruktury (Argo CD, Longhorn, observability) mają tylko polityki z chartów albo żadne [wniosek KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1, krok 8].

Cechy (hasła):
- bezpieczeństwo dostępu: z internetu tylko 80/443 i zakres portów gier [wniosek: do potwierdzenia skanem w [plan/07](07-weryfikacja.md) temat 7]; jedno wejście HTTP z filtrem CrowdSec i tożsamością; segmentacja w klastrze;
- prywatność: bez proxy Cloudflare ruch HTTP nie przechodzi przez Cloudflare [wniosek]; za to zapytania DNS z LAN i tailnetu idą do resolwera Cloudflare (DoH), a domowe IP jest publiczne;
- dostępność: zależność od routera (hairpin, przekierowania, cotygodniowy restart), jeden węzeł obsługuje adres L2; Traefik w jednej replice [wniosek: brak `replicas` w wartościach, domyślne 1 w chartcie; sprawdzić `kubectl -n traefik get deploy`].

Ograniczenia (hasła):
- konfiguracja routera tylko w opisie;
- L2 Ciliuma w becie; `externalTrafficPolicy: Local` z L2 wymaga sprawdzania przy każdej aktualizacji [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.9];
- OIDC z podów zależy od hairpin NAT [plik [`AGENTS.md`](../../../../AGENTS.md)].

Rysunki i tabele:
- Rys. sieci: droga HTTP (kroki 1–9), obok droga gier na `.13` z DSR, osobno płaszczyzna Tailscale (admin, DNS, CI). Dane: tabela z punktu 2, [`pools.yaml`](../../../../Kubernetes/bootstrap/cilium-lb/pools.yaml), [`middlewares.yaml`](../../../../Kubernetes/bootstrap/traefik/middlewares.yaml), [`Tailscale/policy.hujson`](../../../../Tailscale/policy.hujson). Mermaida w KB brak; rysunek nowy.
- Tab. drogi żądania (punkt 2).

Pułapki:
- Opis split-horizon jako stanu obecnego.
- Tailscale jako droga do aplikacji: dziś tylko administracja, DNS i SFTP `clips`.

Checklista:
- [ ] Obie drogi z internetu narysowane i opisane.
- [ ] Skutki braku split-horizon nazwane.
- Cytować: NIST SP 800-207 §2.1 przy modelu dostępu [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 4 — hasła: tożsamość, Authentik, grupy, granice zaufania

Punkty do napisania:

1. Dostawca tożsamości: Authentik, cała konfiguracja w Terraformie [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)]:
   - jedyna metoda logowania: konto Google (źródło `google`, przepływ `google-only-authentication`, bez formularza hasła) [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §8.4];
   - rejestracja: przepływ `google-source-enrollment` zakłada użytkownika `internal`; w repo brak polityki na tym przepływie, więc konto może założyć każdy z kontem Google [wniosek: brak wiązania w `authentik.tf`; ustawień tenanta repo nie zawiera];
   - nowe konto bez grup: aplikacja bez wiązania polityki jest odmawiana wszystkim (`core_default_app_access = False`) [plik [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md)]; jedyna aplikacja dla każdego konta: copyparty (`any_user`), a w nim odczyt `/members` i `/public` [plik [`Kubernetes/apps/copyparty/copyparty.conf`](../../../../Kubernetes/apps/copyparty/copyparty.conf)];
   - powiadomienia na Discord dla `admins`: nowe konto, usunięte konto, nieudane logowanie, ustawione hasło, błędy systemu [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)];
   - apeks `nerine.dev` → 302 do biblioteki aplikacji; kafelki wynikają tylko z wiązań polityk [plik [`AGENTS.md`](../../../../AGENTS.md)].
2. Grupy i polityki: `admins`, `vips`, `watchers`, `writers`, `photos`, `gamers`; polityki `vips-or-admins`, `gamers-vips-or-admins`, `watchers-vips-or-admins`, `photos-or-admins`, `any-user` [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)]; członków `gamers` dodaje się w UI, Terraform ich nie śledzi [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §8.4].
3. Tryby ochrony aplikacji [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.3]:

   | Tryb | Hosty / aplikacje | Grupy |
   | --- | --- | --- |
   | forward-auth `private-proxy` (`forward_domain`) | *arr, qBittorrent, Bazarr, AdGuard, Argo CD, Longhorn, Grafana, Traefik | `vips`, `admins` |
   | forward-auth `forward_single` | `add` (Seerr), `bans` (tylko `admins`), `print`, `files` (każde konto), `games` | według aplikacji |
   | OIDC w aplikacji | Jellyfin, Immich (bez forward-auth); Grafana, Argo CD, Pelican (z forward-auth) | `watchers`/`vips`/`admins`; `photos`/`admins`; … |
   | Tailscale SSH | clips-sftp (`tag:files`) | `autogroup:owner` jako użytkownik `clips` |
   | bez logowania | c-oop, `auth`, apeks | nie dotyczy |

   - klient spoza przeglądarki (WebDAV, curl): `401 Basic` i hasło aplikacji z Authentika [commit [`60ede01`](https://github.com/ThePhaseless/Interstellar/commit/60ede01)].
4. Strefy zaufania (do rysunku):
   - internet: tylko przez Traefika (CrowdSec + tożsamość) albo porty gier;
   - LAN `192.168.1.0/24`: zaufany tylko przez bouncer (`clientTrustedIPs`), nie przez uwierzytelnianie; klienci LAN i tak przychodzą przez hairpin jako domowe IP;
   - sieć podów `10.244.0.0/16`: omija bouncer; na `games.nerine.dev` trasy serwer-serwer (priorytet 300) omijają Authentika, uwierzytelnia token węzła [plik [`Kubernetes/apps/pelican-panel/ingress.yaml`](../../../../Kubernetes/apps/pelican-panel/ingress.yaml)];
   - tailnet: administracja; tożsamość z Tailscale, ACL jako kod;
   - SaaS: Google (IdP), Bitwarden (sekrety), GitHub Actions (CI z dostępem do tailnetu i sekretów).
5. Świadome wyjątki [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.2]:
   - `auth` i apeks bez forward-auth (z definicji);
   - Jellyfin i Immich tylko na własnym OIDC;
   - anonimowy odczyt `/public`, `/personal/public` w copyparty (`skip_path_regex`);
   - c-oop publiczny z limitem na adres;
   - trasy serwer-serwer Pelicana; porty gier.
6. Zaufanie wewnątrz aplikacji:
   - Sonarr/Radarr/Prowlarr z `AuthenticationMethod=External` ufają nagłówkowi proxy; AdGuard i qBittorrent bez własnego logowania; przed obejściem chroni NetworkPolicy [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1, krok 9];
   - Traefik usuwa nagłówki `X-authentik-*` przysłane przez klienta [plik [`Kubernetes/apps/copyparty/copyparty.conf`](../../../../Kubernetes/apps/copyparty/copyparty.conf)], [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)].
7. Zestawienie z zasadami zero trust (NIST SP 800-207 §2.1, CISA ZTMM v2.0; brzmienie zasad ze źródła):
   - zgodne: dostęp po tożsamości przy każdym żądaniu (forward-auth), brak allowlist po adresie źródłowym, wszystkie hosty na `public-chain` [plik [`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../../Kubernetes/bootstrap/traefik/middlewares.yaml)], segmentacja w klastrze, polityki per aplikacja jako kod;
   - odstępstwa: LAN i pody zaufane przez bouncer; ruch wychodzący nieograniczony poza Pelicanem; przestrzenie infrastruktury bez default-deny; jeden IdP zewnętrzny; MFA zależy od konta Google [nieznane: repo nie wymusza MFA]; otwarta rejestracja kontem Google [wniosek, punkt 1].

Cechy (hasła):
- bezpieczeństwo dostępu: jedna brama tożsamości, grupy, NetworkPolicy, PSS;
- prywatność: Google widzi każde logowanie do Authentika [wniosek]; Discord dostaje nazwy kont z powiadomień;
- dostępność: Authentik jest pojedynczym punktem dla wszystkich aplikacji za forward-auth [wniosek]; repliki serwera Authentika: [wniosek: brak `replicas` w wartościach; sprawdzić `kubectl -n authentik get deploy`]; awaria Google blokuje nowe logowania [wniosek].

Ograniczenia (hasła):
- odstępstwa od zero trust z pkt 7;
- jeden IdP zewnętrzny, brak logowania awaryjnego bez Google [wniosek: domyślna marka (`authentik_brand.default`) używa `google-only-authentication`, etap identyfikacji bez pól użytkownika, tylko źródło Google];
- członkowie `gamers` poza Terraformem (pkt 2).

Rysunki i tabele:
- Rys. granic zaufania: strefy z punktu 4, wyjątki z punktu 5 zaznaczone. Może być połączony z rysunkiem sieci, jeśli zostanie czytelny.
- Tab. trybów (punkt 3). Tab. zero trust: zasada, mechanizm, odstępstwo, test w [plan/07](07-weryfikacja.md) temat 7.

Pułapki:
- „Authentik jedyną bramą” bez wyjątków z punktu 5.
- Otwarta rejestracja opisana jako zamierzona, zanim autor to potwierdzi.

Checklista:
- [ ] Każdy host przypisany do trybu dostępu.
- [ ] Wyjątki nazwane wprost.
- Cytować: NIST SP 800-207, CISA ZTMM v2.0 [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 5 — hasła: dane, kategorie, kopie, domeny awarii

Punkty do napisania:

1. Kategorie danych [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5]:

   | Kategoria | Gdzie żyje | Kopia poza domem | Skutek utraty hosta |
   | --- | --- | --- | --- |
   | biblioteka mediów | NFS `/Storage/Media` (PV 8Ti) | brak | ponowne pobranie |
   | pobierane pliki | mergerfs `/SSDStage/Downloads` + `/Storage/Downloads` | brak | ponowne pobranie |
   | zdjęcia Immich | NFS `/Storage/Photos` | Borg `utilities-` (bez miniatur i transkodów) | odtworzenie z Borga |
   | pliki osobiste | NFS `/SSDStorage` | Borg (bez `.hist` i `public/` poza `public/safe`) | odtworzenie z Borga |
   | bazy Postgres Immich, Authentik | Longhorn | `pg_dump -Fc` → Borg | odtworzenie z Borga |
   | konfiguracje aplikacji mediów | Longhorn, etykieta `backup.interstellar/enabled=true` | Borg (`media-backup`) | odtworzenie z Borga |
   | AdGuard | Longhorn | Borg (`home-backup`, AdGuard zatrzymany) | odtworzenie z Borga |
   | obserwowalność, Traefik (`acme.json`), CrowdSec | Longhorn | Borg (osobne CronJoby) | odtworzenie z Borga |
   | panel Pelican | Longhorn `pelican-data` | Borg (`pelican-backup`) | odtworzenie z Borga |
   | światy gier | Longhorn w `pelican-servers` | brak | utrata |
   | Pagewire, clips-sftp, panel CrowdSec | Longhorn | brak | utrata stanu |
   | cache Immich ML | lokalny PV | brak | odtworzy się sam |
   | stan klastra (etcd) | `rpool` | brak | odtworzenie z gita |
   | stan Terraformu | OCI `tf-state`, wersjonowanie | jest w chmurze | brak utraty |
   | sekrety, kod | Bitwarden SM, GitHub | są w chmurze | brak utraty |
   | VM HA, `/etc/pve`, router | lokalnie | brak w repo | ręczna odbudowa |

2. Kopie Borg [plik [`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)], [plik [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf)]:
   - jedno repozytorium na Hetzner Storage Box BX11 (1 TB, lokalizacja `fsn1` [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)]), SSH; 9 CronJobów 03:00–04:45; strefa czasowa nieustawiona [wniosek];
   - `zstd`, retencja `--keep-daily 7 --keep-weekly 4 --keep-monthly 6`, potem `borg compact`;
   - szyfrowanie po stronie klienta: `borg init --encryption=repokey`; klucz zaszyfrowany hasłem leży w repozytorium, Storage Box widzi tylko szyfrogram [źródło: [dokumentacja `borg init`](https://borgbackup.readthedocs.io/en/stable/usage/init.html), dostęp 2026-12-08];
   - migawki Storage Boxa co tydzień (niedziela 06:00, maks. 10, ok. 10 tygodni); powód zapisany: klucz SSH poda ma prawo zapisu, a migawek nim nie usunie [commit [`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81)]; `delete_protection`, `prevent_destroy`;
   - alert „Backup Not Succeeding” obejmuje wszystkie 9 CronJobów [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7].
3. Spójność: Postgres zrzucany logicznie, AdGuard zatrzymywany, reszta kopiowana na żywo (crash-consistent), także SQLite aplikacji *arr i panelu Pelican [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7].
4. Dane celowo bez kopii: biblioteka mediów (BX11 1 TB wobec puli ok. 10,77 TiB; PV 8Ti); pobierane pliki „re-downloadable” [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)]. Czy to decyzja autora: Od ciebie.
5. Domeny awarii [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.1, B.8]:
   - dysk: RAIDZ1 (`Storage`) i lustro (`rpool`) [wniosek];
   - VM: repliki Longhorna, kworum etcd; wolumen z repliką na utraconej VM ma do końca odbudowy o kopię mniej [wniosek KB];
   - host: tylko git + Borg (S2, S3);
   - dom: tylko na papierze (S4).
6. Ocena 3-2-1: „raczej 2-2-1” to [wniosek] KB (migawki Hetznera i repliki Longhorna nie liczą się jako osobne kopie) [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7]; sprawdzenie w [plan/07](07-weryfikacja.md) temat 5.

Cechy (hasła):
- trwałość: kopia poza domem raz na dobę (RPO do ~24 h dla danych objętych kopią [wniosek KB]), retencja 6 miesięcy, migawki przeciw przejętemu klientowi;
- prywatność: zdjęcia i pliki opuszczają dom tylko zaszyfrowane; Hetzner w Niemczech (`fsn1`);
- odtwarzalność: [`SETUP.md`](../../../../SETUP.md), sekcja „Restore from Backups”, ma tylko przygotowanie (sekrety Borga z Bitwardena, klucz SSH), listę archiwów i tabelę rodzin archiwów; przetestowanej procedury odtworzenia danych w repo nie ma i nie ma śladu pełnego wykonania [plik], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5].

Ograniczenia (hasła):
- wszystkie repliki Longhorna i etcd na jednym `rpool`;
- brak migawek ZFS na hoście i kopii Longhorna (`RecurringJob` niezdefiniowane) [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7];
- `repokey` bez `borg key export` w repo: klucz istnieje tylko w repozytorium na Hetznerze; dokumentacja Borga zaleca kopię klucza poza repozytorium [wniosek: brak `key export` w `git grep`], [źródło: jw.];
- światy gier bez kopii;
- PVC renderowane przez charty nie zostały sprawdzone [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7].

Rysunki i tabele:
- Rys. danych i kopii: pule ZFS → NFS/mergerfs → PV; Longhorn na `rpool`; CronJoby (godziny) → Hetzner + migawki; dane bez kopii zaznaczone. Dane: [`media-pv.yaml`](../../../../Kubernetes/apps/common/media-pv.yaml), [`borgbackup/cronjob.yaml`](../../../../Kubernetes/apps/borgbackup/cronjob.yaml), [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf), tabela z punktu 1.
- Tab. kategorii (punkt 1). Tab. domen awarii (punkt 5).

Pułapki:
- RPO, RTO i wynik testu odtworzenia: należą do [plan/07](07-weryfikacja.md); tu tylko przepływ i założenia.
- Repliki Longhorna liczone jako kopia.

Checklista:
- [ ] Każda kategoria danych ma miejsce i status kopii.
- [ ] Dane bez kopii i granica „jeden host” nazwane.
- Cytować: Ruggiero, Heckathorn 2012 (3-2-1) [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 6 — hasła: sekrety, Bitwarden, korzenie zaufania

Punkty do napisania:

1. Jedno źródło sekretów: Bitwarden Secrets Manager, dwa projekty [plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf)], [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §8]:
   - `interstellar`: wpisywane ręcznie przed pierwszym `terraform apply` (17 pozycji w [`SETUP.md`](../../../../SETUP.md)); Terraform ich nie zapisuje, tylko czyta i zatrzymuje plan, gdy któregoś brak albo jest pusty; jedyna wartość, którą Terraform zapisuje w tym projekcie, to `tf-state-bucket` [plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf)];
   - `interstellar-generated`: tworzone przez Terraform (`random_password`, `tls_private_key`, `random_bytes` → `bitwarden-secrets_secret`), wartość należy do Terraformu; w tym klucze API Sonarra, Radarra i Prowlarra, które aplikacje czytają ze zmiennej środowiskowej z Secretu `arr-api-keys` [plik [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md)], [plik [`Terraform/secrets.tf`](../../../../Terraform/secrets.tf)].
2. Trzech konsumentów:
   - klaster: ESO z `bitwarden-sdk-server`, `ClusterSecretStore` `bitwarden-store` i `bitwarden-store-generated` [plik [`Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml`](../../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml)]; Reloader restartuje workload po zmianie Secretu;
   - CI: zmienne `BWS_ID_*` (identyfikatory, nie wartości) zapisuje Terraform; jedyny sekret repo wpisany ręcznie: `BW_ACCESS_TOKEN` [plik [`Terraform/github.tf`](../../../../Terraform/github.tf)], [plik [`SETUP.md`](../../../../SETUP.md)];
   - stacja robocza: `BWS_ACCESS_TOKEN` i [`scripts/setup-env.sh`](../../../../scripts/setup-env.sh).
3. „Jajko i kura”: token ESO (`bitwarden-access-token-kubernetes`, ręczny) zakłada w klastrze Terraform providerem `kubernetes` [commit [`c7e08a1`](https://github.com/ThePhaseless/Interstellar/commit/c7e08a1)], [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)]. Token należy do osobnego konta maszynowego z samym odczytem obu projektów; konto Terraformu i CI (`BWS_ACCESS_TOKEN`, `BW_ACCESS_TOKEN`) ma odczyt i zapis; nic w klastrze nie zapisuje do Bitwardena [plik [`SETUP.md`](../../../../SETUP.md), „Bitwarden projects and machine accounts”].
4. Repo publiczne [wniosek: `gh repo view` → `PUBLIC`]; w gicie brak wartości sekretów, pre-commit `detect-private-key` [plik [`.pre-commit-config.yaml`](../../../../.pre-commit-config.yaml)]; sekret OIDC Jellyfina jako atrybut write-only, poza stanem [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.7].
5. Korzenie zaufania (bez nich nic się nie odtworzy) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.3]:

   | Korzeń | Gdzie | Co przepada bez niego |
   | --- | --- | --- |
   | `BWS_ACCESS_TOKEN` | poza infrastrukturą [nieznane gdzie] | dostęp do wszystkich pozostałych poświadczeń |
   | konto Bitwarden SM (oba projekty) | SaaS | sekrety ręczne i generowane |
   | bucket `tf-state` + `oci-config`, `oci-private-key` | OCI + Bitwarden | wiedza Terraformu o istniejących zasobach |
   | hasło Borga + klucz SSH Storage Boxa | Bitwarden i stan Terraformu | odczyt kopii |
   | repo GitHub, konta Tailscale, Cloudflare, Hetzner, Google OAuth | SaaS | źródło GitOps, sieć admin, DNS, kopie, logowanie |

6. Zależność cykliczna: hasło Borga w Bitwardenie i w stanie w OCI; bez nich archiwów nie da się odszyfrować [wniosek KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7]; kopia offline: Od ciebie.

Cechy (hasła):
- odtwarzalność: sekrety przeżywają utratę domu, bo są w SaaS; hasła generowane jako kod;
- bezpieczeństwo dostępu: brak sekretów w publicznym repo; CI dostaje identyfikatory, nie wartości;
- prywatność: sekrety u zewnętrznego dostawcy; wartości generowane leżą też w stanie Terraformu w OCI [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2]; czy Bitwarden SM szyfruje po stronie klienta: [nieznane, sprawdzić w dokumentacji Bitwardena przed pisaniem].

Ograniczenia (hasła): zależność od chmury Bitwardena przy starcie od zera; CA i certyfikat `bitwarden-sdk-server` wystawia Terraform (`hashicorp/tls`) i zapisuje w Secrecie `external-secrets/bitwarden-tls-certs` przed instalacją Argo CD, więc oba klucze prywatne leżą w stanie Terraformu w OCI, a certyfikat odnawia dopiero `terraform apply` w ostatnim roku ważności (CA 10 lat, serwer 3 lata) [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)], [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.13].

Rysunki i tabele:
- Tab. korzeni zaufania (punkt 5). Opcjonalnie strzałki sekretów na rysunku przepływu zmiany (temat 7).

Pułapki:
- Opis wzorców Terraformu (odczyt sekretów ręcznych z `precondition`/`postcondition`, `random_bytes` dla kluczy *arr): to „jak”, należy do [plan/06](06-implementacja.md) temat 1 pkt 6.

Checklista:
- [ ] Każdy korzeń zaufania ma miejsce przechowywania albo pytanie w „Od ciebie”.

### Temat 7 — hasła: przepływ zmiany, pull i push, dryf, OpenGitOps

Punkty do napisania:

1. Źródło prawdy: publiczne repo GitHub, gałąź `main` [plik [`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)].
2. Pięć dróg zmiany [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §11], [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.3]:

   | Zmiana | Model | Kto stosuje | Wykrywanie dryfu |
   | --- | --- | --- | --- |
   | A. Kubernetes | pull | Argo CD w klastrze: jedna `Application` `app-of-apps` na `Kubernetes/` poza `bootstrap/cilium` i `bootstrap/argocd` (te dwa katalogi należą do B), `prune`, `selfHeal`, `PruneLast`, ponawianie bez limitu na najnowszym commicie (`retry: {limit: -1, refresh: true}`); odpytywanie w domyślnym cyklu [wniosek: brak webhooka i `timeout.reconciliation`] | ciągłe |
   | B. infrastruktura (`Terraform/`, w klastrze Cilium i Argo CD) | push | lokalnie `plan`/`apply`, potem CI: na `main` apply niepustego planu z `-auto-approve`; workflow uruchamia też zmiana w `Kubernetes/bootstrap/cilium` i `Kubernetes/bootstrap/argocd` | tylko przy uruchomieniu `plan` |
   | C. konfiguracja aplikacji (`Terraform/apps/`) | push | jak B, osobny workflow `terraform-apps.yaml`; lokalnie i w CI przez `scripts/port-forward-apps.sh` (w CI `kubectl` przez tailnet); aplikacja musi już działać | jak B |
   | D. host (Ansible) | push | CI przez Tailscale SSH po pushu w plikach playbooka | tylko przy uruchomieniu |
   | E. zależności | PR | Renovate: reszta według presetu `local>ThePhaseless/renovate-config` [wniosek: preset poza repo]; minor/major Kubernetesa i Ciliuma, wtyczka bouncera ręcznie | nie dotyczy |

   - źródła: [`.github/workflows/terraform.yaml`](../../../../.github/workflows/terraform.yaml), [`.github/workflows/terraform-apps.yaml`](../../../../.github/workflows/terraform-apps.yaml), [`.github/workflows/ansible.yaml`](../../../../.github/workflows/ansible.yaml), [`renovate.json5`](../../../../renovate.json5).
3. Kto ma poświadczenia: Argo CD czyta publiczne repo z wnętrza klastra; CI ma `tag:ci` (porty z tematu 3), token Bitwardena, token GitHub App; stacja robocza ma wszystko [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §11, „Porównanie”].
4. Reguła pracy: lokalny `terraform plan` przed pushem jako kontrola dryfu, CI tylko potwierdza [plik [`AGENTS.md`](../../../../AGENTS.md), sekcja Workflow].
5. Zabezpieczenia przed skutkami `prune`:
   - pule `cilium-lb`, przestrzeń `pelican-servers`, CRD pelican-k8s i CRD ESO z `Prune=false` (pule i CRD ESO także `Delete=false`) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5], [plik [`AGENTS.md`](../../../../AGENTS.md)], [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)];
   - Cilium i Argo CD poza Argo CD: należą do Terraformu, a DaemonSet Ciliuma, przestrzeń i CRD Argo CD oraz `app-of-apps` mają `prevent_destroy` [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)];
   - zasada: zasobów Argo CD nie usuwa się i nie tworzy od nowa, a `app-of-apps` i jej aplikacji nie przemianowuje ani nie przebudowuje [plik [`AGENTS.md`](../../../../AGENTS.md), gotchas „NEVER recreate…” i „Never rename or restructure ArgoCD's app-of-apps…”]; incydent utraty danych, z którego wzięła się zasada, opisuje [KB [historia/04](../../knowledge-base/historia/04-przebudowa-gitops.md) §9B] (punkt „Critical incident history” usunięty z `AGENTS.md` PR-em porządków z 2026-12-11, #820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a));
   - finalizer na `app-of-apps`: usunięcie tej aplikacji kasuje kaskadowo wszystko poza obiektami z `Delete=false` [wniosek KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.12].
6. Zestawienie z OpenGitOps v1.0.0 (brzmienie zasad ze źródła):
   - deklaratywność, wersjonowanie: wszystkie warstwy od VM w górę;
   - automatyczne pobieranie i ciągłe uzgadnianie: tylko Kubernetes;
   - odstępstwa: Terraform i Ansible w modelu push, w tym instalacja i aktualizacje Ciliuma i Argo CD przez Terraform ([plan/06](06-implementacja.md) temat 2); host bazowy i router poza repo.
7. Słabe miejsce: CI na `main` pada na blokadzie stanu w OCI (`412`/`404`) i nikt go nie ponawia, więc scalona zmiana może zostać niezastosowana [plik [`AGENTS.md`](../../../../AGENTS.md)]; automerge + auto-apply może zmienić system bez człowieka [wniosek KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §11 E].

Cechy (hasła):
- odtwarzalność: stan klastra uzgadniany z repo w sposób ciągły; infrastruktura uzgadniana przy każdym `plan`;
- bezpieczeństwo dostępu: klaster nie wystawia poświadczeń dla CI (pull); CI dostaje tylko wybrane porty;
- dostępność: zmiany w ścieżce danych (Cilium, wtyczka Traefika) czekają na człowieka.

Ograniczenia (hasła):
- push dla Terraformu i Ansible, więc dryf widać tylko przy uruchomieniu `plan` (pkt 2, 6);
- brak ponowień CI przy blokadzie stanu; automerge bez człowieka (pkt 7);
- Cilium i Argo CD uzgadniane tylko przy `terraform apply`, host bazowy poza pętlą uzgadniania.

Rysunki i tabele:
- Rys. przepływu zmiany: commit → pre-commit/lint → (A) Argo CD pull → klaster; (B) Terraform → Proxmox, Talos, Cilium i Argo CD w klastrze, OCI, Cloudflare, Tailscale, Bitwarden, Hetzner, GitHub; (C) `Terraform/apps` przez port-forward; (D) Ansible → `carbon`; Renovate jako źródło PR; sekrety z Bitwardena. Dane: tabela z punktu 2; Mermaida w KB brak (lista kroków w [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.3]).
- Tab. dróg zmiany (punkt 2). Tab. OpenGitOps (punkt 6).

Pułapki:
- Porównanie z E1–E4 (kto miał poświadczenia wcześniej): [plan/06](06-implementacja.md) temat 4 pkt 6, tu tylko odesłanie.
- Kroki CI i lintery: [plan/06](06-implementacja.md) temat 1.

Checklista:
- [ ] Podział pull/push i odstępstwa od OpenGitOps pokazane, z cytatem.
- Cytować: OpenGitOps v1.0.0; Beetz, Harrer 2022; Morris (IaC) [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 8 — hasła: dom i chmura, dostawcy, skutki utraty

Punkty do napisania:

1. W domu: dane i aplikacje (media, zdjęcia, pliki, DNS z filtrem, automatyka, druk, gry, monitoring, logi) [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1].
2. Poza domem [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.4], [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2], [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.41–2.48]:

   | Dostawca | Rola | Co widzi [wniosek] | Skutek zniknięcia |
   | --- | --- | --- | --- |
   | Cloudflare | autorytatywny DNS, DNS-01, resolver DoH AdGuarda | rekordy, zapytania DNS z LAN i tailnetu | brak rozwiązywania `nerine.dev`, brak odnowienia certyfikatu |
   | Let's Encrypt | certyfikat wildcard | nazwa domeny | brak odnowienia |
   | Google | jedyne logowanie do Authentika | fakt i czas logowania, adres e-mail | brak nowych logowań |
   | Tailscale | sieć admin, DNS tailnetu, CI | metadane urządzeń | brak administracji zdalnej i CI |
   | Bitwarden SM | sekrety | [nieznane: szyfrowanie po stronie klienta] | brak odtworzenia, brak ESO przy restarcie |
   | Oracle (OCI) | stan Terraformu, VPS `compute`, Email Delivery | stan (z wartościami generowanymi), treść powiadomień e-mail | Terraform bez stanu; brak poczty wychodzącej |
   | Hetzner | cel Borga | szyfrogram, rozmiary, czasy | brak kopii poza domem |
   | GitHub | repo, Actions, obrazy własnych projektów (GHCR: `pagewire`, `pagewire-device`) | cała konfiguracja (repo publiczne) | Argo CD i CI bez źródła, Pagewire bez obrazów |
   | Discord | powiadomienia (Authentik, *arr, Grafana, ZED/smartd) | nazwy kont, tytuły, stan systemu | brak alertów |
   | dostawca skrzynek | poczta przychodząca („No self-hosting”) | poczta | [nieznane: dostawca] |

   - źródło do poczty: [`docs/email-provider-research.md`](../../../email-provider-research.md).
3. Reguła podziału [wniosek KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2]: w chmurze to, co musi przeżyć awarię domu (stan, sekrety, kopie, repo), albo czego łącze domowe nie zapewni (reputacja IP poczty, autorytatywny DNS); motywy zapisane w repo tylko dla `proxied = false` i „No self-hosting”.
4. VPS `compute`: `VM.Standard.A1.Flex`, 4 OCPU / 24 GB [plik [`Terraform/oracle.tf`](../../../../Terraform/oracle.tf)]; urządzenie osobiste w tailnecie (nieotagowane), używane m.in. jako stacja z `kubectl` [plik [`AGENTS.md`](../../../../AGENTS.md)]; nie jest częścią ścieżki żądania.
5. Budżet OCI `free_tier_guard` (alert przy wydatku 1 jednostki waluty) [plik [`Terraform/oracle.tf`](../../../../Terraform/oracle.tf)]; tryb konta: Od ciebie.

Cechy (hasła):
- prywatność: kolumna „Co widzi”; dane osobiste (zdjęcia, pliki) poza domem tylko zaszyfrowane;
- odtwarzalność: korzenie zaufania celowo poza domem;
- dostępność: każda usługa z tabeli to zależność zewnętrzna.

Ograniczenia (hasła):
- każdy dostawca z tabeli to zależność, której dom nie zastąpi; brak planu wyjścia od Bitwardena, Tailscale i GitHuba [wniosek];
- motywy „dlaczego w chmurze” w większości [wniosek] (punkt 3);
- poczta przychodząca u zewnętrznego dostawcy (Od ciebie 12).

Rysunki i tabele:
- Tab. dostawców (punkt 2); kolumny „Co widzi” i „Skutek” to [wniosek], do potwierdzenia w dokumentacji dostawców albo pomiarem przepływu danych w [plan/07](07-weryfikacja.md).
- Opcjonalnie schemat dom / chmura (wspólny z [plan/02](02-cel-i-zakres.md), jeśli tam powstanie).

Pułapki:
- Koszty dostawców: [plan/08](08-koszty.md).
- Motyw „dlaczego w chmurze” z KB [wniosek] wpisany jako motyw autora.

Checklista:
- [ ] Każdy dostawca: rola, co widzi, skutek utraty.

### Temat 9 — hasła: decyzje o złożeniu systemu

Uwaga: tylko decyzje o tym, jak składniki są połączone. Wybór narzędzia i jego alternatywy: [plan/04](04-zalozenia-wymagania-technologie.md) tematy 6–7 (Talos, Argo CD, Cilium, Longhorn, Authentik, Bitwarden, Borg i inne).

| Decyzja | Alternatywa | Powód | Dowód | Temat |
| --- | --- | --- | --- | --- |
| bez split-horizon | przepisanie DNS w AdGuardzie | jedna nazwa `games.nerine.dev` dla TCP i UDP | [commit [`5765f4f`](https://github.com/ThePhaseless/Interstellar/commit/5765f4f)], PR #807 | 3 |
| DNS bez proxy Cloudflare | proxy Cloudflare | proxy podmienia IP klienta | [commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e)] | 3 |
| LB-IPAM + L2 w Cilium, DSR | MetalLB, tryb `hybrid` | prawdziwe IP klienta po UDP | [plik [`AGENTS.md`](../../../../AGENTS.md)], PR #791 | 3 |
| panele za Authentikiem, nie za Tailscale | allowlisty po adresie | dostęp tylko po tożsamości | [commit [`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)] | 3, 4 |
| default-deny ingress w przestrzeniach aplikacji | płaska sieć | RCE przez qBittorrent, podszycie w copyparty | [commit [`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281)] | 3 |
| `hostAliases` dla Jellyfina | nadpisanie CoreDNS | zmiana tylko tam, gdzie trzeba | [plik [`AGENTS.md`](../../../../AGENTS.md)] | 3 |
| jedna `Application` na całe `Kubernetes/` | ApplicationSets | [nieznane] (odstępstwo od planu) | [KB [historia/04](../../knowledge-base/historia/04-przebudowa-gitops.md) §10] | 7 |
| Cilium i Argo CD w Terraformie (`prevent_destroy`), `Prune=false` dla `pelican-servers` i CRD ESO | Cilium wgrywany ręcznie i przejmowany przez Argo CD; domyślny prune | Argo CD nie wstanie bez sieci podów, a usunięcie DaemonSetu wyłącza sieć; usunięcie przestrzeni kasuje światy gier; usunięcie CRD ESO kasuje Secrety | [plik [`AGENTS.md`](../../../../AGENTS.md)], [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)], [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)] | 7 |
| dwa rooty Terraformu, stan obu w OCI | jeden root | provider zależny od zasobu z tego samego planu [wniosek] | [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §3] | 7 |
| Borg z migawkami po stronie Hetznera | sam Borg | klucz poda nie usunie migawek | [commit [`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81)] | 5 |
| Borg zamiast kopii Longhorna | backup target Longhorna | deduplikacja i `zstd` | [commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8)] | 5 |
| media bez kopii | kopia całej biblioteki | da się pobrać ponownie [wniosek] | [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7] | 5 |
| jedno źródło sekretów dla klastra, CI i stacji | osobne magazyny | [nieznane] | [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §8] | 6 |

- Bez zapisanego motywu (nie wpisywać powodu bez odpowiedzi autora): trzy węzły CP na jednym hoście, otwarta rejestracja przez Google, logowanie tylko przez Google (Od ciebie).

## Zestawienie: cechy z plan/02 a projekt

Do tabeli w pracy albo jako szkielet podsumowania części. Wartości docelowe i testy: [plan/04](04-zalozenia-wymagania-technologie.md) (F1–F9, N1–N10), [plan/07](07-weryfikacja.md).

| Cecha | Mechanizmy w projekcie (tematy) | Granice | Sprawdzenie |
| --- | --- | --- | --- |
| prywatność | dane i aplikacje w domu (2, 8); kopie szyfrowane po stronie klienta (5); DNS bez proxy Cloudflare (3) | Google jako IdP, DoH do Cloudflare, Discord, stan w OCI, repo publiczne (4, 6, 8) | [plan/07](07-weryfikacja.md) temat 1 (przepływ danych); N1 w [plan/04](04-zalozenia-wymagania-technologie.md) |
| odtwarzalność | Terraform, Ansible, Argo CD, sekrety w SaaS, stan w OCI (1, 6, 7) | host bazowy, router, VM HA ręcznie; CI bez ponowień (1, 7) | [plan/07](07-weryfikacja.md) tematy 2, 3 |
| dostępność | 3 CP, repliki Longhorna, descheduler (2) | jeden host, router, pojedyncze repliki Traefika i Authentika [wniosek], monitoring w klastrze (2, 3, 4) | [plan/07](07-weryfikacja.md) temat 6 |
| trwałość | RAIDZ1, lustro, Borg + migawki (5) | wspólny `rpool`, media i gry bez kopii, klucz Borga tylko w repozytorium (5) | [plan/07](07-weryfikacja.md) tematy 4, 5 |
| bezpieczeństwo dostępu | jedno wejście, CrowdSec, Authentik, NetworkPolicy, PSS, Tailscale dla administracji (3, 4) | wyjątki z tematu 4 pkt 5, brak kontroli ruchu wychodzącego, otwarta rejestracja | [plan/07](07-weryfikacja.md) temat 7 |

## Rysunki i tabele do przygotowania

Źródła Mermaid w KB są dwa: [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.1] (zależności platformy) i [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.1] (ścieżka mediów). Reszta rysunków jest nowa.

1. Rys. kontekstu (temat 1).
2. Rys. warstw (temat 2); źródło: Mermaid platformy.
3. Rys. sieci i dróg żądania (temat 3).
4. Rys. granic zaufania (temat 4); może się połączyć z 3.
5. Rys. danych i kopii (temat 5).
6. Rys. przepływu zmiany (temat 7).
7. Opcjonalnie rys. ścieżki mediów; źródło: Mermaid aplikacji; tylko jeśli *arr wchodzi do pracy.
8. Tabele: VM (2), droga żądania (3), tryby dostępu (4), kategorie danych (5), domeny awarii (5), korzenie zaufania (6), drogi zmiany (7), OpenGitOps (7), dostawcy (8), decyzje (9), cechy (zestawienie).

## Czego brakuje (pomiary, odpowiedzi autora)

- Sprzęt `carbon` i UPS (Od ciebie 1).
- Numerowana lista wymagań: F1–F9, N1–N10 w [plan/04](04-zalozenia-wymagania-technologie.md); bez niej tabela „cechy” nie ma kolumny wymagań.
- Liczba replik Traefika i Authentika w działającym klastrze (`kubectl get deploy -A`); w repo tylko domyślne wartości chartów [wniosek].
- Otwarte porty z internetu i odpowiedzi hostów bez sesji: pomiar w [plan/07](07-weryfikacja.md) temat 7.
- Czy Bitwarden SM szyfruje sekrety po stronie klienta: dokumentacja Bitwardena (sprawdzić przed pisaniem kolumny „Co widzi”).

## Pułapki

- Powtarzanie opisu narzędzi z części o technologiach [DOD] albo „jak w dokumentacji” [U1, U2].
- Diagram bez źródła w repo; każdy element musi mieć plik, z którego go narysowano.
- Mieszanie projektu z historią: zdania z „od 2026-…” z KB przepisywać bez daty.
- Liczby z KB (stan `e51499c`, 2026-12-07) bez sprawdzenia na commicie, który opisuje praca.
- Motywy decyzji z KB oznaczone [wniosek] podane jako motywy autora.
- Dokumentacja repo miejscami nieaktualna: [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md) podaje dla CI adresy `TF_VAR_*` przez MagicDNS, a [`terraform-apps.yaml`](../../../../.github/workflows/terraform-apps.yaml) uruchamia `port-forward-apps.sh`; [`README.md`](../../../../README.md) podaje inny sprzęt. Zamknięte PR-em porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)): `Terraform/AGENTS.md` podawał stan `Terraform/apps` w sekrecie Kubernetesa (tak było do 2026-06-23, [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.8]), dziś podaje `backend "oci"` jak [`Terraform/apps/backend.tf`](../../../../Terraform/apps/backend.tf); README nie wspomina już `nfs-csi`. Cytować kod.
- Rozdział z jednym podrozdziałem albo nagłówki czwartego poziomu [DOD].

## Checklista przed oddaniem tej części

- [ ] Każdy diagram ma plik w [`images/`](../../images) i podpis ze źródłem w repo.
- [ ] Każdy element projektu da się odnieść do wymagania z części o założeniach.
- [ ] Każda cecha z [plan/02](02-cel-i-zakres.md) ma mechanizmy i granice (tabela „cechy”).
- [ ] Granice zaufania i świadome wyjątki nazwane wprost.
- [ ] Podział pull/push i odstępstwa od OpenGitOps pokazane, z cytatem.
- [ ] Dane bez kopii i granica „jeden host” nazwane.
- [ ] Sprzęt i rozmiary VM sprawdzone z autorem i z [`Terraform/variables.tf`](../../../../Terraform/variables.tf).
- [ ] Żaden opis narzędzia nie powtarza części o technologiach.
- [ ] Data i commit opisywanego stanu podane raz, na początku.

## Od ciebie

Tylko pytania, na które odpowiedź znasz ty. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) albo w sekcji „Od autora” plików komponentów.

1. Na jakim sprzęcie działa `carbon` (README: i5-12600K, 32 GB; commity: Ryzen 9 3950X, 64 GB) i czy ma UPS? *Sekcja „Najpierw”: „Na jakim sprzęcie działa `carbon`?”; sekcja „Sprzęt i koszty”: „Czy serwer ma UPS?”.*
2. Dlaczego trzy węzły control-plane na jednym hoście? *Sekcja „Platforma”: „Dlaczego trzy węzły control-plane…”.*
3. Czy VM Home Assistanta wchodzi w zakres pracy, jakie inne VM działają na `carbon` i jak robiona jest kopia HA? *Sekcja „Platforma”: „Jakie VM poza trzema węzłami…”; sekcja „Dane i kopie”: „Jak robiona jest kopia VM Home Assistanta…”; sekcja „Aplikacje i repatriacja”: „Czy VM Home Assistanta to HA OS…”.*
4. Jak przedstawić *arr (czy rysunek ścieżki mediów trafia do pracy)? *Sekcja „Najpierw”: „Jak przedstawić w pracy Sonarr, Radarr, Prowlarr i qBittorrent…”.*
5. Czy rejestracja nowego konta przez dowolne konto Google jest zamierzona (nowe konto widzi tylko copyparty, a admin dostaje powiadomienie na Discordzie)? Czy masz włączone 2FA na koncie Google? *Brak w pytania-do-autora.md; najbliżej sekcja „Uwierzytelnianie”: „Dlaczego aplikacja Authentika bez wiązań polityk…”.*
6. Dlaczego logowanie tylko przez Google? *Brak w pytania-do-autora.md (motyw oznaczony jako [pytanie] w [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2]).*
7. Gdzie poza infrastrukturą leżą `BWS_ACCESS_TOKEN`, dane logowania do Bitwardena, Hetznera, OCI, Tailscale i hasło Borga? Czy masz wyeksportowany klucz Borga (`borg key export`)? *Sekcja „Najpierw”: „Na wypadek utraty domu…”; część o kluczu Borga brak w pytania-do-autora.md.*
8. Które dane są celowo bez kopii (media, Pagewire, clips-sftp) i czy światy gier mają zostać bez kopii poza domem? *Sekcja „Dane i kopie”: „Które dane są celowo bez kopii…” i „Czy dane serwerów gier…”.*
9. Czy konto Oracle jest w trybie Free Tier, czy Pay As You Go? *Sekcja „Najpierw”: „Czy konto Oracle Cloud jest w trybie Free Tier…”.*
10. Czy konfiguracja routera jest gdzieś zapisana? *Sekcja „Sieć i dostęp”: „Czy konfiguracja routera Mercusys…”.*
11. Ile osób korzysta z systemu, w przybliżeniu w każdej grupie? *Sekcja „Aplikacje i repatriacja”: „Ile osób poza Tobą…”.*
12. Gdzie są skrzynki pocztowe z domeną? *Sekcja „Aplikacje i repatriacja”: „Czy poczta z domeny przeszła z Gmaila…”.*
13. Czy przy awarii całego klastra dopuszczasz brak alertów (monitoring w klastrze, poza nim tylko smartd/ZED)? *Sekcja „Dane i kopie”: „Czy dopuszczasz, że przy awarii całego klastra…”.*
14. Dlaczego `kubectl` przez API-proxy operatora Tailscale, a nie wprost na API węzłów? Dlaczego repo i CI na GitHubie, a nie u siebie? *[KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §4 „Od autora”], nowe pytania (2.18; 2.36, 2.46).*
15. Dlaczego jedna `Application` zamiast ApplicationSets? *Sekcja „Platforma”: „Dlaczego nie zrealizowano z planu migracji Longhorna na iSCSI…”.*
