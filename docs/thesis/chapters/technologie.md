# Technologie

Projekt był tworzony mając pięć kluczowych cech wraz z ich weryfikowalnym wymogiem, sortując istotnością malejąco: prywatność, dostępność, trwałość danych, bezpieczeństwo dostępu oraz zgodność z kodem. Dodatkową cechą jest również roczny koszt utrzymania, który miał pozostać poniżej dwukrotności sumy subskrypcji.

## Wymagania

Aby jednak projekt był intuicyjny i przyjazny użytkownikom, należało również ustanowić wymagania w postaci:

### Wymagania funkcjonalne

- **F1** --- Jednej wspólnej domeny `nerine.dev` na serwisy dla zdjęć, plików, DNS i serwerów gier
- **F2** --- Dostępu zabezpieczonego logowaniem do wszystkich publicznych adresów aplikacji z możliwością dodawania wyjątków:
  - Strona główna
  - Strona logowania
  - Publiczny folder z plikami `/public`
  - Aplikacje posiadające własny system logowania
  - Serwery gier
- **F3** --- Dostępu do interfejsów API Kubernetesa i Talosa, panelu Proxmoxa i SSH tylko przez sieci lokalne lub prywatne
- **F4** --- Stanu docelowego opisanego w kodzie z cofanym dryfem
- **F5** --- Codziennych zaszyfrowanych kopii zapasowych na serwer zewnętrzny z deduplikacją danych

### Wymagania niefunkcjonalne

- **N1** --- Zewnętrzne serwisy mogą odczytywać (tam, gdzie to możliwe, zaszyfrowane) dane i metadane:
  - Google --- obsługuje logowanie. Przechowuje i jest traktowane jako źródło imienia, nazwiska, e-maila oraz ikony
  - Cloudflare, Google --- mogą odczytywać zapytania DNS jako serwer nadrzędny oraz publiczne rekordy DNS domeny
  - Hetzner --- przechowuje zaszyfrowane kopie zapasowe
  - Oracle --- wysyłanie e-maili, dodatkowy serwer VPS oraz trzymanie pliku ze stanem, przez co również sekrety
  - Pozostałe serwisy, których użytek wymaga udostępnienia części danych do poprawnego działania:
    - CrowdSec --- informacje o wykrytych atakach
    - Let's Encrypt --- nazwy domen, na które są wydawane certyfikaty (`nerine.dev`)
    - Tailscale --- lista i informacje o urządzeniach
    - Bitwarden --- zaszyfrowane sekrety
    - GitHub --- kod publicznego repozytorium z logami GitHub Actions
    - Discord --- treść powiadomień
- **N2** --- Sekrety trzymane są oddzielnie od kodu
- **N3** --- Repozytorium jako źródło prawdy
- **N4** --- Dostępność wszystkich serwisów z F1 na poziomie przynajmniej 99%
- **N5** --- Koszt prądu i serwisów zewnętrznych nie przekracza dwukrotności sumy subskrypcji serwisów odpowiadających hostowanym serwisom

## Założenia i ograniczenia

Ze względu na optymalizację złożoności bądź kosztów utrzymania projektu, zostały świadomie postawione następujące granice:

- Jeden host fizyczny --- jedna z niewielu rzeczy do zmiany, jeżeli warunki pozwolą. Aktualnie jednak nakład finansowy zakupu dodatkowego hosta jest za duży ze względu na sytuację braków na rynku [@computerbase-2026].
- Trzy węzły Kubernetes --- liczba nieparzysta większa od jednego zgodnie z zaleceniami [@etcd-faq], ale na tyle mała, by ciągle miało sens w kontekście jednej maszyny fizycznej.
- Konfiguracja routera domowego zostaje poza kodem
- Każdy użytkownik musi być zweryfikowany po pierwszym logowaniu przed pierwszym użyciem jakiegokolwiek serwisu wymagającego potwierdzenia tożsamości.
- Zaufanie do używanych serwisów zewnętrznych --- zakłada się, że serwisy używane w tym projekcie są bezpieczne i można bezpiecznie trzymać w nich hasła, tokeny, pliki, klucze oraz inne sekrety.
- Budżet --- nie powinien przekroczyć 2374,24 zł/rok.

## Wybór technologii

Dzięki postawionym wymaganiom jak deklaratywność oraz granicom jak koszt licencji, można teraz przejść przez dostępne technologie i upewnić się, że wybrane zostanie odpowiednie narzędzie do zadania.

