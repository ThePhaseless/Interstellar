# Projekt

## Warstwy

Aktualna implementacja projektu ma 5 warstw (rysunek \ref{fig:warstwy}), gdzie każde następne poziomy korzystają z poprzednich:

1. Host fizyczny: `carbon` z Proxmoxem
2. Zasoby dyskowe i pamięciowe: ZFS oraz serwer NFS
3. Maszyny wirtualne: 3 maszyny Talos Linux
4. Klaster Kubernetes
5. Serwisy podzielone na tzw. Namespace'y

gdzie występują następujące zależności:

- 1->3: Zasoby CPU, RAM, urządzenia GPU i USB oraz połączenie sieciowe
- 2->3: Dyski przypisane dla węzłów, na których trzymane są repliki wolumenów serwisów
- 2->4: Wspólny dysk sieciowy NFS na duże pliki dla klastra gdzie pody mają bezpośredni dostęp
- 3->4: Klaster stworzony z węzłów z maszyn wirtualnych
- 1,2,4->5: Dane do metryk z logami

![Warstwy systemu od sprzętu do aplikacji](figures/warstwy.tex){#fig:warstwy}



![Przepływ zmiany od repozytorium do infrastruktury](figures/przeplyw.tex){#fig:przeplyw}
