# Projekt

## Warstwy

### Warstwy abstrakcji

Aktualna implementacja projektu ma 5 warstw (rysunek \ref{fig:warstwy}), gdzie każda następna korzysta z poprzednich.

#### Host fizyczny

To komputer stacjonarny z zainstalowanym Proxmoxem z nazwą sieciową `carbon`. Jest konfigurowany przez Ansible oraz służy jako bezpośredni serwer do NFS 4.2 a maszyny wirtualne są tworzone głównie przez Terraform. Specyfikacja komputera to:

- Procesor: AMD Ryzen 9 3950X
- Karta graficzna: Intel Arc B580
- RAM: 64GB DDR4
- Dyski twarde: 5x3TB
- Dyski SSD: 2x1TB + 256GB

#### Dyski

Część dysków została przypisana do macierzy ZFS. Zostały stworzone 2 takie macierze:

- Dwa dyski SSD 1TB - mirror `rpool` - dla systemu Proxmox
- 5 dysków HDD 3TB - RAIDZ1 `Storage` - jeden dysk można stracić bez utraty danych

Powstała również pula ZFS `SSDStage`, zunifikowana przez `mergerfs` z pulą `Storage` z priorytetem zapisu na SSD, jako `/srv/downloads`. To miejsce stworzone do pobierania większych plików albo pobierania przy wolnym połączeniu, aby zminimalizować czas włączenia dysków HDD i tym samym zmniejszyć użycie prądu.

#### Maszyny wirtualne

Na Proxmoxie postawiono przy pomocy Terraforma 3 maszyny Talos Linux `talos-1`, `talos-2` oraz `talos-3`. Do `talos-1` przypisano kartę graficzną wymienioną w specyfikacji, natomiast do `talos-2` przypisana została drukarka USB - przeznaczenie poza zakresem pracy. Każda z maszyn otrzymała 120GB z `rpool` na wolumeny PVC Kubernetes oraz 64GB z `rpool` na system. Do każdej z maszyn można również połączyć się m.in. przez lokalny adres IP zależny od ID maszyny - 192.168.1.\<VMID\> (np. 192.168.1.110)

#### Klaster Kubernetes

Aby nie uzależniać adresu IP od maszyny, na której działa serwis, stworzono dla serwisów wirtualne adresy IP przez Cilium w zakresie `192.168.1.11–20`. Z tego samego powodu wybrano również wspólny wirtualny IP klastra do API `192.168.1.100`. Ustawiono również, że każda maszyna jest jednocześnie kontrolerem i workerem w klastrze. Nieparzysta liczba 3 węzłów pozwala utrzymać większość (2 z 3) przy niedostępności jednego węzła (np. podczas restartu albo aktualizacji).

#### Aplikacje

Serwisy, czyli inaczej aplikacje, uruchamiane są wewnątrz klastra oraz podzielono je na tzw. Namespace'y, czyli rozdzielone logiczne przestrzenie.

### Zależności

- Host fizyczny -> Maszyny wirtualne: Zasoby CPU, RAM, urządzenia GPU i USB oraz połączenie sieciowe
- Dyski -> Maszyny wirtualne: Dyski przypisane dla węzłów, na których trzymane są repliki wolumenów serwisów
- Dyski -> Klaster Kubernetes: Wspólny dysk sieciowy NFS na duże pliki dla klastra gdzie pody mają bezpośredni dostęp
- Maszyny wirtualne -> Klaster Kubernetes: Klaster stworzony z węzłów z maszyn wirtualnych
- Klaster Kubernetes -> Serwisy: Dane do metryk z logami, sieć Cilium, sekrety, internet oraz wolumeny