Należy jednak zwrócić uwagę na to, że część z tych technologii została wybrana jako pozostałość po poprzednich implementacjach z racji wcześniejszej ich znajomości, takich jak Cloudflare albo Traefik.

### Proxmox VE

Został wybrany dzięki dobrej warstwie wirtualizacji maszyn KVM oraz mniejszych kontenerów systemowych LXC [@proxmox-intro]. Dzięki narzędziom społeczności pozwala również na integrację z Terraformem, a wbudowane narzędzie CLI pomaga w integracjach napisanych w Ansible.

**Alternatywy:**

Poprzednio używany Ubuntu z Docker Compose wymagałby dodatkowej pracy, żeby dodać wszystkie potrzebne funkcje.
Bezpośrednimi alternatywami dla Proxmoxa są VMware ESXi, który odpadł z powodu braku wspieranej darmowej wersji [@vmware-vsphere9-faq], lub Unraid, gdzie limity w wersji najtańszej dotyczące między innymi maksymalnie 6 obsługiwanych dysków z 8 używanych w aktualnej konfiguracji znacząco ograniczają możliwości rozbudowy systemu [@unraid-cennik].

### Kubernetes

W celu uzyskania jak największej dostępności, na przykład podczas aktualizacji serwisów lub maszyn wirtualnych, wybór był praktycznie oczywisty. Kubernetes wspiera dobrą praktykę izolacji i ekosystem Dockera, deklaratywność w postaci plików YAML bezpośrednio w technologii zamiast Terraformu [@kubernetes-overview] oraz szeroką popularność, dużo wyższą niż alternatywy [@cncf-survey-2025].

Dodatkowo był to jasny następny krok po narzędziu Docker Compose z poprzednich implementacji.

**Alternatywy:**

- Docker Compose --- jak wyżej
- Nomad, Docker Swarm --- własne, oddzielne orkiestratory, ograniczają do konkretnej technologii zamiast popularniejszego w świecie IT Kubernetesa [@nomad-intro; @docker-swarm]

### Talos Linux

Idealnie wpasowuje się w wymaganie deklaratywności z użyciem Kubernetesa. Od wstępnej konfiguracji, przez deklaratywne zarządzanie rozszerzeniami na wsparcie aktualizacji przez Terraform kończąc, jest to wybór stworzony właśnie na takie wymagania [@talos-what; @talos-philosophy].

**Alternatywy:**

- Flatcar z `kubeadm` --- Flatcar to tylko system, do którego i tak trzeba doinstalować Kubernetes, co dokłada pracy oraz skomplikowania [@flatcar-k8s]

### Cilium

Pierwotnie Cilium miał być tylko łącznikiem z siecią zewnętrzną, ponieważ żadne inne rozwiązanie nie pozwalało na odczyt oryginalnego adresu IP zapytania do serwerów gier, jednocześnie wystawiając wiele serwisów na jednym adresie IP [@cilium-kpr; @cilium-lbipam]. Okazało się jednak, że jest w stanie zastąpić również każdą inną pojedynczą funkcję, którą domyślnie obsługują oddzielne serwisy i które wymagają dodatkowej konfiguracji, dlatego Cilium odpowiada również za:

- sieć między podami
- sieć pomiędzy usługami
- wymuszanie reguł dostępu sieciowego pomiędzy podami
- przydział i ogłaszanie adresów typu LoadBalancer w sieci lokalnej [@cilium-l2]
- udostępnianie logów przepływów sieciowych w klastrze [@cilium-intro]

**Alternatywy:**

- Flannel i MetalLB --- dwa oddzielne zasoby, brak możliwości uzyskania oryginalnego adresu IP przy wspólnym adresie IP pomiędzy serwisami [@metallb-usage]
- ServiceLB --- pozostałość z poprzedniej implementacji sprzed Talos Linux, nie wspiera wspólnego wirtualnego adresu IP [@k3s-servicelb]
- Calico z eBPF --- brak możliwości przypisania wielu serwisów do jednego wirtualnego adresu IP [@calico-lbipam]

### Terraform

Pozwala, przez pliki HCL przypominające w formacie pliki JSON, deklarować stan przez używanie dostawców do usług zewnętrznych, deklaracje zasobów, dynamizowanie ich dzięki warunkom i pętlom oraz odczyt informacji z tych serwisów bez definiowania ich wcześniej [@terraform-intro]. W tym przypadku wybór został wymuszony przez brak opcji ze wszystkimi wymaganymi funkcjami. Alternatywą, do której były podejmowane dwie próby migrowania, miał być pochodny projekt OpenTofu, ale niestety na moment pisania pracy nie ma natywnego backendu `oci`.

