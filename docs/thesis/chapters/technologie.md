# Technologie

Projekt był tworzony mając cztery kluczowe cechy wraz z ich weryfikowalnym wymogiem, sortując istotnością malejąco: prywatność, dostępność, trwałość danych oraz bezpieczeństwo dostępu. Dodatkową cechą jest również roczny koszt utrzymania, który chciałem utrzymać poniżej dwukrotności sumy subskrypcji.

## Wymagania

Aby jednak projekt był intuicyjny i przyjazny użytkownikom, należało również ustanowić wymagania w postaci:

### Wymagania funkcjonalne

- **F1** --- Jednej wspólnej domeny `nerine.dev` na wszystkie serwisy
- **F2** --- Posiadać opcje łatwych konfiguracji dostępu do aplikacji, jak na przykład wyjątki od wymogu logowania przed dostępem do usługi
- **F3** --- Dostęp do zarządzania systemem tylko przez sieci lokalne lub prywatne
- **F4** --- Stan docelowy opisany w kodzie, z automatycznie cofanym dryfem
- **F5** --- Codzienne zaszyfrowane kopie zapasowe na serwer zewnętrzny oszczędzające dane dla powtarzających się danych

### Wymagania niefunkcjonalne

- **N1** --- Zewnętrzne serwisy mogą jedynie odczytywać zaszyfrowane dane bądź dozwolone wymagane metadane:
  - Google --- obsługuje logowanie. Przechowuje i jest traktowane jako źródło imienia, nazwiska, e-maila oraz ikony
  - Cloudflare --- może odczytywać zapytania DNS jako serwer nadrzędny oraz publiczne rekordy DNS domeny
  - Hetzner --- przechowuje zaszyfrowane kopie zapasowe
  - Oracle --- wysyłanie e-maili, dodatkowy serwer VPS oraz trzymanie pliku ze stanem
  - Pozostałe serwisy, których użytek wymaga bezpośrednio użycia danych:
    - Tailscale
    - Bitwarden
    - GitHub
    - Discord
- **N2** --- Sekrety trzymane są oddzielnie od kodu
- **N3** --- Repozytorium jako jedyne źródło prawdy
- **N4** --- Dostępność na poziomie przynajmniej 99,0%
- **N5** --- Koszt całkowity utrzymania nie przekracza dwukrotności sumy subskrypcji serwisów odpowiadających hostowanym serwisom

## Założenia i ograniczenia

Ze względu na optymalizację złożoności bądź kosztów utrzymania projektu, zostały świadomie postawione następujące granice:

- Jeden host fizyczny --- jedna z niewielu rzeczy do zmiany, jeżeli warunki pozwolą. Aktualnie jednak nakład finansowy zakupu dodatkowego hosta jest za duży ze względu na sytuację braków na rynku.
- Trzy węzły Kubernetes --- liczba nieparzysta większa od jednego zgodnie z zaleceniami, ale na tyle mała, by ciągle miało sens w kontekście jednej maszyny fizycznej.
- Konfiguracja routera domowego zostaje poza kodem
- Każdy użytkownik musi być zweryfikowany po pierwszym logowaniu przed pierwszym użyciem jakiegokolwiek serwisu wymagającego potwierdzenia tożsamości.
- Ufność używanym serwisom zewnętrznym --- zakładamy, że serwisy używane w tym projekcie są bezpieczne i można bezpiecznie trzymać w nich hasła, tokeny, pliki, klucze oraz inne sekrety.
- Budżet --- nie powinien przekroczyć 2374,24 zł/rok.

## Wybór technologii

Dzięki postawionym wymaganiom jak deklaratywność oraz granicom jak koszt licencji, jesteśmy w stanie teraz przejść przez dostępne technologie i upewnić się, że wybierzemy odpowiednie narzędzie do zadania.

Należy jednak zwrócić uwagę na to, że część z tych technologii została wybrana jako pozostałość po poprzednich implementacjach z racji wcześniejszej ich znajomości, takich jak Cloudflare albo Traefik.

### Proxmox VE

Został wybrany ze względu na szerokie wsparcie społeczności, skrupulatną dokumentację, ale przede wszystkim dzięki dobrej warstwie wirtualizacji maszyn wirtualnych KVM oraz mniejszych kontenerów systemowych LXC [@proxmox-intro]. Dzięki narzędziom społeczności pozwala również na integrację z Terraformem, a wbudowane narzędzie CLI pomaga w integracjach napisanych w Ansible.

