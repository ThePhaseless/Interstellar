# Implementacja {#sec:implementacja}

Z powodu potrzeby częstej ręcznej odbudowy infrastruktury projekt (włącznie z częścią chmurową) był z czasem poprawiany zgodnie z podejściem IaC.

## Układ projektu

Projekt podzielony został według sposobu wdrażania zmian.

Zmiany wdrażane bezpośrednio przez dewelopera albo GitHub Actions:

- `Terraform/` --- główny katalog zawierający pliki deklaracyjne infrastruktury
  - `apps/` --- deklaracje stanu aplikacji takich jak Jellyfin, Sonarr, Authentik oraz AdGuard Home
  - `./` --- deklaracje stanu systemów i zasobów, zarówno w domu, jak i w chmurze: m.in. Proxmox, Talos, Oracle Cloud, Tailscale oraz Bitwarden Secrets Manager
- `Ansible/` --- zestawy instrukcji (_playbooki_) dla tego, czego nie dało się zadeklarować w Terraform, np. ustawień hosta Proxmox

Zmiany wdrażane przez Argo CD:

- `Kubernetes/` --- zasoby w postaci plików YAML działające na klastrze oraz pliki konfiguracyjne usług, które nie mają swojego dostawcy (_providera_) Terraform
  - `bootstrap/` --- usługi platformy, z których korzystają aplikacje, np. Traefik, Authentik i Longhorn (wyjątek: `cilium/` i `argocd/`, wdrażane przez Terraform) oraz własna wtyczka do Traefik, zwracająca kod `401` zamiast przekierowania na stronę logowania programom innym niż przeglądarka
  - `apps/` --- aplikacje użytkowe i ich usługi pomocnicze, np. kopie zapasowe

Pozostałe katalogi:

- `Tailscale/` --- zasady dostępu do sieci prywatnej
- `scripts/` --- skrypty pomocnicze do zarządzania projektem
- `.github/workflows/` --- automatyzacje (_workflowy_) GitHub Actions do wdrażania zmian na infrastrukturze bez potrzeby ręcznego pobierania sekretów na inne urządzenie

Wybrane pliki:

- `.mise.toml` i `mise.lock` --- deklaracja narzędzi wymaganych w projekcie, instalowanych przez `mise` [@mise]
- `pyproject.toml` i `uv.lock` --- zależności języka Python
- `.env` --- jedyny sekret zapisywany w kopii lokalnej: token do Bitwarden Secrets Manager (wzór w `.env.example`)
- `scripts/setup-env.sh` --- skrypt wczytujący pozostałe sekrety do powłoki dewelopera
- `.pre-commit-config.yaml` i `.kube-linter.yaml` --- reguły sprawdzające kod odpowiednio przed zapisaniem zmiany w kopii lokalnej i w GitHub Actions
- `renovate.json5` --- zasady automatycznych aktualizacji
- `AGENTS.md` --- zbiór zasad dla agentów AI

## Konta i wymagania wstępne

Instrukcje budowy środowiska zostały już opisane w ramach przejścia na IaC w pliku `SETUP.md`, po angielsku, w repozytorium projektu, ale na potrzeby tej pracy przedstawiono je poniżej.

Usługi zewnętrzne, z których korzysta ten homelab, to: Cloudflare (z domeną kupioną w OVH), Google Cloud, Oracle Cloud, Bitwarden Secrets Manager, Tailscale, Hetzner Cloud, Discord oraz GitHub.

Wiele akcji i wymagań jest na tyle niskopoziomowych i niezmiennych, że zadeklarowanie ich w kodzie nie daje dużych korzyści lub bywa niemożliwe, dlatego przed rozpoczęciem należy:

