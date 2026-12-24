# Implementacja

Z powodu potrzeby ciągłej ręcznej odbudowy infrastruktury oraz systemu projekt był z czasem tworzony i poprawiany zgodnie z konceptem IaC, dzięki czemu odtworzenie całości (włącznie z częścią chmurową) wymaga mniejszego nakładu wiedzy niż stawianie wszystkiego ręcznie.

## Układ projektu

Projekt podzielony został logicznie i funkcjonalnie, według sposobu wdrażania zmian.

### Zmiany wdrażane bezpośrednio przez dewelopera albo GitHub Actions

- `Terraform/` - główny folder trzymający pliki deklaracyjne infrastruktury
  - `apps/` - deklaracje stanu aplikacji takich jak Jellyfin, Sonarr, Authentik oraz AdGuard Home
  - `./` - deklaracje stanu systemów oraz zasobów, zarówno w domu, jak i w chmurze: m.in. Proxmox, Talos, Oracle Cloud, Tailscale oraz Bitwarden Secrets Manager
- `Ansible/` - zestawy instrukcji (_playbooki_) dla tego, czego nie dało się zadeklarować w Terraformie, np. ustawień hosta Proxmox

### Zmiany wdrażane przez Argo CD

- `Kubernetes/` - zasoby w postaci plików YAML działające na klastrze oraz pliki konfiguracyjne serwisów, które nie mają swojego dostawcy (_providera_) Terraform
  - `bootstrap/` - usługi, z których korzystają serwisy, np. Traefik, Authentik i Longhorn (wyjątek: `cilium/` i `argocd/`, wdrażane przez Terraform)
  - `apps/` - serwisy, z którymi użytkownik bezpośrednio wchodzi w interakcje

### Pozostałe

- `scripts/` - skrypty pomocnicze do zarządzania projektem
- `.github/workflows/` - automatyzacje (_workflowy_) GitHub Actions do wdrażania zmian na infrastrukturze bez potrzeby ręcznego pobierania sekretów na inne urządzenie

### Pliki ważne

- `.mise.toml` oraz `mise.lock` - deklaracja narzędzi wymaganych w projekcie, instalowanych przez `mise`
- `pyproject.toml` oraz `uv.lock` - wymagania Pythonowe
- `.env` - jedyny sekret lokalny: token do Bitwarden Secrets Manager (wzór w `.env.example`)
- `scripts/setup-env.sh` - skrypt wczytujący pozostałe sekrety do powłoki dewelopera
- `.pre-commit-config.yaml` oraz `.kube-linter.yaml` - reguły sprawdzające kod w GitHub Actions oraz przed wypuszczeniem go poza kopię lokalną
- `renovate.json5` - zasady automatycznych aktualizacji
- `AGENTS.md` - zbiór zasad dla agentów AI

## Stawianie środowiska

Instrukcje do poprawnego postawienia środowiska zostały już opisane w ramach przejścia na IaC w pliku `SETUP.md`, po angielsku, w repozytorium projektu, ale na potrzeby tej pracy opisano je również poniżej.

### Konta zewnętrzne

Serwisy, z których korzysta ten homelab, to: Cloudflare (z domeną kupioną w OVH), Google Cloud, Oracle Cloud, Bitwarden Secrets Manager, Tailscale, Hetzner Cloud oraz GitHub.

### Wymagania wstępne

Wiele akcji i wymagań jest na tak niskim poziomie i na tyle niezmienne, że zadeklarowanie ich w kodzie nie daje dużych korzyści lub bywa niemożliwe, dlatego przed rozpoczęciem należy:

1. Zainstalować Proxmox VE na wybranej maszynie i wygenerować token do jego API.
2. Stworzyć pule ZFS `Storage` oraz `SSDStage`.
3. Zmapować w Proxmoxie kartę graficzną jako `gpu` oraz koordynator USB Zigbee (łączność z urządzeniami inteligentnego domu) jako `Zigbee`.
4. Zdefiniować w Tailscale tag `tag:ci`, a maszynę z Proxmoxem dodać do sieci z tagiem `tag:proxmox`.
5. Przypisać w routerze maszynie statyczny adres IP `192.168.1.10`, ograniczyć pulę DHCP do `192.168.1.180-253` oraz przekierować porty 80 i 443 na adres Traefika `192.168.1.11`.
6. Stworzyć aplikację GitHub z dostępem do sekretów i zmiennych repozytorium oraz zainstalować aplikację Renovate.
7. Stworzyć w Bitwarden Secrets Manager 2 projekty: `interstellar` na sekrety ręczne i `interstellar-generated` na sekrety tworzone przez Terraform.
8. Wygenerować osobne tokeny do Bitwarden Secrets Manager dla dewelopera, GitHub Actions (sekret `BW_ACCESS_TOKEN`) i klastra.
9. W projekcie `interstellar` uzupełnić sekrety wymienione wraz z uprawnieniami w `SETUP.md`.

