# Technologie {#sec:technologie}

Projekt był tworzony z myślą o pięciu cechach z weryfikowalnymi wymaganiami, od najważniejszej: prywatność, dostępność, trwałość danych, bezpieczeństwo dostępu oraz zgodność z kodem. Ważny jest roczny koszt utrzymania, którego celem jest poziom sumy subskrypcji, a warunek zakłada najwyżej jej dwukrotność (zapas na usługi spoza porównania, np. Jellyfin i obsługa drukarki, oraz ewentualne przyszłe usługi).

## Wymagania {#sec:wymagania}

Aby ustalić zasady osiągnięcia celów, należało ustanowić wymagania zestawione w tabeli \ref{tbl:wymagania}:

| ID | Wymaganie | Próg | Sprawdzenie |
| ------ | ------------------------ | ------------------------------ | ------------------------------ |
| F1 | Samodzielnie zarządzane usługi dla zdjęć, plików i serwerów gier na domenie `nerine.dev` oraz DNS dostępny lokalnie i przez Tailscale | Dostęp do każdej usługi | Potwierdzony dostęp do każdej usługi ręcznie oraz w metrykach bazy Mimir |
| F2 | Dostęp z internetu, ale tylko po logowaniu | Przekierowanie niezalogowanych przeglądarek na stronę logowania dla wszystkich usług, pomijając wyjątki | Żądania sieciowe przez internet bez uwierzytelnienia |
| F3 | Dostęp serwisowy SSH, API Kubernetes oraz Talos i panel sterowania Proxmox tylko z sieci prywatnej | Odrzucenie żądań płynących spoza sieci prywatnej | Wysyłanie żądań sieciowych na te zasoby z sieci Tailscale i internetu |
| F4 | Stan definiowany kodem z poprawianym dryfem | Plan narzędzia Terraform pokazuje brak zmian, wykluczając błędy dostawców, oraz Argo CD utrzymuje klaster jako zdrowy i zsynchronizowany | `terraform plan` i weryfikacja Argo CD w panelu w dwóch różnych momentach w czasie |
| F5 | Zgodna z oryginałem kopia zapasowa | Kopie są codzienne i sprawdzone pod kątem uszkodzenia | Sprawdzenie przebiegu i integralności kopii, porównanie próbki z jej oryginałem |
| N1 | Maksymalizacja prywatności | Usługi zewnętrzne posiadają tylko te (tam, gdzie to możliwe, zaszyfrowane) dane lub metadane, które wymieniono pod tabelą | Sprawdzenie przepływu ruchu sieciowego przez Hubble |
| N2 | Brak sekretów w kodzie | Repozytorium i jego historia nie zawierają w sobie aktywnych sekretów | Projekt sprawdzony narzędziem `gitleaks` |
| N3 | Repozytorium źródłem prawdy | Zmiany przechowywane w kodzie, a ręczne kroki opisane w dokumentacji | Dwa przypadki awarii naprawione kodem lub kroki dodano do dokumentacji |
| N4 | Dostępność SLO | Minimum 99% dostępności wszystkich usług z F1 | Weryfikacja błędnych kodów odpowiedzi sieciowych, mierzenie czasu gotowości podów i jej braku |
| N5 | Koszt | <= 2 × (Google AI Plus 2 TB + NextDNS Pro + G-Portal) = 2374,24 zł rocznie | Monitorowanie poboru prądu w czasie z gniazdka, cen prądu oraz opłat za usługi zewnętrzne |