**Alternatywy:**

- OpenTofu --- brak natywnego backendu stanu dla OCI [@opentofu-backends], Oracle odradza użycie S3 do przechowywania stanu [@oci-terraform-state]
- Ansible --- gorsze zarządzanie stanem oraz brak narzędzi do tworzenia zasobów w serwisach. Ansible jest użyte do innego celu w tym projektcie
- Pulumi --- potrzeba przepisania plików definiujących stan na język programowania, brak natywnego backendu stanu dla OCI [@pulumi-backends]

### Argo CD

Argo CD jest jednym z najpopularniejszych narzędzi do implementacji Continuous Delivery --- wysoce konfigurowalny został wybrany głównie ze względu na swój interfejs WWW, który daje szybki i prosty sposób na monitorowanie statusu implementowania zmian i zdrowia stanu synchronizacji klastra [@argocd-docs].

**Alternatywy:**

- Flux CD --- brak wbudowanego graficznego panelu WWW [@flux-ecosystem]
- Fleet --- nie posiada własnego interfejsu graficznego [@rancher-fleet]
- Helmfile --- nie działa bezpośrednio w klastrze [@helmfile-docs], brak wbudowanego systemu ciągłej detekcji dryfu

### Traefik

To jeden z tych serwisów, który zostałby wybrany, nawet gdyby nie był pozostałością z poprzednich implementacji. Traefik, podobnie jak jego alternatywy, pozwala definiować zasady na podstawie których przekierowywane są zapytania sieciowe do serwisów, aby na przykład móc definiować wiele serwisów na jednym adresie IP, zależnie od, na przykład, poddomeny. Żadna z nich jednak nie posiada wbudowanego narzędzia do certyfikatu TLS na każdą subdomenę na raz przez wyzwanie DNS w Cloudflare [@traefik-acme].

**Alternatywy:**

- Envoy Gateway --- wymaga cert-managera do zarządzania certyfikatami TLS
- `ingress-nginx` --- wycofany [@k8s-ingress-nginx-retirement]
- Caddy --- wymaga własnego obrazu dla wsparcia Cloudflare
- HAProxy --- TLS wildcard przez DNS oznaczony jako eksperymentalny

### Longhorn

Bardzo popularny, lekki, w pełni otwartoźródłowy system do tworzenia wolumenów, które potrafią migrować pomiędzy węzłami Kubernetesa na ich dyski przed ich użytkiem, co pomaga utrzymać zasadę nadmiarowości, zachowując wydajność [@longhorn-concepts].

**Alternatywy:**

- Rook-Ceph --- Dokumentacja wymaga min. 12GiB RAM + 100 GB per węzeł [@ceph-minimum-hardware]
- OpenEBS Mayastor --- wysokie wymagania CPU
- democratic-csi --- wymaga skonfigurowania SSH do hosta ZFS, co niepotrzebnie zmniejsza bezpieczeństwo i izolację

### Grafana + Mimir

Grafana to miejsce do wyświetlania statystyk z wielu miejsc na raz oraz zarządzania powiadomień o awariach oraz statusach systemu [@grafana-intro]. Często łączone z tworzonym przez tę samą firmę Grafana Labs Mimirem jako bazą metryk [@grafana-stack].

**Alternatywy:**

- Thanos --- stworzony do skalowania na wielu maszynach. Dokumentacja zaleca Prometheusa do jednej instancji [@thanos-quick-tutorial]
- Prometheus + Alertmanager --- dodatkowy zasób powiadomień do zarządzania i utrzymania [@prometheus-alerting]

### Bitwarden Secrets Manager + External Secrets Operator

Pomimo że ten projekt trzyma się założeń IaC, to po powyższym widać, że i tak takie podejście często wymaga wielu niezależnych od siebie narzędzi, dlatego trzeba było znaleźć coś, co jest w stanie być używane we wszystkich miejscach, gdzie używane są sekrety.

Po sprawdzeniu opcji okazało się, że Bitwarden Secrets Manager ma hojne limity dla darmowego planu, a sama w sobie implementacja jest prosta, bo wymaga tylko jednego klucza per maszyna do odczytania sekretów. Jedyną rzeczą dodatkową był wymóg użycia External Secrets Operator (ESO) w Kubernetesie, czyli uniwersalnego łącznika pomiędzy systemem sekretów Kubernetesa i menedżerami sekretów [@eso-bitwarden].

**Alternatywy:**

