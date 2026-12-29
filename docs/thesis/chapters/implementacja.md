# Implementacja

Z powodu potrzeby ciągłej ręcznej odbudowy infrastruktury oraz systemu projekt był z czasem tworzony i poprawiany zgodnie z konceptem IaC, dzięki czemu odtworzenie całości (włącznie z częścią chmurową) wymaga mniejszego nakładu wiedzy niż stawianie wszystkiego ręcznie.

## Układ projektu

Projekt podzielony został logicznie i funkcjonalnie, według sposobu wdrażania zmian.

### Zmiany wdrażane bezpośrednio przez dewelopera albo GitHub Actions

- `Terraform/` --- główny folder trzymający pliki deklaracyjne infrastruktury
  - `apps/` --- deklaracje stanu aplikacji takich jak Jellyfin, Sonarr, Authentik oraz AdGuard Home
  - `./` --- deklaracje stanu systemów oraz zasobów, zarówno w domu, jak i w chmurze: m.in. Proxmox, Talos, Oracle Cloud, Tailscale oraz Bitwarden Secrets Manager
- `Ansible/` --- zestawy instrukcji (_playbooki_) dla tego, czego nie dało się zadeklarować w Terraformie, np. ustawień hosta Proxmox

### Zmiany wdrażane przez Argo CD

- `Kubernetes/` --- zasoby w postaci plików YAML działające na klastrze oraz pliki konfiguracyjne serwisów, które nie mają swojego dostawcy (_providera_) Terraform
  - `bootstrap/` --- usługi, z których korzystają serwisy, np. Traefik, Authentik i Longhorn (wyjątek: `cilium/` i `argocd/`, wdrażane przez Terraform) oraz własna wtyczka do Traefika, zwracająca kod `401` zamiast przekierowania na stronę logowania programom innym niż przeglądarka
  - `apps/` --- serwisy, z którymi użytkownik bezpośrednio wchodzi w interakcje

### Pozostałe

- `scripts/` --- skrypty pomocnicze do zarządzania projektem
- `.github/workflows/` --- automatyzacje (_workflowy_) GitHub Actions do wdrażania zmian na infrastrukturze bez potrzeby ręcznego pobierania sekretów na inne urządzenie

### Pliki ważne

- `.mise.toml` oraz `mise.lock` --- deklaracja narzędzi wymaganych w projekcie, instalowanych przez `mise`
- `pyproject.toml` oraz `uv.lock` --- wymagania pythonowe
- `.env` --- jedyny sekret wpisywany ręcznie: token do Bitwarden Secrets Manager (wzór w `.env.example`)
- `scripts/setup-env.sh` --- skrypt wczytujący pozostałe sekrety do powłoki dewelopera
- `.pre-commit-config.yaml` oraz `.kube-linter.yaml` --- reguły sprawdzające kod w GitHub Actions oraz przed wypuszczeniem go poza kopię lokalną
- `renovate.json5` --- zasady automatycznych aktualizacji
- `AGENTS.md` --- zbiór zasad dla agentów AI

## Stawianie środowiska

Instrukcje do poprawnego postawienia środowiska zostały już opisane w ramach przejścia na IaC w pliku `SETUP.md`, po angielsku, w repozytorium projektu, ale na potrzeby tej pracy opisano je również poniżej.

### Konta zewnętrzne

Serwisy, z których korzysta ten homelab, to: Cloudflare (z domeną kupioną w OVH), Google Cloud, Oracle Cloud, Bitwarden Secrets Manager, Tailscale, Hetzner Cloud, Discord oraz GitHub.

### Wymagania wstępne

Wiele akcji i wymagań jest na tak niskim poziomie i na tyle niezmiennych, że zadeklarowanie ich w kodzie nie daje dużych korzyści lub bywa niemożliwe, dlatego przed rozpoczęciem należy:

1. Zainstalować Proxmox VE na wybranej maszynie i wygenerować token do jego API.
2. Stworzyć pule ZFS `Storage` oraz `SSDStage`.
3. Zmapować w Proxmoxie kartę graficzną jako `gpu` oraz koordynator USB Zigbee (łączność z urządzeniami inteligentnego domu) jako `Zigbee`.
4. Zdefiniować w Tailscale tagi `tag:ci` i `tag:proxmox`, a maszynę z Proxmoxem dodać do sieci z tagiem `tag:proxmox`.
5. Przypisać w routerze maszynie statyczny adres IP `192.168.1.10`, ograniczyć pulę DHCP do `192.168.1.180-253` oraz przekierować porty 80 i 443 na adres Traefika `192.168.1.11`.
6. Stworzyć aplikację GitHub z dostępem do sekretów i zmiennych repozytorium oraz zainstalować aplikację Renovate.
7. Stworzyć w Bitwarden Secrets Manager 2 projekty: `interstellar` na sekrety ręczne i `interstellar-generated` na sekrety tworzone przez Terraform, a identyfikatory organizacji i projektów wpisać do `bitwarden-store.yaml` i `bitwarden-store-generated.yaml` w repozytorium.
8. Wygenerować osobne tokeny do Bitwarden Secrets Manager dla dewelopera, GitHub Actions (sekret `BW_ACCESS_TOKEN`) i klastra.
9. W projekcie `interstellar` uzupełnić sekrety wymienione wraz z uprawnieniami w `SETUP.md`.

### Środowisko deweloperskie

W tej części założono, że deweloper używa środowiska bazującego na UNIX (_Unix-like_), czyli macOS lub dowolnej popularnej dystrybucji Linuxa, a samo repozytorium jest już na dysku użytkownika.

Z racji tego, że projekt był tworzony na dużej liczbie maszyn, od laptopów z macOS, przez tablety z Windowsem, po komputery z Linuxem, ważna była również przenośna i deklaratywna metoda utrzymania środowiska deweloperskiego. Po wielu próbach ostatecznie najwygodniejszym wyborem okazał się `mise` [@mise], który wraz ze standardowym `git` oraz `gh` i `tailscale` należy do jedynych wymagań na systemie dewelopera, aby móc kontynuować.

Trzema komendami --- `mise trust`, `mise install` i `mise run install` --- instalowane są wszelkie zależności narzędziowe projektu (zadeklarowane wcześniej m.in. w `.mise.toml` i `mise.lock`). Następnie w pliku `.env` skopiowanym z `.env.example` uzupełnia się pole `BWS_ACCESS_TOKEN` jednym z wcześniej wygenerowanych tokenów do Bitwarden Secrets Manager **z uprawnieniem do zapisu**.

Pozostałe sekrety znajdują się już w wyżej wymienionym BWS, więc wystarczy uruchomić skrypt komendą `source scripts/setup-env.sh`. Dzięki niemu zostaną one wpisane do aktualnej powłoki jako zmienne środowiskowe, z których niedługo skorzysta Terraform. Ważne jest, że nie zostaną one zapisane na stałe (poza konfiguracją i kluczem OCI w `~/.oci/`), tylko do końca aktywnej sesji powłoki, więc po ponownym uruchomieniu okna terminala ten krok trzeba ponowić.

### Wdrażanie

Gdy wszystkie sekrety zostały już załadowane, można zacząć stawianie zasobów z folderu `Terraform/` (krok 1 na rysunku \ref{fig:budowa}):

```bash
# stan lokalnie: bucket na plik stanu tworzy dopiero ten apply
echo 'terraform { backend "local" {} }' > backend_override.tf
# pobranie dostawców (providerów)
terraform init
# przejęcie zasad Tailscale zmienionych ręcznie (tag:ci)
terraform import tailscale_acl.main acl
terraform apply
```

Komendą `terraform plan` można zweryfikować, co zostanie stworzone. Ta komenda służy również do sprawdzenia, jakie konsekwencje będą miały ewentualne zmiany w przyszłości. Komenda `terraform apply` najpierw również wykonuje planowanie zmian, a potem faktycznie wykonuje dane polecenia na zasobach.