: Wymagania z progami i sposobem sprawdzenia {#tbl:wymagania}

```{=latex}
\begin{center}\small F -- wymaganie funkcjonalne, N -- wymaganie niefunkcjonalne\end{center}
```

Wyjątki od F2:

- Strona główna
- Strona logowania
- Publiczny katalog z plikami `/public`
- Aplikacje posiadające własny system logowania
- Serwery gier
- Nieznane poddomeny (odpowiedź `404`)

Usługi zewnętrzne i dane, które mogą odczytywać (N1):

- Google --- obsługuje logowanie. Przechowuje imię, nazwisko, e-mail oraz ikonę i jest traktowane jako ich źródło
- Cloudflare, Google --- mogą odczytywać zapytania DNS (jako serwer nadrzędny) oraz publiczne rekordy DNS domeny
- Hetzner --- przechowuje zaszyfrowane kopie zapasowe
- Oracle --- wysyłanie wiadomości e-mail, dodatkowy serwer VPS oraz przechowywanie pliku stanu, przez co również sekretów
- Pozostałe usługi, których użycie wymaga udostępnienia części danych do poprawnego działania:
  - CrowdSec --- informacje o wykrytych atakach
  - Let's Encrypt --- nazwy domen, na które są wydawane certyfikaty (`nerine.dev`)
  - Tailscale --- lista i informacje o urządzeniach
  - Bitwarden --- zaszyfrowane sekrety
  - GitHub --- kod publicznego repozytorium z logami GitHub Actions oraz tokeny do BWS i Proxmox
  - Discord --- treść powiadomień

**Wymagania niesprawdzane**

Pełne odtworzenie danych z kopii zapasowej zostało zastąpione próbką. Decyzję podjęto na podstawie założenia, że reszta danych jest przechowywana w taki sam sposób --- wszystko jest szyfrowane i zapisane w repozytorium Borg.

Na potrzeby weryfikacji dostępności mierzone są tylko usługi z części F1. Nie uwzględnia się metryk niezależnych od systemu, takich jak:

- Dostępność łącza --- niezależnie od tego, czy wina leży po stronie operatora czy routera
- Nadrzędny serwer DNS Cloudflare
- Stan włączenia maszyny --- wyłączona maszyna nie zapisuje metryk

## Założenia i ograniczenia

Ze względu na optymalizację złożoności bądź kosztów utrzymania projektu zostały świadomie przyjęte następujące granice:

- Jeden host fizyczny --- jeden z niewielu elementów do zmiany, jeżeli warunki pozwolą. Aktualnie nakład finansowy zakupu dodatkowego hosta jest za duży ze względu na braki na rynku [@computerbase-2026].
- Trzy węzły Kubernetes --- liczba nieparzysta większa od jednego zgodnie z zaleceniami [@etcd-faq], ale na tyle mała, by miała uzasadnienie w kontekście jednej maszyny fizycznej.
- Celowe unikanie przechowywania konfiguracji routera jako kodu, aby nie narażać pozostałych użytkowników sieci lokalnej przez nieautoryzowany dostęp do zapisu w repozytorium.
- Każdy użytkownik musi być zweryfikowany po pierwszym logowaniu przed pierwszym użyciem jakiejkolwiek usługi wymagającej potwierdzenia tożsamości.
- Zaufanie do używanych usług zewnętrznych --- zakłada się, że są bezpieczne i można przechowywać w nich hasła, tokeny, pliki, klucze oraz inne sekrety.

## Wybór technologii

Na podstawie przyjętych wymagań, jak deklaratywność czy koszt, oraz granic można porównać dostępne technologie i wybrać narzędzie odpowiednie do zadania (rysunek \ref{fig:technologie}).

![Wybrane technologie i ich role \protect\citegsi{claude-code}](figures/technologie.tex){#fig:technologie}

Część z tych technologii, takie jak Cloudflare albo Traefik, została jednak wybrana jako pozostałość po poprzednich implementacjach, z racji wcześniejszej ich znajomości.

### Proxmox VE

Proxmox został wybrany dzięki warstwie wirtualizacji maszyn KVM i mniejszych kontenerów systemowych LXC [@proxmox-intro]. Dzięki dostawcy tworzonemu przez społeczność pozwala na integrację z narzędziem Terraform, a wbudowane narzędzie CLI pomaga w zadaniach napisanych w Ansible.

**Alternatywy:**

- Ubuntu z Docker Compose --- wymaga dodatkowej pracy, aby dodać wszystkie potrzebne funkcje
- VMware ESXi --- odrzucony z powodu braku darmowej wersji w najnowszym wydaniu [@vmware-vsphere9-faq]
- Unraid --- limity w wersji najtańszej, między innymi maksymalnie 6 obsługiwanych dysków z 8 używanych w aktualnej konfiguracji, ograniczają możliwości rozbudowy systemu [@unraid-cennik]

### Kubernetes

W celu uzyskania jak największej dostępności, na przykład podczas aktualizacji usług lub maszyn wirtualnych, wybrano Kubernetes. Pozwala on na uruchamianie usług na różnych maszynach, dzięki czemu w sytuacji, gdy jedna z nich stanie się niedostępna, jest w stanie uruchomić je na innej w tym klastrze (zakładając, że spełnia ona wymagania usługi) [@kubernetes-self-healing].

Dodatkowo wspiera on izolację i ekosystem Docker, deklaratywność w postaci plików YAML bezpośrednio w technologii zamiast w narzędziu Terraform [@kubernetes-overview] oraz jest powszechnie używany [@cncf-survey-2025].

Był to następny krok po narzędziu Docker Compose z poprzednich implementacji.

**Alternatywy:**

- Docker Compose --- działa w założeniu na jednej maszynie, bez możliwości rozłożenia pracy na większą liczbę maszyn
- Nomad, Docker Swarm --- oddzielne orkiestratory, bez wsparcia w Argo CD, Longhorn i ESO [@nomad-intro; @docker-swarm]

### Talos Linux

Talos spełnia wymaganie deklaratywności z użyciem Kubernetes --- od wstępnej konfiguracji, przez deklaratywne zarządzanie rozszerzeniami, na wsparciu aktualizacji przez Terraform kończąc [@talos-what; @talos-philosophy].

**Alternatywy:**

- Flatcar z `kubeadm` --- Flatcar to sam system, do którego trzeba doinstalować Kubernetes, co zwiększa nakład pracy i złożoność [@flatcar-k8s]

### Cilium

Pierwotnie Cilium miało być łącznikiem z siecią zewnętrzną, ponieważ żadne z porównanych rozwiązań nie pozwalało na odczyt oryginalnego adresu IP żądania do serwerów gier przy jednoczesnym wystawianiu wielu usług na jednym adresie IP [@cilium-kpr; @cilium-lbipam]. Jest ono jednak w stanie zastąpić inne funkcje, które domyślnie obsługują oddzielne usługi, wymagające dodatkowej konfiguracji, dlatego Cilium odpowiada także za:

- sieć między podami (najmniejszymi jednostkami uruchomieniowymi Kubernetes)
- sieć pomiędzy usługami
- wymuszanie reguł dostępu sieciowego pomiędzy podami
- przydział i ogłaszanie adresów typu LoadBalancer w sieci lokalnej [@cilium-l2]
- udostępnianie logów przepływów sieciowych w klastrze (Hubble) [@cilium-intro]

**Alternatywy:**

- Flannel i MetalLB --- dwa oddzielne zasoby, brak możliwości uzyskania oryginalnego adresu IP przy wspólnym adresie IP pomiędzy usługami [@metallb-usage]
- ServiceLB --- pozostałość z poprzedniej implementacji sprzed Talos Linux, nie wspiera wirtualnych adresów IP [@k3s-servicelb]
- Calico z eBPF --- brak możliwości przypisania wielu usług do jednego wirtualnego adresu IP [@calico-lbipam]

### Terraform

Terraform pozwala, przez pliki HCL przypominające formatem JSON, deklarować stan przez używanie dostawców do usług zewnętrznych, deklaracje zasobów, parametryzowanie ich dzięki warunkom i pętlom oraz odczyt informacji z tych usług bez definiowania ich wcześniej [@terraform-intro]. Wybór został wymuszony przez brak u alternatyw natywnego backendu `oci` (miejsca na plik stanu w Oracle Cloud Infrastructure, OCI) albo samego stanu. Do pochodnego projektu OpenTofu podjęto dwie próby migracji.

**Alternatywy:**

- OpenTofu --- brak natywnego backendu stanu dla OCI [@opentofu-backends], Oracle odradza użycie S3 do przechowywania stanu [@oci-terraform-state]
- Ansible --- brak stanu, więc brak możliwości porównania przed zmianą (planowania) i usuwania wcześniej stworzonych zasobów. Ansible jest użyty do innego celu w tym projekcie
- Pulumi --- brak natywnego backendu stanu dla OCI [@pulumi-backends]

### Argo CD

Argo CD jest narzędziem do implementacji Continuous Delivery. Zostało wybrane głównie ze względu na interfejs WWW, który pozwala monitorować status wdrażania zmian, zdrowie i stan synchronizacji klastra [@argocd-docs].

**Alternatywy:**

- Flux CD --- brak wbudowanego graficznego panelu WWW [@flux-ecosystem]
- Fleet --- nie posiada własnego interfejsu graficznego [@rancher-fleet]
- Helmfile --- nie działa bezpośrednio w klastrze [@helmfile-docs], brak wbudowanego systemu ciągłej detekcji dryfu

### Traefik

Traefik, podobnie jak jego alternatywy, pozwala definiować zasady, na podstawie których przekierowywane są żądania sieciowe, aby móc wystawić wiele usług na jednym adresie IP, np. zależnie od poddomeny. Żadna z alternatyw jednak nie posiada stabilnego wbudowanego narzędzia do certyfikatu TLS na każdą poddomenę naraz przez wyzwanie DNS w Cloudflare [@traefik-acme].

**Alternatywy:**

- Envoy Gateway --- wymaga narzędzia cert-manager do automatycznego odnawiania certyfikatów TLS [@envoy-gateway-cert-manager]
- `ingress-nginx` --- wycofany [@k8s-ingress-nginx-retirement]
- Caddy --- wymaga własnego obrazu dla wsparcia Cloudflare [@caddy-cloudflare; @caddy-build]
- HAProxy --- TLS wildcard przez DNS oznaczony jako eksperymentalny [@haproxy-acme]

### Longhorn

Longhorn to w pełni otwartoźródłowy system do tworzenia wolumenów z repliką na każdym węźle, co pomaga utrzymać zasadę nadmiarowości [@longhorn-concepts].

**Alternatywy:**

- Rook-Ceph --- suma minimów z dokumentacji dla klastra tej wielkości to 26 GiB RAM + 300 GB [@ceph-minimum-hardware]
- OpenEBS Mayastor --- 2 rdzenie CPU na wyłączność na każdym węźle [@openebs-prerequisites]
- democratic-csi --- wymaga skonfigurowania SSH do hosta ZFS, co zmniejsza bezpieczeństwo i izolację [@democratic-csi]

### Grafana + Mimir

Grafana to miejsce do wyświetlania statystyk z wielu źródeł naraz i zarządzania powiadomieniami o awariach i statusach systemu [@grafana-intro]. Można ją połączyć z bazą metryk Mimir, tworzoną przez tę samą firmę (Grafana Labs) [@grafana-stack]. Alloy (oprogramowanie do zbierania danych) wysyła metryki, a Mimir je przyjmuje, zamiast samodzielnie je pobierać.

**Alternatywy:**

- Thanos --- dokumentacja zaleca Prometheus do jednej instancji [@thanos-quick-tutorial]
- Prometheus + Alertmanager --- dodatkowy zasób powiadomień do zarządzania i utrzymania [@prometheus-alerting]

### Bitwarden Secrets Manager + ESO

Podejście IaC często wymaga wielu niezależnych od siebie narzędzi, dlatego należało znaleźć rozwiązanie działające we wszystkich miejscach, gdzie używane są sekrety.

Bitwarden Secrets Manager ma darmowy plan z limitem 3 projektów i 3 kont maszynowych [@bitwarden-sm-plany], a do odczytania sekretów wymaga jednego klucza na maszynę. Dodatkowym wymogiem było użycie External Secrets Operator (ESO) w klastrze, czyli uniwersalnego łącznika pomiędzy systemem sekretów Kubernetes i menedżerami sekretów, wraz z serwerem pośredniczącym Bitwarden SDK Server [@eso-bitwarden].

**Alternatywy:**

- Sealed Secrets --- dostępne tylko dla Kubernetes, więc sekrety dla Terraform i CI trzeba utrzymywać w drugim miejscu [@sealed-secrets]
- Vault i OpenBao --- wymaganie utrzymania własnego serwera, który powinien być odporny na utratę danych, ponieważ po awarii nie dałoby się odzyskać kopii zapasowych
- SOPS --- wymaga przechowywania sekretów w repozytorium, nawet jeżeli zaszyfrowanych [@sops-docs]
- 1Password --- dodatkowe i płatne konto do utrzymania [@1password-cennik]

### Borg + Hetzner Storage Box

Kopia zapasowa, niezależnie od tego, jak duża, powinna być szybka i tania w tworzeniu, przechowywaniu i odzyskiwaniu, a także szyfrowana i wersjonowana.

Połączenie usługi Hetzner Storage Box z programem Borg pozwala utrzymywać długotrwałe i z czasem coraz większe kopie bez wysokich kosztów albo kilkudniowego odzyskiwania danych. Hetzner oferuje 1 TB za 3,20 EUR netto miesięcznie z bezpłatnym odczytem i zapisem danych [@hetzner-storage-box-ceny], a Borg --- wersjonowanie, konfigurowalną kompresję i szyfrowanie [@borg-docs].

**Alternatywy:**

- Restic --- Hetzner Storage Box nie uruchamia go bezpośrednio u siebie, więc dane musiałyby przejść w obie strony podczas przepakowania [@restic-docs]
- Velero --- wymaga magazynu obiektowego, a Storage Box to zwykły dysk sieciowy [@velero-fsb]

### Authentik

Dostęp do usług miał być zawsze możliwy z internetu, z zastrzeżeniem, że użytkownicy muszą być weryfikowani na podstawie logowania niezależnie od urządzenia. Wybrano Authentik, ponieważ ma oficjalne wsparcie narzędzia Terraform oraz zintegrowane proxy `forward-auth` (sprawdzenie logowania przed przekazaniem żądania do usługi) [@authentik-proxy].

**Alternatywy:**

- Keycloak --- brak wbudowanego proxy `forward-auth`, więc zwiększa złożoność projektu [@keycloak-louketo]
- Authelia --- nie wspiera konfiguracji przez Terraform, tylko przez plik konfiguracyjny, sekrety lub zmienne środowiskowe [@authelia-config-methods]
- oauth2-proxy --- nie jest dostawcą tożsamości, tylko służy jako bramka do usług, więc nie da się go użyć w tych, które implementują własne logowanie [@oauth2-proxy-docs]

### Tailscale

Dostęp do API administracyjnych (np. Kubernetes i Talos) nie może być kontrolowany przez przeglądarkę. Docelowym klientem takiej usługi jest narzędzie, a nie graficzna strona, dlatego przyjęty został wymóg weryfikowania urządzenia poprzez dodanie go do sieci prywatnej przed pierwszym dostępem [@tailscale-how]. Tailscale ma funkcje używane w tym projekcie, jak użycie go jako narzędzia do logowania SSH bez potrzeby wymiany kluczy [@tailscale-ssh]. Jest też łącznikiem z klastrem, do którego buduje zaszyfrowaną drogę dostępu [@tailscale-k8s-api-proxy].

**Alternatywy:**

- Headscale --- pozwala na uniknięcie wysyłania danych do Tailscale, ale wymaga przygotowania sieci pod pełną funkcjonalność [@headscale-wymagania]
- Cloudflare Tunnel z Cloudflare Access --- TLS zarządzany na ich poziomie, więc Cloudflare widzi jawny ruch sieciowy [@cloudflare-proxy]; oraz limity dotyczące wielkości przesyłanych plików [@cloudflare-413]
- ZeroTier --- mniej wbudowanych funkcji, takich jak obsługa SSH, oraz limit 10 urządzeń w darmowym planie [@zerotier-cennik]
- NetBird --- młodszy ekosystem, narzędzia często w wersjach alpha i beta [@netbird-operator; @netbird-kubernetes]
