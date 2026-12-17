# Projekt

## Warstwy

### Warstwy abstrakcji

Aktualna implementacja projektu ma 5 warstw (rysunek \ref{fig:warstwy}), gdzie każde następne poziomy korzystają z poprzednich:

1. Host fizyczny: `carbon` z Proxmoxem
    - Konfigurowany przez Ansible
    - Serwer NFS 4.2
    - Zarządzany przez Terraform
    - AMD Ryzen 9 3950X
    - Intel Arc B580
    - 64GB DDR4
    - 5x3TB HDD
    - 2x1TB + 256GB SSD
2. Zasoby dyskowe i pamięciowe: ZFS oraz serwer NFS
    - Macierze ZFS:
      - mirror SSD 1TB - `rpool` - dla systemu Proxmox
      - RAIDZ1 HDD - `Storage` - jeden dysk można stracić bez utraty danych
    - SSDStage - Pełny dysk jako cache do pobrania danych. Minimalizuje czas pracy dysków HDD
    - `/srv/downloads` - zunifikowany, przy pomocy `mergerfs`, folder łączący `SSDStage` oraz `Storage` z priorytetem zapisu na `SSDStage`
3. Maszyny wirtualne: 3 maszyny Talos Linux `talos-1` - `talos-3`
    - `talos-1` dostaje GPU Intel Arc
    - `talos-2` dostaje drukarkę USB - przeznaczenie poza zakresem pracy
    - 120GB z `rpool` na wolumeny PVC Kubernetes
    - 64GB z `rpool` na system
    - 192.168.1.\<VMID\> (np. 192.168.1.110)
4. Klaster Kubernetes
    - Wirtualne adresy IP dla serwisów z Cilium 192.168.1.11–20
    - Każda maszyna jest jednocześnie kontrolerem i workerem w klastrze
    - Wspólny wirtualny IP klastra bez potrzeby odpytywania konkretnej maszyny
    - Nieparzysta liczba 3 węzłów pozwala utrzymać większość 2 przy rozjechanym stanie klastra (np. po restarcie albo aktualizacji)
5. Serwisy podzielone na tzw. Namespace'y

gdzie występują następujące zależności:

- 1->3: Zasoby CPU, RAM, urządzenia GPU i USB oraz połączenie sieciowe
- 2->3: Dyski przypisane dla węzłów, na których trzymane są repliki wolumenów serwisów
- 2->4: Wspólny dysk sieciowy NFS na duże pliki dla klastra gdzie pody mają bezpośredni dostęp
- 3->4: Klaster stworzony z węzłów z maszyn wirtualnych
- 4->5: Dane do metryk z logami, sieć Cilium, sekrety, internet oraz wolumeny

![Warstwy systemu od sprzętu do aplikacji](figures/warstwy.tex){#fig:warstwy}

### Aplikacje

Aby infrastruktura logiczna założeń działała dobrze z serwisami w klastrze trzeba było również stworzyć łączniki pomiędzy klastrem a warstwami wyżej:

- Platforma:
  - `kube-system`
    - Sieć: Cilium pomiędzy podami, Cilium LB - wirtualne adresy IP w sieci lokalnej
    - Urządzenia: `generic-device-plugin` (USB)
    - Utrzymanie: descheduler
  - `intel-device-plugins`, `node-feature-discovery` - urządzenia: `intel-gpu-operator` (GPU)
  - `tailscale` - sieć: operator Tailscale, dostęp spoza sieci lokalnej
  - `traefik`, `crowdsec`, `authentik` - wejście: Traefik, CrowdSec, Authentik
  - `longhorn-system` - miejsce na dane: wolumeny Longhorn
  - `external-secrets` - sekrety: External Secrets Operator ze źródłem Bitwarden Secrets Manager
  - `argocd` - utrzymanie: ArgoCD
  - `reloader` - utrzymanie: Reloader
  - `observability` - obserwacja: Grafana, Loki, Mimir, Alloy, Promtail, `talos-kmsg-shipper`, `node-exporter`
- Serwisy:
  - `media`: Jellyfin, Sonarr, Seerr
  - `utilities`: copyparty, Immich, borgbackup
  - `home`: AdGuard Home
  - `printing`: Pagewire
  - `pelican`: Pelican
  - `pelican-servers`: Serwery gier, np. Valheim
- Pod Security: `baseline`, wyjątek `printing` - `privileged` (USB)

## Przepływ zmian z kodu do systemu

![Przepływ zmiany od repozytorium do infrastruktury](figures/przeplyw.tex){#fig:przeplyw}