#### Alternatywy dla Proxmox VE

Poprzednio używany Ubuntu z Docker Compose wymagałby dodatkowej pracy, żeby dodać wszystkie potrzebne funkcje.
Bezpośrednimi alternatywami do Proxmoxa są VMware ESXi, który odpadł z powodu braku darmowej wersji lub Unraid, gdzie limity dotyczące między innymi maksymalnie 6 obsługiwanych dysków z 8 używanych w aktualnej konfiguracji znacząco ograniczają możliwości rozbudowy systemu [@unraid-cennik].

### Kubernetes

W celu uzyskania wysokiej dostępności, nawet podczas aktualizacji, wybór był praktycznie oczywisty [@kubernetes-overview]. Kubernetes wspiera dobrą praktykę izolacji i ekosystem Dockera, deklaratywność w postaci plików YAML bezpośrednio w technologii zamiast Terraformu oraz szeroką popularność, dużo wyższą niż alternatywy.

Dodatkowo był to jasny następny krok po narzędziu Docker Compose z poprzednich implementacji.

#### Alternatywy dla Kubernetes

- Docker Compose --- jak wyżej
- Nomad, Docker Swarm --- własne, oddzielne orkiestratory, limitują do konkretnej technologii zamiast popularniejszego w świecie IT Kubernetesa

### Talos Linux

Idealnie wpasowuje się w wymaganie deklaratywności z użyciem Kubernetesa. Od wstępnej konfiguracji, przez deklaratywne zarządzanie pluginami na wsparcie aktualizacji przez Terraform kończąc, jest to wybór stworzony właśnie na takie wymagania [@talos-what; @talos-philosophy].

#### Alternatywy dla Talos Linux

- Flatcar z `kubeadm` --- Flatcar to tylko system, do którego i tak trzeba doinstalować Kubernetes, co dokłada pracy oraz skomplikowania [@flatcar-k8s].

### Cilium

Pierwotnie Cilium miał być tylko łącznikiem z siecią zewnętrzną, ponieważ żadne inne rozwiązanie nie pozwalało na odczyt oryginalnego adresu IP zapytania do serwerów gier [@cilium-kpr; @cilium-lbipam]. Okazało się jednak, że jest w stanie zastąpić również każdą inną pojedynczą funkcję, którą domyślnie obsługują oddzielne serwisy i które wymagają dodatkowej konfiguracji, dlatego Cilium odpowiada również za:

- sieć między podami
- sieć pomiędzy usługami
- wymuszanie reguł dostępu sieciowego pomiędzy podami
- przydział i ogłaszanie adresów typu LoadBalancer w sieci lokalnej [@cilium-l2]
- udostępnianie logów dostępu i zapytań sieciowych w klastrze [@cilium-intro]

#### Alternatywy dla Cilium

- Flannel lub MetalLB --- dwa oddzielne zasoby, brak możliwości uzyskania oryginalnego adresu IP przy wspólnym adresie IP pomiędzy serwisami [@metallb-usage].
- ServiceLB --- pozostałość z k3s, odrzucony z tych samych powodów
- Calico z eBPF --- brak możliwości przypisania wielu serwisów do jednego wirtualnego adresu IP bez zachowania źródła zapytań [@calico-lbipam]

### Terraform

W tym przypadku wybór został wymuszony przez brak opcji ze wszystkimi wymaganymi funkcjami. Alternatywą, do której były podejmowane dwie próby migrowania, miał być bliźniaczy projekt OpenTofu, ale niestety na moment pisania pracy nie ma wszystkich wymaganych dla tego projektu funkcji swojego pierwowzoru.

#### Alternatywy dla Terraform

- OpenTofu --- brak backendu stanu dla OCI [@opentofu-backends]
- Ansible --- gorsze zarządzanie stanem oraz implementacja do tworzenia i zarządzania zasobami
- Pulumi --- potrzeba przepisania plików definiujących stan na język programowania, brak backendu stanu dla OCI [@pulumi-backends]

### Argo CD

Argo CD jest jednym z najpopularniejszych narzędzi do implementacji Continuous Deployment --- wysoce konfigurowalny został wybrany głównie ze względu na swoje WebUI, które daje szybki i prosty sposób na monitorowanie statusu implementowania zmian i zdrowia stanu synchronizacji klastra [@argocd-docs].

#### Alternatywy dla Argo CD