- Sealed Secrets --- dostępne tylko dla Kubernetesa, więc sekrety trzeba utrzymywać w dwóch miejscach dla Terraformu i CI [@sealed-secrets]
- Vault i OpenBao --- wymaganie utrzymania własnego serwera, który właśnie powinien być odporny na utratę danych, bo potem nie dałoby się odzyskać kopii zapasowych
- SOPS --- nie podobał mi się koncept trzymania sekretów w repozytorium, nawet jeżeli zaszyfrowanych [@sops-docs]
- 1Password --- dodatkowe i płatne konto do utrzymania [@1password-cennik]

### Borg + Hetzner Storage Box

Kopia zapasowa, niezależnie od tego, jak duża, najlepiej jakby była: tania w przechowaniu, szybko tworzona, szyfrowalna, wersjonowana oraz tania i szybka w odzyskaniu.

Połączenie serwisu Hetzner Storage Box, który zapewnia niską cenę oraz bezpłatny odczyt i zapis danych [@hetzner-storage-box-ceny] wraz z programem Borg pozwalającym na wersjonowanie przez trzymanie wielostopniowej kopii zapasowej oraz konfigurację rodzaju kompresji zapewniającej prędkość i szyfrowania zapewniającego bezpieczeństwo danych daje nam bardzo dobrą podstawę do utrzymywania długotrwałych i z czasem coraz większych kopii bez martwienia się o wysokie koszty albo kilkudniowe sekwencje odzyskiwania danych [@borg-docs].

**Alternatywy:**

- Restic --- Storage Box Hetznera nie uruchamia go bezpośrednio u siebie, więc dane musiałyby przejść w obie strony podczas przepakowania [@restic-docs]
- Velero --- wymaga magazynu obiektowego, a Storage Box to zwykły dysk sieciowy [@velero-fsb]

### Authentik

Dostęp do serwisów miał być zawsze dostępny z internetu, z zastrzeżeniem, że serwisy muszą być weryfikowane na podstawie sprawdzenia logowania użytkownika niezależnie od urządzenia. Decyzja zapadła na Authentika, ponieważ jako jeden z niewielu ma pełne i oficjalne wsparcie Terraformu oraz zintegrowane proxy `forward-auth`.

**Alternatywy:**

- Keycloak --- brak wbudowanego proxy `forward-auth`, więc zwiększa złożoność projektu
- Authelia --- dużo prostsze oprogramowanie, nie wspiera konfiguracji przez Terraform, tylko przez plik konfiguracyjny, sekrety lub zmienne środowiskowe [@authelia-config-methods] z ograniczonymi opcjami do grupowania użytkowników
- oauth2-proxy --- nie jest dostawcą tożsamości, tylko służy jako bramka do serwisów, więc nie da się go użyć w serwisach, które implementują własne logowanie

### Tailscale

W tym samym czasie, dostęp do API przez swoją naturę nie może być kontrolowany przez przeglądarkę, bo docelowym klientem takiego serwisu jest narzędzie, a nie graficzna strona, dlatego przyjęty został wymóg weryfikowania urządzenia poprzez dodanie go do sieci prywatnej przed pierwszym dostępem zamiast weryfikować go w trakcie zapytania [@tailscale-how]. Tailscale wyróżnia się na tle swoich alternatyw dzięki wielu pomocnym w tym projekcie funkcjom, jak używanie go jako narzędzia do logowania SSH bez potrzeby wymiany kluczy [@tailscale-ssh] oraz łącznika z klastrem, który buduje do niego niezależną i zaszyfrowaną drogę dostępu [@tailscale-k8s-api-proxy].

**Alternatywy:**

- Headscale --- własny serwer dla Tailscale, więc nie zyskuje się nic, bo połączenie i tak jest szyfrowane, a trzeba zarządzać serwerem własnoręcznie [@headscale-features]
- Cloudflare Tunnel z Cloudflare Access --- TLS zarządzany na ich poziomie, więc istnieje szansa podejrzenia czystego ruchu sieciowego [@cloudflare-proxy] oraz limity dotyczące wielkości przesyłanych plików [@cloudflare-warunki; @cloudflare-413]
- ZeroTier --- mniej wbudowanych funkcji, takich jak obsługa SSH oraz małe limity urządzeń [@zerotier-cennik]
- NetBird --- młodszy ekosystem, narzędzia często w wersjach alpha i beta [@netbird-operator; @netbird-kubernetes]

## Weryfikacja potrzeb

Aby poprawnie zweryfikować wymagania, stworzono następującą listę warunków:

- Test na dostępność do danych przez wykonywanie zapytań sieciowych na konkretne serwisy (F1)
- Monitorowanie sieci przez Hubble przez przynajmniej 24 h (N1)
- Sprawdzenie szyfrowania danych przepływających przez serwisy zewnętrzne (N1)
- Zapis dostępności serwisów wobec SLO, wliczając w to awarie (N4)
- Zliczanie sumarycznej kwoty utrzymania projektu (N5)
- Weryfikacja nieoczekiwanego dryfu w systemie (F4)
- Próby połączenia do API oraz przez SSH przez Tailscale, które powinno zezwalać na dostęp, oraz internetu, które powinno odrzucić połączenia (F3)
- Zweryfikowanie całej historii w celu znalezienia sekretów zapisanych bezpośrednio w kodzie lub gicie (N2)
- Sprawdzenie zgodności z praktyką utrzymania kopii zapasowych 3-2-1 (F5)
- Udane odtworzenie danych z kopii i porównanie jej z oryginałem (F5)
- Wykluczając wyjątki, osoby niezalogowane wracają na ekran logowania (F2)
- Każda awaria jest naprawiona w miarę możliwości w kodzie lub w innych przypadkach, udokumentowana (N3)

### Tabela wymagań

| ID | Wymaganie | Próg | Sprawdzenie |
| ------ | ------------------------ | ------------------------------ | ------------------------------ |
| F1 | Samozarządzane serwisy dla zdjęć, plików, serwerów gier oraz DNS na domenie `nerine.dev` | Dostęp do każdego serwisu | Potwierdzony dostęp do każdej usługi ręcznie oraz w metrykach Mimira |
| F2 | Dostęp z internetu, ale tylko po logowaniu | Powrót niezalogowanych na stronę logowania dla wszystkich serwisów pomijając wyjątki | Zapytania sieciowe przez internet bez uwierzytelnienia |
| F3 | Dostęp serwisowy SSH, API Kubernetesa oraz Talosa i panel sterowania Proxmoxa tylko z sieci prywatnej | Odrzucenie zapytań płynących spoza sieci prywatnej | Wysyłanie zapytań sieciowych na te zasoby z sieci Tailscale i internetu |
| F4 | Stan definiowany kodem z poprawianym dryfem | Plan Terraformu pokazuje brak zmian oraz Argo CD utrzymuje klaster jako zdrowy i zsynchronizowany | `terraform plan` i weryfikacja Argo CD w panelu w dwóch różnych momentach w czasie |
| F5 | Zgodna z oryginałem kopia zapasowa | Kopie są codzienne i sprawdzone pod kątem uszkodzenia | Sprawdzenie przebiegu oraz integralności kopii, porównanie próbki ze swoim oryginałem |
| N1 | Maksymalizacja prywatności | Serwisy zewnętrzne posiadają (tam, gdzie to możliwe, zaszyfrowane) dane lub metadane wymienione w N1 | Sprawdzenie przepływu ruchu sieciowego przez Hubble |
| N2 | Brak sekretów w kodzie | Repozytorium oraz jego historia nie zawierają w sobie aktywnych sekretów | Projekt sprawdzony narzędziem `gitleaks` |
| N3 | Repozytorium źródłem prawdy | Każda zmiana w systemie ma swój zapis | Dwa przypadki awarii naprawione kodem lub kroki dodano do dokumentacji |
| N4 | Dostępność SLO | Minimum 99% dostępności wszystkich serwisów z F1 | Weryfikacja błędnych kodów odpowiedzi sieciowych, mierzenie czasu gotowości podów i jego brak |
| N5 | Koszt | <= 2 × (Google AI Plus 2 TB + NextDNS Pro + G-Portal) = 2374,24 zł rocznie | Monitorowanie poboru prądu w czasie z gniazdka, cen prądu oraz opłat za serwisy zewnętrzne |

: Wymagania z progami i sposobem sprawdzenia

### Wymagania niesprawdzane

Pełne odtworzenie danych oraz przywrócenie kopii zapasowej zostały zastąpione próbką. Decyzję podjęto na podstawie założenia, że reszta danych jest przechowywana w taki sam sposób w takich samych warunkach.

Monitorowane są tylko serwisy z części F1, bez całej maszyny. Nie zapisuje się również metryk niezależnych od systemu, takich jak:

- Dostępność łącza --- niezależnie od tego, czy wina leży po stronie operatora czy routera
- Nadrzędny serwer DNS Cloudflare
- Stan włączenia maszyny --- nie można niczego zapisać, jeżeli sam serwis jest wyłączony