### Środowisko deweloperskie

W tej części założono, że deweloper używa środowiska bazującego na UNIX (_Unix-like_), czyli macOS lub dowolnej popularnej dystrybucji Linuxa, a samo repozytorium jest już na dysku użytkownika.

Z racji tego, że projekt był tworzony na dużej liczbie maszyn, od laptopów z macOS, przez tablety z Windowsem, po komputery z Linuxem, ważna była również przenośna i deklaratywna metoda utrzymania środowiska deweloperskiego. Po wielu próbach ostatecznie najwygodniejszym wyborem okazał się `mise` [@mise], który wraz ze standardowym `git` oraz `gh` i `tailscale` należy do jedynych wymagań na systemie dewelopera, aby móc kontynuować.

Trzema komendami - `mise trust`, `mise install` i `mise run install` - instalowane są wszelkie zależności narzędziowe projektu (zadeklarowane wcześniej m.in. w `.mise.toml` i `mise.lock`). Następnie w pliku `.env` skopiowanym z `.env.example` uzupełnia się pole `BWS_ACCESS_TOKEN` jednym z wcześniej wygenerowanych tokenów do Bitwarden Secrets Manager **z uprawnieniem do zapisu**.

Pozostałe sekrety znajdują się już w wyżej wymienionym BWS, więc wystarczy uruchomić skrypt komendą `source scripts/setup-env.sh`. Dzięki niemu zostaną one wpisane do aktualnej powłoki jako zmienne środowiskowe, z których niedługo skorzysta Terraform. Ważne jest, że nie zostaną one zapisane na stałe, tylko do końca aktywnej sesji powłoki, więc po ponownym uruchomieniu okna terminala ten krok trzeba ponowić.

### Wdrażanie

Gdy wszystkie sekrety zostały już załadowane, można zacząć stawianie zasobów z folderu `Terraform/` (krok 1 na rysunku \ref{fig:budowa}):

```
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
  - ACL (_Access Control List_/lista kontroli dostępów) z pliku w repozytorium
  - klucz `cluster`, którym maszyny z Talosem dołączają do sieci
  - klienci OAuth dla GitHub Actions oraz operatora Tailscale w klastrze
- Oracle Cloud:
  - maszyna wirtualna na użytek własny (poza zakresem pracy) wraz z siecią i zasadami zapory sieciowej
  - kontener (_bucket_) na plik stanu Terraforma
  - serwis SMTP do wysyłania wiadomości e-mail z własnej domeny
  - budżet z powiadomieniem e-mail po przekroczeniu darmowego limitu
- Hetzner Storage Box o pojemności 1 TB - tania przestrzeń na zewnętrzną kopię zapasową
- Zmienne i sekrety GitHub Actions, aby CI/CD mogło samo wdrażać zmiany
- Proxmox:
  - obrazy instalacyjne Talosa (osobny dla maszyny z kartą graficzną) z rozszerzeniami `iscsi-tools`, `qemu-guest-agent`, `util-linux-tools` i `tailscale`, a dla GPU również `mei`, `xe` i `i915`
  - 3 maszyny wirtualne z adresami IP `192.168.1.<id maszyny>` i wspólnym wirtualnym adresem klastra `192.168.1.100`
- Klaster Talos:
  - konfiguracja łącząca maszyny w klaster oraz pliki dostępu `kubeconfig` i `talosconfig`
  - token i certyfikat do Bitwarden Secrets Manager dla External Secrets Operator
  - Cilium oraz Argo CD, które wdraża resztę folderu `Kubernetes/`

Maszyny wirtualne zostały od siebie uzależnione w Terraformie, aby w momencie aktualizacji Talosa były aktualizowane po kolei zamiast naraz, co ogranicza przerwy techniczne. Gdy jedna maszyna przechodzi aktualizację, pozostałe są w stanie przejąć jej pracę.

#### Ansible