![Warstwy systemu od sprzętu do aplikacji](figures/warstwy.tex){#fig:warstwy}

### Aplikacje

Aby infrastruktura logiczna założeń działała z serwisami w klastrze trzeba było również stworzyć łączniki pomiędzy klastrem a warstwami wyżej:

- Platforma:
  - `kube-system`
    - Sieć: Cilium pomiędzy podami, Cilium LB - wirtualne adresy IP w sieci lokalnej
    - Urządzenia: `generic-device-plugin` (USB)
    - Utrzymanie: descheduler
  - `observability` - obserwacja:
    - Grafana, Loki, Mimir, Alloy, Promtail
    - `talos-kmsg-shipper`, `node-exporter`
  - Po jednym komponencie, w namespace o jego nazwie:
    - Sieć: operator Tailscale - dostęp spoza sieci lokalnej
    - Wejście: Traefik, CrowdSec, Authentik
    - Miejsce na dane: wolumeny Longhorn (`longhorn-system`)
    - Sekrety: External Secrets Operator ze źródłem Bitwarden Secrets Manager
    - Urządzenia: `intel-gpu-operator` (GPU, `intel-device-plugins`)
    - Utrzymanie: Argo CD, Reloader
- Serwisy:
  - `media`: Jellyfin, Sonarr, Seerr
  - `utilities`: copyparty, Immich, borgbackup
  - Po jednej aplikacji:
    - `home` (AdGuard Home), `printing` (Pagewire)
    - `pelican` (Pelican), `pelican-servers` (serwery gier, np. Valheim)
  - Pod Security: `baseline`, wyjątek `printing` - `privileged` (USB)

## Przepływ zmian z kodu do systemu (F4, N3)

Wcześniej wspomniane IaC wymaga jednego źródła kodu. Aktualny system używa autorskiego repozytorium GitHub <https://github.com/ThePhaseless/Interstellar>.

W momencie gdy deweloper potrzebuje wprowadzić zmiany do systemu, wystarczy je zapisać i wypchnąć przy pomocy gita. W zależności od ich rodzaju (rysunek \ref{fig:przeplyw}) nastąpi jedna z 3 rzeczy.

### Terraform

Jeżeli zmiana dotyczyła Terraforma, automatycznie uruchamia się workflow GitHub Actions, który wykonuje `terraform plan -out=tfplan` a następnie jeżeli istnieją zmiany do zaaplikowania, wdraża je przy pomocy `terraform apply tfplan`

Analogicznie implementowane są zmiany w podfolderze Terraforma `Terraform/apps/` dedykowanym aplikacjom już działającym na klastrze, takim jak Sonarr, Jellyfin, AdGuard Home.

### Ansible

Jeżeli zmiana dotyczy Ansible, automatycznie uruchamia się workflow GitHub Actions oraz zestawy instrukcji wykonują się na wyznaczonych maszynach przez SSH używając Tailscale, tam gdzie to możliwe.

### Kubernetes

Jeżeli zmiana dotyczy zasobów Kubernetes, GitHub Actions tylko sprawdza poprawność manifestów, bez wdrażania. Zamiast tego Argo CD okresowo zaciąga zmiany z w.w. repozytorium i po wykryciu zmian aplikuje je z następującymi ustawieniami:

- `app-of-apps` (nadrzędny zasób Argo CD) obejmuje cały folder `Kubernetes/` wraz ze wszelkimi serwisami w nim zawartymi
- opcja `prune: true`: usuwa obiekty, których nie ma w gicie
- opcja `selfHeal: true`: cofa zmiany ręczne wprowadzone w klastrze
- wyjątki:
  - Cilium (bez Load Balancera) oraz samo Argo CD - ze względu na specyfikę zależności, są one utrzymywane przez terraforma
  - serwery gier w namespace `pelican-servers` - tworzone przez Pelicana (panel do serwerów gier), co pozwala pominąć definicje tymczasowych serwerów w gicie

![Przepływ zmiany od repozytorium do infrastruktury](figures/przeplyw.tex){#fig:przeplyw}

Warto tutaj zauważyć, że dryf Terraforma i Ansible jest poprawiany tylko w momencie integracji zmian w przeciwieństwie do Argo CD który stale monitoruje stan i go koryguje.

## Sieć i dostęp

Aby można było dostać się do serwisów z internetu (rysunek \ref{fig:dostep}), został utworzony rekord DNS na zakupioną domenę `nerine.dev`. Warto zaznaczyć, że ruch taki może być przenoszony przez proxy Cloudflare'a dla zwiększonego bezpieczeństwa. Z tej opcji jednak zrezygnowano na rzecz CrowdSec (blokowanie szkodliwych adresów IP). Dzięki temu, ruch zewnętrzny idzie bezpośrednio do serwera i widoczne są wszystkie adresy IP z których przychodzą zapytania sieciowe.

Do sieci domowej przypisany jest publiczny, ale jednak zmienny adres IP. Z tego powodu potrzebny jest również serwis `cloudflare-ddns`, który okresowo sprawdza i przypisuje aktualny adres w Cloudflare DNS podczas gdy terraform tylko tworzy rekordy z wartością wstępną.

W routerze domowym stworzono również ręcznie regułę na otwarcie oraz przekierowanie portów 80 i 443 na IP rozgłaszane przez Cilium dla reverse proxy - Traefika, który również zarządza szyfrowaniem TLS przez Let's Encrypt, więc ruch wewnątrz klastra nie jest szyfrowany a serwisy dostają zwykły ruch HTTP bez TLS.

Osoby z sieci lokalnej nie mają żadnego lokalnego specjalnego przekierowania. Router zawraca ich ruch na adres publiczny (hairpin NAT) bez wychodzenia do internetu, dzięki czemu łącze do serwera ma prędkość niezależną od prędkości internetu.

![Droga żądania do usług: publiczna i administracyjna](figures/dostep.tex){#fig:dostep}

## Utrzymanie i aktualizacje

Ważną częścią systemu jest oprogramowanie Renovate. Pozwala na tworzenie propozycji zmian w kodzie (tzw. Pull Requestów) z opcją automatycznego wdrażania przy spełnionych warunkach. Aktualnie Renovate tworzy propozycje aktualizacji kontenerów, wersji Talos Linux, chartów Helma, dostawców Terraform oraz GitHub Actions na następujących zasadach:

- min. 3 dni po wyjściu wersji
- bez automatycznych aktualizacji, jeżeli zmienia się wersja "ważna" (major)
- bez automatycznych aktualizacji minorów Kubernetesa (wersja zależna od Talosa), Ciliuma (CNI wymienia się na każdym węźle), authentika, Longhorna i Grafany (migracje bez możliwości powrotu) oraz każdej wersji wtyczki CrowdSec w Traefiku (błąd wtyczki wyłącza wszystkie trasy do serwisów)

## Bezpieczeństwo dostępu (F2)

Dostęp do serwisów przez przeglądarkę jest zabezpieczony na paru płaszczyznach:

- Szkodliwe IP ze znanej listy, na bieżąco aktualizowanej przez CrowdSec, nigdy nie są wpuszczane
- Ruch sieciowy przychodzący do serwisów jest domyślnie zabroniony, a dozwolony na poziomie każdej aplikacji na konkretnych portach
- WAF (_Web Application Firewall_), który weryfikuje lokalnie zawartość zapytań na podstawie schematów w CrowdSec
- limit 500 jednoczesnych zapytań do każdej usługi
- Każde nowe konto na Authentiku musi zostać potwierdzone przez dowolnego członka z grupy `admins`
- Osoba niezalogowana przenoszona jest na stronę logowania dzięki pośrednikowi `authentik` z następującymi wyjątkami:
  - Jellyfin i Immich mają własne logowanie, również używające Authentika w postaci OIDC
  - Copyparty na ścieżce `/public` - zawiera pliki kompletnie publiczne, żeby dowolna osoba w internecie mogła je pobrać
  - serwery gier na portach 25565–25600, przekierowanych w routerze na adres `192.168.1.13`, z pominięciem Traefika, CrowdSec i Authentika

Dostęp może również zostać przypisany na podstawie grup dowolnie je mieszając. Aktualnie dostępne są grupy:

- admins - administratorzy projektu
- vips - zaufane osoby bez dostępu do najbardziej kluczowych serwisów
- watchers - osoby z dostępem do Jellyfin
- writers - osoby z możliwością wgrywania plików do Copyparty
- photos - osoby z dostępem do tworzenia własnego konta w Immich
- gamers - osoby zarządzające serwerami gier

## Administracja i dostęp do klastra (F3)

Wszelkie następujące porty są dostępne tylko w sieci lokalnej oraz sieci prywatnej Tailscale. Tylko autoryzowane urządzenia Tailscale oraz, w sieci lokalnej, osoby z poświadczeniami mogą łączyć się do tych zasobów. Zasady dotyczące dostępu administracyjnego do API i SSH:

- Proxmox: panel na porcie `8006` oraz SSH na porcie `22`, autoryzowany przez usługę Tailscale SSH
- Talos: API na porcie `50000`
- Kubernetes: API na porcie `6443` przez IP Tailscale lub lokalny adres wirtualny `192.168.1.100`

Zasady dostępów i tagi urządzeń Tailscale zarządzane są przez Terraforma poprzez utrzymywanie ich w zgodności z plikiem `Tailscale/policy.hujson` w repozytorium:

- nieotagowane urządzenia właściciela mają dostęp do każdej maszyny na każdym porcie
- nieotagowane urządzenia właściciela mają dostęp do klastra przez pośrednika - operatora Tailscale w klastrze ze wszelkimi uprawnieniami
- tag `ci` dla maszyn GitHub Actions z dostępem tylko do hosta Proxmox, maszyn wirtualnych z Talosem i usługi DNS
- Maszyny udostępnione innym użytkownikom Tailscale domyślnie mogą być użyte na porcie 53 - DNS dla AdGuard Home
- usługa Funnel (publiczne wystawianie serwisów przez Tailscale) jest wyłączona dla infrastruktury (węzły, usługi, Proxmox)

## Dane (N1)

Zgodnie z zasadą w tym projekcie, dane generowane przez użytkowników powinny pozostać kompletnie prywatne, więc pliki, zdjęcia oraz bazy danych powinny zostać trzymane tylko w domu, na swoich dyskach lub w postaci zaszyfrowanej jako kopia zapasowa w chmurze. Sekrety są trzymane w BWS, skąd pobiera je klaster. Dostęp do nich mają tylko te serwisy zewnętrzne, które ich potrzebują, jak GitHub Actions lub OCI Object Storage ze stanem Terraforma, który i tak jest szyfrowany po ich stronie.

Należy pamiętać, że od zasady prywatności obowiązują wyjątki (podrozdział \ref{sec:wymagania}).

## Kopia zapasowa (F5)

Pomimo częściowego zastosowania technik poprawnej wytrzymałości danych, takich jak repliki Longhorna oraz RAIDZ, nie można traktować ich jako poprawną kopię zapasową, ponieważ ciągle uzależnione są od tej samej puli dysków i miejsca fizycznego. Na wzór metody 3-2-1, wprowadzono jej uproszczoną wersję, 2-2-1, gdzie są tylko 2 kopie danych ale ciągle na 2 różnych mediach i 1 poza domem w postaci lokalnych dysków HDD i SSD oraz przestrzeni sieciowej na Hetznerze. Nad kopiami czuwają również powiadomienia na Grafanie informujące o braku udanego backupu od 36 godzin. Z kopii celowo wykluczono dane, które mogą zostać odtworzone, np. biblioteka mediów, miniatury i przekodowane filmy w Immich.

Aktualnie na Hetzner Storage Box zapisywane są dane codziennie, w godzinach 3:00 - 5:00:

- 03:00: zdjęcia użytkowników Immich, pliki osobiste, skany dokumentów, zrzuty baz danych narzędziami Postgresa
- 03:30–03:50: Mimir, Grafana, Loki, certyfikaty TLS Traefika, CrowdSec;
- 04:00: konfiguracje aplikacji mediów - tylko wolumeny z włączoną flagą kopii zapasowej;
- 04:30: AdGuard - przez sposób działania, musi zostać wyłączony na czas kopii
- 04:45: panel Pelican
- 05:00: serwery gier Pelicana

Trzymane są kopie z ostatnich:

- 7 dni
- 4 tygodni
- 6 miesięcy

Hetzner również posiada darmowe migawki, skonfigurowane cotygodniowo, dostępne przez SSH tylko do odczytu, więc nawet w przypadku wycieknięcia klucza SSH, w najgorszym przypadku utracone zostaną dane tylko z ostatniego tygodnia.

## Sekrety (N2)

Jak wspomniano wyżej, wszelkie sekrety klastra ustawiane przez człowieka lub Terraforma powinny być zapisywane i pobierane tylko z Bitwarden Secrets Manager. Wyjątkiem jest tutaj sam token dostępu do BWS, który jest unikatowy dla każdego urządzenia które odczytuje sekrety. Takimi urządzeniami są głównie:

- External Secrets Operator w klastrze
- GitHub Actions CI runner
- Komputer dewelopera

Zapewniony został również brak sekretów w aktualnym kodzie dzięki narzędziom stworzonym do wykrywania sekretów z historii git oraz blokadzie wypchnięcia, gdy zmiana może zawierać w sobie sekret.
