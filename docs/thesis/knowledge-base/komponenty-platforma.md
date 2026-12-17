# Komponenty platformy: rola, współpraca, alternatywy

Ściąga do pracy: każdy komponent warstwy platformy (host, klaster, IaC, dostarczanie zmian, usługi zewnętrzne) w tym samym układzie pól. Aplikacje z [`Kubernetes/apps/`](../../../Kubernetes/apps) opisuje osobny plik; tutaj pojawiają się tylko jako konsumenci platformy (descheduler, Postfix, cloudflare-ddns, AdGuard, borgbackup).

Stan: `main` w commicie [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42) (2026-12-08). Od [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c), na którym stoi reszta bazy, w `Kubernetes/`, `Terraform/`, `Ansible/`, `.github/`, `scripts/`, `SETUP.md` i `AGENTS.md` nic się nie zmieniło [wniosek: `git diff --stat e51499c cf37e42` na tych ścieżkach jest pusty]. Sekcje 1.1, 2.12-2.14, 2.31-2.33, 2.36 i 2.41 opisują dodatkowo stan po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)); stan sprzed PR zostaje w nich opisany z datą.

Oznaczenia jak w [README.md](README.md): fakt z repo ma link do pliku, commitu albo PR; [KB plik §N] odsyła do bazy; [źródło: URL, dostęp RRRR-MM-DD] to strona WWW; [wniosek] to rozumowanie autora tego pliku, nie motyw autora projektu; [nieznane] to brak danych. Strony WWW dodane w tym pliku otwarto 2026-12-08. Źródła WWW z innych plików bazy nie są tu powtarzane, tylko podlinkowane przez sekcję KB.

Pole „Dlaczego nie” podaje zapisany powód (commit, PR, dokument w repo), jeśli istnieje. Jeśli go nie ma, podaje ogólny kompromis z oznaczeniem [wniosek]. Takiego wniosku nie wolno w pracy przedstawiać jako motywu autora projektu; odpowiadające pytania są w części 4.

## 1. Przegląd zależności

### 1.1 Kto czego potrzebuje