![Kolejność i zależności kroków budowy środowiska](figures/budowa.tex){#fig:budowa}

#### Terraform

Po wykonaniu `terraform apply` powstają:

- Sekrety, których użytkownik nie powinien modyfikować, np. wylosowane hasła i klucze API (projekt `interstellar-generated`)
- Tailscale:
  - ACL (_Access Control List_/lista kontroli dostępu) z pliku w repozytorium
  - klucz `cluster`, którym maszyny z Talosem dołączają do sieci
  - klienci OAuth dla GitHub Actions oraz operatora Tailscale w klastrze
- Oracle Cloud:
  - maszyna wirtualna na użytek własny (poza zakresem pracy) wraz z siecią i zasadami zapory sieciowej
  - kontener (_bucket_) na plik stanu Terraforma
  - serwis SMTP do wysyłania wiadomości e-mail z własnej domeny
  - budżet z powiadomieniem e-mail po przekroczeniu darmowego limitu
- Hetzner Storage Box o pojemności 1 TB --- tania przestrzeń na zewnętrzną kopię zapasową
- Zmienne i sekrety GitHub Actions, aby CI/CD mogło samo wdrażać zmiany
- Proxmox:
  - obrazy instalacyjne Talosa (osobny dla maszyny z kartą graficzną) z rozszerzeniami `iscsi-tools`, `qemu-guest-agent`, `util-linux-tools` i `tailscale`, a dla GPU również `mei`, `xe` i `i915`
  - 3 maszyny wirtualne z adresami IP `192.168.1.<id maszyny>` i wspólnym wirtualnym adresem klastra `192.168.1.100`
- Klaster Talos:
  - konfiguracja łącząca maszyny w klaster oraz pliki dostępu `kubeconfig` i `talosconfig`
  - token i certyfikat do Bitwarden Secrets Manager dla External Secrets Operator
  - Cilium oraz Argo CD, które wdraża resztę folderu `Kubernetes/`

Maszyny wirtualne zostały od siebie uzależnione w Terraformie, aby w momencie aktualizacji Talosa były aktualizowane po kolei zamiast naraz, co ogranicza przerwy techniczne. Gdy jedna maszyna przechodzi aktualizację, pozostałe są w stanie przejąć jej pracę (poza usługami przypiętymi do sprzętu: Jellyfin i uczenie maszynowe Immicha na `talos-1`, drukarka na `talos-2`).

#### Ansible

Zadaniem Ansible jest uruchomienie komend, które ustawią środowisko tam, gdzie Terraform jest niemożliwy lub przynajmniej niewygodny w użyciu. Uruchamiając komendę

```bash
ansible-playbook setup-proxmox.yaml
```

w folderze `Ansible`, otrzymuje się:

- serwer NFS --- testowany przy każdym uruchomieniu komendy
- tryb oszczędzania energii przez oprogramowanie `TLP`, `powertop` oraz `hd-idle` do usypiania dysków twardych, ustawienie krzywej wentylatorów oraz wyłączenie nieużywanych urządzeń USB
- alerty na Discord dla smartd oraz ZFS do monitorowania zdrowia dysków
- skonfigurowane parametry sieciowe potrzebne, aby host działał jako węzeł wyjściowy (_exit node_) Tailscale
- zapisywanie logów z konsol szeregowych maszyn wirtualnych
- przekazanie drukarki do maszyny `talos-2`
- skonfigurowany folder `/srv/downloads` na podstawie `mergerfs` stworzony z puli SSD `SSDStage` oraz macierzy HDD `Storage`
- parametry konfiguracji modułu ZFS

Krok ten wykonuje się po Terraform, ponieważ konfiguruje on również maszyny wirtualne, a nie tylko samego hosta.

#### Przeniesienie stanu

Stan, który trzyma informacje o zasobach, został utworzony w kroku Terraform tylko jako plik lokalny. Jeżeli ma on być dostępny dla CI GitHub Actions oraz innych maszyn, należy przenieść go do utworzonego wcześniej bucketa w OCI, używając komend:

```bash
rm backend_override.tf
# najpierw plik backend.auto.hcl według SETUP.md
terraform init -migrate-state -backend-config=backend.auto.hcl
```

Program zapyta o pozwolenie, a wpisanie `yes` uruchamia migrację stanu na backend OCI Object Storage.

#### Samobudowa w Argo CD

Od momentu wykonania kroku Ansible zasoby powinny już mieć wszystko, czego potrzebują do uruchomienia się (z wyjątkiem Grafany, Immicha, Pelicana i panelu CrowdSec, czekających na sekrety z `Terraform/apps`). Można monitorować stan w terminalu przy pomocy skryptu `./scripts/setup-kubeconfig.sh`, który stworzy pliki konfiguracyjne potrzebne dla `talosctl` oraz `kubectl`, których to właśnie można użyć do podglądu aktualnego stanu systemu.

Argo CD powinno po jakimś czasie przejść w stan Synced, po drodze tworząc przestrzenie nazw, wolumeny, definicje, deploymenty i na końcu zasoby spoza standardu Kubernetes.

W statusie `app-of-apps` może być również status wskazujący na błędy podczas wdrażania --- jest to spowodowane wymaganymi zależnościami, które jeszcze nie zostały spełnione --- np. brak zsynchronizowanego sekretu.

#### Terraform aplikacji

W tym momencie można już zaaplikować konfigurację aplikacji na serwerze. Aby to zrobić, trzeba uruchomić komendę:

```bash
./scripts/port-forward-apps.sh &
```

która uruchomi w tle most pomiędzy aplikacjami przez `kubectl port-forward` a maszyną, na której uruchamiany jest skrypt, żeby Terraform miał dostęp do ich API bezpośrednio.

Nie trzeba już tworzyć tymczasowego pliku stanu, ponieważ jego docelowe miejsce już istnieje. Teraz zostało tylko uruchomić na wzór kroku Terraform:

```bash
cd Terraform/apps
terraform init -backend-config=../backend.auto.hcl && terraform apply
```

Terraform stworzy wszystkie zasoby w aplikacjach takich jak Authentik, Jellyfin oraz AdGuard. Od tej chwili cały rozwój aplikacji może iść wyłącznie przez repozytorium GitHub, a logowanie przechodzi przez centralny system Authentika (OIDC albo pośrednik `forward-auth`).

## Historia i rozwój

Poniżej opisane będą główne etapy rozwoju projektu:

### Skrypty ręczne

1 stycznia 2024 roku zostało założone repozytorium z tym projektem. Zawierało wtedy tylko pliki docker-compose oraz parę skryptów. Na tamtą chwilę wszystko było wdrażane ręcznie, ale był to już moment, gdy powstawały skrypty dla ułatwienia pracy w przyszłych odtworzeniach systemu. Dodatkowo cały ruch był przekierowywany przez VPS na Oracle, czego przyczyną był CG-NAT, czyli brak publicznego adresu IP od dostawcy internetu.

Następnie w lipcu tego samego roku doszły GitHub Actions, Tailscale SSH oraz Renovate. Nie było jednak żadnego systemu do wykrywania dryfu, żadnego monitoringu oraz kopii zapasowych, a zmiany w większości były wdrażane najpierw ręcznie, potem dopiero wrzucane na repozytorium (od kwietnia 2025 przez CI).

### k3s i IaC

Rok później, bo w lipcu 2025, zostały wypchnięte zmiany, które po raz pierwszy zawierały w sobie pliki Terraform oraz Ansible. Było to również pierwsze podejście do Kubernetesa. Na tamtą chwilę był to tylko jeden węzeł k3s (lekkiej dystrybucji Kubernetesa), który w dodatku był kontenerem LXC, a nie pełną maszyną wirtualną, więc nie było ani zalet wielu maszyn naraz, ani zalet dodatkowej warstwy wirtualizacji.

### Talos Linux, Argo CD i maszyny wirtualne

Jest to implementacja aktualna --- wdrożona w lutym 2026. Zawierała w sobie kompletne odnowienie infrastruktury, czyli zamiast jednego kontenera weszły 3 maszyny wirtualne z Talos Linux, stan aktualny trzymany przez Argo CD, automatyczne pobieranie zmian z repozytorium i dużo szersze definicje w Terraformie.

W drugiej połowie 2026 roku projekt przeszedł też przegląd bezpieczeństwa, po którym dodano filtrowanie sieci pomiędzy serwisami przez NetworkPolicy w Kubernetesie, a z powodu zmiany dostawcy internetu wycofano VPS na Oracle jako proxy do serwera domowego, który ma teraz publiczny adres IP.

Zrobiono również przejście z Flannela na Cilium przez potrzebę implementacji serwerów gier z zachowaniem oryginalnych adresów graczy.

Pod koniec roku 2026 projekt dostał również przegląd zgodności z IaC, z powodu którego usunięto część skryptów i czynności ręcznych na rzecz Terraforma oraz IaC.