- Flux CD --- brak graficznego panelu WWW [@flux-ecosystem]
- Fleet --- narzuca użycie innego systemu Kubernetes --- Ranchera [@rancher-fleet]
- Helmfile --- nie działa bezpośrednio w klastrze, wymaga budowy własnego systemu monitorowania stanu

### Bitwarden Secrets Manager + External Secrets Operator

Pomimo że ten projekt trzyma się założeń IaC, to po powyższym widać, że i tak takie podejście często wymaga wielu niezależnych od siebie narzędzi, dlatego trzeba było znaleźć coś, co jest w stanie być używane we wszystkich miejscach, gdzie używane są sekrety.

Po sprawdzeniu opcji okazało się, że Bitwarden Secrets Manager jest już w cenie zwykłej subskrypcji Bitwarden, za którą i tak już płaciłem, a sama w sobie implementacja jest prosta, bo wymaga tylko jednego klucza do odczytania sekretów. Jedyną rzeczą dodatkową był wymóg użycia External Secrets Operator (ESO) w Kubernetesie, czyli uniwersalnego łącznika pomiędzy systemem sekretów Kubernetesa i menedżerami sekretów [@eso-bitwarden].

#### Alternatywy dla BWS + ESO

- Sealed Secrets --- dostępne tylko dla Kubernetesa, więc sekrety trzeba utrzymywać w dwóch miejscach dla Terraformu i CI [@sealed-secrets]
- Vault i OpenBao --- wymaganie utrzymania własnego serwera, który właśnie powinien być odporny na utratę danych, bo potem nie dałoby się odzyskać kopii zapasowych [@openbao-seal]
- SOPS --- nie podobał mi się koncept trzymania sekretów w repo, nawet jeżeli zaszyfrowanych [@sops-docs]
- 1Password --- dodatkowe i płatne konto do utrzymania

### Borg + Hetzner Storage Box

Kopia zapasowa, niezależnie od tego, jak duża, najlepiej jakby była: tania w przechowaniu, szybko tworzona, szyfrowalna, wersjonowana oraz tania i szybka w odzyskaniu.

Połączenie serwisu Hetzner Storage Box, który zapewnia niską cenę oraz bezpłatny odczyt i zapis danych wraz z programem Borg pozwalającym na wersjonowanie przez trzymanie wielostopniowej kopii zapasowej oraz konfigurację rodzaju kompresji zapewniającej prędkość i szyfrowania zapewniającego bezpieczeństwo danych daje nam bardzo dobrą podstawę do utrzymywania długotrwałych i z czasem coraz większych kopii bez martwienia się o wysokie koszty albo parodniowe sekwencje odzyskiwania danych [@borg-docs].

#### Alternatywy dla Borg + Hetzner

- Restic --- Storage Box Hetznera nie wspiera go natywnie [@hetzner-storage-box; @restic-docs]
- Velero --- wymaga magazynu obiektowego, a Storage Box to zwykły dysk sieciowy [@velero-fsb]

### Authentik

Dostęp do serwisów oraz dostęp do API infrastruktury miał być zawsze dostępny z każdego miejsca, gdzie jest internet, z różnicą, że serwisy muszą być weryfikowane na podstawie sprawdzenia logowania użytkownika niezależnie od urządzenia [@authentik-proxy]. Decyzja zapadła na Authentika, ponieważ jako jeden z niewielu ma pełne i oficjalne wsparcie Terraformu.

#### Alternatywy dla Authentika

- Authelia --- dużo prostsze oprogramowanie, nie wspiera konfiguracji przez Terraform, tylko przez plik konfiguracyjny z ograniczonymi opcjami do grupowania użytkowników
- oauth2-proxy --- brak wsparcia OIDC kluczowego dla niektórych serwisów

### Tailscale

W tym samym czasie, dostęp do API przez swoją naturę nie może być kontrolowany przez przeglądarkę, bo docelowym klientem takiego serwisu jest narzędzie, a nie graficzna strona, dlatego przyjęty został wymóg weryfikowania urządzenia przed pierwszym dostępem zamiast weryfikować go w trakcie zapytania [@tailscale-how; @tailscale-acl]. Tailscale wyróżnia się na tle swoich alternatyw dzięki wielu pomocnym w tym projekcie funkcjom, jak używanie go jako narzędzia do logowania SSH bez potrzeby wymiany kluczy oraz łącznika z klastrem, który buduje do niego niezależną i zaszyfrowaną drogę dostępu.

#### Alternatywy dla Tailscale