- Proxmox VE na hoście `carbon` niesie wszystko: trzy VM Talosa, serwer NFS na ZFS, VM Home Assistanta [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §3].
- Talos startuje bez CNI i bez kube-proxy (`cni.name none`, `proxy.disabled true`), więc węzły są `NotReady`, dopóki nie pojawi się Cilium. Cilium jest więc warunkiem wszystkiego w klastrze, łącznie z Argo CD [commit [`1b214f1`](https://github.com/ThePhaseless/Interstellar/commit/1b214f1), 2026-12-01]. Instaluje go Terraform tym samym `terraform apply`, zaraz po `talos_cluster`, razem z Argo CD [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]. Wcześniej Cilium wgrywało się ręcznie w fazie 0 bootstrapu [plik [`SETUP.md`](https://github.com/ThePhaseless/Interstellar/blob/68a0bf51/SETUP.md) w `68a0bf51`, krok E].
- Kolejność bootstrapu z [`SETUP.md`](../../../SETUP.md): projekty, konta maszynowe i 17 sekretów ręcznych w Bitwardenie → Terraform z lokalnym stanem (od 2026-12-11 przez plik `backend_override.tf` i z importem ACL tailnetu); ten sam `apply` zakłada przestrzeń `external-secrets`, Secret z tokenem ESO i certyfikat `bitwarden-sdk-server`, a potem instaluje Cilium i Argo CD z `app-of-apps` [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)] → Ansible na hoście → migracja stanu do OCI → kubeconfig z `setup-kubeconfig.sh` i czekanie, aż `app-of-apps` będzie Synced, a Deploymenty, z którymi rozmawia Terraform `apps`, Available → Terraform `apps` przez port-forward (jedyny ręczny krok w klastrze) → walidacja, która zaczyna od czekania, aż `app-of-apps` będzie Healthy. Healthy przychodzi dopiero po Terraformie `apps`, bo ExternalSecrety kluczy, które on zapisuje do Bitwardena, do tego czasu padają [plik [`SETUP.md`](../../../SETUP.md), kroki D i E, walidacja]. Resztę `Kubernetes/` Argo CD stosuje jednym syncem, bez warstw: pierwsze próby padają, dopóki nie zarejestrują się CRD i nie ruszy webhook ESO, a `app-of-apps` ponawia je bez limitu [plik [`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)]. Wcześniej po migracji stanu szły ręcznie: certyfikaty TLS ze skryptu, faza 0 Cilium, warstwy `cilium-lb`, Reloader → Longhorn, ESO → Traefik, CrowdSec, operator Tailscale → GPU, obserwowalność, metrics-server, Authentik, CoreDNS → aplikacje → Terraform `apps` → Argo CD na końcu [plik [`SETUP.md`](https://github.com/ThePhaseless/Interstellar/blob/68a0bf51/SETUP.md) w `68a0bf51`].
- External Secrets Operator potrzebuje tokenu Bitwardena, który zakłada Terraform providerem `kubernetes` (problem „jajka i kury”) [commit [`c7e08a1`](https://github.com/ThePhaseless/Interstellar/commit/c7e08a1), 2026-02-18]. Wartość tokenu wpisuje się ręcznie do Bitwardena (`bitwarden-access-token-kubernetes`); od 2026-12-11 to osobne konto maszynowe tylko do odczytu obu projektów [plik [`SETUP.md`](../../../SETUP.md)]. Prawie każdy komponent z sekretem (Traefik, CrowdSec, Authentik, Argo CD, Tailscale, obserwowalność) czeka na ESO.
- Longhorn potrzebuje rozszerzeń Talosa `iscsi-tools` i `util-linux-tools` oraz dysku `scsi1` każdej VM [plik [`Terraform/variables.tf`](../../../Terraform/variables.tf)], [plik [`Terraform/talos.tf`](../../../Terraform/talos.tf)]. Z Longhorna korzystają bazy Authentika, Grafana, Loki, Mimir i konfiguracje aplikacji.
- Traefik woła Authentika (forward-auth) i LAPI/AppSec CrowdSec (wtyczka bouncera), adres `192.168.1.11` dostaje od Cilium LB-IPAM, certyfikat od Let's Encrypt przez DNS-01 w Cloudflare [plik [`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml)], [plik [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml)].
- Argo CD śledzi ścieżkę `Kubernetes` na `main` i zarządza resztą klastra [plik [`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)]. Siebie i Ciliuma nie renderuje: katalogów `bootstrap/cilium` i `bootstrap/argocd` nie ma w [`Kubernetes/bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml), a należą do Terraformu [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)].
- Terraform zarządza wszystkim poza klastrem (VM, konfiguracja Talosa, Cloudflare, Tailscale, Bitwarden, OCI, Hetzner, zmienne GitHuba), a w klastrze Ciliumem, Argo CD i dwoma Secretami ESO (token Bitwardena, certyfikat `bitwarden-sdk-server`) [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]; drugi root `Terraform/apps` konfiguruje działające już aplikacje przez ich API [KB [technologie/02](technologie/02-iac-gitops-ci.md) §1, §3].
- Tailscale niesie administrację: `kubectl` przez API-proxy operatora, API Talosa, SSH i Proxmox dla CI i Ansible, DNS tailnetu [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §7].

```mermaid
flowchart TB
  subgraph EXT[Usługi zewnętrzne]
    GH[GitHub: repo + Actions + Renovate]
    BW[Bitwarden Secrets Manager]
    OCI[Oracle Cloud: stan TF, VPS, Email Delivery]
    CF[Cloudflare DNS]
    LE[Let's Encrypt]
    TSN[Tailscale]
    HZ[Hetzner Storage Box]
  end
  subgraph HOST[carbon: Proxmox VE]
    ZFS[ZFS] --> NFS[serwer NFS]
    ZFS --> MFS[mergerfs] --> NFS
    PWR[hd-idle, TLP, powertop]
    VMS[3 x VM Talos]
  end
  subgraph K8S[Klaster Kubernetes]
    CIL[Cilium + cilium-lb] --> ARGO[Argo CD]
    ESO[External Secrets] --> LH[Longhorn]
    TRF[Traefik] --> AK[Authentik]
    TRF --> CS[CrowdSec]
    OBS[Grafana, Loki, Mimir, Alloy, Promtail]
    TSO[operator Tailscale]
  end
  TF[Terraform] --> VMS
  TF --> CF
  TF --> TSN
  TF --> BW
  TF --> HZ
  TF --> OCI
  TF --> GH
  ANS[Ansible] --> HOST
  VMS --> CIL
  GH -->|git pull| ARGO
  ARGO -->|sync| K8S
  ESO -->|API| BW
  TRF -->|DNS-01| CF
  TRF -->|ACME| LE
  LH -.->|dyski scsi1| VMS
  NFS -->|PV NFS 4.2| K8S
  TSO --> TSN
```

### 1.2 Droga jednego żądania HTTP z internetu do aplikacji

Przykład: `sonarr.nerine.dev` [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §12.1].

1. Klient pyta Cloudflare o `sonarr.nerine.dev`. Rekord wildcard `*.nerine.dev` wskazuje domowe IP (DNS-only, bez proxy), a utrzymuje go `cloudflare-ddns` [plik [`Terraform/cloudflare.tf`](../../../Terraform/cloudflare.tf)]. Klienci w LAN dostają to samo IP i wracają przez hairpin NAT routera [commit [`5765f4f`](https://github.com/ThePhaseless/Interstellar/commit/5765f4f), 2026-12-02].
2. Router Mercusys przekazuje TCP 80/443 na `192.168.1.11` (konfiguracja routera jest tylko opisana w [`AGENTS.md`](../../../AGENTS.md), nie ma jej w kodzie).
3. Na ARP dla `.11` odpowiada węzeł, który trzyma Lease ogłoszenia Ciliuma, czyli węzeł z podem Traefika (`externalTrafficPolicy: Local` zachowuje IP klienta) [plik [`Kubernetes/bootstrap/cilium-lb/pools.yaml`](../../../Kubernetes/bootstrap/cilium-lb/pools.yaml)], [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)].
4. Traefik: entrypoint `web` robi 301 na HTTPS; `websecure` terminuje TLS certyfikatem wildcard z Let's Encrypt, tylko szyfry AEAD i `sniStrict`, nagłówki bezpieczeństwa na całym entrypoincie [plik [`Kubernetes/bootstrap/traefik/tls-options.yaml`](../../../Kubernetes/bootstrap/traefik/tls-options.yaml)].
5. `public-chain`: wtyczka bouncera CrowdSec pyta LAPI o decyzje (tryb `stream`) i wysyła treść żądania do AppSec (WAF) [plik [`Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml`](../../../Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml)].
6. Middleware `authentik`: wtyczka `authentik-challenge`, potem forwardAuth do outpostu `authentik-server` (`/outpost.goauthentik.io/auth/traefik`). Brak sesji oznacza przekierowanie na `auth.nerine.dev` i logowanie kontem Google [plik [`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml)], [plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf)].
7. Traefik łączy się z podem aplikacji. NetworkPolicy, którą egzekwuje Cilium, wpuszcza do przestrzeni `media` tylko Traefika i wymienione pody [plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)].
8. Aplikacja mówi zwykłym HTTP. Konfigurację trzyma na wolumenie Longhorna, media czyta z NFS hosta (`media-pvc`) [plik [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)].
9. Po drodze: Traefik pisze log dostępu, CrowdSec agent czyta go z `/var/log/containers`, Promtail wysyła do Loki, Alloy zbiera metryki Traefika do Mimira, Grafana alarmuje na 5xx i p95 [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9].

Druga droga, ruch gier (`192.168.1.13`, porty 25565-25600 TCP/UDP), omija Traefika, CrowdSec i Authentika; Cilium przekazuje go w trybie DSR do poda gry [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §12.1].

### 1.3 Droga jednej zmiany od commita do klastra

Szczegółowo w [KB [technologie/02](technologie/02-iac-gitops-ci.md) §11]. Skrót:

1. Lokalnie: `mise run lint` (kustomize build + kube-linter, tflint, ansible-lint), przy commicie pre-commit [plik [`.mise.toml`](../../../.mise.toml)], [plik [`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml)].
2. `git push` na `main` (albo PR). GitHub Actions powtarza lint (`kubernetes-lint.yaml`, `ansible-lint.yaml`) i testuje lokalną wtyczkę Traefika [plik [`.github/workflows/kubernetes-lint.yaml`](../../../.github/workflows/kubernetes-lint.yaml)].
3. Kubernetes: Argo CD widzi nowy commit, renderuje `Kubernetes/` przez `kustomize build --enable-helm` i stosuje różnicę (`prune`, `selfHeal`, `PruneLast`, ponowienia bez limitu: `retry: {limit: -1, refresh: true}`). Cilium i samo Argo CD nie wchodzą do tego renderu: zmiany w `Kubernetes/bootstrap/cilium/**` i `Kubernetes/bootstrap/argocd/**` uruchamiają workflow `terraform.yaml`, a stosuje je Terraform (punkt 5) [plik [`.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml)]. Repo nie ustawia webhooka GitHuba ani `timeout.reconciliation`, więc Argo CD odpytuje repo w domyślnym cyklu [wniosek: brak tych kluczy w [`Kubernetes/bootstrap/argocd/`](../../../Kubernetes/bootstrap/argocd)].
4. Sekrety: ExternalSecret → ESO → `bitwarden-sdk-server` → Bitwarden SM → `Secret`. Reloader restartuje Deployment, StatefulSet albo DaemonSet, który montuje zmieniony ConfigMap lub Secret.
5. Infrastruktura: `terraform plan`/`apply` lokalnie po `source scripts/setup-env.sh`, potem `terraform.yaml` w CI robi plan i, na `main`, apply niepustego planu [commit [`111db10`](https://github.com/ThePhaseless/Interstellar/commit/111db10), 2026-08-19], [commit [`ffea00e`](https://github.com/ThePhaseless/Interstellar/commit/ffea00e), 2026-05-23].
6. Host: push w plikach Ansible uruchamia `ansible.yaml`, który przez Tailscale SSH wykonuje wybrany playbook [plik [`.github/workflows/ansible.yaml`](../../../.github/workflows/ansible.yaml)].
7. Zależności: Renovate otwiera PR; non-major scala się automatycznie po 3 dniach (preset autora) [KB [technologie/02](technologie/02-iac-gitops-ci.md) §8], a minor i major Kubernetesa i Ciliuma oraz wtyczka bouncera czekają na człowieka [plik [`renovate.json5`](../../../renovate.json5)].

## 2. Komponenty

Układ każdej sekcji: Rola dziś, Współpraca, Alternatywy, Dlaczego nie, Ograniczenia napotkane, Szczegóły w KB.

### A. Host i maszyny wirtualne

#### 2.1 Proxmox VE (hypervisor na `carbon`)

- **Rola dziś.** Uruchamia trzy VM Talosa (VMID 110-112), VM Home Assistanta (poza Terraformem) i serwer NFS na ZFS. VM zakłada Terraform providerem `bpg/proxmox`: q35, OVMF, CPU `host`, dysk systemowy i dysk Longhorna na `local-zfs`, GPU przez `hostpci` z mapowaniem `gpu` [plik [`Terraform/proxmox.tf`](../../../Terraform/proxmox.tf)]. Sam host konfiguruje Ansible [plik [`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml)]. Instalacja PVE i mapowanie PCI są ręczne [plik [`SETUP.md`](../../../SETUP.md)].
- **Współpraca.** Terraform → API Proxmoxa (token API, port 8006 przez Tailscale dla CI). Ansible → SSH przez Tailscale (`tag:proxmox`). Proxmox → VM Talosa (dyski zvol, przekazanie GPU i drukarki USB). Serwer NFS na hoście → pody w VM (sieć `vmbr0`).
- **Alternatywy.** XCP-ng + Xen Orchestra; VMware ESXi/vSphere; Talos bezpośrednio na sprzęcie (bez hypervisora).
- **Dlaczego nie.**
  - XCP-ng: powód nie jest zapisany. [wniosek] Brak LXC i osobny interfejs (XO); Proxmox ma ZFS i NFS na tym samym hoście [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §3].
  - ESXi: powód nie jest zapisany. [wniosek] Licencje Broadcomu, darmowy ESXi z limitem 8 vCPU na VM, brak darmowej wersji 9.0 [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §3].
  - Bez hypervisora: [wniosek] trzy węzły control-plane wymagałyby trzech maszyn, a NFS, ZFS i Home Assistant i tak potrzebują hosta z pełnym systemem.
- **Ograniczenia napotkane.** Zmiana urządzeń PCIe przesuwa grupy IOMMU i psuje przekazanie GPU; `reboot_after_update` providera `bpg` może zrestartować trzy węzły naraz [plik [`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)]. Surowe USB (`host=`) może ustawić tylko `root@pam`, więc drukarkę przekazuje Ansible. NFS musi startować przed `pve-guests.service`. Jeden host oznacza, że awaria sprzętu wyłącza cały klaster [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §2-§3; [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) część A.

#### 2.2 ZFS (pule `Storage`, `rpool`, `SSDStage`)

- **Rola dziś.** `Storage` (HDD, RAIDZ1 z 5 dysków): media, zdjęcia, pliki osobiste, pobrane. `rpool`: system Proxmoxa i datastore `local-zfs` z dyskami VM. `SSDStage` (NVMe): pobierane torrenty. Ansible stroi `atime=off`, `zfs_txg_timeout=30`, `zfs_arc_max=4 GiB`, `zfs_dirty_data_max=256 MiB`, `compression=zle` i `sync=disabled` na datasetach pobierania, `quota=2T` [plik [`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml)], [plik [`Ansible/vars/proxmox.yaml`](../../../Ansible/vars/proxmox.yaml)]. Pul repo nie tworzy, tylko je stroi.
- **Współpraca.** ZFS → serwer NFS (eksport katalogów) i mergerfs (gałęzie unii). `local-zfs` → zvole VM, na których leżą etcd i repliki Longhorna. ZED + smartd → Discord (alerty dyskowe poza klastrem) [commit [`dc32b4e`](https://github.com/ThePhaseless/Interstellar/commit/dc32b4e), 2026-10-26].
- **Alternatywy.** mdadm + ext4 (używane w 2024); btrfs; SnapRAID + mergerfs albo Unraid.
- **Dlaczego nie.**
  - mdadm + ext4: zastąpione 2024-03-26, commit podaje tylko „Update RAID10 setup script to use ZFS” [commit [`d68bcf6`](https://github.com/ThePhaseless/Interstellar/commit/d68bcf6), 2024-03-26]. Motyw [nieznane]. [wniosek] md nie liczy sum kontrolnych danych [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §1].
  - btrfs: [wniosek] profil RAID5/6 ma w dokumentacji status „unstable” [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §1].
  - SnapRAID/Unraid: [wniosek] parzystość na żądanie pasuje do rzadko zmienianych danych; Unraid to osobny system hosta, wykluczający Proxmoxa [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §1].
- **Ograniczenia napotkane.** Parametry modułu ZFS są globalne: strojenie pod uśpienie HDD spowolniło txg na `rpool` do 6-25 s i wywołało wybory lidera etcd [commit [`34899c2`](https://github.com/ThePhaseless/Interstellar/commit/34899c2), 2026-09-21], [commit [`cca052c`](https://github.com/ThePhaseless/Interstellar/commit/cca052c), 2026-09-22]. `compression=off` wyłącza wykrywanie bloków zerowych [commit [`064f440`](https://github.com/ThePhaseless/Interstellar/commit/064f440), 2026-09-02]. Zmiana `zfs.conf` wymaga `update-initramfs -u` [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §1; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §5.3.

#### 2.3 Serwer NFS na hoście i statyczne PV

- **Rola dziś.** `nfs-kernel-server` na `carbon` eksportuje `/Storage`, `/SSDStorage`, `/SSDStage` i unię `/srv/downloads` (`fsid=72`) tylko dla trzech węzłów Talosa [plik [`Ansible/vars/proxmox.yaml`](../../../Ansible/vars/proxmox.yaml)]. W klastrze są statyczne PV/PVC NFS 4.2: `media-pvc`, `personal-pvc`, `downloads-pool-pvc`, `immich-upload` [plik [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)]. Adres serwera wstawia root [`Kubernetes/kustomization.yaml`](../../../Kubernetes/kustomization.yaml) przez `replacements`.
- **Współpraca.** ZFS i mergerfs → NFS → kubelet w VM Talosa (montowanie po sieci `vmbr0`) → pody aplikacji mediów. Ansible zakłada eksporty i sprawdza montowanie testowe. systemd: NFS startuje przed `pve-guests.service`.
- **Alternatywy.** Dynamiczny `nfs-csi` (używany 4 dni w 2026-02); `democratic-csi` (datasety ZFS przez NFS/iSCSI); `hostPath` (używany w k3s).
- **Dlaczego nie.**
  - `nfs-csi`: zastąpiony statycznymi PV; commit wymienia „Fix Jellyfin media mount (movies/tv/downloads instead of UUID dirs)” [commit [`a338df4`](https://github.com/ThePhaseless/Interstellar/commit/a338df4), 2026-02-20]. [wniosek] Biblioteka mediów potrzebuje stałych, czytelnych ścieżek, a dynamiczny provisioner tworzy katalogi z UUID.
  - `hostPath`: [wniosek] katalog hosta Proxmox nie istnieje wewnątrz VM Talosa; działał tylko, gdy k3s był w LXC na tym samym hoście [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §2].
  - `democratic-csi`: [wniosek] wydania oznaczone jako prerelease; przy kilku stałych udziałach statyczne PV są prostsze [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §2, §4].
- **Ograniczenia napotkane.** Domyślne `hard` w kliencie NFS: po kilkusekundowym przestoju VM montowanie wisi na zawsze, a `talosctl processes` tego nie pokazuje [commit [`034599f`](https://github.com/ThePhaseless/Interstellar/commit/034599f), 2026-09-21]. Usunięcie otwartego pliku przez NFS na unii mergerfs zostawia osierocone `.nfs*` [plik [`AGENTS.md`](../../../AGENTS.md)]. Ansible nie kasuje linii w `/etc/exports`.
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §2; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §5.5.

#### 2.4 mergerfs (pula pobierania NVMe + HDD)

- **Rola dziś.** Unia `/srv/downloads`: najpierw `/SSDStage/Downloads` (NVMe), przy braku miejsca `/Storage/Downloads` (HDD); `category.create=ff`, `moveonenospc=true`, `inodecalc=path-hash` [plik [`Ansible/vars/proxmox.yaml`](../../../Ansible/vars/proxmox.yaml)], [plik [`docs/ssd-download-pool.md`](../../ssd-download-pool.md)].
- **Współpraca.** Ansible instaluje i montuje unię → eksport NFS → `downloads-pool-pvc` → qBittorrent, Sonarr, Radarr (aplikacje).
- **Alternatywy.** Osobny dataset NVMe dla niepełnych plików i przenoszenie przez qBittorrent (wersja z 2026-08-31); pobieranie wprost na HDD (stan sprzed 2026-08-31); L2ARC lub special vdev ZFS.
- **Dlaczego nie.**
  - Pobieranie na HDD: zmierzone 32-37 ms opóźnienia zapisu i spadek pobierania ze 128 MB/s do poniżej 2 MB/s [commit [`b4744b4`](https://github.com/ThePhaseless/Interstellar/commit/b4744b4), 2026-08-31]; po unii `write_cache_overload` 44% → 0% [plik [`docs/ssd-download-pool.md`](../../ssd-download-pool.md)].
  - Osobny dataset z przenoszeniem: zastąpiony dzień później. Powody zapisane: jedna ścieżka NFS obsługuje oba poziomy, a istniejących 2,4 TiB torrentów nie trzeba było przenosić [plik [`docs/ssd-download-pool.md`](../../ssd-download-pool.md)], [commit [`0bdd584`](https://github.com/ThePhaseless/Interstellar/commit/0bdd584), 2026-09-01].
  - L2ARC/special vdev: [wniosek] przyspieszają odczyt i metadane, nie zapis danych [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §3].
- **Ograniczenia napotkane.** Brak rebalancera, pliki nie wracają na NVMe. Zmiana nazwy zmienia `st_ino` i psuje otwarte pliki po NFS. `sendfile()` przy relokacji zapisuje dziury jako zera. Narzut FUSE+NFS ok. 20% [plik [`AGENTS.md`](../../../AGENTS.md)], [plik [`docs/ssd-download-pool.md`](../../ssd-download-pool.md)].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §3; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §5.2.

#### 2.5 hd-idle i strojenie poboru mocy hosta

- **Rola dziś.** Ansible (tag `power`) instaluje i ustawia: `hd-idle -i 600 -c ata` (uśpienie HDD po 10 min), TLP z `DISK_DEVICES=""`, `powertop --auto-tune` jako usługę, ręczne sterowanie wentylatorami przez hwmon, `kvm halt_poll_ns=0`, ASPM w parametrach jądra, odpięcie nieużywanych urządzeń (USB, `nic0`, Wi-Fi/BT) [plik [`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml)]. Do tego `atime=off` i `zfs_txg_timeout=30` z sekcji 2.2.
- **Współpraca.** hd-idle → dyski puli `Storage`; NFS, Jellyfin i qBittorrent budzą dyski, więc część zmian dotyczy aplikacji (artwork Jellyfina na SSD) [commit [`59314da`](https://github.com/ThePhaseless/Interstellar/commit/59314da), 2026-10-12]. smartd potwierdza w logu, czy dyski spały.
- **Alternatywy.** Wewnętrzny zegar uśpienia dysku (`hdparm -S`); uśpienie dysków przez TLP; brak usypiania.
- **Dlaczego nie.**
  - TLP dla dysków: TLP domyślnie dawał `sda` 15-sekundowy autosuspend, co dało ok. 36 tys. cykli start/stop; commit stwierdza, że „hd-idle already owns spindown for the whole pool” [commit [`73d06cc`](https://github.com/ThePhaseless/Interstellar/commit/73d06cc), 2026-10-26].
  - `hdparm -S`: powód nie jest zapisany [nieznane]. [wniosek] hd-idle liczy bezczynność z `/proc/diskstats` po stronie systemu; README projektu podaje, że wiele obudów nie obsługuje ustawiania zegara bezczynności dysku [źródło: https://github.com/adelolmo/hd-idle, dostęp 2026-12-08].
  - Brak usypiania: [wniosek] wtyczka w HA pokazała 147,4 W przed pierwszą fazą oszczędzania i 130,2 W po niej [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §2].
- **Ograniczenia napotkane.** `-c scsi` nigdy nie usypia dysków SATA (pierwsza wersja) [commit [`0eb5f62`](https://github.com/ThePhaseless/Interstellar/commit/0eb5f62), 2026-06-18]. Odpięcie kontrolera ASMedia odcięłoby 2 z 5 dysków puli, a konwertera CH340 koordynator Zigbee. `rfkill` nie przetrwa restartu. udev wymaga `$devpath`, nie `$DEVPATH` [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §1; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §5.1; [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) C.1.

#### 2.6 Talos Linux (system węzłów)

- **Rola dziś.** Trzy VM `talos-1..3`, każda control-plane i worker, VIP API `192.168.1.100`, Talos v1.14.7 i Kubernetes 1.37.3. Obrazy z Image Factory z rozszerzeniami `iscsi-tools`, `qemu-guest-agent`, `util-linux-tools`, `tailscale`, a na węźle GPU `mei`, `xe`, `i915`. Konfigurację generuje provider `siderolabs/talos`; aktualizacje OS idą węzeł po węźle przez moduł `talos-node` z bramką zdrowia Longhorna [plik [`Terraform/talos.tf`](../../../Terraform/talos.tf)], [plik [`Terraform/variables.tf`](../../../Terraform/variables.tf)], [plik [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf)].
- **Współpraca.** Terraform → API Talosa (port 50000 przez Tailscale). Talos → kubelet, etcd, KubePrism (`localhost:7445`, z którego korzysta Cilium). Rozszerzenie `tailscale` wpina węzły do tailnetu. Talos nie generuje CNI ani kube-proxy, to robi Cilium z Argo CD.
- **Alternatywy.** k3s (używany 2025-08 → 2026-02 w LXC); Ubuntu + kubeadm; Flatcar; RKE2.
- **Dlaczego nie.**
  - k3s w LXC: jedyny zapisany motyw to plan migracji: stan „K3s running on Proxmox LXC containers; Manual configuration and deployments”, cel „TalosOS on Proxmox VMs (immutable, API-driven Kubernetes OS)” [commit [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666), 2025-12-17]. [wniosek] Uprzywilejowany LXC z wyłączonym AppArmorem słabo izolował od hosta [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §4].
  - kubeadm, Flatcar, RKE2: porównania w repo brak. [wniosek] System pod spodem trzeba utrzymywać samemu, Flatcar to tylko OS bez Kubernetesa, RKE2 ma wyższe minimum RAM [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §4].
- **Ograniczenia napotkane.** `shutdownGracePeriodByPodPriority` bez wyzerowania dwóch pól położył kubelet na wszystkich węzłach. `runtime.OOMController` zabija całe cgroupy BestEffort. etcd w `EPHEMERAL`. Terraform nie zmieni `cluster.network.*` bez `talosctl upgrade-k8s`. Uszkodzone snapshoty containerd dawały `exec format error` [plik [`AGENTS.md`](../../../AGENTS.md)], [plik [`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)].
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §4; [historia/04](historia/04-przebudowa-gitops.md); [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §5.6-§5.9.

#### 2.7 Kubernetes (orkiestracja)

- **Rola dziś.** Uruchamia wszystkie aplikacje i komponenty platformy z sekcji B. Trzy węzły, każdy control-plane i worker [plik [`Terraform/talos.tf`](../../../Terraform/talos.tf)]. Większość podów nie ma requestów ani limitów (BestEffort) [plik [`.kube-linter.yaml`](../../../.kube-linter.yaml)].
- **Współpraca.** API Kubernetesa jest punktem styku dla Argo CD (stosuje manifesty), ESO (tworzy `Secret`), Ciliuma (CRD, Lease ogłoszeń L2), Longhorna (CSI), operatora Tailscale (API-proxy) i providera `restful` (bramka Longhorna).
- **Alternatywy.** docker-compose (używany 2024-01 → 2025-09, a na VPS do 2026-08-20); Docker Swarm; HashiCorp Nomad.
- **Dlaczego nie.**
  - compose: motyw przejścia nie jest zapisany [nieznane]. Commit „prepare for kubernetes” zmienia tylko devcontainer [commit [`a9ff5be`](https://github.com/ThePhaseless/Interstellar/commit/a9ff5be), 2025-07-27]. [wniosek] Jeden host, brak rozmieszczania podów i samonaprawiania na poziomie klastra.
  - Swarm, Nomad: [wniosek] mały ekosystem (Swarm), licencja BSL i brak operatorów/CSI znanych z k8s (Nomad) [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §5].
- **Ograniczenia napotkane.** Pody BestEffort giną pierwsze przy presji pamięci; LimitRange wycofano tego samego dnia [commit [`787476f`](https://github.com/ThePhaseless/Interstellar/commit/787476f), 2026-08-19]. Drenaż przed restartem obowiązkowy (montowania RWX Longhorna) [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §5.

### B. Klaster: komponenty z `Kubernetes/bootstrap/`

Lista komponentów: [`Kubernetes/bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml). Charty Helm renderuje Kustomize (`helmCharts:`), nie `helm install` (sekcja 2.35).

#### 2.8 Cilium (CNI, zastąpienie kube-proxy, NetworkPolicy, Hubble)

- **Rola dziś.** Chart 1.20.5. Sieć podów z routingiem natywnym na `ens18` (pody `10.244.0.0/16`, `tailscale0` pominięty), zastąpienie kube-proxy przez KubePrism, egzekwowanie NetworkPolicy według tożsamości, `loadBalancer.mode: dsr` z `dsrDispatch: opt`, `socketLB.hostNamespaceOnly: true`, Hubble (relay, metryki `drop`/`flow`, eksport do pliku) [plik [`Kubernetes/bootstrap/cilium/kustomization.yaml`](../../../Kubernetes/bootstrap/cilium/kustomization.yaml)]. Instaluje go i aktualizuje Terraform (`kustomization_resource` z providera kbst/kustomization), a DaemonSet `cilium` ma `prevent_destroy` [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]. Wcześniej obiekty Cilium należały do Argo CD i, poza Jobem certyfikatów Hubble, miały `Prune=false,Delete=false` [commit [`f2c33d8`](https://github.com/ThePhaseless/Interstellar/commit/f2c33d8), 2026-12-01].
- **Współpraca.** Talos (KubePrism) → Cilium; Cilium → API Kubernetesa (CRD, Lease); Terraform renderuje Cilium z repo i stosuje zmiany przy `apply`, Argo CD go nie renderuje; Alloy zbiera metryki Hubble z Service `hubble-metrics`, Promtail wysyła eksport przepływów do Loki; operator Tailscale wymusza `hostNamespaceOnly` [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Alternatywy.** Flannel + kube-network-policies + kube-proxy (stan 2026-02-01 → 2026-12-01); Calico.
- **Dlaczego nie.**
  - Flannel i reszta: PR z migracją opisuje zmianę tabelą „Before/After”: Flannel VXLAN, kube-proxy iptables, kube-network-policies z zalewem logów `--v=2`, SNAT dla `externalTrafficPolicy: Cluster` z utratą IP klienta, brak widoczności ruchu [PR #791](https://github.com/ThePhaseless/Interstellar/pull/791). Kontroler polityk logował dwie linie na pakiet, ok. 8,4 GiB dziennie [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §10]. Dlaczego akurat wtedy: [nieznane]; [wniosek] tego samego dnia weszły serwery gier, którym DSR daje prawdziwe IP gracza po UDP.
  - Calico: porównania w repo brak. [wniosek] Atutem Calico jest routing BGP do routera, a repo BGP na routerze nie konfiguruje [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §10.3].
- **Ograniczenia napotkane.** Nowy klaster nie ma sieci, dopóki Terraform nie zainstaluje Ciliuma, dlatego robi to zaraz po `talos_cluster`. Podbicie chartu idzie przez workflow Terraform, czyli w modelu push, nie przez Argo CD. `cilium-operator` nie toleruje węzłów w stanie cordon. `ipBlock` nie pasuje do podów. Payload UDP przy DSR najwyżej 1464 bajty. Ręczną zmianę `cilium-config` Terraform cofa dopiero przy następnym `apply`, który zmienia ten ConfigMap, a agenci czytają go tylko przy starcie, więc po każdej zmianie trzeba zrestartować DaemonSet [plik [`AGENTS.md`](../../../AGENTS.md)], [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §10; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.5.

#### 2.9 Cilium LB-IPAM i ogłoszenia L2 (`cilium-lb`)

- **Rola dziś.** Pule `cluster-pool` (`.11-.12`, `.14-.20`) i `games-pool` (`192.168.1.13`, tylko `pelican-servers`); `CiliumL2AnnouncementPolicy` ogłasza adresy przez ARP tylko na `^ens18$`. Pule mają sync-wave -1 i `Prune=false,Delete=false` [plik [`Kubernetes/bootstrap/cilium-lb/pools.yaml`](../../../Kubernetes/bootstrap/cilium-lb/pools.yaml)], [plik [`Kubernetes/bootstrap/cilium-lb/l2-announcement-policy.yaml`](../../../Kubernetes/bootstrap/cilium-lb/l2-announcement-policy.yaml)], [plik [`Kubernetes/bootstrap/cilium-lb/kustomization.yaml`](../../../Kubernetes/bootstrap/cilium-lb/kustomization.yaml)].
- **Współpraca.** Service `LoadBalancer` (Traefik `.11`, AdGuard `.12`, gry `.13`) → LB-IPAM nadaje adres → agent Ciliuma trzyma Lease `cilium-l2announce-<ns>.<svc>` i odpowiada na ARP → router przekazuje porty na te adresy.
- **Alternatywy.** MetalLB L2 (używany 2026-02-01 → 2026-12-01); kube-vip.
- **Dlaczego nie.**
  - MetalLB: zastąpiony w dwóch fazach tego samego dnia, po testach na żywym klastrze [PR #796](https://github.com/ThePhaseless/Interstellar/pull/796), [PR #797](https://github.com/ThePhaseless/Interstellar/pull/797). Motyw nie jest zapisany wprost. [wniosek] Po przejściu na Cilium osobny komponent do adresów był zbędny, a DSR działa w tym samym datapathie [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §6].
  - kube-vip: [wniosek] jego atut, VIP dla API, daje tu Talos (natywny VIP zastąpił `kube-api-lb`) [commit [`066701e`](https://github.com/ThePhaseless/Interstellar/commit/066701e), 2026-02-18].
- **Ograniczenia napotkane.** Ogłoszenia L2 w Cilium są w becie i obciążają API server (podniesiony limit QPS klienta). L2 nie pomija Service z obcą `loadBalancerClass`: ogłosił w LAN adres z tailnetu, stąd etykieta `lb.interstellar/l2-announce: "false"` [commit [`7dd176d`](https://github.com/ThePhaseless/Interstellar/commit/7dd176d), 2026-12-01]. Zawężenie puli zdejmuje adresy z działających Service. Dokumentacja Ciliuma nazywa `externalTrafficPolicy: Local` niezgodnym z L2, a repo na nim polega i każe to sprawdzać przy każdej aktualizacji [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §6.

#### 2.10 MetalLB (pozostałość, nie jest wdrożony)

- **Rola dziś.** Żadna. Usunięty z repo [commit [`6781fa7`](https://github.com/ThePhaseless/Interstellar/commit/6781fa7), 2026-12-01]; nie ma go w [`Kubernetes/bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml). Katalog `Kubernetes/bootstrap/metallb/` istnieje tylko w lokalnej kopii roboczej i zawiera pobrany chart `metallb-0.16.2` w `charts/`, który `.gitignore` wyklucza; w gicie nie ma żadnego pliku z tej ścieżki [wniosek: `git ls-files Kubernetes/bootstrap/metallb` jest pusty, [`.gitignore`](../../../.gitignore) ma `charts/`]. Ten katalog można skasować lokalnie.
- **Współpraca.** Do 2026-12-01: pula `192.168.1.11-20` w trybie L2, adres `.11` dla Traefika; od 2026-02-25 z `ignoreExcludeLB`, bo wszystkie węzły są control-plane [commit [`9b810a8`](https://github.com/ThePhaseless/Interstellar/commit/9b810a8), 2026-02-25].
- **Alternatywy / Dlaczego nie.** Następca to Cilium LB-IPAM (sekcja 2.9).
- **Ograniczenia napotkane.** W trybie L2 cały ruch adresu obsługuje jeden węzeł [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §6]. Usuwanie wymagało wstrzymania auto-sync i kontrolera MetalLB na 0, żeby nie wyczyścił statusu Service [PR #797](https://github.com/ThePhaseless/Interstellar/pull/797).
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §6.

#### 2.11 CoreDNS i `coredns-override`

- **Rola dziś.** CoreDNS dostarcza Talos. Katalog `coredns-override` generuje ConfigMapę `kube-system/coredns` ze standardowym Corefile tylko po to, żeby Argo CD nie usunął żywej ConfigMapy [plik [`Kubernetes/bootstrap/coredns-override/kustomization.yaml`](../../../Kubernetes/bootstrap/coredns-override/kustomization.yaml)], [commit [`7876eb3`](https://github.com/ThePhaseless/Interstellar/commit/7876eb3), 2026-05-14]. Pody rozwiązują `*.nerine.dev` publicznie przez resolvery węzłów (1.1.1.1, 8.8.8.8), nie przez AdGuard [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Współpraca.** Wszystkie pody → CoreDNS → upstream węzła. Jellyfin omija hairpin NAT przez `hostAliases` na `192.168.1.11` [plik [`Kubernetes/apps/jellyfin/deployment.yaml`](../../../Kubernetes/apps/jellyfin/deployment.yaml)].
- **Alternatywy.** Wpis `hosts` w Corefile (używany 2026-02-24 → 2026-05-14); `hostAliases` w pojedynczym podzie (dziś); kierowanie podów na AdGuard.
- **Dlaczego nie.**
  - Wpis `hosts` w CoreDNS: usunięty na rzecz `hostAliases` [commit [`e42d919`](https://github.com/ThePhaseless/Interstellar/commit/e42d919), 2026-05-14]. Zapisana reguła: dla jednego workloadu `hostAliases`, bo omija hairpin tylko tam, gdzie trzeba, i nie rusza DNS całego klastra [plik [`AGENTS.md`](../../../AGENTS.md)].
  - AdGuard dla podów: [wniosek] DNS klastra zależałby od aplikacji w tym samym klastrze; przy awarii AdGuarda padłyby też rozwiązania nazw w podach.
- **Ograniczenia napotkane.** OIDC z podów zależy od hairpin NAT routera, który może zawieść, choć przeglądarki działają [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §5.3.

#### 2.12 Argo CD (app-of-apps)

- **Rola dziś.** Chart 10.20.4. Instaluje go Terraform razem z `app-of-apps`, renderując [`Kubernetes/bootstrap/argocd`](../../../Kubernetes/bootstrap/argocd) przez provider kbst/kustomization 0.9.8 z Helm 3; przestrzeń `argocd`, trzy CRD Argo CD i `app-of-apps` mają `prevent_destroy` [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]. Jedna aplikacja `app-of-apps` śledzi `Kubernetes` na `main`, z `automated: {prune: true, selfHeal: true}`, `PruneLast=true`, ponowieniami bez limitu (`retry: {limit: -1, refresh: true}`: odstęp od 5 s rośnie dwukrotnie do najwyżej 3 minut, a każda próba bierze najnowszy commit) i finalizerem `resources-finalizer.argocd.argoproj.io` [plik [`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)]. Kustomize z `--enable-helm`, logowanie tylko przez OIDC Authentika [plik [`Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml)]. Wcześniej `app-of-apps` miał 5 ponowień, a `argocd-cm` własną regułę zdrowia w Lua dla `app-of-apps` [plik [`argocd-cm.yaml`](https://github.com/ThePhaseless/Interstellar/blob/68a0bf51/Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml) w `68a0bf51`].
- **Współpraca.** Terraform → Argo CD (instalacja i podbicia chartu); Argo CD → GitHub (pull repo); → API Kubernetesa (stosuje resztę `Kubernetes/`, bez siebie i bez Ciliuma); ← Authentik (OIDC); ← ESO (sekret klienta OIDC) [plik [`Kubernetes/bootstrap/argocd-ui/externalsecret.yaml`](../../../Kubernetes/bootstrap/argocd-ui/externalsecret.yaml)]; ← Traefik (`IngressRoute` do panelu) [plik [`Kubernetes/bootstrap/argocd-ui/ingress.yaml`](../../../Kubernetes/bootstrap/argocd-ui/ingress.yaml)]. Trasa panelu i sekret OIDC leżą w osobnym katalogu `bootstrap/argocd-ui/`, który stosuje Argo CD, bo potrzebują CRD Traefika i ESO [plik [`Kubernetes/bootstrap/argocd-ui/kustomization.yaml`](../../../Kubernetes/bootstrap/argocd-ui/kustomization.yaml)].
- **Alternatywy.** Flux CD; push z CI (`kubectl apply`, używany w k3s 2025-09 → 2025-12).
- **Dlaczego nie.**
  - Push z CI: plan migracji opisuje przejściowy workflow `kubectl apply`, który „will eventually be automated by ArgoCD on Git push”, a celem jest „GitOps with ArgoCD” [commit [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666), 2025-12-17]. [wniosek] CI nie musi trzymać kubeconfigu, a dryf wykrywa się ciągle.
  - Flux: powód nie jest zapisany [nieznane]. [wniosek] Argo CD ma interfejs WWW z SSO; Flux nie ma wbudowanego GUI, a jego główny sponsor Weaveworks zamknął się w 2024 [KB [technologie/02](technologie/02-iac-gitops-ci.md) §6].
- **Ograniczenia napotkane.** Nie może być pierwszy w pustym klastrze, bo potrzebuje sieci podów, więc Terraform stosuje go w tym samym kroku co Cilium, po `talos_cluster`, a pody Argo CD stają się gotowe dopiero, gdy działa Cilium (`wait = true` wstrzymuje `apply` do tej chwili) [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]. Podbicia Argo CD i Ciliuma idą przez workflow Terraform (push), a nie przez sync Argo CD (pull), więc te dwa komponenty odstępują od GitOps [plik [`AGENTS.md`](../../../AGENTS.md), Workflow]. kbst/kustomization 0.9.8 renderuje tylko z Helm 3 (wywołuje `helm version -c`, którego Helm 4 nie ma), więc mise, CI i Renovate trzymają Helm 3 [plik [`.mise.toml`](../../../.mise.toml)], [plik [`renovate.json5`](../../../renovate.json5)]. Ponowienia bez limitu znaczą, że zepsuty commit wraca co 3 minuty, aż trafi poprawka. `prune: true` przy usunięciu pliku usuwa zasób, a przebudowa app-of-apps kiedyś skończyła się utratą danych [commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `AGENTS.md`, „Critical incident history”]. Od PR porządków z 2026-12-11 ten wpis brzmi „Never rename or restructure ArgoCD's app-of-apps or its child Applications” i opisuje tylko mechanizm: ArgoCD traktuje wynik jako nową aplikację i usuwa starą razem z PVC i Secretami [plik [`AGENTS.md`](../../../AGENTS.md)]. [wniosek] Finalizer na `app-of-apps` oznacza, że usunięcie tej jednej aplikacji usuwa kaskadowo wszystko poza obiektami z `Delete=false`. Duże CRD wymagają server-side apply [commit [`65b252c`](https://github.com/ThePhaseless/Interstellar/commit/65b252c), 2026-02-26].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §6, §11; [historia/04](historia/04-przebudowa-gitops.md) §9B.

#### 2.13 External Secrets Operator (z `bitwarden-sdk-server`)

- **Rola dziś.** Chart 2.15.0, 2 repliki, z podchartem `bitwarden-sdk-server` (HTTPS na porcie 9998). Dwa `ClusterSecretStore`: `bitwarden-store` (sekrety wpisywane ręcznie) i `bitwarden-store-generated` (tworzone przez Terraform) [plik [`Kubernetes/bootstrap/external-secrets/kustomization.yaml`](../../../Kubernetes/bootstrap/external-secrets/kustomization.yaml)], [plik [`Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml)].
- **Współpraca.** `ExternalSecret` w przestrzeniach aplikacji → ESO → `bitwarden-sdk-server` → API Bitwarden SM → `Secret` → Reloader restartuje konsumenta. Secret z tokenem dostępu zakłada Terraform providerem `kubernetes`, a wartość czyta z sekretu ręcznego `bitwarden-access-token-kubernetes`; tak samo zakłada Secret `bitwarden-tls-certs` z certyfikatem `bitwarden-sdk-server` [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]. Od PR porządków z 2026-12-11 `SETUP.md` każe wydać ten token osobnemu kontu maszynowemu z dostępem tylko do odczytu obu projektów i nigdy nie używać tu `BWS_ACCESS_TOKEN`; nic w klastrze nie zapisuje do Bitwardena. Wcześniej `SETUP.md` dopuszczał token równy `BWS_ACCESS_TOKEN` [plik [`SETUP.md`](../../../SETUP.md)], [commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `SETUP.md`].
- **Alternatywy.** Operator Bitwardena dla Kubernetesa (`sm-operator`); ręczne `kind: Secret` (stan w k3s); SOPS lub Sealed Secrets (inne źródło sekretów, sekcja 2.41).
- **Dlaczego nie.**
  - `sm-operator`: porównania w repo brak [nieznane]. [wniosek] ESO jest niezależny od dostawcy, a status operatora Bitwardena nie jest jasno opisany: strona pomocy instaluje go z `helm ... --devel` [źródło: https://bitwarden.com/help/secrets-manager-kubernetes-operator/, dostęp 2026-12-08], [źródło: https://github.com/bitwarden/sm-kubernetes, dostęp 2026-12-08].
  - Ręczne Secrety: w k3s manifesty miały placeholdery stosowane ręcznie [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §8]. [wniosek] Wartości nie są w repo ani w kodzie, więc nie da się ich odtworzyć z gita.
- **Ograniczenia napotkane.** `bitwarden-sdk-server` serwuje tylko HTTPS, a ESO potrzebuje jego certyfikatu, zanim cokolwiek pobierze z Bitwardena, więc certyfikat nie może przyjść przez ESO. Terraform (`hashicorp/tls`) wystawia CA (10 lat) i certyfikat serwera (3 lata) i zapisuje Secret `external-secrets/bitwarden-tls-certs`, zanim powstanie Argo CD. `apply` w ostatnim roku ważności certyfikatu odnawia go z tymi samymi kluczami, a Reloader restartuje serwer. Oba klucze prywatne leżą w stanie Terraformu w OCI [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]. Wcześniej certyfikaty robił skrypt powłoki uruchamiany ręcznie w kroku D (CA i certyfikat na 10 lat) [plik [`SETUP.md`](https://github.com/ThePhaseless/Interstellar/blob/68a0bf51/SETUP.md) w `68a0bf51`]. Certyfikat, który 2026-12-14 działał w klastrze (ważny rok, do 2027-06-22, CA `bitwarden-sdk-ca`), nie pochodzi z żadnej wersji tego skryptu w repo; Terraform zastępuje go przy migracji [pomiar 2026-12-14, `kubectl get secret`, nie w repo]. CRD ESO instaluje chart (`installCRDs: true`) z `argocd.argoproj.io/sync-options: ServerSideApply=true,Prune=false,Delete=false`: dwa z nich przekraczają limit adnotacji client-side apply, a usunięcie CRD kasuje jego obiekty i wszystkie Secrety utworzone przez ESO [plik [`Kubernetes/bootstrap/external-secrets/kustomization.yaml`](../../../Kubernetes/bootstrap/external-secrets/kustomization.yaml)]. Wcześniej było `installCRDs: false`, bo reapply CRD przez Helm przekraczał limit adnotacji [commit [`3c5ef40`](https://github.com/ThePhaseless/Interstellar/commit/3c5ef40), 2026-02-26]. Brak klucza w Bitwardenie daje `SecretSyncedError`. Odświeżenia o pełnej godzinie podejrzewano o OOM poda CNI na węźle GPU; źródła się tu różnią [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §8].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §8.

#### 2.14 Longhorn (wolumeny aplikacji)

- **Rola dziś.** Chart 1.13.0. Klasy `longhorn` (3 repliki), `longhorn-rwx` (2 repliki, share-manager NFS), `longhorn-cache` (1 replika, `dataLocality: best-effort`); PVC w repo używają tylko `longhorn` (albo `""` dla statycznych PV), `longhorn-rwx` i `longhorn-cache` nie ma dziś żaden PVC [commit [`fb226ed`](https://github.com/ThePhaseless/Interstellar/commit/fb226ed), 2026-08-19], [commit [`e690d6b`](https://github.com/ThePhaseless/Interstellar/commit/e690d6b), 2026-09-24]; dane w `/var/mnt/longhorn` na dysku `scsi1` każdej VM [plik [`Kubernetes/bootstrap/longhorn/storageclass.yaml`](../../../Kubernetes/bootstrap/longhorn/storageclass.yaml)], [plik [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../Kubernetes/bootstrap/longhorn/kustomization.yaml)].
- **Współpraca.** Talos (rozszerzenia iSCSI, dysk danych) → Longhorn CSI → PVC Authentika, obserwowalności i aplikacji. Terraform odpytuje API Longhorna przed aktualizacją węzła: od PR porządków z 2026-12-11 akcją `action "restful_action" "longhorn_healthy"`, którą `talos_machine.this` wyzwala zdarzeniem `before_update`, a wcześniej zasobem `restful_operation.longhorn_healthy` [plik [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf)]. Alloy zbiera metryki z portu 9500. Joby Borga montują PVC do kopii.
- **Alternatywy.** Rook-Ceph; OpenEBS; `local-path-provisioner` (k3s); `democratic-csi` na ZFS hosta.
- **Dlaczego nie.**
  - Wybór Longhorna nie jest zapisany [nieznane]. [wniosek] `local-path` wiąże wolumen z węzłem, a trzy VM wymagały wolumenów, które przeżyją przeniesienie poda [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §4].
  - Rook-Ceph: [wniosek] wymaga surowych urządzeń i jest cięższy; ma sens przy kilku hostach [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §4].
  - Natywne kopie Longhorna (zamiast Borga): odrzucone, bo „Longhorn native snapshots … store full volume data per backup”, a Borg deduplikuje i kompresuje [commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), 2026-06-03].
- **Ograniczenia napotkane.** Repliki na trzech VM jednego hosta nie chronią przed awarią dysku ani hosta. `emergency_ro`, niezmienne `nodeAffinity` PV, RWX wydłużający zamykanie węzła, planowanie replik liczone z rozmiaru PVC (nadprzydział 100 → 200%) [commit [`c07b2c4`](https://github.com/ThePhaseless/Interstellar/commit/c07b2c4), 2026-12-02], polityka sieciowa z charta blokująca metryki [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01], PDB blokujące `kubectl drain` [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §4; [historia/04](historia/04-przebudowa-gitops.md) §9A, §9E.

#### 2.15 Traefik (reverse proxy, ingress)

- **Rola dziś.** Chart 43.0.0, jedyne wejście HTTP(S): Service `LoadBalancer` na `192.168.1.11` z `externalTrafficPolicy: Local`, certyfikat wildcard z Let's Encrypt (DNS-01 w Cloudflare), TLSOption tylko AEAD z `sniStrict`, trasy wyłącznie jako CRD `IngressRoute`, łańcuchy `public-chain`/`streaming-chain` i `authentik`, wtyczki: bouncer CrowdSec i lokalna `authentik-challenge` [plik [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml)], [plik [`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml)].
- **Współpraca.** Cilium LB-IPAM → adres `.11`; Traefik → Cloudflare API (DNS-01) i Let's Encrypt (ACME); → CrowdSec LAPI i AppSec (wtyczka); → outpost Authentika (forwardAuth); → pody aplikacji (przez Service). Logi dostępu (JSON z User-Agent) czytają CrowdSec i Promtail; ESO dostarcza token Cloudflare i klucz bouncera. Kopia konfiguracji przez Borga [plik [`Kubernetes/bootstrap/traefik/backup-cronjob.yaml`](../../../Kubernetes/bootstrap/traefik/backup-cronjob.yaml)].
- **Alternatywy.** ingress-nginx; Caddy; HAProxy Kubernetes Ingress; Gateway API (inne API, Traefik je obsługuje).
- **Dlaczego nie.**
  - Pierwotny wybór Traefika (2024 lub wcześniej) nie jest zapisany [nieznane]. [wniosek] W compose działało wykrywanie kontenerów po etykietach, w k3s Traefik był domyślnym ingressem, więc przejście do Kubernetesa nie zmieniło narzędzia [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §2].
  - ingress-nginx: [wniosek] wycofany przez Kubernetes (ogłoszenie 2025-11-11, repo zarchiwizowane) [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §2].
  - Caddy: [wniosek] kontroler ingress oznaczony jako WIP, ostatnie wydanie z 2023 roku [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §2].
  - HAProxy: używany tu tylko jako forwarder TCP na VPS (2025-03 → 2026-08-20), wyłączony razem z VPS [PR #567](https://github.com/ThePhaseless/Interstellar/pull/567).
- **Ograniczenia napotkane.** HTTP/3 wyłączone: upload przez QUIC 69-76 Mbit/s wobec 181 Mbit/s po HTTP/2 i ok. 15 razy więcej CPU na bajt [commit [`6deeeaf`](https://github.com/ThePhaseless/Interstellar/commit/6deeeaf), 2026-10-06]. Wtyczka, która się nie załaduje, wyłącza wszystkie wtyczki i prawie każdy host daje 404, stąd test w CI [commit [`60ede01`](https://github.com/ThePhaseless/Interstellar/commit/60ede01), 2026-12-06]. `readTimeout: 1200s` dla Pelicana dotyczy całego entrypointu. Wbudowany ACME nie obsługuje kilku instancji Traefika z Let's Encrypt [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §2].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §2-§3, §12; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §3.4.

#### 2.16 Authentik (tożsamość, SSO, forward-auth)

- **Rola dziś.** Chart 2026.8.7 z Postgresem na Longhornie. Logowanie tylko przez Google (źródło OAuth, bez formularza hasła). Forward-auth (`private-proxy` w trybie `forward_domain` i osobne `forward_single`) dla aplikacji bez własnego logowania; natywne OIDC dla Grafany, Argo CD, Jellyfina, Immicha i panelu Pelican. Grupy i polityki decydują o dostępie i kafelkach w bibliotece. Całą konfigurację trzyma Terraform [plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf)], [plik [`Kubernetes/bootstrap/authentik/kustomization.yaml`](../../../Kubernetes/bootstrap/authentik/kustomization.yaml)].
- **Współpraca.** Traefik → outpost (forwardAuth); aplikacje → Authentik (OIDC, także z podów przez hairpin NAT lub `hostAliases`); Authentik → Google (logowanie), Postfix (e-mail); Terraform `apps` → API Authentika (provider `goauthentik/authentik`); CrowdSec czyta logi `authentik-server`; ESO dostarcza sekrety. Apeks `nerine.dev` przekierowuje do biblioteki aplikacji [plik [`Kubernetes/bootstrap/authentik/ingress.yaml`](../../../Kubernetes/bootstrap/authentik/ingress.yaml)].
- **Alternatywy.** Authelia (używana 2024-01 → 2025-02); oauth2-proxy z Google (używany 2026-02-01 → 2026-02-20); Keycloak; Pocket ID.
- **Dlaczego nie.**
  - Authelia: zastąpiona commitem „refactor and migrate to authentik” bez opisu [commit [`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd), 2025-02-12]. Motyw [nieznane]. [wniosek] README z tego commita instruuje założenie outpostu LDAP dla Jellyfina [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §8.2].
  - oauth2-proxy: zastąpiony po 19 dniach, powód nie jest zapisany [nieznane]. Tego samego dnia doszły providery OIDC dla Grafany i Immicha oraz polityka VIP [commit [`bee6057`](https://github.com/ThePhaseless/Interstellar/commit/bee6057), 2026-02-20].
  - Keycloak, Pocket ID: [wniosek] Pocket ID daje tylko OIDC z passkeyami, bez forward-auth; Authentik łączy forward-auth, OIDC, grupy i provider Terraform w jednym serwerze [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §8.4].
- **Ograniczenia napotkane.** Dwa providery `forward_domain` z tym samym `external_host` sprawiły, że każda usługa wpuszczała dowolne konto Google [commit [`c3bd45f`](https://github.com/ThePhaseless/Interstellar/commit/c3bd45f), 2026-08-13]. Trasa outpostu była poza bouncerem do 2026-12-06 [commit [`9c121d6`](https://github.com/ThePhaseless/Interstellar/commit/9c121d6), 2026-12-06]. Authentik 2026.8 tworzył providerowi OIDC pustą listę `grant_types` [PR #801](https://github.com/ThePhaseless/Interstellar/pull/801). Liveness probe zabijał zdrowy serwer [commit [`e0f1e41`](https://github.com/ThePhaseless/Interstellar/commit/e0f1e41), 2026-09-21].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §8; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.1-§4.2.

#### 2.17 CrowdSec (wykrywanie, bany, WAF)

- **Rola dziś.** Chart 0.24.3. Agent (DaemonSet) czyta logi Traefika, Jellyfina i `authentik-server` z `/var/log/containers` (`poll_without_inotify: true`), LAPI podejmuje decyzje, AppSec sprawdza treść żądań, bany rosną z każdą decyzją (`duration_expr`), whitelist domowego IP przez `LookupHost("nerine.dev")`. CronJob co tydzień odświeża hub; sekrety LAPI z ExternalSecret; osobny panel banów [plik [`Kubernetes/bootstrap/crowdsec/values.yaml`](../../../Kubernetes/bootstrap/crowdsec/values.yaml)], [plik [`Kubernetes/bootstrap/crowdsec/kustomization.yaml`](../../../Kubernetes/bootstrap/crowdsec/kustomization.yaml)], [plik [`Kubernetes/bootstrap/crowdsec/hub-refresh-cronjob.yaml`](../../../Kubernetes/bootstrap/crowdsec/hub-refresh-cronjob.yaml)].
- **Współpraca.** Logi podów (kubelet) → agent → LAPI ← wtyczka bouncera w Traefiku (decyzje w trybie `stream`, AppSec). LAPI ↔ Central API CrowdSec (blocklisty). Alloy zbiera metryki `cs_*`. ESO dostarcza `crowdsec-lapi-secrets` i klucz `BOUNCER_KEY_traefik`.
- **Alternatywy.** fail2ban; Cloudflare WAF; rate limiting w samym Traefiku.
- **Dlaczego nie.**
  - Cloudflare WAF: wymaga rekordów proxied, a repo zapisuje, że rekordy są DNS-only, bo „the Cloudflare proxy would replace the client IP that CrowdSec … match[es] on” [commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), 2026-08-21].
  - Rate limit w Traefiku: dodany i usunięty tego samego dnia; komentarz w pliku mówi „Rate limiting comes from the CrowdSec bouncer” [commit [`0429288`](https://github.com/ThePhaseless/Interstellar/commit/0429288), 2026-03-10], [plik [`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml)].
  - fail2ban: porównania w repo brak; CrowdSec jest od 2024-07 [nieznane]. [wniosek] fail2ban działa per host na firewallu, bez wspólnej reputacji, a tu ruch kończy się w podzie Traefika [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §9].
  - Stary bouncer ForwardAuth zamiast wtyczki: dokument migracji podaje „unmaintained” i oszczędność ok. 200 MB [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §9].
- **Ograniczenia napotkane.** Do 2026-07-24 działał „blind” (`DISABLE_AGENT=true` pomijało kolekcje) [commit [`b0099ce`](https://github.com/ThePhaseless/Interstellar/commit/b0099ce), 2026-07-24]. Chart losuje sekret przy każdym renderze i nie ustawia `namespace`. Ban domowego IP przez hairpin NAT [commit [`efac355`](https://github.com/ThePhaseless/Interstellar/commit/efac355), 2026-10-05]. OOM AppSec dawał 403 wszystkim [PR #682](https://github.com/ThePhaseless/Interstellar/pull/682). Ogon logów stał 3,5 dnia przez inotify [commit [`f2d78ea`](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea), 2026-12-06].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §9; [historia/04](historia/04-przebudowa-gitops.md) §9C; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §3.5.

#### 2.18 Operator Tailscale

- **Rola dziś.** Chart 1.106.3 w przestrzeni `tailscale`: API-proxy do Kubernetesa (`apiServerProxyConfig.mode: "true"`, nazwa `talos-operator`) i proxy dla Service z `loadBalancerClass: tailscale` (dziś tylko `adguard-tailscale`, DNS tailnetu), domyślny tag `tag:service` [plik [`Kubernetes/bootstrap/tailscale-operator/kustomization.yaml`](../../../Kubernetes/bootstrap/tailscale-operator/kustomization.yaml)]. Klient OAuth i ACL zakłada Terraform [plik [`Terraform/tailscale.tf`](../../../Terraform/tailscale.tf)].
- **Współpraca.** Operator → API Tailscale (OAuth z ESO) i API Kubernetesa. Właściciel tailnetu → `kubectl` przez API-proxy, który podszywa się pod jego tożsamość (grant `tailscale.com/cap/kubernetes`) [plik [`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)]. Proxy operatora → ClusterIP przez iptables, stąd `socketLB.hostNamespaceOnly` w Ciliumie.
- **Alternatywy.** Bezpośredni dostęp do API servera węzła przez rozszerzenie `tailscale` w Talosie (dziś tylko awaryjnie); Traefik wystawiony w tailnecie przez operator (do 2026-09-03); Headscale zamiast usługi Tailscale.
- **Dlaczego nie.**
  - Traefik przez operator: zdjęty, bo proxy L3 terminowało WireGuard w podzie w przestrzeni użytkownika i dawało ok. 57 MB/s na strumień wobec 276 MB/s bezpośrednio [commit [`905ab74`](https://github.com/ThePhaseless/Interstellar/commit/905ab74), 2026-09-03]. Usługi L3 operatora nie przekazują też IP klienta [plik [`AGENTS.md`](../../../AGENTS.md)].
  - Bezpośrednie API: [wniosek] API-proxy w trybie auth uwierzytelnia po tożsamości z tailnetu i podszywa się pod nią przy RBAC, więc nie trzeba rozdawać certyfikatów klienta [źródło: https://tailscale.com/kb/1437/kubernetes-operator-api-server-proxy, dostęp 2026-12-08]. Awaryjny kubeconfig przez `talosctl` istnieje, bo API-proxy pada razem z CNI [plik [`AGENTS.md`](../../../AGENTS.md)].
  - Headscale: [wniosek] własny serwer koordynacyjny do utrzymania [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §7].
- **Ograniczenia napotkane.** Klucz Helm `operatorConfig`, nie `operator`; zły klucz przechodzi bez błędu [commit [`15c1ae1`](https://github.com/ThePhaseless/Interstellar/commit/15c1ae1), 2026-08-20]. Dopisek `-1` do nazwy hosta po przebudowie węzła [plik [`AGENTS.md`](../../../AGENTS.md)]. Reloader pomija przestrzeń `tailscale`, bo proxy przepisują własne Secrety [commit [`700a268`](https://github.com/ThePhaseless/Interstellar/commit/700a268), 2026-11-12].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §7; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.4.

#### 2.19 Stakater Reloader

- **Rola dziś.** Chart 2.2.21, `autoReloadAll: true`: restartuje Deployment, StatefulSet i DaemonSet po zmianie montowanego ConfigMap lub Secret. Wyjątki: Joby i CronJoby, przestrzenie `kube-system`, `tailscale`, `pelican-servers`, opt-out qBittorrenta i Jellyfina [plik [`Kubernetes/bootstrap/reloader/kustomization.yaml`](../../../Kubernetes/bootstrap/reloader/kustomization.yaml)].
- **Współpraca.** ESO (nowy `Secret`) i configMapGenerator Kustomize (nowa ConfigMapa) → Reloader → API Kubernetesa (restart workloadu).
- **Alternatywy.** Adnotacje Reloadera per aplikacja (stan do 2026-11-12); sufiks z hashem w nazwie ConfigMapy (`configMapGenerator`); aplikacje, które same przeładowują pliki.
- **Dlaczego nie.**
  - Adnotacje per aplikacja: „Config edits to unannotated apps … never reached the running pod” [commit [`700a268`](https://github.com/ThePhaseless/Interstellar/commit/700a268), 2026-11-12].
  - Hash w nazwie: [wniosek] działa dla ConfigMap z generatora, ale nie dla Secretów tworzonych przez ESO [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §10].
- **Ograniczenia napotkane.** Zmiana samego komentarza w pliku generatora restartuje aplikacje [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]. Restart CronJoba przerwałby kopię Borga i zostawił blokadę.
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §10.

#### 2.20 metrics-server

- **Rola dziś.** Chart 3.14.0, 2 repliki, `--kubelet-insecure-tls`, preferowane adresy InternalIP [plik [`Kubernetes/bootstrap/metrics-server/kustomization.yaml`](../../../Kubernetes/bootstrap/metrics-server/kustomization.yaml)]. Dostarcza API `metrics.k8s.io` dla `kubectl top` i descheduler'a (profil `LowNodeUtilization` na rzeczywistym zużyciu) [commit [`fe74ed3`](https://github.com/ThePhaseless/Interstellar/commit/fe74ed3), 2026-02-28].
- **Współpraca.** metrics-server → kubelet (`/metrics/resource`) każdego węzła → API aggregation → descheduler (aplikacja w `Kubernetes/apps/descheduler`), `kubectl top`.
- **Alternatywy.** prometheus-adapter (API metryk z Prometheusa/Mimira); brak API metryk.
- **Dlaczego nie.**
  - Brak: commit podaje cel wprost: „so metrics.k8s.io is available and kubectl top works” [commit [`fe74ed3`](https://github.com/ThePhaseless/Interstellar/commit/fe74ed3), 2026-02-28].
  - prometheus-adapter: [wniosek] może zastąpić metrics-server w klastrze, który ma już Prometheusa [źródło: https://github.com/kubernetes-sigs/prometheus-adapter, dostęp 2026-12-08], ale tu łączyłby API klastra z Mimirem, który ma jedną replikę na `filesystem`.
- **Ograniczenia napotkane.** Projekt sam zastrzega, że jest „meant only for autoscaling purposes”, nie jako źródło monitoringu [źródło: https://github.com/kubernetes-sigs/metrics-server, dostęp 2026-12-08]; monitoring robi osobny stos (sekcje 2.23-2.30).
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §8.

#### 2.21 Wtyczka GPU Intela i Node Feature Discovery (`intel-gpu-operator`)

- **Rola dziś.** Mimo nazwy katalogu operatora Intela tu nie ma: jest DaemonSet `intel/intel-gpu-plugin:0.37.3` z `-shared-dev-num=5`, chart NFD 0.20.1 i `NodeFeatureRule`, która oznacza węzły z GPU [plik [`Kubernetes/bootstrap/intel-gpu-operator/gpu-plugin.yaml`](../../../Kubernetes/bootstrap/intel-gpu-operator/gpu-plugin.yaml)], [plik [`Kubernetes/bootstrap/intel-gpu-operator/gpu-feature-rule.yaml`](../../../Kubernetes/bootstrap/intel-gpu-operator/gpu-feature-rule.yaml)]. Pody (Jellyfin, Immich ML) proszą o `gpu.intel.com/xe` z `nodeSelector: intel.feature.node.kubernetes.io/gpu: "true"` [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)].
- **Współpraca.** Proxmox (`hostpci`) → VM talos-1 → rozszerzenia Talosa `xe`, `i915`, `mei` → NFD (etykieta węzła) → wtyczka (zasób `gpu.intel.com/xe` w kubelecie) → pody aplikacji.
- **Alternatywy.** Intel Device Plugins Operator (z CRD); plugin NVIDIA (era k3s, inna karta); transkodowanie na CPU; ręczna etykieta węzła zamiast NFD.
- **Dlaczego nie.**
  - Operator Intela: używany na początku i zastąpiony DaemonSetem, „removing the cert-manager dependency” [commit [`9d423ce`](https://github.com/ThePhaseless/Interstellar/commit/9d423ce), 2026-02-18]. Intel dokumentuje taką instalację bez operatora, z NFD [źródło: https://github.com/intel/intel-device-plugins-for-kubernetes/blob/main/cmd/gpu_plugin/README.md, dostęp 2026-12-08].
  - NVIDIA: karta wymieniona na Arc B580; powód zmiany [nieznane].
  - Ręczna etykieta: [wniosek] NFD wykrywa GPU po klasie i producencie PCI, więc po przeniesieniu karty etykieta sama się przesunie (ten sam commit dodał `NodeFeatureRule`).
- **Ograniczenia napotkane.** Rozszerzenie Talosa `xe` nie miało firmware DMC, więc GPU nie zasypiało (ok. 9 W); obejście przez `i915`. Eksportery metryk GPU wybudzają kartę (7-8 W), więc ich nie ma. Firmware karty aktualizuje się ręcznie przez `fwupdtool` [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §8; [historia/04](historia/04-przebudowa-gitops.md) §9D.

#### 2.22 generic-device-plugin (USB drukarki w podzie)

- **Rola dziś.** DaemonSet `squat/generic-device-plugin:0.2.0` w `kube-system`, uprzywilejowany; wystawia cały `/dev/bus/usb` węzła jako zasób `devic.es/usb` (`count: 1`), żeby drukarka włączona później też dotarła do poda [plik [`Kubernetes/bootstrap/generic-device-plugin/daemonset.yaml`](../../../Kubernetes/bootstrap/generic-device-plugin/daemonset.yaml)]. Od [commit [`e3857f4`](https://github.com/ThePhaseless/Interstellar/commit/e3857f4), 2026-11-25], forma katalogowa od [commit [`7567e40`](https://github.com/ThePhaseless/Interstellar/commit/7567e40), 2026-12-06].
- **Współpraca.** Ansible (`usb0: host=04e8:342e` na VM talos-2) → plugin → kubelet → DaemonSet `pagewire-device` (aplikacja, uid 65532) prosi o `devic.es/usb`. Terraform włącza w containerd `device_ownership_from_security_context` tylko na węźle z `usb_printer = true` [plik [`Terraform/talos.tf`](../../../Terraform/talos.tf)].
- **Alternatywy.** Pod uprzywilejowany z `hostPath: /dev/bus/usb`; Akri; smarter-device-manager.
- **Dlaczego nie.**
  - Powód wyboru nie jest zapisany [nieznane]. [wniosek] Z pluginem uprzywilejowany jest tylko on, a kontener urządzenia działa bez roota (uid 65532) i dostaje urządzenie jak zasób, z planowaniem na właściwy węzeł [plik [`AGENTS.md`](../../../AGENTS.md)].
  - Akri: [wniosek] projekt CNCF Sandbox do wykrywania urządzeń brzegowych w sieci i lokalnie; cięższy niż jedna drukarka [źródło: https://github.com/project-akri/akri, dostęp 2026-12-08].
  - smarter-device-manager: [wniosek] ostatnie wydanie 0.0.10 z 2025-03-03 [źródło: https://github.com/smarter-project/smarter-device-manager, dostęp 2026-12-08]; generic-device-plugin wydał 0.2.0 2026-10-19 [źródło: https://github.com/squat/generic-device-plugin, dostęp 2026-12-08].
- **Ograniczenia napotkane.** Nazwa zasobu musi zgadzać się z żądaniem w `pagewire-device`, inaczej pod wisi w `Pending`; wersja 0.2.0 zmieniła domyślną domenę z `squat.ai` na `devic.es`, więc repo podaje ją jawnie [plik [`Kubernetes/bootstrap/generic-device-plugin/daemonset.yaml`](../../../Kubernetes/bootstrap/generic-device-plugin/daemonset.yaml)]. Plugin nie ma kroku w runbooku bootstrapu [`SETUP.md`](../../../SETUP.md); [wniosek] przy budowie od zera wgra go dopiero Argo CD.
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §8 („Urządzenia USB w podach”); [technologie/05](technologie/05-aplikacje-i-repatriacja.md) (Pagewire).

#### Obserwowalność (`Kubernetes/bootstrap/observability/`)

Wspólne dla 2.23-2.30: wszystko w przestrzeni `observability`, cały stos od [commit [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719), 2026-02-01]; serwera Prometheus w repo nie ma [plik [`Kubernetes/bootstrap/observability/kustomization.yaml`](../../../Kubernetes/bootstrap/observability/kustomization.yaml)]. Wybór stosu Grafana Labs (Mimir + Alloy zamiast Prometheusa) nie jest zapisany [nieznane]. Przed 2026-02 monitoringu jako kodu w repo nie było [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9]. Wspólne ograniczenie: monitoring działa w klastrze, który monitoruje, więc przy awarii całego klastra alerty z Grafany nie wyjdą; niezależne są tylko smartd i ZED na hoście [wniosek, KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9].

#### 2.23 Grafana

- **Rola dziś.** Deployment `grafana/grafana:13.3.2` z PVC na Longhornie; dashboardy z configMapGeneratora (cluster, Traefik, media, logi, geo, „Security & Incidents”, IP, CrowdSec, Longhorn), alerty zarządzane przez Grafanę z kontaktami Discord i e-mail, logowanie przez OIDC Authentika [plik [`Kubernetes/bootstrap/observability/grafana.yaml`](../../../Kubernetes/bootstrap/observability/grafana.yaml)], [plik [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml)].
- **Współpraca.** Grafana → Mimir (PromQL) i Loki (LogQL) jako źródła danych [plik [`Kubernetes/bootstrap/observability/config/grafana-datasources.yaml`](../../../Kubernetes/bootstrap/observability/config/grafana-datasources.yaml)]; → Authentik (OIDC); → Postfix i Discord (powiadomienia); ← Traefik (`IngressRoute`).
- **Alternatywy.** Perses (CNCF); Netdata (gotowe dashboardy hosta); Alertmanager zamiast alertów w Grafanie.
- **Dlaczego nie.**
  - Brak zapisanego porównania [nieznane]. [wniosek] Perses jest projektem CNCF Sandbox [źródło: https://github.com/perses/perses, dostęp 2026-12-08]; Netdata ma zamknięty interfejs [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9]; osobny Alertmanager to kolejny komponent, a Grafana ma alerty wbudowane.
- **Ograniczenia napotkane.** Szablony powiadomień korzystają z forka alertmanagera bez części funkcji; brakująca funkcja wywraca Grafanę przy starcie [commit [`b3eb223`](https://github.com/ThePhaseless/Interstellar/commit/b3eb223), 2026-07-23]. Plik alertów musi być poprawnym YAML-em (cytowane `summary` z `printf`) [commit [`f09c21e`](https://github.com/ThePhaseless/Interstellar/commit/f09c21e), 2026-07-16]. Licencja AGPL-3.0 od 2021 [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9; [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §6.2.

#### 2.24 Loki

- **Rola dziś.** StatefulSet `grafana/loki:3.7.11`, jedna replika, `filesystem` na PVC 10 Gi; retencja 720 h, krócej `debug` (48 h) i przepływy Hubble (168 h) [plik [`Kubernetes/bootstrap/observability/config/loki.yaml`](../../../Kubernetes/bootstrap/observability/config/loki.yaml)], [plik [`Kubernetes/bootstrap/observability/loki-pvc.yaml`](../../../Kubernetes/bootstrap/observability/loki-pvc.yaml)].
- **Współpraca.** Promtail → Loki (push `/loki/api/v1/push`); Grafana → Loki (zapytania, alerty logowe, np. „Game Server Reaching Private Network”); Borg kopiuje dane Lokiego [plik [`Kubernetes/bootstrap/observability/backup-cronjob.yaml`](../../../Kubernetes/bootstrap/observability/backup-cronjob.yaml)].
- **Alternatywy.** VictoriaLogs; OpenSearch (z OpenSearch Dashboards).
- **Dlaczego nie.**
  - Porównania w repo brak [nieznane]. [wniosek] Loki indeksuje tylko etykiety, więc jest lekki dla małego klastra [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9]. VictoriaLogs (Apache-2.0) [źródło: https://github.com/VictoriaMetrics/VictoriaLogs, dostęp 2026-12-08] i OpenSearch są spoza stosu Grafana Labs, z którego są już Alloy i Mimir.
- **Ograniczenia napotkane.** WAL powyżej 90% wolumenu odrzuca wszystkie zapisy; PVC powiększony 1 → 10 Gi [commit [`62cdbd0`](https://github.com/ThePhaseless/Interstellar/commit/62cdbd0), 2026-08-08], [commit [`2874089`](https://github.com/ThePhaseless/Interstellar/commit/2874089), 2026-08-08]. Do 2026-12-01 97% wolumenu logów robił `kube-network-policies`; zniknął razem z przejściem na Cilium [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9], [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01]. Dziennik audytu Authentika żyje tylko jako linie `info`, więc skrócenie retencji `info` kasuje go [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9.

#### 2.25 Mimir

- **Rola dziś.** StatefulSet `grafana/mimir:3.2.7`, jedna replika, backend `filesystem`, `replication_factor: 1`, retencja 90 dni na PVC 10 Gi [plik [`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml)], [plik [`Kubernetes/bootstrap/observability/mimir.yaml`](../../../Kubernetes/bootstrap/observability/mimir.yaml)].
- **Współpraca.** Alloy → Mimir (`remote_write` na `/api/v1/push`) [plik [`Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy)]; Grafana → Mimir (PromQL, alerty).
- **Alternatywy.** Prometheus (serwer z lokalnym TSDB); VictoriaMetrics.
- **Dlaczego nie.**
  - Prometheus: powód nie jest zapisany [nieznane]. [wniosek] Przy jednej replice Mimir w trybie monolitycznym nie daje przewagi skali, a Prometheus sam scrapuje i przechowuje; wybór wygląda na spójność ze stosem Grafana Labs (Alloy + Mimir) [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9].
  - VictoriaMetrics: [wniosek] jeden prosty serwer na Apache-2.0, ale downsampling i część narzędzi kopii tylko w Enterprise [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9].
- **Ograniczenia napotkane.** Mimir zajmował najwięcej miejsca w Longhornie (retencja 31 → 14 dni w 2026-03, potem 90 dni) [commit [`142f214`](https://github.com/ThePhaseless/Interstellar/commit/142f214), 2026-03-06]. Niezmienny szablon PVC w StatefulSecie blokował sync Argo CD [commit [`5dd5867`](https://github.com/ThePhaseless/Interstellar/commit/5dd5867), 2026-02-28]. Mimir zabijał się sam i alarmował NoData [commit [`6046838`](https://github.com/ThePhaseless/Interstellar/commit/6046838), 2026-09-21].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9; [historia/04](historia/04-przebudowa-gitops.md) §9A.

#### 2.26 Grafana Alloy (zbieranie metryk)

- **Rola dziś.** DaemonSet `grafana/alloy:v1.22.0`: scrape kubeleta, cAdvisora, podów z adnotacjami, Longhorna, Hubble (osobny job z Service `hubble-metrics`), CrowdSec, exportarr; allowlista metryk tylko pod dashboardy i alerty; `remote_write` do Mimira [plik [`Kubernetes/bootstrap/observability/alloy.yaml`](../../../Kubernetes/bootstrap/observability/alloy.yaml)], [plik [`Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy)].
- **Współpraca.** Alloy → API Kubernetesa (odkrywanie celów) → endpointy metryk podów i węzłów → Mimir. NetworkPolicy muszą go wpuszczać (Longhorn 9500, sidecary exportarr w `media`) [commit [`31dffaa`](https://github.com/ThePhaseless/Interstellar/commit/31dffaa), 2026-12-02].
- **Alternatywy.** Prometheus w trybie agenta; OpenTelemetry Collector.
- **Dlaczego nie.**
  - Porównania w repo brak [nieznane]. [wniosek] Tryb agenta Prometheusa robi to samo (scrape i `remote_write`, bez zapytań i lokalnego magazynu) [źródło: https://prometheus.io/docs/prometheus/latest/prometheus_agent/, dostęp 2026-12-08]; OpenTelemetry Collector jest neutralny wobec dostawcy [źródło: https://github.com/open-telemetry/opentelemetry-collector, dostęp 2026-12-08]. Alloy może przejąć też zbieranie logów po Promtailu (sekcja 2.27).
- **Ograniczenia napotkane.** Alloy nie obserwuje swojego pliku konfiguracyjnego, zmiana działa po restarcie [commit [`d10f74a`](https://github.com/ThePhaseless/Interstellar/commit/d10f74a), 2026-09-22]. Allowlista odcięła metrykę potrzebną alertowi kopii [commit [`c37bf8b`](https://github.com/ThePhaseless/Interstellar/commit/c37bf8b), 2026-09-22]. NetworkPolicy managera Longhorna odcinała Alloyowi metryki, więc alerty i dashboard Longhorna nie miały danych [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01]. Adnotacja scrape na podzie Ciliuma liczyłaby serie podwójnie [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9.

#### 2.27 Promtail (zbieranie logów)

- **Rola dziś.** DaemonSet `grafana/promtail:3.6.11`: logi podów, GeoIP dla logów Traefika (baza `dbip-city-lite` pobierana w init containerze), etykieta `kmsg_level` dla logu jądra, eksport przepływów Hubble z `/var/run/cilium/hubble/events.log` z limitem 10 linii/s [plik [`Kubernetes/bootstrap/observability/promtail.yaml`](../../../Kubernetes/bootstrap/observability/promtail.yaml)], [plik [`Kubernetes/bootstrap/observability/config/promtail.yaml`](../../../Kubernetes/bootstrap/observability/config/promtail.yaml)].
- **Współpraca.** Pliki logów kubeleta i Hubble na węźle → Promtail → Loki.
- **Alternatywy.** Grafana Alloy (już działa w klastrze); OpenTelemetry Collector.
- **Dlaczego nie.**
  - Alloy: powód pozostania przy Promtailu nie jest zapisany [nieznane]. [wniosek] Promtail jest od 2026-03-02 po końcu wsparcia, a potok Hubble dodano do niego już po EOL; migracja na Alloy to dług techniczny [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9].
- **Ograniczenia napotkane.** Baza GeoIP bieżącego miesiąca pojawia się kilka godzin po jego początku; do poprawki każdy pod stał w `Init:CrashLoopBackOff` [commit [`15a8ebe`](https://github.com/ThePhaseless/Interstellar/commit/15a8ebe), 2026-12-01], [PR #792](https://github.com/ThePhaseless/Interstellar/pull/792).
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9.

#### 2.28 kube-state-metrics

- **Rola dziś.** Deployment `kube-state-metrics:v2.20.0` z własnym ClusterRole; metryki stanu obiektów (pody, Joby, PVC, węzły) pod alerty typu Pod Not Ready, crashloop, „Backup Not Succeeding” [plik [`Kubernetes/bootstrap/observability/kube-state-metrics.yaml`](../../../Kubernetes/bootstrap/observability/kube-state-metrics.yaml)], [commit [`4491ce8`](https://github.com/ThePhaseless/Interstellar/commit/4491ce8), 2026-02-19].
- **Współpraca.** kube-state-metrics → API Kubernetesa (odczyt) ← Alloy (scrape) → Mimir → Grafana.
- **Alternatywy.** Chart pakujący cały stos (np. kube-prometheus-stack, który zawiera kube-state-metrics); metryki tylko z kubeleta i cAdvisora.
- **Dlaczego nie.** [wniosek] Kubelet i cAdvisor nie mówią o stanie obiektów (np. ostatni udany Job), a gotowy chart przyniósłby Prometheusa, którego repo nie używa. kube-state-metrics to dodatek, który „generate[s] and expose[s] cluster-level metrics” [źródło: https://github.com/kubernetes/kube-state-metrics, dostęp 2026-12-08]. Zapisanego porównania brak.
- **Ograniczenia napotkane.** Repo nie opisuje problemów z tym komponentem [nieznane].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9.

#### 2.29 node-exporter

- **Rola dziś.** Chart `prometheus-node-exporter` 6.0.0 (release `node-exporter`): metryki węzłów (CPU, pamięć, dyski, sieć) [plik [`Kubernetes/bootstrap/observability/kustomization.yaml`](../../../Kubernetes/bootstrap/observability/kustomization.yaml)], [plik [`Kubernetes/bootstrap/observability/config/node-exporter-values.yaml`](../../../Kubernetes/bootstrap/observability/config/node-exporter-values.yaml)]. W repo od [commit [`d7f1515`](https://github.com/ThePhaseless/Interstellar/commit/d7f1515), 2026-07-16].
- **Współpraca.** node-exporter (na każdym węźle Talosa) ← Alloy → Mimir.
- **Alternatywy.** Komponent Alloya `prometheus.exporter.unix`, który korzysta z `node_exporter` [źródło: https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.exporter.unix/, dostęp 2026-12-08]; tylko metryki kubeleta.
- **Dlaczego nie.** [wniosek] Osobny DaemonSet nie wiąże metryk węzła z konfiguracją Alloya; motywu nie zapisano [nieznane].
- **Ograniczenia napotkane.** Metryki dotyczą VM Talosa, nie hosta `carbon`; dyski hosta pilnuje smartd [wniosek].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9.

#### 2.30 talos-kmsg-shipper (log jądra do Loki)

- **Rola dziś.** DaemonSet `talos-kmsg-shipper` (obraz `alpine`, kontener `privileged`), który wykonuje `cat /dev/kmsg` na stdout; Promtail dodaje etykietę poziomu [plik [`Kubernetes/bootstrap/observability/talos-dmesg-shipper.yaml`](../../../Kubernetes/bootstrap/observability/talos-dmesg-shipper.yaml)]. Zapytanie w Loki: `{app="talos-kmsg-shipper"}`.
- **Współpraca.** `/dev/kmsg` węzła (hostPath) → stdout → Promtail → Loki → Grafana. Instrukcje każą zaczynać od niego diagnozę klastra [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Alternatywy.** Ręczne `talosctl dmesg` i jednorazowe pody (stan przed 2026-06-21); wbudowane w Talosa wysyłanie logu jądra (`talos.logging.kernel`) i logów usług (`machine.logging.destinations`).
- **Dlaczego nie.**
  - Ręczne `dmesg`: zastąpione, bo alerty o „awarii” GPU okazały się pętlą restartów Flannela, a „without dmesg in Loki, every future investigation was a manual 'talosctl dmesg' session” [commit [`70fb7b4`](https://github.com/ThePhaseless/Interstellar/commit/70fb7b4), 2026-06-21].
  - Wbudowany mechanizm Talosa: porównania brak [nieznane]. [wniosek] Talos wysyła log jądra przez TCP/UDP w formacie `json_lines`, a argument jądra działa dopiero po aktualizacji Talosa [źródło: https://docs.siderolabs.com/talos/v1.13/configure-your-talos-cluster/logging-and-telemetry/logging.md, dostęp 2026-12-08]; Loki potrzebowałby dodatkowego odbiornika takiego strumienia.
- **Ograniczenia napotkane.** Polityka SELinux Talosa nie pozwala kontenerowi otworzyć `/dev/kmsg` nawet z `CAP_SYSLOG`, więc jedyną działającą drogą jest `privileged: true`; `capabilities.drop: [ALL]` psuje odczyt (`EPERM`). `cat` czyta od najstarszego wpisu, więc każdy start poda wysyła cały bufor jądra ponownie. Oba fakty z komentarzy w [pliku [`Kubernetes/bootstrap/observability/talos-dmesg-shipper.yaml`](../../../Kubernetes/bootstrap/observability/talos-dmesg-shipper.yaml)]. Nazwa pliku (`dmesg`) różni się od nazwy obiektu (`kmsg`).
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §9; [historia/04](historia/04-przebudowa-gitops.md) §9D.

### C. Infrastruktura jako kod i dostarczanie zmian

#### 2.31 Terraform (root główny `Terraform/`)

- **Rola dziś.** Tworzy wszystko poza klastrem i sam klaster: VM Talosa na Proxmoxie, konfigurację i aktualizacje Talosa, zasoby Oracle, Cloudflare, Tailscale, Hetzner, sekrety w Bitwarden oraz zmienną i sekret GitHub Actions [plik [`Terraform/backend.tf`](../../../Terraform/backend.tf)], [plik [`Terraform/talos.tf`](../../../Terraform/talos.tf)]. W klastrze instaluje Cilium i Argo CD z `app-of-apps` (provider kbst/kustomization) i zakłada dwa Secrety ESO: token Bitwardena i certyfikat `bitwarden-sdk-server` z providera `hashicorp/tls` [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)]. `required_version >= 1.15.1`, mise przypina 1.17.3 [plik [`.mise.toml`](../../../.mise.toml)]. Stan w OCI Object Storage (`backend "oci"`, klucz `interstellar/terraform.tfstate`).
- **Współpraca.** Terraform → Proxmox API, Talos API, chmury; → Bitwarden (zapis wygenerowanych sekretów, które potem czyta ESO); → Kubernetes (Secrety z tokenem ESO i certyfikatem `bitwarden-sdk-server`, Cilium, Argo CD); ← GitHub Actions (`terraform.yaml`: plan na PR, apply na `main`). Kolejność modułów węzłów `talos_1 → talos_2 → talos_3` z bramką zdrowia Longhorna przed kolejnym węzłem [plik [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf)]. Od PR porządków z 2026-12-11 bramka to akcja Terraformu (`action "restful_action" "longhorn_healthy"`, `action_trigger` z `events = [before_update]` i `condition = var.upgrade_gate`): działa przed każdą aktualizacją `talos_machine` w miejscu (obraz, konfiguracja maszyny, endpoint), nigdy przy tworzeniu, więc budowa klastra od zera nie potrzebuje już `-var talos_upgrade_gates=false`. Zmienna zostaje na odtwarzanie, gdy cały klaster leży [plik [`AGENTS.md`](../../../AGENTS.md)], i na aktualizację węzła przed instalacją Longhorna [plik [`Terraform/variables.tf`](../../../Terraform/variables.tf)]. Wcześniej bramka była zasobem `restful_operation`, tworzonym razem z węzłem i odnawianym przy zmianie obrazu przez nagłówek `X-Talos-Installer-Image` [commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `Terraform/modules/talos-node/main.tf`]. Sekrety: Terraform zapisuje wygenerowane do projektu `interstellar-generated`, a 17 sekretów ręcznych z projektu `interstellar` od 2026-12-11 tylko czyta (2.41).
- **Alternatywy.** OpenTofu; Pulumi; Crossplane.
- **Dlaczego nie.**
  - OpenTofu: dwa krótkie epizody (2025-07-26 i 2026-02-01), za każdym razem powrót na Terraform tego samego dnia [commit [`6930efc`](https://github.com/ThePhaseless/Interstellar/commit/6930efc), 2025-07-26], [commit [`afad10b`](https://github.com/ThePhaseless/Interstellar/commit/afad10b), 2026-02-01]. Powodu commity nie podają [nieznane]. [wniosek] Przy drugim epizodzie przeważył brak backendu `oci` w OpenTofu [KB [technologie/02](technologie/02-iac-gitops-ci.md) §3].
  - Pulumi, Crossplane: [wniosek] Crossplane instaluje się do istniejącego klastra, więc nie postawi klastra, w którym działa; Pulumi to infrastruktura w językach ogólnego przeznaczenia [KB [technologie/02](technologie/02-iac-gitops-ci.md) §3].
- **Ograniczenia napotkane.** Auto-apply na `main` od [commit [`ffea00e`](https://github.com/ThePhaseless/Interstellar/commit/ffea00e), 2026-05-23], więc dryf po ręcznej naprawie może dać plan niszczący; stąd reguła „plan i apply lokalnie, CI tylko jako potwierdzenie” [plik [`AGENTS.md`](../../../AGENTS.md)]. Blokada stanu w OCI (`412`/`404`) potrafi zatrzymać apply bez ponowienia [PR #788](https://github.com/ThePhaseless/Interstellar/pull/788). Zmiana konfiguracji kubeleta położyła wszystkie węzły naraz, bo łańcuch modułów serializuje tylko aktualizacje OS [plik [`AGENTS.md`](../../../AGENTS.md)]. Do 2026-12-11 start od zera nie przechodził: puste sekrety ręczne zatrzymywały plan na `postcondition`, a krok A z `terraform init -backend=false` kończył się `Backend initialization required` [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) B.4. PR porządków z 2026-12-11 zamknął obie luki; z tego samego PR zniknęły stare bloki `moved` i `removed` w [`Terraform/talos.tf`](../../../Terraform/talos.tf) po przejściu na moduły per węzeł. Licencja BUSL 1.1 od 2023-08-10 [KB [technologie/02](technologie/02-iac-gitops-ci.md) §3].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §3; [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md).

#### 2.32 Providery Terraform

Wersje z [pliku [`Terraform/backend.tf`](../../../Terraform/backend.tf)] i [pliku [`Terraform/apps/versions.tf`](../../../Terraform/apps/versions.tf)]. Alternatywa „bez providera” to zawsze ręczna konfiguracja w panelu albo skrypt na API; kolumna poniżej podaje inną drogę, jeśli istnieje.

| Provider | Root | Czym zarządza (plik) | Inna droga | Powód wyboru |
|---|---|---|---|---|
| `bpg/proxmox` | główny | obrazy ISO Talosa, VM `talos` ([`proxmox.tf`](../../../Terraform/proxmox.tf)) | `Telmate/proxmox` (używany do 2026-02) | [nieznane]; pytanie w [pytania-do-autora](pytania-do-autora.md), sekcja IaC i CI, „Dlaczego przy migracji na Talosa zmieniłeś provider…” |
| `siderolabs/talos` | główny | sekrety maszyn, konfiguracje, schematy Image Factory, bootstrap, kubeconfig ([`talos.tf`](../../../Terraform/talos.tf)) | `talosctl` ze skryptu | [wniosek] oficjalny provider Sidero Labs |
| `oracle/oci` | główny | kompartment, bucket stanu, VCN, VPS `compute`, budżet, Email Delivery ([`oracle.tf`](../../../Terraform/oracle.tf), [`email.tf`](../../../Terraform/email.tf)) | konsola OCI | jedyny provider tej chmury |
| `cloudflare/cloudflare` | główny | rekordy CAA, apex, wildcard, SPF/DKIM ([`cloudflare.tf`](../../../Terraform/cloudflare.tf), [`email.tf`](../../../Terraform/email.tf)) | external-dns w klastrze | [wniosek] rekordów jest kilka i stałe, IP aktualizuje `cloudflare-ddns` |
| `tailscale/tailscale` | główny | ACL, klucze, klient OAuth, wyłączenie wygasania kluczy, DNS tailnetu ([`tailscale.tf`](../../../Terraform/tailscale.tf)) | edycja polityki w panelu | polityka w repo ([`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)) |
| `bitwarden/bitwarden-secrets` 1.0.1 | oba | zapis wygenerowanych haseł i kluczy, odczyt sekretów dla providerów ([`secrets.tf`](../../../Terraform/secrets.tf), [`apps/bitwarden.tf`](../../../Terraform/apps/bitwarden.tf)); od 2026-12-11 sekrety ręczne tylko odczytem, przez `data "bitwarden-secrets_secret" "manual"` ([`bitwarden.tf`](../../../Terraform/bitwarden.tf)) | CLI `bws` w skryptach | jedyny provider Bitwarden SM; wersja przypięta dokładnie, powód [nieznane] |
| `hashicorp/kubernetes` | główny | namespace `external-secrets` i Secret z tokenem Bitwarden ([`kubernetes.tf`](../../../Terraform/kubernetes.tf)) | ręczny `kubectl create secret` | problem jajka i kury przy ESO [commit [`c7e08a1`](https://github.com/ThePhaseless/Interstellar/commit/c7e08a1)] |
| `hetznercloud/hcloud` | główny | Storage Box `backups` ([`hetzner.tf`](../../../Terraform/hetzner.tf)) | panel Hetznera | [nieznane] |
| `integrations/github` | główny | zmienna `BWS_ID`, sekret tokenu Proxmoxa ([`github.tf`](../../../Terraform/github.tf)) | `gh secret set` | wymaga tokenu GitHub App w CI [plik [`AGENTS.md`](../../../AGENTS.md)] |
| `hashicorp/tls`, `hashicorp/random` | oba (`tls` tylko główny) | klucze SSH (Hetzner, Oracle), hasła (`random_password`), od 2026-12-11 klucze API Sonarra, Radarra i Prowlarra (`random_bytes`, którego `.hex` jest oznaczony jako wrażliwy i nie trafia do publicznych logów CI) | generowanie ręczne | konwencja repo [plik [`AGENTS.md`](../../../AGENTS.md)], [plik [`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)]. Od 2026-12-11 konwencja mówi, że `ignore_changes = [value]` ma tylko wpis, którego bieżącą wartość trzyma Bitwarden; wcześniej opisywała `ignore_changes` przy każdym sekrecie [commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `AGENTS.md`] |
| `magodo/restful` | główny | zapytanie GET do API Longhorna jako bramka przed aktualizacją kolejnego węzła ([`modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf)); od 2026-12-11 akcja `restful_action` wyzwalana `before_update`, wcześniej zasób `restful_operation` | `null_resource` ze skryptem | [wniosek] deklaratywny odpowiednik `curl` z ponawianiem |
| `devopsarr/sonarr`, `radarr`, `prowlarr` | apps | klienci pobierania, powiadomienia Discord/Emby, zarządzanie mediami, aplikacje Prowlarra ([`apps/servarr.tf`](../../../Terraform/apps/servarr.tf)) | Recyclarr, Buildarr | [nieznane] |
| `gmichels/adguard` | apps | konfiguracja, listy filtrów, reguły ([`apps/adguard.tf`](../../../Terraform/apps/adguard.tf)) | `AdGuardHome.yaml` w ConfigMap | [nieznane] |
| `goauthentik/authentik` | apps | aplikacje, providery proxy, przepływy, grupy, reguły zdarzeń ([`apps/authentik.tf`](../../../Terraform/apps/authentik.tf)) | blueprinty Authentika | [nieznane] |
| `ThePhaseless/jellyfin` 0.9.0 | apps | biblioteki, kodowanie, sieć, wtyczki ([`apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)) | konfiguracja w UI | własny provider autora; pytanie w [pytania-do-autora](pytania-do-autora.md), sekcja IaC i CI |

#### 2.33 Terraform, root `Terraform/apps/`

- **Rola dziś.** Konfiguracja aplikacji działających w klastrze: Authentik, AdGuard, Sonarr/Radarr/Prowlarr, Jellyfin; stan w OCI (`interstellar/servarr.tfstate`) [plik [`Terraform/apps/backend.tf`](../../../Terraform/apps/backend.tf)].
- **Współpraca.** Wymaga działającego klastra i port-forwardu do aplikacji ([`scripts/port-forward-apps.sh`](../../../scripts/port-forward-apps.sh)); w CI `terraform-apps.yaml` bierze kubeconfig przez `talosctl`. Czyta z Bitwardena klucze API *arr (od 2026-12-11 generowane przez root główny, sekcja 2.31) i hasła, zapisuje tam nowe sekrety (np. dla OIDC Pelicana), które potem czyta ESO [plik [`Terraform/apps/bitwarden.tf`](../../../Terraform/apps/bitwarden.tf)], [plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf)]. Od PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) provider Jellyfina loguje się jako `admin` hasłem `jellyfin-admin-password` i na świeżym serwerze sam przechodzi kreator startowy, a klienta OIDC Jellyfina bierze wprost z `authentik_provider_oauth2.jellyfin` [plik [`Terraform/apps/providers.tf`](../../../Terraform/apps/providers.tf)], [plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)]. Wcześniej czytał z Bitwardena `jellyfin-api-key`, którego Terraform nie tworzył, i kopie `authentik-jellyfin-client-id`/`-secret` [commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `Terraform/apps/bitwarden.tf`]. Init `terraform init -backend-config=../backend.auto.hcl` [plik [`SETUP.md`](../../../SETUP.md), krok E].
- **Alternatywy.** Jeden root z całością; konfiguracja deklaratywna wewnątrz aplikacji (blueprinty Authentika, pliki konfiguracyjne w ConfigMapach); operator Kubernetesa dla danej aplikacji.
- **Dlaczego nie.**
  - Jeden root: [wniosek] provider aplikacji potrzebowałby zasobu tworzonego w tym samym planie (klastra i aplikacji), czego Terraform nie obsługuje dobrze [KB [technologie/02](technologie/02-iac-gitops-ci.md) §3].
  - Blueprinty i ConfigMapy: [nieznane].
  - Stan w sekrecie Kubernetesa: porzucony w commicie „recovery: fix perpetual drift…” [commit [`eefc9d7`](https://github.com/ThePhaseless/Interstellar/commit/eefc9d7), 2026-06-23]; [wniosek] stan ginął razem z klastrem, którym root zarządza.
- **Ograniczenia napotkane.** Bez port-forwardu plan pada. Plan referencyjny z 2026-12-11, zrobiony przed zmianami PR porządków (plik roboczy, nie w repo), kończył się błędem providera Authentika na tokenie `pelican-sync` (`date_joined`) i pokazywał stałą zmianę `adguard_config.main` (`dns.allowed_clients`/`disallowed_clients`, blok `tls`). Ostatni commit PR-a przypina w [`Terraform/apps/.terraform.lock.hcl`](../../../Terraform/apps/.terraform.lock.hcl) provider Authentika 2026.11.0 zamiast 2026.8.2, w tej samej wersji co serwer, który Renovate podbił do 2026.11.0 w [PR #818](https://github.com/ThePhaseless/Interstellar/pull/818); według opisu tego commita błąd `date_joined` pochodził właśnie z tej niezgodności. Planu po tej zmianie nikt nie zapisał, więc nie wiadomo, czy błąd zniknął [nieznane]. Stałej zmiany `adguard_config.main` PR nie naprawia. Drugi składnik logowania dla konta `admin` w Jellyfinie (wtyczka JellyfinSecurity) odciąłby providera, bo ten loguje się hasłem [plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf), komentarz przy `jellyfin_security_plugin_configuration`]. Do 2026-12-11 dokumentacja [`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md) podawała `backend "kubernetes"`; PR porządków to poprawił ([README](README.md), „Znane rozbieżności”).
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §3, §11.

#### 2.34 Ansible

- **Rola dziś.** Konfiguracja hosta `carbon` (NFS, sysctl, zasilanie, smartd/ZED na Discord, passthrough drukarki), aktualizacje Proxmoxa, unattended-upgrades na urządzeniach osobistych [plik [`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml)], [plik [`Ansible/maintenance.yaml`](../../../Ansible/maintenance.yaml)], [plik [`Ansible/setup-personal.yaml`](../../../Ansible/setup-personal.yaml)]. Inwentarz dynamiczny z tagów Tailscale [plik [`Ansible/inventory_tailscale.py`](../../../Ansible/inventory_tailscale.py)]. Instalowany przez uv (`ansible-dev-tools`) [plik [`pyproject.toml`](../../../pyproject.toml)].
- **Współpraca.** Ansible → SSH przez Tailscale → `carbon`; ← GitHub Actions `ansible.yaml` (playbook wybierany po zmienionych plikach). Węzłów Kubernetesa nie dotyka: tam konfiguracja idzie przez Talos API.
- **Alternatywy.** Salt; Puppet/OpenVox; cloud-init.
- **Dlaczego nie.** Repo nie zapisuje porównania [nieznane]. [wniosek] Ansible jest bezagentowy (SSH), a jest jeden host do konfigurowania; Salt i Puppet zakładają agenta; cloud-init działa tylko przy pierwszym starcie [KB [technologie/02](technologie/02-iac-gitops-ci.md) §4].
- **Ograniczenia napotkane.** `pveupgrade` przerywa się bez TTY [PR #761](https://github.com/ThePhaseless/Interstellar/pull/761); surowy passthrough USB tylko dla root@pam, więc drukarka idzie przez Ansible, nie Terraform [plik [`AGENTS.md`](../../../AGENTS.md)]; push bez zmiany obsługiwanego pliku kończy `ansible.yaml` błędem [plik [`.github/workflows/ansible.yaml`](../../../.github/workflows/ansible.yaml)].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §4.

#### 2.35 Kustomize + Helm

- **Rola dziś.** Każdy katalog w `Kubernetes/` ma `kustomization.yaml`; charty Helm renderowane przez `helmCharts:` (13 plików `kustomization.yaml` z tym polem), nie przez `helm install` [plik [`Kubernetes/kustomization.yaml`](../../../Kubernetes/kustomization.yaml)]. Argo CD renderuje z `kustomize.buildOptions: --enable-helm` [plik [`Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml)]. Katalogi `bootstrap/cilium` i `bootstrap/argocd` renderuje zamiast niego Terraform przez provider kbst/kustomization 0.9.8, który ma wbudowany Kustomize i woła Helm 3 (mise i CI przypinają 3.22.2) [plik [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf)], [plik [`.mise.toml`](../../../.mise.toml)]. Root wstrzykuje adres NFS przez `replacements`.
- **Współpraca.** Kustomize ← Argo CD (render), ← Terraform (render Ciliuma i Argo CD przez kbst/kustomization), ← `mise run lint-kubernetes` i CI `kubernetes-lint.yaml` (render + kube-linter), ← Renovate (manager `kustomize` aktualizuje wersje chartów i obrazów).
- **Alternatywy.** Helm jako warstwa główna (umbrella chart albo `helm install`); źródła Helm w aplikacjach Argo CD; Jsonnet/Tanka.
- **Dlaczego nie.** Powód nie jest zapisany [nieznane]. [wniosek] `helmCharts:` pozwala łatać wyjście chartu w tym samym pliku (patrz łaty namespace CrowdSec) i trzyma jeden sposób renderowania dla całego repo [KB [technologie/02](technologie/02-iac-gitops-ci.md) §5].
- **Ograniczenia napotkane.** Chart CrowdSec generuje losowy sekret przy każdym renderze i nie ustawia `metadata.namespace`; Helm po cichu przyjmuje nieznane klucze wartości (`operator` zamiast `operatorConfig` w operatorze Tailscale) [plik [`AGENTS.md`](../../../AGENTS.md)]. Brak historii wydań i `helm rollback`; cofnięcie to `git revert` [wniosek].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §5.

#### 2.36 GitHub Actions

- **Rola dziś.** Pięć workflow: `terraform.yaml`, `terraform-apps.yaml`, `ansible.yaml`, `ansible-lint.yaml`, `kubernetes-lint.yaml`. Szósty, uruchamiany ręcznie `terraform-destroy.yaml`, usunął PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)); czytał tylko stare sekrety i zmienne repo, których obecna konfiguracja nie używa [commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `.github/workflows/terraform-destroy.yaml`] [plik [`.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml)], [plik [`.github/workflows/kubernetes-lint.yaml`](../../../.github/workflows/kubernetes-lint.yaml)]. Runner wchodzi do tailnetu jako `tag:ci`, sekrety bierze z Bitwarden (`bitwarden/sm-action`), plan szyfruje `gpg` przed zapisaniem jako artefakt.
- **Współpraca.** GitHub (repo) → Actions → Tailscale → Proxmox/Talos/`carbon`; → Bitwarden; → OCI (stan). Wdrożenia manifestów nie robi: to zadanie Argo CD (pull).
- **Alternatywy.** Forgejo Actions lub Woodpecker na własnym serwerze; GitLab CI.
- **Dlaczego nie.** Porównania brak [nieznane]. [wniosek] CI musi działać, gdy domowy serwer leży, więc runner hostowany poza domem pomaga przy odtwarzaniu; runnery hostowane są darmowe dla repozytoriów publicznych [źródło: https://docs.github.com/en/billing/concepts/product-billing/github-actions, dostęp 2026-12-08]; [KB [technologie/02](technologie/02-iac-gitops-ci.md) §7].
- **Ograniczenia napotkane.** Domyślny `GITHUB_TOKEN` nie czyta zmiennych i sekretów repo, potrzebny token GitHub App [plik [`AGENTS.md`](../../../AGENTS.md)]. Pobrania z GitHub Releases w CI czasem padają z `jwt:expired`. Lokalne uruchamianie przez `act` porzucone jako „unused” [KB [technologie/02](technologie/02-iac-gitops-ci.md) §7]. Mniej więcej co czwarte uruchomienie Terraform kończy się błędem (stan na 2026-11-27) [KB [technologie/02](technologie/02-iac-gitops-ci.md) §7].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §7, §11.

#### 2.37 Renovate

- **Rola dziś.** PR-y z aktualizacjami obrazów, chartów w `helmCharts`, providerów, akcji, hooków pre-commit i narzędzi z `.mise.toml`; preset autora `local>ThePhaseless/renovate-config`, własny manager regex dla wtyczki bouncera CrowdSec i reguły wyłączające automerge (wtyczka CrowdSec, podbicia minor Ciliuma) [plik [`renovate.json5`](../../../renovate.json5)].
- **Współpraca.** Renovate → PR → CI lint/plan → automerge → Argo CD (manifesty) albo `terraform.yaml` (np. Talos/Kubernetes w [PR #788](https://github.com/ThePhaseless/Interstellar/pull/788)).
- **Alternatywy.** Dependabot; ręczne aktualizacje.
- **Dlaczego nie.**
  - Dependabot: usunięty, bo „was only watching devcontainers”; ten sam PR naprawił wykrywanie obrazów przez Renovate (ścieżka `Kubernetes/` z wielkiej litery) [PR #311](https://github.com/ThePhaseless/Interstellar/pull/311), [commit [`bd423ac`](https://github.com/ThePhaseless/Interstellar/commit/bd423ac), 2026-04-06]. Dependabot nie ma managerów Kustomize i mise [KB [technologie/02](technologie/02-iac-gitops-ci.md) §8].
  - Wybór Renovate w 2024 nie jest uzasadniony w repo [nieznane].
- **Ograniczenia napotkane.** Automerge zmian w ścieżce danych wymaga wyjątków (Cilium, wtyczka Traefika, której błąd ładowania wyłącza wszystkie trasy) [plik [`renovate.json5`](../../../renovate.json5)]. Scalony automatycznie PR z Terraformem może wisieć niezastosowany po błędzie blokady stanu (2.31).
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §8.

#### 2.38 pre-commit i lintery

- **Rola dziś.** Hooki: ruff (format, check), `terraform_fmt`, `terraform_validate`, `terraform_tflint`, `check-yaml`, `check-json`, `check-merge-conflict`, `detect-private-key`, `check-added-large-files`, `end-of-file-fixer`, `trailing-whitespace`, lokalny prettier [plik [`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml)]. Poza pre-commit: kube-linter i ansible-lint (CI i zadania mise) [plik [`.kube-linter.yaml`](../../../.kube-linter.yaml)], [plik [`Terraform/.tflint.hcl`](../../../Terraform/.tflint.hcl)].
- **Współpraca.** pre-commit (instalowany przez uv) ← commit lokalny; te same sprawdzenia w CI.
- **Alternatywy.** lefthook; husky; same kontrole w CI.
- **Dlaczego nie.** [nieznane]. [wniosek] Repo ma już Pythona przez uv, więc pre-commit nie dokłada nowego środowiska; repo nie ma `package.json` ani projektu Node, w którym zwykle instaluje się husky.
- **Ograniczenia napotkane.** `.kube-linter.yaml` wyłącza z komentarzem m.in. `run-as-non-root` i wymóg limitów; brak limitów ma skutek w OOM controllerze Talosa (2.6) [KB [technologie/02](technologie/02-iac-gitops-ci.md) §9]. W CI `terraform fmt -check` ma `continue-on-error`.
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §9.

#### 2.39 mise

- **Rola dziś.** Przypięte wersje narzędzi (python 3.15.2, uv 0.13.12, terraform 1.17.3, kubectl 1.37.3, helm 4.3.2, kube-linter 0.8.3, tflint 0.66.0, talosctl 1.14.7, kustomize `latest`), zadania `install` i `lint*`, automatyczny `.env` i `.venv` [plik [`.mise.toml`](../../../.mise.toml)].
- **Współpraca.** mise → uv (venv) → Ansible, pre-commit, oci-cli; ← Renovate (manager `mise`).
- **Alternatywy.** Nix flake (używany 2026-03-01 → 2026-05-03); Dev Container (nadal w `.devcontainer/`); asdf.
- **Dlaczego nie.** Powodu przejścia z Nix na mise commit nie podaje [commit [`80cebb2`](https://github.com/ThePhaseless/Interstellar/commit/80cebb2), 2026-05-03] [nieznane]. [wniosek] Flake brał narzędzia z `nixos-unstable` bez przypinania pojedynczych wersji, a mise przypina każdą i ma manager w Renovate [KB [technologie/02](technologie/02-iac-gitops-ci.md) §10].
- **Ograniczenia napotkane.** mise ładuje tylko statyczne `.env` i `.venv`; sekrety z Bitwarden wymagają `source scripts/setup-env.sh` [plik [`AGENTS.md`](../../../AGENTS.md)]. `kustomize = latest` to jedyne nieprzypięte narzędzie [wniosek]. Devcontainer nie pokrywa listy z `.mise.toml` [KB [technologie/02](technologie/02-iac-gitops-ci.md) §10].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §10.

#### 2.40 uv

- **Rola dziś.** `pyproject.toml` + `uv.lock` z `ansible-dev-tools`, `oci-cli`, `pre-commit`, `requests`; `mise run install` robi `uv sync --frozen`; w CI `astral-sh/setup-uv` [plik [`pyproject.toml`](../../../pyproject.toml)], [commit [`7a357aa`](https://github.com/ThePhaseless/Interstellar/commit/7a357aa), 2025-07-26].
- **Współpraca.** uv ← mise; → Ansible, pre-commit, oci-cli; ← Dependabot (alerty bezpieczeństwa dla `uv.lock`, mimo usunięcia `dependabot.yml`).
- **Alternatywy.** Poetry; pip-tools; pip + `requirements.txt`.
- **Dlaczego nie.** [nieznane]. [wniosek] uv zarządza też wersją Pythona i venv jednym narzędziem; repo nie ma własnego pakietu Pythona do publikacji, więc funkcje Poetry nie są potrzebne. Uwaga z KB: OpenAI ogłosiło 2026-03-19 zamiar przejęcia Astral [KB [technologie/02](technologie/02-iac-gitops-ci.md) §10].
- **Ograniczenia napotkane.** Repo nie opisuje problemów z uv [nieznane].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §10.

### D. Usługi zewnętrzne

Wspólne dla 2.41-2.48: koszty i limity planów w [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) część C.2; które z tych kont są korzeniami zaufania przy odtwarzaniu, w części B.3 tego samego pliku. Tu tylko rola, zależności i alternatywy.

#### 2.41 Bitwarden Secrets Manager

- **Rola dziś.** Jedno źródło sekretów dla Terraformu, CI i klastra. Dwa projekty: ręczny `interstellar` (store ESO `bitwarden-store`) i generowany przez Terraform `interstellar-generated` (`bitwarden-store-generated`) [plik [`SETUP.md`](../../../SETUP.md)], [plik [`Terraform/secrets.tf`](../../../Terraform/secrets.tf)]. Od PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)): projekty muszą nosić dokładnie te nazwy; 17 sekretów ręcznych zakłada się przed pierwszym `apply`, a Terraform tylko je czyta (`data "bitwarden-secrets_secret" "manual"`, `precondition` na brak klucza, `postcondition` na pustą wartość, błąd z nazwą klucza); są dwa konta maszynowe: Terraform i CI z zapisem w obu projektach oraz ESO tylko z odczytem [plik [`Terraform/bitwarden.tf`](../../../Terraform/bitwarden.tf)], [plik [`SETUP.md`](../../../SETUP.md)]. Wcześniej Terraform zakładał te 17 wpisów sam, z wartościami startowymi (`""`, `placeholder…`) i `ignore_changes = [value]`, a pierwszy `apply` na pustym projekcie kończył się błędami `postcondition` [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) B.4. Lokalnie przez `BWS_ACCESS_TOKEN` i `source scripts/setup-env.sh` [plik [`scripts/setup-env.sh`](../../../scripts/setup-env.sh)].
- **Współpraca.** Terraform zapisuje sekrety generowane (`bitwarden-secrets_secret`) i czyta ręczne → ESO czyta przez `bitwarden-sdk-server` (2.13) → Secrety Kubernetesa; GitHub Actions czyta przez `bitwarden/sm-action`; root `apps` czyta klucze API aplikacji. Od 2026-12-11 klucze API Sonarra, Radarra i Prowlarra też są sekretami generowanymi: `random_bytes` → Bitwarden → ExternalSecret `arr-api-keys` → zmienna `<APP>__AUTH__APIKEY` w podzie [plik [`Terraform/secrets.tf`](../../../Terraform/secrets.tf)], [plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]. Nic w klastrze nie zapisuje do Bitwardena [plik [`SETUP.md`](../../../SETUP.md)].
- **Alternatywy.** SOPS (szyfrowane pliki w repo); Sealed Secrets; Vault/OpenBao (własny serwer); 1Password z ESO.
- **Dlaczego nie.** Motyw nie jest zapisany [nieznane]; pytanie już jest w [pytania-do-autora](pytania-do-autora.md), sekcja Dane i kopie, „Dlaczego Bitwarden Secrets Manager, a nie SOPS…”. [wniosek] Jedno źródło dla trzech konsumentów (Terraform, CI, klaster) i generowanie haseł w Terraformie bez ich zapisu w repo; Vault/OpenBao w klastrze ginąłby razem z klastrem [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §8].
- **Ograniczenia napotkane.** Zależność od chmury i licencji SDK spoza OSI; plan Free ma 3 projekty, używane 2 [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §8]. Wartości generowane żyją też w stanie Terraformu w OCI [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) B.2.
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §8; [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) B.3, C.2.

#### 2.42 Oracle Cloud (stan Terraformu, VPS, poczta)

- **Rola dziś.** Kompartment, bucket `tf-state` na stan obu rootów, VCN i VPS `compute` (`VM.Standard.A1.Flex`, 4 OCPU / 24 GB), budżet `free-tier-guard` z alertem przy wydatku 1 jednostki waluty [plik [`Terraform/oracle.tf`](../../../Terraform/oracle.tf)]; Email Delivery (2.48). `compute` to dziś urządzenie osobiste w tailnecie, nie infrastruktura [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Współpraca.** Terraform (lokalnie i w CI) → bucket stanu (blokada przez `If-None-Match`); Postfix w klastrze → Email Delivery. Do 2026-08-20 VPS był też publicznym wejściem (HAProxy) [PR #567](https://github.com/ThePhaseless/Interstellar/pull/567), [commit [`7158f21`](https://github.com/ThePhaseless/Interstellar/commit/7158f21), 2026-08-20].
- **Alternatywy.** Dla stanu: HCP Terraform, backend `s3` (np. Cloudflare R2, Backblaze B2), backend `kubernetes`. Dla VPS: Hetzner Cloud.
- **Dlaczego nie.**
  - Backend `kubernetes`: porzucony dla rootu `apps` w commicie „recovery…” [commit [`eefc9d7`](https://github.com/ThePhaseless/Interstellar/commit/eefc9d7), 2026-06-23]; [wniosek] stan w klastrze, którym root zarządza, ginie razem z nim.
  - HCP Terraform i S3: [nieznane]. [wniosek] Konto Oracle już istniało (VPS od 2024), a natywny backend `oci` z blokadą jest w Terraformie od 1.12.0 [źródło: https://developer.hashicorp.com/terraform/language/backend/oci, dostęp 2026-12-08]. Ten sam backend był prawdopodobnie przeszkodą dla OpenTofu (2.31).
- **Ograniczenia napotkane.** Dokumentacja Always Free podaje dziś 2 OCPU / 12 GB dla A1, a `compute` ma 4 / 24; rozbieżność nierozstrzygnięta [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §7]. Blokada stanu (`412`/`404`) zatrzymuje równoległe przebiegi CI (2.31). VPS miał kolejno cztery role (WireGuard, HAProxy, proxy + compute, sam compute) [KB [technologie/01](technologie/01-platforma-i-orkiestracja.md) §7].
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §7; [technologie/02](technologie/02-iac-gitops-ci.md) §3; [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) C.2.

#### 2.43 Cloudflare (DNS publiczne)

- **Rola dziś.** Strefa `nerine.dev`: rekord CAA (tylko `letsencrypt.org`), A dla apeksu i wildcard z `proxied = false` i `ignore_changes = [content]`, SPF i DKIM poczty [plik [`Terraform/cloudflare.tf`](../../../Terraform/cloudflare.tf)], [plik [`Terraform/email.tf`](../../../Terraform/email.tf)]. Token API do wyzwań DNS-01 Traefika [plik [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml)].
- **Współpraca.** Terraform zakłada rekordy → `cloudflare-ddns` (Deployment w `utilities`) utrzymuje IP domu [plik [`Kubernetes/apps/cloudflare-ddns/deployment.yaml`](../../../Kubernetes/apps/cloudflare-ddns/deployment.yaml)] → klienci (także LAN, przez hairpin NAT) → Traefik. Traefik → API Cloudflare (rekord TXT dla Let's Encrypt).
- **Alternatywy.** deSEC; DNS u rejestratora; DNS z proxy Cloudflare (`proxied = true`) albo Cloudflare Tunnel.
- **Dlaczego nie.**
  - Proxy Cloudflare: wyłączone, bo „the Cloudflare proxy would replace the client IP that CrowdSec … match[es] on” [commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), 2026-08-21].
  - Inny dostawca DNS: [nieznane]. [wniosek] Cloudflare jest w repo od pierwszego commita (DNS-01) [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §3], a autorytatywny DNS jest w każdym planie, także darmowym [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) C.2.
- **Ograniczenia napotkane.** Brak split-horizon: bez łącza internetowego klienci w LAN nie rozwiążą nazw usług [plik [`AGENTS.md`](../../../AGENTS.md)]. `proxied = false` odsłania domowe IP i wyklucza WAF Cloudflare [wniosek, KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §5.1].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §3, §5.1.

#### 2.44 Tailscale (usługa)

- **Rola dziś.** Sieć administracyjna: ACL, tagi, klucze i DNS tailnetu jako kod [plik [`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)], [plik [`Terraform/tailscale.tf`](../../../Terraform/tailscale.tf)]; dostęp CI (`tag:ci`), Tailscale SSH, exit node na Proxmoxie, inwentarz Ansible, API-proxy Kubernetesa przez operator (2.18).
- **Współpraca.** Terraform → API Tailscale (OAuth client); GitHub Actions → tailnet → Proxmox/Talos; AdGuard → DNS tailnetu; `tailscale_device_key.infra` wyłącza wygasanie kluczy urządzeń infrastruktury.
- **Alternatywy.** Własny WireGuard (E1); Headscale (własny serwer koordynacji); NetBird; ZeroTier.
- **Dlaczego nie.** Motywu porzucenia własnego WireGuarda repo nie podaje [nieznane]; pytanie już jest w [pytania-do-autora](pytania-do-autora.md), sekcja Sieć i dostęp, „Dlaczego zrezygnowałeś z własnego tunelu WireGuard…”. [wniosek] ACL i klucze jako kod, Tailscale SSH bez zarządzania kluczami i API-proxy Kubernetesa [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §7]. Headscale: [nieznane].
- **Ograniczenia napotkane.** Wygasły klucz węzła `carbon` odciął NFS i exit node [commit [`4fe6631`](https://github.com/ThePhaseless/Interstellar/commit/4fe6631), 2026-08-18]. Dopisek `-1` do nazwy hosta po przebudowie węzła [plik [`AGENTS.md`](../../../AGENTS.md)]. Serwer koordynacji jest zamknięty i zewnętrzny; plan Personal ma limit 50 zasobów otagowanych [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §7].
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §7.

#### 2.45 Hetzner Storage Box

- **Rola dziś.** Skrzynka `interstellar-backups` z SSH, dostępem z zewnątrz, migawkami ZFS raz w tygodniu (maks. 10) jako ochroną przed klientem, który skasuje repozytorium borg [plik [`Terraform/hetzner.tf`](../../../Terraform/hetzner.tf)]. Klucz SSH i passphrase borg generuje Terraform i zapisuje w Bitwarden.
- **Współpraca.** CronJoby borg w klastrze (dane aplikacji, Loki, Mimir, Grafana) → SSH → Storage Box [plik [`Kubernetes/bootstrap/observability/backup-cronjob.yaml`](../../../Kubernetes/bootstrap/observability/backup-cronjob.yaml)]; alert „Backup Not Succeeding” przez kube-state-metrics (2.28).
- **Alternatywy.** Backblaze B2 lub inny S3 (z restic albo Kopią); kopia Longhorna do S3; drugi serwer u znajomego.
- **Dlaczego nie.**
  - Kopia Longhorna: Borg wybrany ze względu na deduplikację i kompresję [commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), 2026-06-03].
  - Hetzner zamiast S3: [nieznane]; pytanie już jest w [pytania-do-autora](pytania-do-autora.md), sekcja Dane i kopie (Borg/Hetzner). [wniosek] Storage Box obsługuje Borga natywnie przez SSH, bez pośredniej warstwy [KB [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6].
- **Ograniczenia napotkane.** Przerwany klient zostawia blokadę repozytorium, którą trzeba zdjąć `borg break-lock`; wzorce wykluczeń `fm:` nie pozwalają na ponowne włączenie ścieżki [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6, §7; [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) B.5, C.2.

#### 2.46 GitHub (repozytorium)

- **Rola dziś.** Źródło prawdy dla Argo CD (pull z `main`), hosting CI (2.36), cel Renovate (2.37); zmienna `BWS_ID` i sekret tokenu Proxmoxa zarządzane Terraformem [plik [`Terraform/github.tf`](../../../Terraform/github.tf)]. Repo publiczne [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) C.2.
- **Współpraca.** GitHub ← Argo CD (odczyt), ← Renovate (PR), → Actions → Tailscale; Terraform → API GitHub przez token GitHub App.
- **Alternatywy.** Forgejo lub Gitea na własnym serwerze; GitLab.com; Codeberg.
- **Dlaczego nie.** [nieznane]. [wniosek] Repo poza domem przetrwa awarię serwera i jest punktem startu odtwarzania (B.3 w [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md)); Forgejo w klastrze tworzyłoby zależność cykliczną (Argo CD czyta repo z klastra, który z niego powstaje). Przy temacie repatriacji to pytanie do autora (sekcja 4).
- **Ograniczenia napotkane.** `GITHUB_TOKEN` nie wystarcza do odczytu zmiennych i sekretów; pobrania z Releases w CI czasem padają z `jwt:expired` [plik [`AGENTS.md`](../../../AGENTS.md)].
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §6, §7.

#### 2.47 Let's Encrypt

- **Rola dziś.** Jeden certyfikat wildcard `nerine.dev` + `*.nerine.dev`, resolver `letsencrypt` w Traefiku z wyzwaniem DNS-01 przez Cloudflare; stan ACME w `/data/acme.json` [plik [`Kubernetes/bootstrap/traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml)]. CAA dopuszcza tylko `letsencrypt.org` [plik [`Terraform/cloudflare.tf`](../../../Terraform/cloudflare.tf)].
- **Współpraca.** Traefik → ACME Let's Encrypt; Traefik → API Cloudflare (TXT). DNS-01 nie zależy od drogi ruchu przychodzącego, więc zmiany wejścia (WireGuard, HAProxy, bezpośrednio) nie dotykały certyfikatów [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §3].
- **Alternatywy.** ZeroSSL (ACME); cert-manager zamiast ACME w Traefiku; certyfikaty z Tailscale (tylko dla nazw `*.ts.net`).
- **Dlaczego nie.**
  - Wyzwanie DNS-01: wymuszone, bo Let's Encrypt wydaje wildcard tylko przez DNS-01 [źródło: https://letsencrypt.org/docs/faq/, dostęp 2026-11-27, za KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §3].
  - cert-manager: [nieznane]. [wniosek] Jeden certyfikat dla jednej instancji Traefika nie potrzebuje osobnego kontrolera; wbudowany ACME Traefika nie obsługuje kilku instancji [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §2], więc cert-manager byłby potrzebny dopiero przy kilku replikach.
  - ZeroSSL: [nieznane].
- **Ograniczenia napotkane.** Czas życia certyfikatów się skraca: profil `tlsserver` daje 45 dni od 2026-05-13, profil domyślny przechodzi na 64 dni 2027-02-10 i na 45 dni 2028-02-16 [źródło: https://letsencrypt.org/2025/12/02/from-90-to-45.html, dostęp 2026-12-08]. [wniosek] Automatyczne odnawianie to obsługuje, ale awaria Traefika lub tokenu Cloudflare szybciej da wygasły certyfikat. `acme.json` wymaga `chmod 600` w init containerze.
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §3.

#### 2.48 OCI Email Delivery (poczta wychodząca)

- **Rola dziś.** Przekaźnik SMTP dla Postfixa w klastrze: domena, DKIM, nadawca `noreply`, poświadczenia SMTP w Terraformie; SPF i DKIM w Cloudflare; host, login i hasło SMTP trafiają do Bitwarden [plik [`Terraform/email.tf`](../../../Terraform/email.tf)]. Provider „email” nie istnieje: to zasoby `oci_email_*` providera `oracle/oci`.
- **Współpraca.** Authentik, Grafana, Immich → Postfix (*arr od 2026-02-26 tylko Discord [commit [`de7b99c`](https://github.com/ThePhaseless/Interstellar/commit/de7b99c), 2026-02-26]) (`Kubernetes/apps/postfix/`) → OCI Email Delivery → odbiorcy [KB [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §11]. Skrzynek odbiorczych nie ma w domu: [`docs/email-provider-research.md`](../../email-provider-research.md) zakłada „No self-hosting” i traktuje OCI jako nadawcę.
- **Alternatywy.** Amazon SES; Brevo; SMTP Gmaila (używany w E1 przez Authelię); własny serwer pocztowy.
- **Dlaczego nie.**
  - Własny serwer: [nieznane] dla poczty wychodzącej. Dokument [`docs/email-provider-research.md`](../../email-provider-research.md) wyklucza self-hosting tylko dla skrzynek odbiorczych i przyjmuje OCI jako już używanego nadawcę; powodu wyboru OCI nie podaje.
  - SES, Brevo, Gmail: [nieznane]. [wniosek] Konto Oracle już istniało, a Email Delivery w Always Free daje 100 wiadomości dziennie i do 3000 miesięcznie [źródło: https://blogs.oracle.com/apex/free-oci-email-for-apex, dostęp 2026-12-08]; SES kosztuje 0,10 USD za 1000 wiadomości [źródło: https://aws.amazon.com/ses/pricing/, dostęp 2026-12-08].
- **Ograniczenia napotkane.** Repo nie opisuje problemów z dostarczaniem [nieznane]. Limit darmowy podany tylko z bloga Oracle, cena powyżej limitu nie została sprawdzona.
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §11; [odtwarzanie-i-koszty](odtwarzanie-i-koszty.md) C.2.

## 3. Zestawienie

Typ dowodu dotyczy powodu odrzucenia głównej alternatywy: **repo** (plik lub komentarz w nim), **commit**/**PR** (zapisany powód), **KB** (ustalenie z innego pliku bazy), **[wniosek]** (nikt nie zapisał powodu; uzasadnienie z dokumentacji lub z układu repo).

| # | Komponent | Rola w jednym zdaniu | Główna alternatywa | Powód niewybrania | Typ dowodu |
|---|---|---|---|---|---|
| 2.1 | Proxmox VE | hypervisor z ZFS i NFS na `carbon` | XCP-ng | LXC, ZFS i NFS na jednym hoście | [wniosek] |
| 2.2 | ZFS | pule danych i systemu, sumy kontrolne, migawki | mdadm + ext4 | commit bez motywu; integralność danych | [wniosek] |
| 2.3 | NFS + statyczne PV | media i pobrane pliki dla podów | `nfs-csi` | katalogi UUID zamiast znanych ścieżek | commit |
| 2.4 | mergerfs | unia NVMe + HDD dla pobierania | pobieranie wprost na HDD | 32-37 ms opóźnienia, spadek do < 2 MB/s | commit |
| 2.5 | hd-idle + strojenie mocy | usypianie HDD i oszczędzanie energii hosta | TLP dla dysków | 36 tys. cykli start/stop, hd-idle już steruje | commit |
| 2.6 | Talos Linux | niezmienny system węzłów, sterowany API | k3s w LXC | plan: „immutable, API-driven” | commit |
| 2.7 | Kubernetes | orkiestracja wszystkich usług | docker-compose | motyw nie zapisany | [wniosek] |
| 2.8 | Cilium | CNI, kube-proxy, NetworkPolicy, Hubble | Flannel + kube-proxy | tabela przed/po: IP klienta, logi, widoczność | PR |
| 2.9 | Cilium LB-IPAM | adresy LoadBalancer i ogłoszenia L2 | MetalLB | migracja przetestowana, motyw nie wprost | PR + [wniosek] |
| 2.10 | MetalLB | pozostałość, nie wdrożony | (następca: 2.9) | usunięty w migracji na Cilium | commit |
| 2.11 | CoreDNS + override | DNS w klastrze | wpis `hosts` w Corefile | reguła: `hostAliases` tylko tam, gdzie trzeba | commit + repo |
| 2.12 | Argo CD | GitOps pull z `main` | Flux CD | brak GUI w Flux | [wniosek] |
| 2.13 | ESO | sekrety z Bitwarden do klastra | Bitwarden `sm-operator` | niezależność od dostawcy, status operatora niejasny | [wniosek] |
| 2.14 | Longhorn | replikowane wolumeny aplikacji | Rook-Ceph | motyw nie zapisany | [wniosek] |
| 2.15 | Traefik | reverse proxy, TLS, wtyczki | ingress-nginx | ciągłość od compose i k3s | [wniosek] |
| 2.16 | Authentik | SSO, OIDC, forward-auth | Authelia | commit bez motywu | [wniosek] |
| 2.17 | CrowdSec | bany, WAF (AppSec) w Traefiku | fail2ban | per host, bez wspólnej reputacji | [wniosek] |
| 2.18 | Operator Tailscale | API-proxy Kubernetesa przez tailnet | bezpośrednie API przez tailnet | tożsamość z tailnetu zamiast certyfikatów | [wniosek] |
| 2.19 | Reloader | restart podów po zmianie konfiguracji | adnotacje per aplikacja | zmiany nie docierały do podów | commit |
| 2.20 | metrics-server | API `metrics.k8s.io`, `kubectl top` | prometheus-adapter | cel wprost: `kubectl top`; adapter wiązałby API z Mimirem | commit + [wniosek] |
| 2.21 | Intel GPU plugin + NFD | GPU dla Jellyfina | Intel Device Plugins Operator | bez zależności od cert-manager | commit |
| 2.22 | generic-device-plugin | USB drukarki jako zasób | pod uprzywilejowany | motyw nie zapisany | [wniosek] |
| 2.23 | Grafana | dashboardy i alerty | Perses | motyw nie zapisany | [wniosek] |
| 2.24 | Loki | magazyn logów | VictoriaLogs | spójność ze stosem Grafana Labs | [wniosek] |
| 2.25 | Mimir | magazyn metryk (90 dni) | Prometheus | spójność ze stosem Grafana Labs | [wniosek] |
| 2.26 | Alloy | zbieranie metryk | Prometheus agent | motyw nie zapisany | [wniosek] |
| 2.27 | Promtail | zbieranie logów (po EOL) | Alloy | migracja niezrobiona | [wniosek] |
| 2.28 | kube-state-metrics | metryki stanu obiektów | kube-prometheus-stack | przyniósłby Prometheusa | [wniosek] |
| 2.29 | node-exporter | metryki węzłów | `prometheus.exporter.unix` w Alloy | motyw nie zapisany | [wniosek] |
| 2.30 | talos-kmsg-shipper | log jądra do Loki | ręczne `talosctl dmesg` | każda diagnoza była ręczną sesją | commit |
| 2.31 | Terraform | VM, Talos, chmury jako kod | OpenTofu | brak backendu `oci` w OpenTofu (drugi epizod) | KB + [wniosek] |
| 2.32 | Providery Terraform | 18 różnych providerów (20 deklaracji) w dwóch rootach | różne (tabela 2.32) | w większości nie zapisany | [wniosek] |
| 2.33 | Root `Terraform/apps/` | konfiguracja aplikacji w klastrze | jeden root | provider zależny od zasobu z tego samego planu | KB + [wniosek] |
| 2.34 | Ansible | konfiguracja hosta `carbon` | Salt | bezagentowy, jeden host | [wniosek] |
| 2.35 | Kustomize + Helm | render manifestów i chartów | Helm jako warstwa główna | łaty na wyjściu chartów | [wniosek] |
| 2.36 | GitHub Actions | CI: lint, plan, apply | Forgejo Actions | CI poza domem przeżywa awarię serwera | [wniosek] |
| 2.37 | Renovate | aktualizacje zależności | Dependabot | „was only watching devcontainers” | PR |
| 2.38 | pre-commit | kontrole przy commicie | lefthook | Python już jest przez uv | [wniosek] |
| 2.39 | mise | wersje narzędzi, zadania, `.env` | Nix flake | commit bez motywu; przypinanie wersji | [wniosek] |
| 2.40 | uv | zależności Pythona | Poetry | brak pakietu do publikacji | [wniosek] |
| 2.41 | Bitwarden SM | źródło sekretów | SOPS | jedno źródło dla trzech konsumentów | [wniosek] |
| 2.42 | Oracle Cloud | stan Terraformu, VPS, poczta | backend `kubernetes` (stan) | stan ginąłby z klastrem | commit + [wniosek] |
| 2.43 | Cloudflare | DNS publiczne, DNS-01 | inny dostawca DNS (deSEC, rejestrator) | Cloudflare od pierwszego commita, DNS w darmowym planie; osobno zapisany powód `proxied = false` | [wniosek] (+ commit dla proxy) |
| 2.44 | Tailscale | sieć administracyjna | własny WireGuard | ACL i klucze jako kod | [wniosek] |
| 2.45 | Hetzner Storage Box | cel kopii borg | Backblaze B2 lub inny S3 | natywny Borg przez SSH; osobno zapisany powód Borg zamiast kopii Longhorna | [wniosek] (+ commit dla Borga) |
| 2.46 | GitHub | repozytorium, źródło GitOps | Forgejo u siebie | repo poza domem do odtwarzania | [wniosek] |
| 2.47 | Let's Encrypt | certyfikat wildcard | ZeroSSL | DNS-01 wymagany dla wildcard; wybór CA nie zapisany | [wniosek] |
| 2.48 | OCI Email Delivery | przekaźnik SMTP | Amazon SES | konto Oracle już było, darmowy limit | [wniosek] |

## 4. Od autora

Decyzje bez zapisanego motywu. Pytania, które już są w [pytania-do-autora](pytania-do-autora.md), są wskazane przez sekcję i pierwsze słowa.

Już zadane (bez powtarzania):

- Proxmox (2.1): sekcja Platforma, „Kiedy (między 2024-01 a 2025-03) i dlaczego serwer przeszedł…”.
- ZFS (2.2): sekcja Dane i kopie, „Dlaczego w 2024-03 zastąpiłeś mdadm…”.
- `nfs-csi` (2.3): sekcja Dane i kopie, „Dlaczego 2026-02-20 … zrezygnowałeś z `nfs-csi`…”.
- Kubernetes zamiast compose (2.7): sekcja Platforma, „Co w lipcu 2025 przesądziło…”.
- Talos (2.6): sekcja Platforma, „Co skłoniło do przejścia z k3s w LXC na Talosa…”; trzy control-plane: „Dlaczego trzy węzły control-plane…”.
- Cilium (2.8, 2.9): sekcja Sieć i dostęp, „Dlaczego w 2026-12 przeszedłeś na Cilium…”.
- Argo CD (2.12): sekcja IaC i CI, „Dlaczego Argo CD, a nie Flux CD?”.
- Longhorn (2.14): sekcja Dane i kopie, „Dlaczego Longhorn, a nie Rook-Ceph…”.
- Traefik (2.15): sekcja Sieć i dostęp, „Dlaczego pierwotnie wybrałeś Traefika…”.
- Authentik (2.16): sekcja Uwierzytelnianie, „Dlaczego 2025-02-12 Authelię i LLDAP zastąpił Authentik…” oraz „Dlaczego w nowym klastrze 2026-02-01 najpierw postawiłeś oauth2-proxy…”.
- GPU (2.21): sekcja Sprzęt i koszty, „Jaką kartę NVIDIA miał serwer…”.
- Mimir i Alloy (2.25, 2.26): sekcja Dane i kopie, „Jak monitorowałeś serwer przed 2026-02?…”; Promtail (2.27): „Czy planujesz migrację z Promtaila…”; monitoring zewnętrzny: „Czy dopuszczasz, że przy awarii całego klastra alerty nie wyjdą…”.
- OpenTofu (2.31): sekcja IaC i CI, „Skąd pochodziły pliki Terraform z 2025-07-26?…” i „Dlaczego 2026-02-01 przeszedłeś na OpenTofu…”.
- `bpg/proxmox` (2.32): sekcja IaC i CI, „Dlaczego przy migracji na Talosa zmieniłeś provider…”; provider Jellyfina: „Czy provider Terraform `ThePhaseless/jellyfin` napisałeś sam…”.
- Stan `apps` w OCI (2.33, 2.42): sekcja IaC i CI, „Czy przeniesienie stanu `Terraform/apps`…”.
- Nix i mise (2.39): sekcja IaC i CI, „Dlaczego w marcu 2026 wprowadziłeś Nix flake…”.
- Bitwarden (2.41): sekcja Dane i kopie, „Dlaczego Bitwarden Secrets Manager, a nie SOPS…”.
- Oracle (2.42): sekcja Najpierw, „Czy konto Oracle Cloud jest w trybie Free Tier…”.
- Tailscale (2.44): sekcja Sieć i dostęp, „Dlaczego zrezygnowałeś z własnego tunelu WireGuard…”; plany usług: sekcja Sprzęt i koszty, „Na jakich planach są Cloudflare, Tailscale i Bitwarden…”.
- Hetzner i Borg (2.45): sekcja Dane i kopie, „Dlaczego Borg z Hetzner Storage Box…”.
- Korzenie zaufania (2.41-2.46): sekcja Najpierw, „Na wypadek utraty domu…”.

Nowe (jeszcze ich nie ma w [pytania-do-autora](pytania-do-autora.md)):

- [ ] Dlaczego w 2024 wybrałeś CrowdSec, a nie fail2ban? (2.17)
- [ ] Dlaczego charty Helm renderuje Kustomize (`helmCharts:`), a nie `helm install` albo źródła Helm w aplikacjach Argo CD? (2.35)
- [ ] Dlaczego w 2024-07 dodałeś Renovate, skoro był już Dependabot? (2.37)
- [ ] Czy rozważałeś trzymanie repo i CI u siebie (Forgejo, Woodpecker), skoro praca jest o repatriacji usług? Co przesądziło o GitHubie? (2.36, 2.46)
- [ ] Dlaczego DNS w Cloudflare, a nie u rejestratora albo w deSEC? (2.43)
- [ ] Dlaczego do wysyłki poczty OCI Email Delivery, a nie Amazon SES, Brevo czy SMTP Gmaila z czasów Authelii? (2.48)
- [ ] Dlaczego stan głównego rootu Terraform w OCI Object Storage, a nie w HCP Terraform albo w backendzie `s3`? (2.42)
- [ ] Dlaczego `kubectl` idzie przez API-proxy operatora Tailscale, a nie wprost na API server węzłów przez tailnet? (2.18)
- [ ] Dlaczego External Secrets Operator, a nie operator Bitwardena (`sm-operator`)? (2.13)
- [ ] Dlaczego drukarka trafia do poda przez generic-device-plugin, a nie przez pod uprzywilejowany z `/dev/bus/usb`? (2.22)
- [ ] Dlaczego hd-idle, a nie wewnętrzny zegar uśpienia dysków (`hdparm -S`)? (2.5)
- [ ] Dlaczego uv, a nie Poetry albo pip-tools? (2.40)
- [ ] Dlaczego Ansible, a nie inny system konfiguracji (Salt, Puppet) albo same skrypty? (2.34)
- [ ] Dlaczego Loki, a nie VictoriaLogs albo OpenSearch? Czy liczyła się spójność ze stosem Grafana Labs? (2.24)
- [ ] Dlaczego log jądra wysyła własny DaemonSet, a nie wbudowane w Talosa `talos.logging.kernel` / `machine.logging.destinations`? (2.30)
