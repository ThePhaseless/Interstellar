# Projekt {#sec:projekt}

## Warstwy systemu

Aktualna implementacja projektu ma 5 warstw (rysunek \ref{fig:warstwy}), gdzie każda następna korzysta z poprzednich.

![Warstwy systemu od sprzętu do aplikacji \protect\citegsi{claude-code}](figures/warstwy.tex){#fig:warstwy}

Host fizyczny to komputer stacjonarny o nazwie sieciowej `carbon`, z zainstalowanym systemem Proxmox. Jest konfigurowany przez Ansible oraz służy jako bezpośredni serwer do NFS 4.2. Specyfikacja komputera to:

- Procesor: AMD Ryzen 9 3950X
- Karta graficzna: Intel Arc B580
- RAM: 64 GB DDR4
- Dyski twarde: 5 × 3 TB
- Dyski SSD: 2 × 1 TB + 256 GB

Część dysków została przypisana do macierzy ZFS. Zostały stworzone 2 takie macierze:

- Dwa dyski SSD 1 TB --- mirror `rpool` --- dla systemu Proxmox, dysków maszyn wirtualnych i plików osobistych
- 5 dysków HDD 3 TB --- RAIDZ1 `Storage` --- jeden dysk można stracić bez utraty danych

Powstała również pula ZFS `SSDStage`, zunifikowana przez `mergerfs` z pulą `Storage` jako `/srv/downloads`, z priorytetem zapisu na SSD. To miejsce stworzone do pobierania plików, zwłaszcza dużych albo przy wolnym połączeniu, aby zminimalizować czas włączenia dysków HDD i tym samym zmniejszyć zużycie prądu.

Na hoście utworzono za pomocą narzędzia Terraform 3 maszyny Talos Linux `talos-1`, `talos-2` oraz `talos-3`. Do `talos-1` przypisano kartę graficzną wymienioną w specyfikacji, natomiast do `talos-2` drukarkę USB --- przeznaczenie poza zakresem pracy. Każda z maszyn otrzymała 120 GB z `rpool` na wolumeny PVC Kubernetes oraz 64 GB z `rpool` na system. Z każdą z maszyn można połączyć się m.in. przez lokalny adres IP zależny od ID maszyny --- 192.168.1.\<VMID\> (np. 192.168.1.110).

Aby nie uzależniać adresu IP od maszyny, na której działa usługa, stworzono wirtualne adresy IP przez Cilium w zakresie `192.168.1.11–20`. Z tego samego powodu wybrano również wspólny wirtualny IP klastra do API `192.168.1.100`.

Każda maszyna jest jednocześnie kontrolerem i workerem w klastrze. Nieparzysta liczba 3 węzłów pozwala utrzymać większość głosów w klastrze (2 z 3) przy niedostępności jednego węzła (np. podczas restartu albo aktualizacji).

Usługi, czyli inaczej aplikacje, uruchamiane są wewnątrz klastra oraz podzielono je na przestrzenie nazw (_namespaces_), czyli rozdzielone logiczne obszary.

Zależności pomiędzy warstwami:

- Host fizyczny -> Maszyny wirtualne: Zasoby CPU, RAM, urządzenia GPU i USB oraz połączenie sieciowe
- Dyski -> Maszyny wirtualne: Dyski przypisane dla węzłów, na których przechowywane są repliki wolumenów usług
- Dyski -> Klaster Kubernetes: Wspólny dysk sieciowy NFS na duże pliki dla klastra, gdzie pody mają bezpośredni dostęp
- Maszyny wirtualne -> Klaster Kubernetes: Klaster stworzony z węzłów z maszyn wirtualnych
- Klaster Kubernetes -> Usługi: Dane do metryk z logami, sieć Cilium, sekrety, internet oraz wolumeny

## Podział aplikacji

System nie może zawierać w sobie wyłącznie aplikacji, z których użytkownicy korzystają bezpośrednio na co dzień. Potrzebuje on połączeń pomiędzy warstwami a wyżej wspomnianymi usługami, a połączenia te same w sobie są również usługami. Z tego powodu aplikacje można podzielić na:

- Platforma:
  - `kube-system`
    - Sieć: Cilium pomiędzy podami, Cilium LB --- wirtualne adresy IP w sieci lokalnej
    - Urządzenia: `generic-device-plugin` (USB)
    - Utrzymanie: descheduler
  - `observability` --- obserwacja:
    - Grafana, Loki, Mimir, Alloy, Promtail
    - `talos-kmsg-shipper`, `node-exporter`
  - Po jednym komponencie, w osobnej przestrzeni nazw:
    - Sieć: operator Tailscale --- dostęp spoza sieci lokalnej
    - Wejście: Traefik, CrowdSec, Authentik
    - Miejsce na dane: wolumeny Longhorn (`longhorn-system`)
    - Sekrety: External Secrets Operator ze źródłem Bitwarden Secrets Manager
    - Urządzenia: `intel-gpu-operator` (GPU, `intel-device-plugins`)
    - Utrzymanie: Argo CD, Reloader
- Usługi:
  - `media`: Jellyfin (odtwarzanie filmów i seriali), Sonarr (pobieranie seriali), Seerr (prośby o nowe pozycje)
  - `utilities`: Copyparty (pliki), Immich (zdjęcia), borgbackup (kopia zapasowa)
  - Po jednej aplikacji:
    - `home` (AdGuard Home --- DNS), `printing` (Pagewire --- drukarka)
    - `pelican` (Pelican --- panel serwerów gier), `pelican-servers` (serwery gier, np. Valheim)
  - Pod Security: `baseline`, wyjątek `printing` --- `privileged` (USB)

## Przepływ zmian z kodu do systemu (F4, N3)

Wcześniej wspomniane IaC wymaga jednego źródła kodu. Dlatego system używa autorskiego repozytorium GitHub: <https://github.com/ThePhaseless/Interstellar>.

Gdy deweloper potrzebuje wprowadzić zmiany do systemu, wystarczy je zapisać i przesłać do repozytorium Git. W zależności od ich rodzaju (rysunek \ref{fig:przeplyw}) nastąpi jedno z 3 działań.

![Przepływ zmiany od repozytorium do infrastruktury \protect\citegsi{claude-code}](figures/przeplyw.tex){#fig:przeplyw}

Jeżeli zmiana dotyczy plików Terraform, automatycznie uruchamia się workflow GitHub Actions, który wykonuje `terraform plan -out=tfplan`, a następnie, jeżeli istnieją różnice, wdraża zmiany za pomocą `terraform apply tfplan`. Analogicznie wdrażane są zmiany w podkatalogu `Terraform/apps/` dedykowanym aplikacjom już działającym na klastrze, takim jak Sonarr, Jellyfin, AdGuard Home.

Jeżeli zmiana dotyczy Ansible, automatycznie uruchamia się workflow GitHub Actions, a zestawy instrukcji wykonują się na wyznaczonych maszynach przez SSH, używając Tailscale tam, gdzie to możliwe.

Jeżeli zmiana dotyczy zasobów Kubernetes, GitHub Actions sprawdza poprawność manifestów, bez wdrażania. Zamiast tego Argo CD okresowo pobiera zawartość ww. repozytorium i po wykryciu różnic wdraża ją z następującymi ustawieniami (listing \ref{lst:app-of-apps}):

- `app-of-apps` (nadrzędny zasób Argo CD) obejmuje cały katalog `Kubernetes/` wraz ze wszelkimi usługami w nim zawartymi
- opcja `prune: true`: usuwa obiekty, których nie ma w repozytorium
- opcja `selfHeal: true`: cofa zmiany ręczne wprowadzone w klastrze
- wyjątki:
  - Cilium (bez Cilium LB) oraz samo Argo CD --- ze względu na specyfikę zależności są one utrzymywane przez Terraform
  - serwery gier w przestrzeni nazw `pelican-servers` --- tworzone przez Pelican (panel do zarządzania nimi), co pozwala pominąć definicje tymczasowych serwerów w repozytorium

```{#lst:app-of-apps .yaml caption="Fragment zasobu app-of-apps"}
spec:
  source:
    repoURL: https://github.com/ThePhaseless/Interstellar.git
    targetRevision: main
    path: Kubernetes
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

Dryf w narzędziach Terraform i Ansible jest poprawiany wyłącznie w momencie integracji zmian, w przeciwieństwie do Argo CD, które stale monitoruje stan i go koryguje.

## Sieć i dostęp

Aby można było z internetu uzyskać dostęp do usług (rysunek \ref{fig:dostep}), został utworzony w Cloudflare rekord DNS na zakupioną domenę `nerine.dev`. Ruch taki może być przenoszony przez proxy Cloudflare dla zwiększonego bezpieczeństwa. Z tej opcji jednak zrezygnowano na rzecz CrowdSec (blokowanie szkodliwych adresów IP). Bez proxy ruch zewnętrzny trafia bezpośrednio do serwera i widoczne są wszystkie adresy IP, z których przychodzą żądania sieciowe.

![Droga żądania do usług: publiczna i administracyjna \protect\citegsi{claude-code}](figures/dostep.tex){#fig:dostep}

Do sieci domowej przypisany jest publiczny, ale zmienny adres IP. Z tego powodu potrzebna jest również usługa `cloudflare-ddns`, która okresowo sprawdza i przypisuje aktualny adres w Cloudflare DNS, podczas gdy Terraform tworzy rekordy z wartością wstępną.

W routerze domowym stworzono ręcznie regułę na otwarcie oraz przekierowanie portów 80 i 443 na IP rozgłaszane przez Cilium dla reverse proxy --- Traefik. Zarządza on również szyfrowaniem TLS przez Let's Encrypt i na nim się ono kończy, więc ruch wewnątrz klastra nie jest szyfrowany, a usługi otrzymują nieszyfrowane żądania HTTP.

Osoby z sieci lokalnej nie mają żadnego specjalnego przekierowania. Router zawraca ich ruch na adres publiczny (hairpin NAT) bez wychodzenia do internetu, dzięki czemu łącze do serwera ma prędkość niezależną od internetu.

## Utrzymanie i aktualizacje

Ważną częścią systemu jest oprogramowanie Renovate. Pozwala na tworzenie propozycji zmian w kodzie (tzw. Pull Requestów) z opcją automatycznego wdrażania przy spełnionych warunkach (rysunek \ref{fig:renovate}). Aktualnie Renovate tworzy propozycje aktualizacji kontenerów, wersji Talos Linux, pakietów Helm, dostawców Terraform oraz GitHub Actions na następujących zasadach:

- min. 3 dni po wydaniu wersji
- bez automatycznych aktualizacji, jeżeli zmienia się wersja główna (_major_)
- bez automatycznych aktualizacji wersji pobocznych (_minor_) Kubernetes (wersja zależna od Talos), Cilium (CNI wymienia się na każdym węźle), Authentik, Longhorn i Grafana (migracje bez możliwości powrotu) oraz każdej wersji wtyczki CrowdSec w Traefik (błąd wtyczki wyłącza wszystkie trasy do usług)

![Pull Request utworzony i wdrożony przez Renovate](renovate.png){#fig:renovate width=95%}

## Bezpieczeństwo dostępu (F2)

Dostęp do usług przez przeglądarkę jest zabezpieczony na kilku płaszczyznach:

- Szkodliwe IP ze znanej listy, na bieżąco aktualizowanej przez CrowdSec, nigdy nie są wpuszczane
- Ruch sieciowy przychodzący do usług jest domyślnie zabroniony, a dozwolony na poziomie każdej aplikacji na konkretnych portach
- WAF (_Web Application Firewall_), który weryfikuje lokalnie zawartość żądań na podstawie schematów w CrowdSec
- limit 500 jednoczesnych żądań do każdej usługi
- Każde nowe konto w systemie Authentik musi zostać potwierdzone przez dowolnego członka z grupy `admins`
- Osoba niezalogowana przenoszona jest na stronę logowania dzięki pośrednikowi `authentik` (tożsamość potwierdzana wyłącznie kontem Google, rysunek \ref{fig:logowanie}) z następującymi wyjątkami:
  - Jellyfin i Immich mają własne logowanie, również używające systemu Authentik w postaci OIDC
  - Copyparty na ścieżce `/public` --- zawiera pliki publiczne, aby dowolna osoba w internecie mogła je pobrać
  - serwery gier na portach 25565–25600 oraz 2456 (Valheim), przekierowanych w routerze na adres `192.168.1.13`, z pominięciem Traefik, CrowdSec i Authentik

![Strona logowania dla osoby niezalogowanej](logowanie.png){#fig:logowanie width=45%}

Dostęp może również zostać przypisany na podstawie grup, które można dowolnie łączyć. Aktualnie dostępne są grupy:

- admins --- administratorzy projektu
- vips --- zaufane osoby bez dostępu do kluczowych usług
- watchers --- osoby z dostępem do Jellyfin
- writers --- osoby z możliwością wgrywania plików do Copyparty
- photos --- osoby z dostępem do tworzenia własnego konta w Immich
- gamers --- osoby zarządzające serwerami gier

## Administracja i dostęp do klastra (F3)

Porty administracyjne są dostępne wyłącznie w sieci lokalnej oraz sieci prywatnej Tailscale. Łączyć się z tymi zasobami mogą wyłącznie autoryzowane urządzenia Tailscale oraz, w sieci lokalnej, osoby z poświadczeniami. Zasoby te to:

- Proxmox: panel na porcie `8006` oraz SSH na porcie `22` (autoryzowane przez usługę Tailscale SSH)
- Talos: API na porcie `50000`
- Kubernetes: API na porcie `6443` przez IP Tailscale lub lokalny adres wirtualny `192.168.1.100`

Zasady dostępu i tagi urządzeń Tailscale zarządzane są przez Terraform poprzez utrzymywanie ich w zgodności z plikiem `Tailscale/policy.hujson` w repozytorium:

- nieotagowane urządzenia właściciela mają dostęp do każdej maszyny na każdym porcie
- nieotagowane urządzenia właściciela mają dostęp do klastra przez pośrednika --- operatora Tailscale --- ze wszelkimi uprawnieniami
- tag `ci` dla maszyn GitHub Actions z dostępem ograniczonym do hosta Proxmox, maszyn wirtualnych Talos i usługi DNS
- maszyny udostępnione innym użytkownikom Tailscale domyślnie mogą być użyte na porcie 53 --- DNS dla AdGuard Home
- usługa Funnel (publiczne wystawianie usług przez Tailscale) jest wyłączona dla infrastruktury (węzły, usługi, Proxmox)

## Dane (N1)

Zgodnie z przyjętą zasadą dane generowane przez użytkowników powinny pozostać całkowicie prywatne. Pliki, zdjęcia oraz bazy danych są więc przechowywane na własnych dyskach w domu lub, wyłącznie w postaci zaszyfrowanej, jako kopia zapasowa w chmurze. Z kolei sekrety są przechowywane w BWS, skąd pobiera je klaster. Dostęp do nich mają jedynie te usługi zewnętrzne, które ich potrzebują, jak GitHub Actions lub OCI Object Storage z plikiem stanu Terraform (zawiera sekrety), który jest szyfrowany po stronie Oracle.

Od zasady prywatności obowiązują wyjątki (podrozdział \ref{sec:wymagania}).

## Kopia zapasowa (F5)

Pomimo częściowego zastosowania technik trwałości danych, takich jak repliki Longhorn oraz RAIDZ, nie można traktować ich jako poprawnej kopii zapasowej, ponieważ uzależnione są od tej samej puli dysków i miejsca fizycznego. Na wzór metody 3-2-1 wprowadzono jej uproszczoną wersję, 2-2-1. Są w niej 2 kopie danych na 2 różnych nośnikach (lokalne dyski HDD i SSD oraz przestrzeń sieciowa Hetzner, rysunek \ref{fig:kopia}), w tym 1 poza domem. Kopie są również monitorowane przez powiadomienia w systemie Grafana, informujące o braku udanej kopii zapasowej od 36 godzin. Z kopii celowo wykluczono dane, które mogą zostać odtworzone, np. biblioteka mediów, miniatury, przekodowane filmy w Immich oraz główny katalog publiczny na serwerze plików.

![Położenie danych i droga kopii zapasowej \protect\citegsi{claude-code}](figures/kopia.tex){#fig:kopia}

Aktualnie w usłudze Hetzner Storage Box zapisywane są dane codziennie, w godzinach 03:00--05:00 UTC:

- 03:00: zdjęcia użytkowników Immich, pliki osobiste, skany dokumentów, zrzuty baz danych narzędziami PostgreSQL
- 03:30–03:50: Mimir, Grafana, Loki, certyfikaty TLS Traefik, CrowdSec
- 04:00: konfiguracje aplikacji mediów --- wyłącznie wolumeny z włączoną flagą kopii zapasowej
- 04:30: AdGuard --- ze względu na sposób działania musi zostać wyłączony na czas kopii
- 04:45: panel Pelican
- 05:00: serwery gier Pelican

Przechowywane są kopie z ostatnich:

- 7 dni
- 4 tygodni
- 6 miesięcy

Hetzner również posiada darmowe migawki, skonfigurowane cotygodniowo, dostępne przez SSH tylko do odczytu, więc nawet po wycieku klucza SSH w najgorszym przypadku utracone zostaną dane najwyżej z ostatniego tygodnia.

## Sekrety (N2)

Wszelkie sekrety klastra ustawiane przez człowieka lub Terraform powinny być zapisywane w Bitwarden Secrets Manager i pobierane wyłącznie z niego. Wyjątkiem jest sam token dostępu do BWS, który jest unikatowy dla każdego urządzenia, które odczytuje sekrety. Takimi urządzeniami są głównie:

- External Secrets Operator w klastrze
- GitHub Actions CI runner
- Komputer dewelopera

Zapewniony został również brak sekretów w aktualnym kodzie (listing \ref{lst:sekret}) dzięki narzędziom stworzonym do wykrywania ich w historii repozytorium Git oraz blokadzie przesłania, gdy zmiana może zawierać w sobie sekret.

```{#lst:sekret .hcl caption="Hasło wylosowane i zapisane w BWS przez Terraform"}
resource "random_password" "grafana_admin_password" {
  length = 32
}

resource "bitwarden-secrets_secret" "grafana_admin_password" {
  key        = "grafana-admin-password"
  value      = random_password.grafana_admin_password.result
  project_id = local.bitwarden_generated_project_id
}
```