1. Zainstalować Proxmox VE na ZFS, z nazwą hosta `carbon`, i wygenerować token do jego API.
2. Stworzyć pule ZFS `Storage` i `SSDStage`.
3. Zmapować w Proxmox kartę graficzną jako `gpu` oraz koordynator USB Zigbee (łączność z urządzeniami inteligentnego domu, dla maszyny Home Assistant poza zakresem pracy) jako `Zigbee`.
4. Zdefiniować w Tailscale tagi `tag:ci` i `tag:proxmox`, a maszynę z systemem Proxmox dodać do sieci z tagiem `tag:proxmox`.
5. Przypisać w routerze maszynie statyczny adres IP `192.168.1.10`, ograniczyć pulę DHCP do `192.168.1.180-253` oraz przekierować porty 80 i 443 na adres usługi Traefik `192.168.1.11`.
6. Stworzyć aplikację GitHub z dostępem do sekretów i zmiennych repozytorium i zainstalować aplikację Renovate.
7. Stworzyć w Bitwarden Secrets Manager 2 projekty: `interstellar` na sekrety ręczne i `interstellar-generated` na sekrety tworzone przez Terraform, a identyfikatory organizacji i projektów wpisać do `bitwarden-store.yaml` i `bitwarden-store-generated.yaml` w repozytorium.
8. Wygenerować osobne tokeny do Bitwarden Secrets Manager dla dewelopera, GitHub Actions (sekret `BW_ACCESS_TOKEN`) i klastra.
9. W projekcie `interstellar` uzupełnić sekrety wymienione wraz z uprawnieniami w `SETUP.md`.

## Środowisko deweloperskie

W tej części założono, że deweloper używa środowiska bazującego na UNIX (_Unix-like_), czyli macOS lub dystrybucji systemu Linux, a samo repozytorium jest już na dysku użytkownika.

Z racji tego, że projekt był tworzony na wielu maszynach, od laptopów z macOS, przez tablety z Windows, po komputery z Linux, ważna była przenośna i deklaratywna metoda utrzymania środowiska deweloperskiego. Wybrano narzędzie `mise` (aktywowane w powłoce), które wraz ze standardowym `git`, `gh` (zalogowanym) i `tailscale` należy do jedynych wymagań na komputerze dewelopera.

Trzema poleceniami --- `mise trust`, `mise install` i `mise run install` --- instalowane są wszelkie zależności narzędziowe projektu (zadeklarowane wcześniej m.in. w `.mise.toml` i `mise.lock`). Następnie w pliku `.env` skopiowanym z `.env.example` uzupełnia się pole `BWS_ACCESS_TOKEN` jednym z wcześniej wygenerowanych tokenów do Bitwarden Secrets Manager **z uprawnieniem do zapisu**.

Pozostałe sekrety znajdują się w BWS, więc wystarczy uruchomić skrypt poleceniem `source scripts/setup-env.sh`. Dzięki niemu sekrety potrzebne narzędziom lokalnym zostaną wpisane do aktualnej powłoki jako zmienne środowiskowe, z których skorzystają Terraform i Ansible. Nie zostaną one zapisane na stałe (poza konfiguracją i kluczem OCI w `~/.oci/`), a jedynie do końca aktywnej sesji powłoki, więc po ponownym uruchomieniu okna terminala tę czynność trzeba powtórzyć.

## Krok 1: infrastruktura w Terraform

Gdy wszystkie sekrety zostały już załadowane, można zacząć tworzenie zasobów z katalogu `Terraform/` (krok 1 na rysunku \ref{fig:budowa}, listing \ref{lst:krok1}).