- Headscale --- własny serwer dla Tailscale, więc nie zyskujemy nic, bo połączenie i tak jest szyfrowane, a musimy zarządzać serwerem własnoręcznie [@headscale-features]
- Cloudflare Tunnel z Cloudflare Access --- TLS zarządzany na ich poziomie, więc istnieje szansa podejrzenia czystego ruchu sieciowego oraz limity dotyczące wielkości przesyłanych plików [@cloudflare-warunki; @cloudflare-413].
- ZeroTier --- mniej wbudowanych funkcji, takich jak obsługa SSH oraz małe limity urządzeń [@zerotier-cennik]
- NetBird --- młodszy ekosystem, często w wersjach wczesnych alpha

## Weryfikacja potrzeb

Aby poprawnie sprawdzić, czy narzędzia zostały dobrane poprawnie, należy teraz sprawdzić wytyczne, którymi się kierowaliśmy przy ich wyborze:

- Test na dostępność do danych przez wykonywanie zapytań sieciowych na konkretne serwisy
- Monitorowanie sieci przez Hubble przez przynajmniej 24 h
- Sprawdzenie szyfrowania danych przepływających przez serwisy zewnętrzne
- Zapis dostępności serwisów wobec SLO, wliczając w to awarie
- Zliczanie sumarycznej kwoty utrzymania projektu
- Weryfikacja nieoczekiwanego dryfu w systemie
- Próby połączenia do API oraz przez SSH przez Tailscale, które powinno zezwalać na dostęp, oraz internetu, które powinno odrzucić połączenia
- Zweryfikowanie całej historii w celu znalezienia sekretów zapisanych bezpośrednio w kodzie lub gicie
- Sprawdzenie zgodności z praktyką utrzymania kopii zapasowych 3-2-1
- Udane odtworzenie danych z kopii i porównanie jej z oryginałem

| ID | Wymaganie | Próg | Sprawdzenie |
| ------ | ------------------------ | ------------------------------ | ------------------------------ |
| F1 | Lokalne serwisy na jednej domenie | Hostowanie każdego wymaganego serwisu | potwierdzony dostęp do każdej usługi |
| F2 | Dostęp z internetu, ale tylko po logowaniu | powrót na stronę logowania dla określonych serwisów | Zapytania sieciowe bez uwierzytelnienia |
| F3 | dostęp serwisowy SSH i k8s API tylko z sieci prywatnej | Odrzucenie zapytań płynących spoza sieci prywatnej | Wysyłanie zapytań sieciowych na te zasoby z sieci Tailscale i internetu |
| F4 | Stan definiowany kodem z automatycznie poprawianym dryfem | Plan Terraforma oraz Argo CD pokazuje brak zmian | `terraform plan` w dwóch różnych momentach w czasie |
| F5 | Solidna dzięki praktyce 3-2-1, zgodna z oryginałem, kopia zapasowa | Kopie są cykliczne i zdrowe | Sprawdzenie przebiegu oraz integralności kopii, porównanie próbki ze swoim oryginałem |
| N1 | Maksymalizacja prywatności | Serwisy zewnętrzne posiadają tylko dane zaszyfrowane lub ich metadane | Sprawdzenie przepływu ruchu sieciowego |
| N2 | Brak sekretów w kodzie | Repozytorium oraz jego historia nie zawiera w sobie aktywnych sekretów | Projekt sprawdzony narzędziem `gitleaks` |
| N3 | Repozytorium jedynym źródłem prawdy | CI/CD cofa zmiany niezapisane w tej kopii kodu | Tak samo jak F4 |
| N4 | Dostępność SLO | minimum 99% | Narzędzia Grafana i Mimir |
| N5 | Koszt | <=2374,24 zł rocznie | Monitorowanie poboru prądu w czasie z gniazdka, cen prądu oraz opłat za serwisy zewnętrzne |

### Wymagania nie sprawdzane

Pełne odtworzenie danych oraz przywrócenie kopii zapasowej zostało zastąpione próbką. Decyzję podjęto na podstawie założenia, że reszta danych jest przechowywana w taki sam sposób w takich samych warunkach.

Monitorowane serwisy są ograniczone tylko do całej maszyny. Nie zapisujemy metryk od nas niezależnych, takich jak:

- Dostępność łącza --- niezależnie od tego, czy wina leży po stronie operatora czy routera
- Nadrzędny serwer DNS Cloudflare
- Stan włączenia maszyny --- nie możemy czegoś zapisać, jeżeli sam serwis jest wyłączony