![Kolejność i zależności kroków budowy środowiska \protect\citegsi{claude-code}](figures/budowa.tex){#fig:budowa}

```{#lst:krok1 .bash caption="Krok 1: pierwsze wdrożenie infrastruktury"}
# stan lokalnie: kontener na plik stanu tworzy dopiero ten apply
printf 'terraform {\n  backend "local" {}\n}\n' > backend_override.tf
# pobranie dostawców (providerów)
terraform init
# najpierw certyfikaty klastra, potrzebne dostawcom do planowania
terraform apply -target=talos_machine_secrets.cluster
# cała infrastruktura
terraform apply
```

Poleceniem `terraform plan` można zweryfikować, co zostanie stworzone. Służy ono też do sprawdzenia, jakie konsekwencje będą miały ewentualne zmiany w przyszłości. Polecenie `terraform apply` najpierw wykonuje planowanie, a następnie wprowadza zmiany w zasobach.

Po wykonaniu `terraform apply` powstają:

- Sekrety, których użytkownik nie powinien modyfikować, np. wylosowane hasła i klucze API (projekt `interstellar-generated`)
- Tailscale:
  - ACL (_Access Control List_/lista kontroli dostępu) z pliku w repozytorium
  - klucz `cluster`, którym maszyny Talos dołączają do sieci
  - klienci OAuth dla GitHub Actions i operatora Tailscale w klastrze
- Cloudflare: rekordy DNS domeny i poczty
- Oracle Cloud:
  - maszyna wirtualna na użytek własny (poza zakresem pracy) wraz z siecią i zasadami zapory sieciowej
  - kontener (_bucket_) na plik stanu Terraform
  - usługa SMTP do wysyłania wiadomości e-mail z własnej domeny
  - budżet z powiadomieniem e-mail po przekroczeniu darmowego limitu
- Hetzner Storage Box o pojemności 1 TB --- przestrzeń na zewnętrzną kopię zapasową
- Zmienne i sekrety GitHub Actions, aby CI/CD mogło samo wdrażać zmiany
- Proxmox:
  - obrazy instalacyjne Talos (osobny dla maszyny z kartą graficzną) z rozszerzeniami `iscsi-tools`, `qemu-guest-agent`, `util-linux-tools` i `tailscale`, a dla GPU również `mei`, `xe` i `i915`
  - 3 maszyny wirtualne z adresami IP `192.168.1.<id maszyny>` i wspólnym wirtualnym adresem klastra `192.168.1.100`
- Klaster Talos:
  - konfiguracja łącząca maszyny w klaster oraz dane dostępowe `kubeconfig` i `talosconfig`
  - token i certyfikat do Bitwarden Secrets Manager dla External Secrets Operator
  - Cilium i Argo CD, które wdraża resztę katalogu `Kubernetes/`

Maszyny wirtualne zostały od siebie uzależnione w Terraform, aby system Talos był na nich aktualizowany po kolei zamiast naraz, co ogranicza przerwy techniczne. Gdy jedna maszyna przechodzi aktualizację, pozostałe są w stanie przejąć jej pracę (poza usługami przypiętymi do sprzętu: Jellyfin, uczenie maszynowe Immich i synchronizacja napisów na `talos-1`, drukarka na `talos-2`).

## Krok 2: konfiguracja hosta w Ansible

Zadaniem Ansible (krok 2 na rysunku \ref{fig:budowa}) jest uruchomienie poleceń, które ustawią środowisko tam, gdzie użycie Terraform jest niemożliwe lub niewygodne. Uruchamiając polecenie `ansible-playbook setup-proxmox.yaml` w katalogu `Ansible`, otrzymuje się:

- serwer NFS --- testowany przy każdym uruchomieniu polecenia
- tryb oszczędzania energii przez oprogramowanie `TLP`, `powertop` oraz `hd-idle` do usypiania dysków twardych, ustawienie stałej prędkości wentylatorów oraz wyłączenie nieużywanych urządzeń (USB, Wi-Fi, karta sieciowa)
- alerty na Discord dla smartd i ZFS do monitorowania zdrowia dysków
- skonfigurowane parametry sieciowe potrzebne, aby host działał jako węzeł wyjściowy (_exit node_) Tailscale
- zapisywanie logów z konsol szeregowych maszyn wirtualnych
- przekazanie drukarki do maszyny `talos-2`
- skonfigurowany katalog `/srv/downloads` na podstawie `mergerfs` stworzony z puli SSD `SSDStage` i macierzy HDD `Storage`
- parametry modułu i zbiorów danych ZFS
- utwardzona konfiguracja SSH (logowanie tylko kluczem)

Krok ten wykonuje się po kroku 1, ponieważ konfiguruje on też maszyny wirtualne, a nie tylko samego hosta.

## Krok 3: przeniesienie stanu

Plik stanu, który przechowuje informacje o zasobach, został utworzony w kroku 1 jako plik lokalny. Jeżeli ma on być dostępny dla CI GitHub Actions i innych maszyn, należy przenieść go do utworzonego wcześniej kontenera w OCI (krok 3 na rysunku \ref{fig:budowa}, listing \ref{lst:krok3}).

```{#lst:krok3 .bash caption="Krok 3: przeniesienie pliku stanu do OCI"}
cd ../Terraform
rm backend_override.tf
# najpierw plik backend.auto.hcl według SETUP.md
terraform init -migrate-state -backend-config=backend.auto.hcl
```

Program zapyta o pozwolenie, a wpisanie `yes` uruchamia migrację stanu na backend OCI Object Storage.

## Krok 4: synchronizacja klastra w Argo CD

Od momentu wykonania kroku 2 zasoby mają spełnione zależności potrzebne do uruchomienia się (krok 4 na rysunku \ref{fig:budowa}), z wyjątkiem usług Grafana, Immich, Pelican i panelu CrowdSec, czekających na sekrety z `Terraform/apps`. Można monitorować stan klastra w terminalu za pomocą `talosctl` i `kubectl`, których pliki konfiguracyjne stworzy skrypt `./scripts/setup-kubeconfig.sh`.

Argo CD powinno po pewnym czasie przejść w stan Synced, tworząc kolejno przestrzenie nazw, wolumeny, definicje, deploymenty i na końcu zasoby spoza standardu Kubernetes.

W zasobie `app-of-apps` może być widoczny status wskazujący na błędy podczas wdrażania --- jest to spowodowane wymaganymi zależnościami, które jeszcze nie zostały spełnione --- np. brak zsynchronizowanego sekretu.

## Krok 5: konfiguracja aplikacji w Terraform

W tym momencie, po wpisaniu do BWS klucza API z Seerr, można wdrożyć konfigurację aplikacji (krok 5 na rysunku \ref{fig:budowa}, listing \ref{lst:krok5}). W tym celu trzeba wywołać skrypt `port-forward-apps.sh`, który uruchomi w tle tunel przez `kubectl port-forward` pomiędzy aplikacjami a maszyną dewelopera, aby Terraform miał bezpośredni dostęp do ich API. Nie trzeba tworzyć tymczasowego pliku stanu, ponieważ jego docelowe miejsce już istnieje.

```{#lst:krok5 .bash caption="Krok 5: wdrożenie konfiguracji aplikacji"}
# z katalogu głównego repozytorium
./scripts/port-forward-apps.sh &
cd Terraform/apps
terraform init -backend-config=../backend.auto.hcl && terraform apply
```

Terraform stworzy wszystkie zasoby w aplikacjach takich jak Authentik, Jellyfin oraz AdGuard. Od tej chwili cały rozwój aplikacji może odbywać się wyłącznie przez repozytorium GitHub, a logowanie przechodzi przez centralny system Authentik (OIDC albo pośrednik `forward-auth`).

## Historia i rozwój

Poniżej opisane są główne etapy rozwoju projektu (rysunek \ref{fig:historia}).

![Etapy projektu i zmiany w kodzie na miesiąc, bez automatów \protect\citegsi{claude-code}](figures/historia.tex){#fig:historia}

1 stycznia 2024 roku zostało założone repozytorium z tym projektem. Zawierało wtedy pliki Docker Compose i kilka skryptów. Wszystko było wdrażane ręcznie, ale powstawały już skrypty ułatwiające przyszłe odtworzenia systemu. Dodatkowo cały ruch był przekierowywany przez VPS na Oracle, czego przyczyną był CG-NAT, czyli brak publicznego adresu IP od dostawcy internetu.

Następnie w lipcu tego samego roku dodano GitHub Actions, Tailscale SSH oraz Renovate. Nie było jednak żadnego systemu do wykrywania dryfu, monitoringu ani kopii zapasowych, a zmiany w większości były wdrażane najpierw ręcznie, a dopiero potem przesyłane do repozytorium (od kwietnia 2025 przez CI).

Rok później, w lipcu 2025, do repozytorium przesłano po raz pierwszy pliki Terraform i Ansible, a w sierpniu --- Kubernetes. Klaster miał jeden węzeł k3s (lekkiej dystrybucji Kubernetes), który był kontenerem LXC, a nie pełną maszyną wirtualną, więc nie było ani zalet wielu maszyn naraz, ani zalet dodatkowej warstwy wirtualizacji.

Implementacja aktualna --- wdrożona w lutym 2026 --- obejmowała całkowite odnowienie infrastruktury, czyli 3 maszyny wirtualne z systemem Talos Linux zamiast jednego kontenera, stan utrzymywany przez Argo CD, automatyczne pobieranie zmian z repozytorium i szersze definicje w Terraform.

W drugiej połowie 2026 roku projekt przeszedł też przegląd bezpieczeństwa, po którym dodano filtrowanie sieci pomiędzy usługami przez NetworkPolicy w Kubernetes, a z powodu zmiany dostawcy internetu wycofano VPS na Oracle jako proxy do serwera domowego, który ma teraz publiczny adres IP.

Wykonano też przejście z Flannel na Cilium z powodu potrzeby uruchomienia serwerów gier z zachowaniem oryginalnych adresów graczy.

Pod koniec roku 2026 projekt przeszedł przegląd zgodności z IaC, po którym usunięto część skryptów i czynności ręcznych na rzecz Terraform.
