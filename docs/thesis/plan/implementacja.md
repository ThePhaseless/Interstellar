# Przewodnik: chapters/implementacja.md

Rola: w tym rozdziale pokazujesz, jak projekt z `projekt.md` jest zrobiony w repozytorium: jakie katalogi i narzędzia go tworzą, w jakiej kolejności stawia się całość od pustych kont do działającego klastra (kroki A–E z `SETUP.md`) i które kroki zostają ręczne, zawsze z powodem. Tu jest też jedyne w pracy miejsce na historię repo (okresy E1–E5, od skryptów instalacyjnych w 2024 do Cilium w grudniu 2026) i na granicę: twój kod, konfiguracja cudzych narzędzi, udział agentów AI. Twój obecny tekst w `chapters/implementacja.md` (wiersze 1–134) zostaje w rozdziale i poprawiasz go akapit po akapicie według tego przewodnika (decyzja 6 z 2026-12-11).
Budżet: około 1400 słów (50 + 230 + 240 + 130 + 300 + 170 + 180 + 100), listingi i tabela poza liczbą słów. Części 1–5 to twój obecny tekst (1676 słów), skrócony do 950, czyli o ok. 725; części 6–8 (450 słów) dopisujesz. Stan kodu: dziś (`c07cbe3`, 2026-12-11) kod poza `docs/` i `.markdownlint.jsonc` jest taki sam jak w `50b712c` z 2026-12-11; wszystkie liczby i numery linii niżej policzono na tym stanie.
Stan 2026-12-24: części 1–5 i 9 są zrobione w rozdziale (bez listingu 1 i 2); nie korzystaj z nich, bo numery wierszy i część faktów dotyczą starego tekstu. Zostają części 6 (Ansible i kroki C–E), 7 i 8; ich fakty sprawdzone 2026-12-24 z kodem na dzień stanu pracy (2026-12-20). Kroki na rysunku 4.1 mają numery zamiast liter: A = 1, B = 2, C = 3, D = 4, E = 5; w tekście używaj numerów.
Kiedy: tydzień 4, 29.12.2026–04.01.2027 (harmonogram w `plan/README.md`, §0). Najpierw muszą być: `projekt.md` (tydzień 3), bo tu tylko odsyłasz do warstw, przepływu zmiany i modelu sekretów; `technologie.md` (tydzień 2), bo tam są powody wyboru narzędzi; pierwszy przebieg dryfu (tydzień 1), bo jego commit jest „stanem opisu” całej pracy i trafia do podpisów listingów (`plan/README.md`, §5). Po pierwszym buildzie LaTeX-a zmierz na tym rozdziale, ile słów mieści się na stronie (`plan/README.md`, §0).

## Część 1: wejście do rozdziału (~50 słów)

### Akapit 1: wiersz 3, popraw (3 zdania, ~50 słów)

**Po co:** czytelnik dowiaduje się, po co projekt w ogóle jest zapisany w kodzie i gdzie ten kod leży. Dziś wiersz 3 obiecuje szybką odbudowę, a praca odbudowy nie mierzy (decyzja 3 z 2026-12-11), więc zostaje powód i adres kodu, bez obietnicy czasu.

**Treść do przekazania:**

- Powód: przed repozytorium usługi stawiałeś wiele razy od zera, ręcznie, po utracie danych bez kopii [autor, 2026-12-08]. Konfiguracja w kodzie = mniej wiedzy, którą trzeba pamiętać.
- IaC (Infrastructure as Code) = konfigurację infrastruktury opisuje kod w repozytorium. Definicja jest we wstępie (część 3), tu tylko odesłanie.
- Pełny kod: publiczne repozytorium `github.com/ThePhaseless/Interstellar`, opis według jednego commita `main` `191ce85f` z 2026-12-12 (przebieg 1: 2026-12-12, 00:44–00:47 CET).
- Zakres kodu: maszyny na Proxmoxie + część chmurowa (Oracle Cloud, Cloudflare, Hetzner, Tailscale, Bitwarden, GitHub); wszystko w jednym katalogu `Terraform/` (13 providerów w jednym roocie).
- Podział pracy między rozdziałami: `projekt.md` mówi, co i dlaczego; ten rozdział mówi, jak to jest zrobione w plikach i poleceniach.

**Rozkład na zdania:**

1. Powód przejścia na kod: ręczne odbudowy → konfiguracja zapisana w repozytorium, z odesłaniem do definicji IaC we wstępie.
2. Gdzie jest kod: adres repozytorium i hash commita; zakres: dom i chmura razem.
3. Odesłanie do rozdziału o projekcie: tam architektura, tu realizacja.

**Nie pisz:** „w stosunkowo niewielkim czasie” ani „jesteśmy w stanie odtworzyć”, bo czasu odbudowy praca nie mierzy (decyzja 3); „Infrastructure as a Code”, bo nazwa brzmi „Infrastructure as Code”; definicji IaC, bo jest we wstępie.

**Cytuj:** `morris-iac-3` (s. 2, dosłowna definicja IaC) tylko jeśli przy odesłaniu powtarzasz pojęcie; zwykle wystarczy odesłanie do wstępu.

**Dowody:** [os-czasu.md](../knowledge-base/os-czasu.md) (wiersz „Przed repo”, relacja autora), [historia/01](../knowledge-base/historia/01-start-docker-compose.md), [Terraform/backend.tf](../../../Terraform/backend.tf) (13 providerów), [decyzje w README.md](README.md)

## Część 2: układ repozytorium (~230 słów; dziś 473 w wierszach 5–43)

### Akapit 1: wiersz 7, popraw i skróć (2 zdania, ~25 słów)

**Po co:** czytelnik dostaje klucz do całego układu repo: katalogi są podzielone według narzędzia i według tego, kto wdraża zmianę. Dzięki temu dwa nagłówki z twojego tekstu (wiersze 9 i 16) mają sens.

**Treść do przekazania:**

- Dwa sposoby wdrażania zmian:
  - push: zmianę wysyła na infrastrukturę człowiek albo GitHub Actions (`Terraform/`, `Ansible/`); tą drogą Terraform wgrywa też do klastra Cilium i Argo CD (katalogi `Kubernetes/bootstrap/cilium` i `Kubernetes/bootstrap/argocd`);
  - pull: Argo CD w klastrze sam pobiera stan z gita i go stosuje (reszta `Kubernetes/`).
- Obok: `scripts/` (skrypty pomocnicze) i `.github/workflows/` (CI).

**Rozkład na zdania:**

1. Zasada podziału: według narzędzia i sposobu wdrożenia.
2. Zapowiedź: dwie grupy katalogów (push, pull) plus pliki pomocnicze.

**Nie pisz:** „Best Practices” ani „niezależnego bezpieczeństwa systemów”, bo nic z tego nie wynika; „w.w.”, „przezemnie” (część 9).

**Cytuj:** nic.

**Dowody:** [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [.github/workflows/terraform.yaml](../../../.github/workflows/terraform.yaml), [Terraform/kubernetes.tf](../../../Terraform/kubernetes.tf)

### Akapit 2: wiersze 9–14, Terraform i Ansible, popraw (4 zdania, ~60 słów)

**Po co:** czytelnik wie, co robi Terraform, a co Ansible, i gdzie Terraform trzyma swój stan. Root = katalog, z którego uruchamiasz `terraform plan/apply`, z własnym stanem; stan (state) = plik, w którym Terraform zapamiętuje, co już utworzył.

**Treść do przekazania:**

- Dwa rooty Terraformu:
  - `Terraform/`: infrastruktura: maszyny wirtualne na Proxmoxie, Talos, Oracle Cloud, DNS w Cloudflare, Tailscale (polityka dostępu, klucze, DNS), sekrety generowane w Bitwardenie, Hetzner Storage Box, zmienne i sekrety GitHub Actions; 14 plików `.tf`;
  - `Terraform/apps/`: konfiguracja działających aplikacji przez ich API: Sonarr, Radarr, Prowlarr, AdGuard Home, Authentik, Jellyfin.
- Stan obu rootów: Oracle Object Storage, bucket `tf-state`; klucze `interstellar/terraform.tfstate` i `interstellar/servarr.tfstate`.
- Ansible: konfiguruje host Proxmoxa `carbon` (`setup-proxmox.yaml`, `maintenance.yaml`); trzeci playbook `setup-personal.yaml`: automatyczne aktualizacje na twoich urządzeniach osobistych; klaster poza zakresem Ansible.
- Inwentarz Ansible = lista hostów budowana z tagów Tailscale (`tag:proxmox` → grupa `proxmox`).
- Uruchamiasz lokalnie albo robi to GitHub Actions (workflow `terraform.yaml`, `terraform-apps.yaml`, `ansible.yaml`).

**Rozkład na zdania:**

1. Dwa rooty Terraformu: infrastruktura i konfiguracja aplikacji przez API, z przykładami.
2. Gdzie leży stan: bucket w Oracle Cloud.
3. Ansible: tylko host Proxmoxa (plus aktualizacje urządzeń osobistych), hosty z tagów Tailscale.
4. Kto uruchamia: ty lokalnie albo GitHub Actions.

**Nie pisz:** definicji playbooka (wiersz 14), bo to wiedza o narzędziu, nie o projekcie; że Ansible konfiguruje klaster albo „zależności do uruchomienia serwisów”, bo nie robi tego; „infrastrucktury”, „Aplikacji”, „oracle” (część 9).

**Cytuj:** nic (Terraform cytujesz w `technologie.md`).

**Dowody:** [Terraform/backend.tf](../../../Terraform/backend.tf), [Terraform/apps/backend.tf](../../../Terraform/apps/backend.tf), [Terraform/apps/versions.tf](../../../Terraform/apps/versions.tf), [oracle.tf](../../../Terraform/oracle.tf) (`oci_objectstorage_bucket.tf_state`), [setup-personal.yaml](../../../Ansible/setup-personal.yaml), [inventory_tailscale.py](../../../Ansible/inventory_tailscale.py)

### Akapit 3: wiersze 16–20, Kubernetes, popraw (4 zdania, ~60 słów)

**Po co:** czytelnik wie, jak zbudowany jest katalog `Kubernetes/` i jak trafia do klastra. Kustomize = narzędzie, które składa manifesty YAML z wielu plików; chart Helm = gotowa paczka manifestów od autora narzędzia; pull = agent w klastrze sam pobiera stan z gita, CI niczego do klastra nie wysyła.

**Treść do przekazania:**

- Główny plik `Kubernetes/kustomization.yaml` łączy dwa katalogi:
  - `bootstrap/`: platforma, 14 komponentów: cilium-lb, longhorn, external-secrets, intel-gpu-operator, generic-device-plugin, traefik, crowdsec, tailscale-operator, reloader, observability, metrics-server, authentik, coredns-override, argocd-ui (trasa i sekret OIDC panelu Argo CD);
  - `apps/`: aplikacje i ich wspólne zasoby (29 katalogów, w tym `common` i `networkpolicies`).
- Poza tym plikiem dwa katalogi w `bootstrap/`: `cilium` i `argocd`; renderuje i wgrywa je Terraform (`Terraform/kubernetes.tf`), bo Argo CD nie wstanie w klastrze bez sieci podów.
- Charty Helm: renderowane przez Kustomize (sekcja `helmCharts:`), bez `helm install`; 13 takich kustomizacji (12 w `bootstrap/`, w `apps/` tylko `pelican-k8s`), z tego 2 (Cilium, Argo CD) renderuje Terraform.
- Argo CD: aplikacja `app-of-apps` śledzi gałąź `main`, katalog `Kubernetes`; `prune` = usuwa z klastra to, czego nie ma w gicie; `selfHeal` = cofa ręczne zmiany w klastrze.
- Reloader: bez wdrażania; tylko restart Deployment / StatefulSet / DaemonSet po zmianie używanego ConfigMap lub Secret (`autoReloadAll`).

**Rozkład na zdania:**

1. Kustomize z chartami Helm jako sposób opisu manifestów.
2. Podział `bootstrap/` (platforma) i `apps/` (aplikacje), z liczbą komponentów albo kilkoma nazwami.
3. Argo CD pobiera stan z gita (pull) i usuwa oraz cofa różnice, z odesłaniem do definicji GitOps we wstępie.
4. Reloader: tylko restart po zmianie konfiguracji.

**Nie pisz:** „system CI/CD ArgoCD oraz Reloader” (nagłówek w wierszu 16), bo Argo CD to nie CI/CD z pushem, a Reloader nie wdraża; warstw platformy, bo są w `projekt.md`, część 1; „AgroCD”, „klustrze”, „boostrap” (część 9).

**Cytuj:** `opengitops-v1` (zasada 3: agenci sami pobierają stan ze źródła), tylko jako odesłanie do definicji we wstępie.

**Dowody:** [Kubernetes/kustomization.yaml](../../../Kubernetes/kustomization.yaml), [bootstrap/kustomization.yaml](../../../Kubernetes/bootstrap/kustomization.yaml), [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [argocd-cm.yaml](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml) (`--enable-helm`), [Terraform/kubernetes.tf](../../../Terraform/kubernetes.tf) (`kustomization_build` dla `cilium` i `argocd`), [Kubernetes/AGENTS.md](../../../Kubernetes/AGENTS.md) (Reloader, `autoReloadAll`)

### Akapit 4: wiersze 22–25, skrypty i workflow, zostaje, skróć (2 zdania, ~30 słów)

**Po co:** czytelnik wie, że oprócz kodu deklaratywnego są skrypty i automaty CI, i skąd CI bierze sekrety.

**Treść do przekazania:**

- `scripts/`: 11 skryptów pomocniczych (1177 linii), np. wczytanie sekretów, kubeconfig, port-forwardy do aplikacji, lintery.
- `.github/workflows/`: 5 workflow: `terraform.yaml` (plan przy PR, apply na `main`), `terraform-apps.yaml`, `ansible.yaml`, `ansible-lint.yaml`, `kubernetes-lint.yaml`.
- Sekrety CI: jeden ręczny sekret repozytorium `BW_ACCESS_TOKEN` (token Bitwardena); resztę workflow pobiera z Bitwardena po identyfikatorach `BWS_ID_*`, które zapisuje Terraform → bez kopiowania sekretów na inne urządzenie (twoja myśl z wiersza 25 zostaje).

**Rozkład na zdania:**

1. Skrypty pomocnicze: liczba i dwa, trzy przykłady zastosowań.
2. Workflow: liczba i co robią (plan i apply Terraformu, Ansible, lintery), sekrety z Bitwardena.

**Nie pisz:** listy skryptów po kolei, bo to katalog w repo, nie treść; „Github” (część 9).

**Cytuj:** nic.

**Dowody:** [scripts/](../../../scripts), [.github/workflows/](../../../.github/workflows), [Terraform/github.tf](../../../Terraform/github.tf) (`bws_id_map`, 11 pozycji), [SETUP.md](../../../SETUP.md) (sekcja GitHub Repository Secret)

### Akapit 5: wiersze 27–38, pliki ważne, skróć do haseł (3 zdania, ~55 słów)

**Po co:** czytelnik dostaje krótką listę plików, które pilnują powtarzalnego środowiska i jakości kodu. Pre-commit = narzędzie, które przed każdym commitem uruchamia sprawdzenia i blokuje commit, gdy coś nie przejdzie; linter = program sprawdzający kod pod kątem typowych błędów.

**Treść do przekazania:**

- Narzędzia: `.mise.toml` + `mise.lock` (wersje narzędzi CLI), `pyproject.toml` + `uv.lock` (narzędzia w Pythonie: `ansible-dev-tools`, `oci-cli`, `pre-commit`, `requests`).
- Jeden sekret na dysku: `.env` zawiera tylko `BWS_ACCESS_TOKEN`, bez ścieżki do kubeconfigu (wiersz 33 do poprawy); wzór w `.env.example`.
- `scripts/setup-env.sh`: sekrety z Bitwardena → bieżąca powłoka (konfiguracja OCI, Tailscale, Hetzner, Discord, token Proxmoxa, adresy Talosa). Połączenie z klastrem: `scripts/setup-kubeconfig.sh` (wiersz 34 do poprawy; `k9s` nie ma tu nic do rzeczy).
- Jakość: `.pre-commit-config.yaml` (ruff, `terraform fmt`/`validate`/`tflint`, sprawdzenie YAML i JSON, wykrywanie kluczy prywatnych, prettier), `.kube-linter.yaml` (reguły kube-lintera, nie „kube-lister”).
- `renovate.json5`: reguły automatycznych aktualizacji, dziedziczy po twoim osobnym repo `ThePhaseless/renovate-config`.
- `AGENTS.md` / `CLAUDE.md`: instrukcje dla agentów AI, tylko z nazwy (udział agentów w części 8).

**Rozkład na zdania:**

1. Deklaracja narzędzi: mise i uv, pliki z blokadą wersji.
2. Sekrety lokalnie: tylko jeden token w `.env`, reszta z Bitwardena przez skrypt w powłoce.
3. Kontrola jakości przed commitem i lintery, plus Renovate i instrukcje dla agentów jednym wyliczeniem.

**Nie pisz:** opisu plik po pliku (wiersze 29–38), bo to dokumentacja repo; wierszy 40–42 („Pozostałe pliki (?)”, „TODO: idk czy warto”): wytnij; wersji narzędzi, bo praca ich nie podaje (decyzja 8).

**Cytuj:** nic.

**Dowody:** [.env.example](../../../.env.example), [.mise.toml](../../../.mise.toml), [pyproject.toml](../../../pyproject.toml), [setup-env.sh](../../../scripts/setup-env.sh), [setup-kubeconfig.sh](../../../scripts/setup-kubeconfig.sh), [.pre-commit-config.yaml](../../../.pre-commit-config.yaml), [.kube-linter.yaml](../../../.kube-linter.yaml), [renovate.json5](../../../renovate.json5)

## Część 3: konta zewnętrzne i wymagania wstępne (~240 słów; dziś 427 w wierszach 44–84)

### Akapit 1: wiersze 46–59, `SETUP.md` i konta, popraw i skróć (2 zdania, ~40 słów)

**Po co:** czytelnik wie, skąd bierze się kolejność budowy (runbook = instrukcja krok po kroku w repo, tu `SETUP.md`) i z jakich zewnętrznych kont projekt korzysta.

**Treść do przekazania:**

- `SETUP.md` w repo (po angielsku, 226 linii): sekcje Secrets, Bootstrap (wymagania, środowisko, kroki A–E, walidacja), Restore from Backups; kolejność rozdziału = kolejność `SETUP.md`.
- Konta z `SETUP.md` (Prerequisites, pkt 1): domena w Cloudflare (rejestrator: OVH [autor, wiersz 54]), Oracle Cloud, Bitwarden Secrets Manager, Tailscale, Hetzner Cloud, Google Cloud (klient OAuth do logowania), plus GitHub (repo, GitHub App, Actions).

**Rozkład na zdania:**

1. Runbook `SETUP.md` jako źródło kolejności tego rozdziału.
2. Wyliczenie zewnętrznych kont w jednym zdaniu (zamiast listy z wierszy 52–59).

**Nie pisz:** argumentu o prywatności i „zabezpieczeniach opartych na doświadczeniu firm” (wiersz 50), bo motyw i podział dom/chmura są we wstępie i w `technologie.md` (lista N1); „Hetzer” (część 9).

**Cytuj:** nic.

**Dowody:** [SETUP.md](../../../SETUP.md) (Prerequisites)

### Akapit 2: wiersze 63–69, host Proxmox, popraw (3 zdania, ~60 słów)

**Po co:** czytelnik wie, co trzeba zrobić na serwerze ręcznie, zanim zadziała jakikolwiek kod, i dlaczego tego nie da się albo nie warto zautomatyzować. Mapowanie urządzenia w Proxmoxie = nazwane przypisanie fizycznej karty PCI albo urządzenia USB, które potem podaje się maszynie wirtualnej.

**Treść do przekazania:**

- Ręcznie na hoście `carbon`: instalacja Proxmox VE (z IOMMU), pule ZFS `Storage` (RAIDZ1, 5 dysków po 3 TB) i `SSDStage` (NVMe 238 GiB), mapowanie PCI `gpu` (karta Intel Arc B580 dla węzła talos-1), mapowanie USB `Zigbee` (koordynator Zigbee dla maszyny Home Assistanta, nie dla klastra), token API Proxmoxa → sekrety `proxmox-user`, `proxmox-token-id`, `proxmox-api-token`.
- Powód ogólny: przed tymi krokami narzędzia nie mają się z czym połączyć (Terraform łączy się z API Proxmoxa pod `https://carbon:8006`) [wniosek]; twój powód z wiersza 63: kroki niskopoziomowe i niezmienne.
- Pule: playbook ich nie tworzy, tylko ustawia (`atime=off` na `Storage`, `compression=zle` na `SSDStage`) i zakłada w nich datasety.
- Mapowanie PCI celowo poza Terraformem: zapisuje numer grupy IOMMU, a ten zmienia się po dodaniu karty PCIe (nowy dysk NVMe przesunął GPU z grupy 32 do 34); numer zapisany w kodzie → plan Terraformu cofałby go do starej wartości.
- Poprawka do wiersza 68: mapowanie nazywa się `Zigbee`, nie `zigbee`.

**Rozkład na zdania:**

1. Co ręcznie: wyliczenie (instalacja, pule, dwa mapowania, token).
2. Dlaczego ręcznie: przed tymi krokami nie ma do czego się połączyć; pule tylko ustawia playbook.
3. Wyjątek z osobnym powodem: mapowanie PCI zależne od sprzętu (grupy IOMMU).

**Nie pisz:** listy uprawnień tokenu Proxmoxa, bo jest w `SETUP.md` (wystarczy odesłanie); wersji Proxmoxa (decyzja 8); „Proxmox'a” (część 9).

**Cytuj:** nic.

**Dowody:** [Terraform/AGENTS.md](../../../Terraform/AGENTS.md) (wpis o grupach IOMMU), [setup-proxmox.yaml](../../../Ansible/setup-proxmox.yaml), [variables.tf](../../../Terraform/variables.tf) (`proxmox_endpoint`, `gpu_device`), [SETUP.md](../../../SETUP.md), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (A.1, pule)

### Akapit 3: wiersze 70–71, Tailscale na hoście i router, popraw (3 zdania, ~45 słów)

**Po co:** czytelnik wie, jak host trafia do sieci administracyjnej (tailnet = prywatna sieć Tailscale) i co trzeba ustawić w routerze. Wiersz 71 opisuje stary układ adresów.

**Treść do przekazania:**

- `carbon` dołączasz do tailnetu ręcznie, z tagiem `tag:proxmox`, przed Terraformem: Terraform tworzy klucze tylko dla węzłów Talosa (`cluster`) i jednego poda (`files`), nie dla hosta, a Ansible znajduje hosta wyłącznie po tym tagu.
- Router (Mercusys, `192.168.1.1`), ręcznie w panelu WWW:
  - stały adres `192.168.1.10` dla `carbon` (to też adres serwera NFS);
  - pula DHCP `192.168.1.180–253`; każdy adres statyczny poniżej `.180` (dziś m.in. `.10–.12`, `.110–.112`, `.168`). Kolizja adresu z dzierżawą DHCP dawała w 2026-09 awarie wyglądające na usterkę węzła;
  - przekierowanie portów 80 i 443 na `192.168.1.11` (adres Traefika).
- Wiersz 71 („wykluczyć z DHCP `.10–.20`, `.100–.120`”) jest nieaktualny.

**Rozkład na zdania:**

1. `carbon` w tailnecie z tagiem, ręcznie.
2. Dlaczego przed Terraformem: brak klucza dla hosta, Ansible szuka po tagu.
3. Router: stały IP, pula DHCP z dala od adresów statycznych, przekierowanie 80/443.

**Nie pisz:** historii awarii z DHCP, bo jest w `weryfikacja.md`, część 4; „maszyne” (część 9).

**Cytuj:** nic.

**Decyzja przed pisaniem:** jak `carbon` dostaje `tag:proxmox`, skoro w polityce `Tailscale/policy.hujson` ten tag może nadawać tylko `tag:ci` (pytanie 1). Jeśli znasz odpowiedź: zdanie 2 mówi, jak to zrobiłeś. Jeśli nie: zdanie 2 mówi tylko, że tag nadajesz ręcznie, bez mechanizmu.

**Dowody:** [tailscale.tf](../../../Terraform/tailscale.tf) (klucze `cluster`, `files`), [policy.hujson](../../../Tailscale/policy.hujson) (`tagOwners`), [inventory_tailscale.py](../../../Ansible/inventory_tailscale.py), [nfs-storage-config.yaml](../../../Kubernetes/apps/common/nfs-storage-config.yaml), [CLAUDE.md](../../../CLAUDE.md) (wpisy o puli DHCP, routerze Mercusys i porcie 80/443)

### Akapit 4: wiersze 72–82, Bitwarden, sekrety, GitHub App, popraw (4 zdania, ~80 słów)

**Po co:** czytelnik wie, jakie sekrety zakłada człowiek i jak Terraform pilnuje, żeby żadnego nie zabrakło. Konto maszynowe w Bitwardenie = konto dla programu, z własnym tokenem i uprawnieniami do wybranych projektów. Tu stoi listing 1.

**Treść do przekazania:**

- Dwa projekty w Bitwarden Secrets Manager: `interstellar` (sekrety zakładane ręcznie) i `interstellar-generated` (pisze je Terraform); Terraform szuka ich po dokładnej nazwie i ich nie tworzy.
- Dwa konta maszynowe:
  - Terraform i CI: odczyt i zapis w obu projektach; jego token to `BWS_ACCESS_TOKEN` w `.env` i ten sam token jako sekret GitHub `BW_ACCESS_TOKEN`;
  - External Secrets Operator (ESO, przenosi sekrety z Bitwardena do klastra): tylko odczyt w obu projektach; jego token to sekret `bitwarden-access-token-kubernetes`, nigdy ten sam co `BWS_ACCESS_TOKEN`.
- Identyfikatory organizacji i projektów: na stałe w `bitwarden-store.yaml` i `bitwarden-store-generated.yaml`; nowe konto → zmiana w repo.
- 17 sekretów ręcznych w `interstellar`, przed pierwszym `apply`: `oci-config`, `oci-private-key`, `tailscale-oauth-client-id`, `tailscale-oauth-secret`, `tailscale-tailnet`, `cloudflare-api-token`, `proxmox-user`, `proxmox-token-id`, `proxmox-api-token`, `hcloud-token`, `discord-webhook-url`, `owner-email`, `gh-app-id`, `gh-app-private-key`, `bitwarden-access-token-kubernetes`, `google-oauth-client-id`, `google-oauth-client-secret`. W twojej liście (wiersze 75–81) brakuje `discord-webhook-url` i `owner-email` (e-mail konta Google, które zostaje administratorem Authentika).
- Terraform tylko je czyta: brak klucza → `precondition` zatrzymuje plan, pusta wartość → `postcondition`; komunikat z nazwą klucza. Powód ręcznego zakładania: wartości z zewnętrznych kont [wniosek].
- Inne ręczne kroki z `SETUP.md`: na świeżym tailnecie w konsoli Tailscale wpis `"tagOwners": {"tag:ci": ["autogroup:admin"]}` (klient OAuth potrzebuje `tag:ci`, a tag istnieje dopiero, gdy definiuje go `tagOwners`); GitHub App na koncie właściciela repo z uprawnieniami Secrets i Variables (odczyt i zapis), Metadata (odczyt), zainstalowana na repo; `gh-app-id` to jej Client ID.
- Poprawki do twojego tekstu: wiersz 78, użytkownik OCI musi być w grupie `Administrators` (Terraform tworzy compartment), nie „lub ew.”; wiersz 81, adresy powrotu Google są dwa (`https://auth.<domena>/source/oauth/callback/google/` i `https://grafana.<domena>/login/google`); wiersz 82, `BW_ACCESS_TOKEN` to ten sam token co `BWS_ACCESS_TOKEN`, nie inny.

**Rozkład na zdania:**

1. Dwa projekty Bitwardena: ręczne i generowane.
2. Dwa konta maszynowe: Terraform/CI z zapisem, ESO tylko z odczytem.
3. 17 sekretów ręcznych: skąd wartości (zewnętrzne konta) i że Terraform je tylko czyta i zatrzymuje plan z nazwą brakującego klucza (odesłanie do listingu 1).
4. Pozostałe kroki ręczne: `tag:ci` w konsoli Tailscale i GitHub App.

**Nie pisz:** uprawnień każdego tokenu (wiersze 75–81), bo są w `SETUP.md` i wystarczy odesłanie; uzasadnienia modelu sekretów, bo jest w `projekt.md`, część 4, akapit 3; „projektcie”, „permisja” (część 9).

**Cytuj:** nic (Bitwarden i ESO cytujesz w `technologie.md`).

**Dowody:** [bitwarden.tf](../../../Terraform/bitwarden.tf) (l. 15–51), [SETUP.md](../../../SETUP.md) (Bitwarden projects and machine accounts, Bitwarden Secrets (Manual)), [bitwarden-store.yaml](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml), [terraform.yaml](../../../.github/workflows/terraform.yaml) (token GitHub App)

### Akapit 5: wiersz 83, Renovate, zostaje (1 zdanie, ~15 słów)

**Po co:** czytelnik wie, skąd biorą się aktualizacje wersji w repo.

**Treść do przekazania:**

- Aplikacja GitHub Renovate zainstalowana na repo: sama otwiera pull requesty z aktualizacjami zależności (autor `renovate[bot]`); reguły w `renovate.json5`.
- Bez niej: wszystko działa, wersje stoją w miejscu.

**Rozkład na zdania:**

1. Renovate jako ręcznie dodana aplikacja, która otwiera PR-y z aktualizacjami.

**Nie pisz:** liczby commitów Renovate ani historii jego wejścia, bo to część 7.

**Cytuj:** nic.

**Dowody:** [renovate.json5](../../../renovate.json5), [os-czasu.md](../knowledge-base/os-czasu.md)

## Część 4: środowisko deweloperskie (~130 słów; dziś 199 w wierszach 85–94)

### Akapit 1: wiersze 87–89, system i mise, popraw (3 zdania, ~50 słów)

**Po co:** czytelnik wie, czego potrzebuje na swoim komputerze, żeby pracować z repo. Mise = narzędzie, które instaluje w katalogu projektu narzędzia CLI w wersjach zapisanych w repo.

**Treść do przekazania:**

- System uniksopodobny: macOS albo Linux; repo sklonowane na dysk.
- Mise instaluje narzędzia z `.mise.toml` i `mise.lock`, m.in. `terraform`, `bws`, `kubectl`, `kustomize`, `helm`, `jq`, `talosctl`, `tflint`, `kube-linter`, `yq`, `uv`; mise musi być aktywowany w powłoce.
- Poza mise i gitem dwa narzędzia systemowe: `tailscale`, `gh`. Wiersz 89 („jedynym wymaganiem”) jest więc nieprawdziwy.

**Rozkład na zdania:**

1. Założenie o systemie: uniksopodobny, repo na dysku.
2. Mise deklaruje i instaluje narzędzia z plików w repo.
3. Czego mise nie daje: dwa narzędzia systemowe.

**Nie pisz:** historii „wielu prób” (devcontainer → Nix flake → mise), bo historia jest tylko w części 7 i tam też jest zbędna; „jedynym wymaganiem”; wersji narzędzi (decyzja 8); „Linux'a”, „git'em” (część 9).

**Cytuj:** `mise` (strona projektu mise.jdx.dev); `\cite{mise}` jest już w tekście, a wpis `mise` jest w `bibliography.bib` (dostęp 2026.12.11). `literatura.md` nie ma wiersza z treścią tej strony, a luka 6 nadal podaje klucz jako brakujący: przeczytaj stronę, zanim zostawisz cytowanie.

**Dowody:** [SETUP.md](../../../SETUP.md) (Prerequisites, pkt 2–3), [.mise.toml](../../../.mise.toml), [literatura.md](literatura.md) (Luki, pkt 6)

### Akapit 2: wiersze 91–93, instalacja i sekrety, popraw (4 zdania, ~80 słów)

**Po co:** czytelnik wie, jak w kilku poleceniach przygotować powłokę z narzędziami i sekretami, i że sekrety nie zostają na dysku.

**Treść do przekazania:**

- Polecenia po kolei: `mise trust`, `mise install`, `mise run install` (to ostatnie robi `uv sync --frozen` do `.venv`).
- `.env` z jednym wpisem `BWS_ACCESS_TOKEN=` (token konta Terraformu, z zapisem); mise sam wczytuje `.env` i włącza `.venv` po wejściu do katalogu.
- `source scripts/setup-env.sh`: sekrety z Bitwardena trafiają do zmiennych środowiskowych tylko bieżącej powłoki; w nowym oknie terminala trzeba to powtórzyć (twoja myśl z wiersza 93 zostaje).
- `export GITHUB_TOKEN="$(gh auth token)"`: provider GitHub zapisuje zmienne Actions, więc konto musi być administratorem repo.
- Błąd w wierszu 91: `mise trust & mise install`; `&` uruchamia pierwsze polecenie w tle, a mają iść po kolei.

**Rozkład na zdania:**

1. Trzy polecenia mise i co robią.
2. `.env` z jednym tokenem.
3. Skrypt `setup-env.sh`: sekrety tylko w tej powłoce, do powtórzenia w nowej.
4. `GITHUB_TOKEN` z `gh` i wymóg administratora repo.

**Nie pisz:** `mise trust & mise install`; „zdeklarowane”, „permisja”, „Manager'a” (część 9).

**Cytuj:** nic.

**Dowody:** [SETUP.md](../../../SETUP.md) (1. Environment Setup), [.mise.toml](../../../.mise.toml) (`[env]`, `tasks.install`), [setup-env.sh](../../../scripts/setup-env.sh)

## Część 5: krok A i co tworzy Terraform (~300 słów; dziś 525 w wierszach 95–132)

### Akapit 1: wiersz 97, krok A, przepisz (4 zdania, ~70 słów)

**Po co:** czytelnik rozumie pierwszy krok budowy i jego pułapkę: Terraform ma trzymać stan w buckecie, którego jeszcze nie ma. Backend = miejsce, gdzie Terraform trzyma stan; import = przejęcie do stanu czegoś, co już istnieje.

**Treść do przekazania:**

- Polecenia kroku A w `Terraform/`: plik `backend_override.tf` z `terraform { backend "local" {} }` (stan na dysku, plik w `.gitignore`) → `terraform init` → `terraform import tailscale_acl.main acl` → `terraform apply`.
- Dlaczego stan lokalny: bucket `tf-state` w Oracle tworzy dopiero ten sam `apply`; stan przenosisz do bucketu w kroku C.
- Dlaczego import: politykę tailnetu zmieniłeś ręcznie (wpis `tagOwners` dla `tag:ci`), a provider Tailscale nie utworzy ACL na polityce, która nie jest już domyślna; import ją przejmuje.
- Co było w wierszu 97: `terraform init -backend=false`; potem `terraform apply` kończy się błędem „Backend initialization required” [pomiar 2026-12-10: próbny plan na kopii `Terraform/` z pustym stanem; odtworzone 2026-12-11 na minimalnej konfiguracji z `backend "oci" {}`]. Runbook poprawiono 2026-12-11 (PR #820, `459b17a`).

**Rozkład na zdania:**

1. Krok A jako ciąg poleceń (plik z backendem lokalnym, `init`, `import`, `apply`).
2. Dlaczego stan najpierw lokalnie: bucket powstaje w tym samym `apply`.
3. Po co import polityki Tailscale.
4. Co daje ten `apply`: zapowiedź listy z akapitów 3–7.

**Nie pisz:** `init -backend=false` (wiersz 97), bo nie działa; „łączniki (tzw. dostawcy)” z definicją providera, bo to wiedza o narzędziu.

**Cytuj:** nic.

**Decyzja przed pisaniem:** PR #824 (plik `backend_override.tf.example` zamiast heredoca) jest otwarty (stan 2026-12-11). Jeśli wejdzie przed oddaniem: zdanie 1 mówi „skopiuj `backend_override.tf.example`”. Jeśli nie: zostaje plik pisany heredociem (pytanie 2).

**Dowody:** [SETUP.md](../../../SETUP.md) (krok A), [Terraform/.gitignore](../../../Terraform/.gitignore), [oracle.tf](../../../Terraform/oracle.tf), [commit 459b17a](https://github.com/ThePhaseless/Interstellar/commit/459b17a), [PR #824](https://github.com/ThePhaseless/Interstellar/pull/824)

### Akapit 2: wiersze 99–101, plan i apply, wytnij do minimum (2 zdania, ~25 słów)

**Po co:** czytelnik wie, że przed zmianą jest podgląd i że ten sam podgląd służy potem do kontroli dryfu (dryf = różnica między kodem a tym, co naprawdę działa).

**Treść do przekazania:**

- `terraform plan` = podgląd, co powstanie, zmieni się albo zniknie; ten sam plan bez zmian to później miara dryfu (rozdział `weryfikacja.md`, część 6).
- Jeden `terraform apply` tworzy wszystko z akapitów 3–7.

**Rozkład na zdania:**

1. `plan` jako podgląd i kontrola dryfu, z odesłaniem.
2. Jeden `apply` tworzy całość.

**Nie pisz:** `CREATE, DESTROY, MODIFY, IMPORT` ani `-out=PLIK`, bo to dokumentacja Terraformu.

**Cytuj:** nic (`terraform-intro` jest w `technologie.md`).

**Dowody:** [SETUP.md](../../../SETUP.md) (krok A), [plan weryfikacji](weryfikacja.md) (część 6)

### Akapit 3: wiersz 105, sekrety generowane, popraw (2 zdania, ~30 słów)

**Po co:** czytelnik wie, że większości sekretów nikt nie wpisuje ręcznie: losuje je Terraform i zapisuje w Bitwardenie.

**Treść do przekazania:**

- `interstellar-generated`: zapis tylko Terraform; w klastrze brak zapisu do Bitwardena (ESO: tylko odczyt).
- Hasła: `random_password` (12 w `secrets.tf`, np. hasło admina Grafany, bazy Immicha, token startowy Authentika, hasło admina Jellyfina).
- Klucze API Sonarra, Radarra, Prowlarra: `random_bytes` (16 bajtów → 32 znaki szesnastkowe); powód wyboru: `.hex` oznaczone jako wrażliwe → poza publicznymi logami CI.
- Jedyny zapis Terraformu w ręcznym projekcie `interstellar`: `tf-state-bucket` (`tf-state`).
- Wiersz 105 („generowane również przez same serwisy”) jest nieprawdziwy.

**Rozkład na zdania:**

1. Projekt generowany: pisze tylko Terraform, losując hasła i klucze API.
2. Kto je czyta (ESO) i odesłanie do modelu dostępu w `projekt.md`.

**Nie pisz:** że klucze generują też serwisy; całego modelu dostępu do sekretów, bo jest w `projekt.md`, część 4, akapit 3.

**Cytuj:** nic.

**Dowody:** [secrets.tf](../../../Terraform/secrets.tf), [bitwarden.tf](../../../Terraform/bitwarden.tf) (`tf_state_bucket`), [Terraform/AGENTS.md](../../../Terraform/AGENTS.md) (Secrets Management), [SETUP.md](../../../SETUP.md) (Auto-generated Secrets)

### Akapit 4: wiersze 106–109, Tailscale, popraw (2 zdania, ~35 słów)

**Po co:** czytelnik wie, co Terraform ustawia w Tailscale. ACL (Access Control List) = lista reguł, kto z kim może się łączyć w tailnecie.

**Treść do przekazania:**

- ACL: Terraform wgrywa całą politykę z pliku `Tailscale/policy.hujson` (zasób `tailscale_acl.main`, stosowany jako pierwszy, bo jego `tagOwners` pozwalają potem nadawać tagi) → reguły w repo.
- Klucz rejestracyjny: `cluster` (węzły Talosa, `tag:node`), wielokrotnego użytku, ważny 90 dni.
- Klienci OAuth dla CI (`tag:ci`) i dla operatora Tailscale w Kubernetesie (`tag:k8s-operator`).
- Urządzenia infrastruktury (tagi `proxmox`, `node`, `homeassistant`, `untrusted`, `files`): wygasanie klucza urządzenia wyłączone (`tailscale_device_key.infra`); powód: węzeł bez ekranu bez ponownego logowania.
- DNS tailnetu: jedyny resolver = AdGuard w klastrze (przed bootstrapem klastra zastępczo `1.1.1.1`).
- Poprawki: wiersz 106 („ten krok nie definiuje reguł”) jest nieprawdziwy, reguły definiuje plik w repo; wiersz 108 b) („blokuje ręczną edycję zasad”) nie ma potwierdzenia w repo [nieznane]; wiersz 109: klucz `cluster` jest dla węzłów, nie dla serwisów (serwisy rejestruje operator przez OAuth).

**Rozkład na zdania:**

1. ACL z pliku w repo, stosowana jako pierwsza.
2. Klucze dla węzłów i jednego poda, brak wygasania kluczy urządzeń infrastruktury, DNS tailnetu.

**Nie pisz:** „ten krok nie definiuje reguł”; punktu b) z wiersza 108; „bez wygasania” o kluczach rejestracyjnych, bo te wygasają po 90 dniach.

**Cytuj:** nic (`tailscale-acl` jest w `technologie.md`).

**Dowody:** [tailscale.tf](../../../Terraform/tailscale.tf), [policy.hujson](../../../Tailscale/policy.hujson)

### Akapit 5: wiersze 110–117, Oracle, Hetzner, GitHub, popraw (3 zdania, ~45 słów)

**Po co:** czytelnik wie, co Terraform tworzy w chmurze poza Tailscale. Wiersz 111 przypisuje dzisiejszej maszynie rolę pośrednika, którą w E4 pełniła inna, usunięta VM, a wiersz 115 przypisuje budżetowi działanie, którego nie ma.

**Treść do przekazania:**

- Oracle Cloud: compartment, sieć (VCN, podsieć, reguły zapory), maszyna `oracle-compute`, bucket `tf-state`, poczta (domena e-mail, DKIM, nadawca, dane SMTP; rekordy DKIM i SPF w Cloudflare), budżet `free-tier-guard` (kwota 1 miesięcznie) z alertem e-mail `free-tier-exceeded`; budżet = tylko powiadomienie, bez zatrzymania usług.
- Hetzner: Storage Box `bx11` (1 TB) na kopie Borga, z ochroną przed usunięciem (`delete_protection`, `prevent_destroy`).
- GitHub: zmienne Actions `BWS_ID_*` (identyfikatory 11 sekretów w Bitwardenie, nie wartości) i sekret `PROXMOX_VE_API_TOKEN`.
- Wiersz 111 do poprawy: w E4 HAProxy działał na osobnej VM `oracle-proxy` obok `oracle-compute`; `oracle-proxy` usunięta 2026-08-20 (`7158f21`, PR #567), `oracle-compute` została. Dziś `compute` = twoje urządzenie osobiste w tailnecie. [autor uzupełnia: czy `oracle-compute` kiedykolwiek sama pośredniczyła, np. jako następczyni VPS `argon` z HAProxy z E3]

**Rozkład na zdania:**

1. Oracle: wyliczenie zasobów, budżet tylko z alertem.
2. Hetzner: magazyn kopii z ochroną przed usunięciem.
3. GitHub: zmienne i sekret dla CI.

**Nie pisz:** rozmiarów maszyny ani kosztów, bo są w `koszty.md`, część 3; historii maszyny pośredniczącej (część 7); „powstrzyma usługi” (wiersz 115), bo nieprawda; „wpasowywująca” (część 9).

**Cytuj:** nic.

**Dowody:** [oracle.tf](../../../Terraform/oracle.tf) (`free_tier_guard`), [email.tf](../../../Terraform/email.tf), [hetzner.tf](../../../Terraform/hetzner.tf), [variables.tf](../../../Terraform/variables.tf) (`hetzner_storagebox_type`), [github.tf](../../../Terraform/github.tf), [commit 7158f21](https://github.com/ThePhaseless/Interstellar/commit/7158f21)

### Akapit 6: wiersze 118–128, Talos i Proxmox, popraw (4 zdania, ~75 słów)

**Po co:** czytelnik wie, jak z kodu powstają trzy maszyny z Talosem i klaster, i jak bezpiecznie aktualizuje się węzły. Image Factory = usługa Talosa, która buduje obraz systemu z wybranymi rozszerzeniami (schemat = przepis na taki obraz). Tu stoi listing 2.

**Treść do przekazania:**

- Dwa schematy obrazu: bazowy (rozszerzenia `iscsi-tools`, `qemu-guest-agent`, `util-linux-tools`, `tailscale`) i GPU (dodatkowo `mei`, `xe`, `i915` oraz argumenty jądra); oba ISO Terraform pobiera na Proxmoxa.
- 3 maszyny wirtualne: VMID 110, 111, 112; adres IP `192.168.1.<VMID>`; wspólny adres wirtualny klastra (VIP) `192.168.1.100`.
- Na końcu: klaster (`talos_cluster`), kubeconfig i talosconfig; talosconfig trafia do Bitwardena jako sekret `talosconfig`.
- Aktualizacja węzłów: łańcuch modułów `talos_1` → `talos_2` → `talos_3`; przed aktualizacją istniejącego węzła akcja `longhorn_healthy`: czekanie, aż żaden podpięty wolumen Longhorna nie jest zdegradowany ani w odbudowie; opróżnienie węzła z podów (`drain_on_upgrade`). Akcja tylko przed aktualizacją, nigdy przy tworzeniu → budowa od zera bez API Kubernetesa.
- Zastrzeżenie: łańcuch szereguje tylko aktualizacje systemu (czekanie na powrót węzła); zmiana konfiguracji maszyn → wszystkie węzły naraz (`apply` wraca przed restartem kubeleta).

**Rozkład na zdania:**

1. Dwa obrazy systemu z rozszerzeniami (bazowy i GPU).
2. Trzy maszyny: numery, adresy z VMID, VIP.
3. Klaster i pliki dostępu (kubeconfig, talosconfig w Bitwardenie).
4. Aktualizacja po jednym węźle z bramką Longhorna, z zastrzeżeniem o zmianie konfiguracji (odesłanie do listingu 2).

**Nie pisz:** „zapobiega przerwom technicznym” bez zastrzeżenia (wiersz 128), bo zmiana konfiguracji idzie na wszystkie węzły naraz; nazwy pliku obrazu ani wersji Talosa (decyzja 8); vCPU i RAM maszyn, bo to `projekt.md`, część 1; podwójnej spacji w wierszu 126 (część 9).

**Cytuj:** nic (Talos cytujesz w `technologie.md`).

**Dowody:** [talos.tf](../../../Terraform/talos.tf) (schematy, moduły `talos_1`–`talos_3`), [proxmox.tf](../../../Terraform/proxmox.tf) (IP z VMID, ISO), [variables.tf](../../../Terraform/variables.tf) (rozszerzenia, `cluster_vip`, `nodes`), [modules/talos-node/main.tf](../../../Terraform/modules/talos-node/main.tf), [CLAUDE.md](../../../CLAUDE.md) (wpis o `shutdownGracePeriodByPodPriority` i łańcuchu modułów), [commit feb2ee9](https://github.com/ThePhaseless/Interstellar/commit/feb2ee9)

### Akapit 7: wiersze 130–132, obiekty w klastrze, popraw (1–2 zdania, ~20 słów)

**Po co:** czytelnik wie, co Terraform wkłada do klastra: tylko fundament, bez którego Argo CD nie wstanie; resztę wgrywa Argo CD, a Secrety przenosi ESO. CNI = wtyczka sieci podów; bez niej węzły mają stan `NotReady` i nic się nie uruchamia.

**Treść do przekazania:**

- Ten sam `terraform apply` z kroku A, gdy API klastra już odpowiada (po `talos_cluster` Terraform odpytuje API, aż odpowie):
  - przestrzeń nazw `external-secrets` + Secret `bitwarden-access-token-kubernetes` z tokenem konta ESO (tylko odczyt);
  - Secret `bitwarden-tls-certs`: CA (10 lat) i certyfikat serwera `bitwarden-sdk-server` (3 lata), wystawione providerem `hashicorp/tls`; ESO łączy się z Bitwardenem przez ten serwer tylko po HTTPS, więc certyfikatu nie da się pobrać przez ESO; `apply` w ostatnim roku ważności odnawia certyfikat z tymi samymi kluczami, a Reloader restartuje serwer; oba klucze prywatne leżą w stanie Terraformu w OCI;
  - Cilium i Argo CD razem z `app-of-apps`: provider `kbst/kustomization` renderuje katalogi `Kubernetes/bootstrap/cilium` i `Kubernetes/bootstrap/argocd` (Kustomize z Helmem 3) i wgrywa każdy obiekt; Terraform zostaje ich właścicielem, a DaemonSet Ciliuma, przestrzeń i CRD Argo CD oraz `app-of-apps` mają `prevent_destroy`.
- Dlaczego Terraform: Talos ma wyłączone CNI i kube-proxy (`cni.name = "none"`, `proxy.disabled = true`), więc bez Ciliuma nie wstanie żaden pod, także Argo CD; oba Secrety powstają przed Argo CD.
- Pozostałe Secrety w klastrze → ESO z Bitwardena; reszta `Kubernetes/` → Argo CD (część 6).
- Wiersz 131 („namespace, który będzie przechowywać sekrety z BWS”) jest nieprawdziwy: tam działa operator, a sekrety aplikacji powstają w ich własnych przestrzeniach nazw.

**Rozkład na zdania:**

1. Sekrety, których ESO potrzebuje na start: token i certyfikat serwera SDK, z powodem certyfikatu.
2. Cilium i Argo CD z aplikacją nadrzędną, z powodem (Talos bez CNI).
3. (opcjonalne) Resztę Secretów przenosi ESO, resztę manifestów Argo CD.

**Nie pisz:** wiersza 131; listy obiektów z renderu, bo to kod; że Argo CD zarządza sobą albo Ciliumem, bo ich właścicielem jest Terraform.

**Cytuj:** nic.

**Dowody:** [kubernetes.tf](../../../Terraform/kubernetes.tf), [talos.tf](../../../Terraform/talos.tf) (`cni.name`, `proxy.disabled`), [SETUP.md](../../../SETUP.md) (krok A), [.mise.toml](../../../.mise.toml) (Helm 3), [external-secrets/bitwarden-store.yaml](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml) (`caProvider`)

## Część 6: kroki B–E (~170 słów; dziś pusty nagłówek w wierszu 134)

### Akapit 1: krok B, Ansible (3 zdania, ~50 słów)

**Po co:** czytelnik wie, co playbook robi na hoście i dlaczego idzie dopiero po kroku A.

**Treść do przekazania:**

- Polecenie: `cd ../Ansible`, `ansible-playbook setup-proxmox.yaml` (658 linii).
- Co ustawia na `carbon` (hasła): serwer NFS z testem montowania, przekazywanie pakietów dla exit node Tailscale, oszczędzanie energii (TLP, wentylatory, powertop, usypianie dysków hd-idle, wyłączanie nieużywanych urządzeń USB), alerty smartd i ZFS na Discord, zapis konsoli szeregowej maszyn, przekazanie drukarki USB do VM 111 (talos-2), mergerfs dla puli pobierania, parametry modułu ZFS.
- Dlaczego po kroku A: playbook czyta `qm config 111` (konfigurację maszyny z drukarką), a tę maszynę tworzy Terraform; wymaga też `DISCORD_WEBHOOK_URL` z `setup-env.sh` (inaczej `assert` przerywa).

**Rozkład na zdania:**

1. Krok B: jeden playbook na hoście.
2. Co ustawia: wyliczenie haseł.
3. Dlaczego po kroku A: potrzebuje maszyn z Terraformu.

**Nie pisz:** wszystkich zadań playbooka, bo to kod w repo; override `nfs-server` (`Before=pve-guests.service`), bo w playbooku go nie ma, to ręczny krok opisany tylko w `CLAUDE.md`.

**Cytuj:** nic.

**Dowody:** [setup-proxmox.yaml](../../../Ansible/setup-proxmox.yaml) (zadania „Read the printer VM's config”, „Require the Discord webhook for host alerts”), [Ansible/vars/proxmox.yaml](../../../Ansible/vars/proxmox.yaml) (`printer_vmid: 111`), [SETUP.md](../../../SETUP.md) (krok B)

### Akapit 2: krok C, przeniesienie stanu (2 zdania, ~30 słów)

**Po co:** czytelnik wie, kiedy stan Terraformu trafia z dysku do chmury i dlaczego nie wcześniej.

**Treść do przekazania:**

- Polecenia: `rm backend_override.tf` → plik `backend.auto.hcl` (`bucket = "tf-state"`, `namespace` z sekretu `oci-namespace` przez `bws` i `jq`) → `terraform init -migrate-state -backend-config=backend.auto.hcl` (odpowiedź „yes”).
- Dopiero teraz, bo bucket `tf-state` i sekret `oci-namespace` powstały w kroku A.
- `backend.auto.hcl` jest w `.gitignore`; ten sam plik czyta potem `Terraform/apps` w kroku E.

**Rozkład na zdania:**

1. Przeniesienie stanu do bucketu: trzy ruchy.
2. Dlaczego dopiero po kroku A.

**Nie pisz:** pełnego polecenia z `jq`, bo jest w `SETUP.md`.

**Cytuj:** nic.

**Dowody:** [SETUP.md](../../../SETUP.md) (krok C), [Terraform/.gitignore](../../../Terraform/.gitignore), [bitwarden.tf](../../../Terraform/bitwarden.tf) (`oci-namespace`)

### Akapit 3: krok D, czekanie na Argo CD (3 zdania, ~50 słów)

**Po co:** czytelnik wie, że po kroku C człowiek już niczego do klastra nie wgrywa, tylko czeka, aż Argo CD sam wgra resztę. CRD = definicja nowego rodzaju obiektu w Kubernetesie; obiekt danego rodzaju da się utworzyć dopiero, gdy jego CRD jest zarejestrowane.

**Treść do przekazania:**

- Polecenia z katalogu głównego repo: `./scripts/setup-kubeconfig.sh` zapisuje `~/.talos/config` i `~/.kube/config` z sekretu `talosconfig` (bez nich `kubectl` nie połączy się z klastrem); potem `kubectl wait`, każdy z limitem 30 minut: najpierw stan Synced aplikacji `app-of-apps`, potem stan Available Deploymentów, z którymi łączy się krok E (Sonarr, Radarr, Prowlarr, Jellyfin, AdGuard, serwer i worker Authentika); stan Healthy `app-of-apps` sprawdza dopiero walidacja po kroku E.
- Argo CD wgrywa całą resztę `Kubernetes/` (bez `cilium` i `argocd`) w jednej synchronizacji: najpierw przestrzenie nazw i CRD, czekając, aż każde CRD zostanie zarejestrowane, potem resztę obiektów.
- Pierwsze próby padają, dopóki CRD się rejestrują, a webhook ESO jeszcze nie odpowiada; `app-of-apps` ponawia nieudaną synchronizację bez limitu (`retry.limit: -1`), z rosnącym odstępem (5 s, podwajany, najwyżej 3 minuty), zawsze na najnowszym commicie (`refresh: true`); niczego nie trzeba uruchamiać drugi raz.
- CRD ESO przychodzą z chartu (`installCRDs: true`), wgrywane po stronie serwera i nigdy nieusuwane (`ServerSideApply=true,Prune=false,Delete=false`): dwa z nich przekraczają limit 256 KiB adnotacji przy zwykłym `kubectl apply`, a usunięcie CRD skasowałoby każdy ExternalSecret i każdy Secret, który ESO utworzył.
- ExternalSecrety na kluczach, które zapisuje dopiero krok E (klient OIDC Argo CD, Grafany, Immicha, Pelicana, token synchronizacji Pelicana, hasło panelu CrowdSec), do kroku E kończą się błędem, a Argo CD ocenia taki ExternalSecret jako Degraded; dlatego krok D czeka na Synced i na aplikacje kroku E, a nie na Healthy [wniosek z `Terraform/apps` i reguły zdrowia ExternalSecret w Argo CD].

**Rozkład na zdania:**

1. Krok D: kubeconfig, czekanie na synchronizację aplikacji nadrzędnej i na aplikacje, z którymi łączy się krok E.
2. Argo CD wgrywa resztę klastra w jednej synchronizacji, definicje (CRD) najpierw.
3. Pierwsze próby padają, a Argo CD ponawia je bez limitu na najnowszym commicie.

**Nie pisz:** czasu do stanu Synced jako wyniku, bo test odbudowy wypadł z pracy (decyzja 3); że krok D czeka na Healthy, bo ExternalSecrety z kluczami z kroku E czekają na ten krok i Healthy przychodzi dopiero w walidacji.

**Cytuj:** nic (dokumentacja ponawiania: `argocd-auto-sync`, jeśli opisujesz ponawianie szerzej).

**Dowody:** [SETUP.md](../../../SETUP.md) (krok D, 3. Validation), [setup-kubeconfig.sh](../../../scripts/setup-kubeconfig.sh), [port-forward-apps.sh](../../../scripts/port-forward-apps.sh) (aplikacje kroku E), [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml) (`retry`), [external-secrets/kustomization.yaml](../../../Kubernetes/bootstrap/external-secrets/kustomization.yaml) (`installCRDs: true`, łata CRD), [Kubernetes/AGENTS.md](../../../Kubernetes/AGENTS.md) (wpisy o CRD ESO i o `retry.limit: -1`), [Terraform/apps/authentik.tf](../../../Terraform/apps/authentik.tf) (`bitwarden-secrets_secret`), [auto-sync retry](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/)

### Akapit 4: krok E, konfiguracja aplikacji (2–3 zdania, ~40 słów)

**Po co:** czytelnik wie, jak kończy się budowa, dlaczego ostatni krok zostaje ręczny i od którego momentu zmiany idą już tylko przez git.

**Treść do przekazania:**

- Polecenia z katalogu głównego repo: `./scripts/port-forward-apps.sh &` (połączenia do API aplikacji w tle), `cd Terraform/apps`, `terraform init -backend-config=../backend.auto.hcl && terraform apply`.
- Dlaczego ręcznie i po kroku D: `Terraform/apps` konfiguruje działające aplikacje przez ich API (Authentik, Sonarr, Radarr, Prowlarr, Jellyfin, AdGuard; od 2026-12-22, czyli już po dacie stanu pracy, także Bazarr), przez port-forwardy; dla CrowdSec tylko losuje hasło panelu i zapisuje je w Bitwardenie; to jedyny ręczny krok w klastrze.
- Krok E zakłada m.in. klienta OIDC Argo CD i zapisuje `authentik-argocd-client-secret` w Bitwardenie; ExternalSecret `argocd-oidc-secret` (katalog `Kubernetes/bootstrap/argocd-ui`) daje go Argo CD; logowanie do Argo CD działa tylko przez OIDC Authentika (`admin.enabled: "false"`), więc panel Argo CD jest dostępny dopiero po kroku E [wniosek].
- Po budowie: Cilium i Argo CD należą do Terraformu (podbicie ich chartów uruchamia workflow Terraformu, model push), resztę `Kubernetes/` Argo CD pobiera z gita sam; dalej zmiany tylko przez git.
- Odstępstwo od GitOps: Cilium i Argo CD instaluje i aktualizuje Terraform (push), bo Argo CD nie wstanie w klastrze bez sieci podów [wniosek].

**Rozkład na zdania:**

1. Krok E: konfiguracja działających aplikacji przez API, dlatego ręcznie i po kroku D.
2. Panel Argo CD dopiero po kroku E, bo logowanie idzie przez OIDC z sekretem z tego kroku.
3. (opcjonalne) Od teraz tylko git; Cilium i Argo CD przez Terraform jako odstępstwo od GitOps.

**Nie pisz:** walidacji, czasu odbudowy ani liczby kroków ręcznych jako wyniku, bo test odbudowy wypadł z pracy (decyzja 3); że Argo CD zarządza sobą albo Ciliumem, bo robi to Terraform.

**Cytuj:** nic.

**Dowody:** [SETUP.md](../../../SETUP.md) (krok E), [port-forward-apps.sh](../../../scripts/port-forward-apps.sh), [argocd-cm.yaml](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml), [argocd-ui/externalsecret.yaml](../../../Kubernetes/bootstrap/argocd-ui/externalsecret.yaml), [Terraform/apps/authentik.tf](../../../Terraform/apps/authentik.tf) (`authentik-argocd-client-secret`), [.github/workflows/terraform.yaml](../../../.github/workflows/terraform.yaml) (ścieżki `Kubernetes/bootstrap/cilium/**`, `Kubernetes/bootstrap/argocd/**`), [technologie/02](../knowledge-base/technologie/02-iac-gitops-ci.md)

## Część 7: ewolucja E1–E5 (~180 słów + tabela; dziś brak)

Jedyne miejsce na historię repo; wstęp kończy się na okresie sprzed repo. Każdy okres opisujesz tak samo: słabość poprzedniego stanu → zmiana → commit.

### Akapit 1: od skryptów do CI, E1–E2 (3 zdania, ~55 słów)

**Po co:** czytelnik widzi pierwsze dwa kroki: konfiguracja trafia do gita, potem wdraża ją automat. CGNAT = wspólny publiczny adres operatora dla wielu klientów; z zewnątrz nie da się wtedy połączyć z domem bez pośrednika.

**Treść do przekazania:**

- E1 (2024-01-01 → 2024-07-13): konfiguracja pierwszy raz w gicie (skrypty `install.sh`, pliki docker-compose), wdrażanie ręczne skryptami na maszynach [wniosek]; VPS w Oracle jako wejście z internetu, bo łącze domowe za CGNAT (README: „to bypass CGNAT”, `511a120`, 2024-01-02).
- E2 (2024-07-14 → 2025-07-25): GitHub Actions → Tailscale SSH → `git pull && docker compose up` (`9de8f42`, 2024-07-14); Renovate (`5b2f015`, 2024-07-17).
- Co zostało: dryf (od 2025-04-23 serwer sam commitował swoje zmiany jako „[Skip CI] Synced latest changes”, `a0ed77e`), brak IaC dla hosta i VPS, brak kopii i monitoringu [wniosek].

**Rozkład na zdania:**

1. E1: konfiguracja w gicie, ręczne wdrażanie, VPS jako wejście zza CGNAT.
2. E2: wdrażanie przez CI i Tailscale SSH, Renovate.
3. Co zostało po E2: dryf i brak kopii.

**Nie pisz:** motywów przejść jako faktów, bo repo ich nie podaje (pytanie 3 w `technologie.md`); okresu sprzed repo, bo jest we wstępie.

**Cytuj:** nic.

**Dowody:** [os-czasu.md](../knowledge-base/os-czasu.md) (Okresy), [historia/01](../knowledge-base/historia/01-start-docker-compose.md), [historia/02](../knowledge-base/historia/02-rozwoj-compose.md), [commit 386f12a](https://github.com/ThePhaseless/Interstellar/commit/386f12a), [commit 511a120](https://github.com/ThePhaseless/Interstellar/commit/511a120), [commit 9de8f42](https://github.com/ThePhaseless/Interstellar/commit/9de8f42), [commit 5b2f015](https://github.com/ThePhaseless/Interstellar/commit/5b2f015), [commit a0ed77e](https://github.com/ThePhaseless/Interstellar/commit/a0ed77e)

### Akapit 2: IaC i pierwszy Kubernetes, E3 (2 zdania, ~40 słów)

**Po co:** czytelnik widzi pierwszy kod infrastruktury i pierwszy klaster, z jego słabościami, które tłumaczą przebudowę. LXC = kontener systemowy Proxmoxa; uprzywilejowany = z prawie wyłączoną izolacją od hosta.

**Treść do przekazania:**

- E3 (2025-07-26 → 2026-01-31): Terraform (`6930efc`) i Ansible (`162b32c`), oba 2025-07-26, dla hosta i VPS; k3s w kontenerze LXC `nickel`, wdrażany `kubectl apply` z CI (`06ecf16`, 2025-09-12).
- Co zostało [wniosek z faktów E3]: uprzywilejowany LXC, `kubectl apply` bez usuwania starych obiektów i bez wykrywania dryfu, dane bez replikacji, puste sekrety w repo uzupełniane ręcznie. Od 2025-12-17 workflow bez automatycznych wyzwalaczy, zostaje ręczne uruchomienie (`f3f7297`).

**Rozkład na zdania:**

1. E3: Terraform, Ansible, k3s w LXC z wdrażaniem z CI.
2. Co zostało: wyliczenie słabości, oznaczone jako twoja ocena.

**Nie pisz:** słabości jako zapisanego motywu, bo repo podaje tylko dwa punkty planu („k3s w LXC”, „manual configuration and deployments”).

**Cytuj:** nic.

**Dowody:** [historia/03](../knowledge-base/historia/03-iac-i-pierwszy-kubernetes.md) (§6), [commit 6930efc](https://github.com/ThePhaseless/Interstellar/commit/6930efc), [commit 162b32c](https://github.com/ThePhaseless/Interstellar/commit/162b32c), [commit 06ecf16](https://github.com/ThePhaseless/Interstellar/commit/06ecf16), [commit f3f7297](https://github.com/ThePhaseless/Interstellar/commit/f3f7297)

### Akapit 3: przebudowa i wystawienie, E4–E5 (3 zdania, ~55 słów)

**Po co:** czytelnik widzi, skąd wziął się dzisiejszy układ: przebudowa na Talosa z Argo CD, potem rezygnacja z VPS i zmiana sieci klastra.

**Treść do przekazania:**

- E4 (2026-02-01 → 2026-07-31): budowa na gałęzi od `bc91666` (2025-12-17), migracja `6757719` (2026-02-01), na `main` przez `327eff3` (2026-02-26). Talos w 3 VM zamiast k3s w LXC; Argo CD (pull, `prune`, `selfHeal`) zamiast pushu z CI; Longhorn z replikami; Bitwarden + ESO zamiast pustych sekretów; stan Terraformu w OCI (`e78ea0b`, 2026-02-25); automatyczny apply na `main` (`ffea00e`, 2026-05-23).
- E5 (2026-08-01 → 2026-12-20, data stanu pracy): egzekwowane NetworkPolicy (`930e1e8`, 2026-08-19); koniec VPS z HAProxy jako wejścia (`7158f21`, 2026-08-20, PR #567) i publiczne rekordy A na domowe IP (`5d7f26e`, 2026-08-21); Cilium zamiast Flannela, kube-proxy i MetalLB w trzech krokach, wszystkie 2026-12-01: sieć podów (`1b214f1`, PR #791), adresy LoadBalancer obok MetalLB (`55ecd33`, PR #796), usunięcie MetalLB (`6781fa7`, PR #797); koniec ręcznego stawiania klastra: Terraform instaluje Cilium i Argo CD (`17aa020`, 2026-12-15) i wystawia certyfikat dla łącznika z Bitwardenem (`2c8a971`, 2026-12-17).

**Rozkład na zdania:**

1. E4: przebudowa, wyliczenie zmian (Talos, Argo CD, Longhorn, Bitwarden + ESO).
2. E4 dalej: stan w chmurze i automatyczny apply.
3. E5: koniec VPS jako wejścia, NetworkPolicy, Cilium w trzech krokach, klaster stawiany w całości przez Terraform.

**Nie pisz:** motywów przejść jako faktów (pytanie 3 w `technologie.md`); wersji Talosa i Kubernetesa z tytułów commitów (decyzja 8); historii commit po commicie.

**Cytuj:** nic.

**Dowody:** [historia/04](../knowledge-base/historia/04-przebudowa-gitops.md), [historia/05](../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md), [commit bc91666](https://github.com/ThePhaseless/Interstellar/commit/bc91666), [commit 6757719](https://github.com/ThePhaseless/Interstellar/commit/6757719), [commit 327eff3](https://github.com/ThePhaseless/Interstellar/commit/327eff3), [commit e78ea0b](https://github.com/ThePhaseless/Interstellar/commit/e78ea0b), [commit ffea00e](https://github.com/ThePhaseless/Interstellar/commit/ffea00e), [commit 930e1e8](https://github.com/ThePhaseless/Interstellar/commit/930e1e8), [commit 7158f21](https://github.com/ThePhaseless/Interstellar/commit/7158f21), [commit 5d7f26e](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), [commit 1b214f1](https://github.com/ThePhaseless/Interstellar/commit/1b214f1), [commit 55ecd33](https://github.com/ThePhaseless/Interstellar/commit/55ecd33), [commit 6781fa7](https://github.com/ThePhaseless/Interstellar/commit/6781fa7)

### Akapit 4: co z tego zostało (2 zdania, ~30 słów)

**Po co:** czytelnik dostaje wniosek z historii i most do części 6.

**Treść do przekazania:**

- Wzór [wniosek]: każdy okres usuwa główną słabość poprzedniego: ręczne stawianie → git → automat CI → kod dla hosta i chmury → pull z Argo CD i sekrety w Bitwardenie → wejście bez VPS i nowa sieć klastra.
- Czego żaden okres nie usunął: kroki ręczne z części 3 i 6 (host, router, konta, sekrety ręczne, konfiguracja aplikacji w kroku E).

**Rozkład na zdania:**

1. Wspólny wzór: każdy okres usuwa słabość poprzedniego.
2. Co nadal ręczne, z odesłaniem do kroków ręcznych w częściach 3 i 6.

**Nie pisz:** historii commit po commicie; oceny, że dziś nic nie jest ręczne.

**Cytuj:** nic.

**Dowody:** [os-czasu.md](../knowledge-base/os-czasu.md), [SETUP.md](../../../SETUP.md)

## Część 8: wkład własny, cudze narzędzia, agenci AI (~100 słów; dziś brak)

### Akapit 1: co napisane samodzielnie (3 zdania, ~55 słów)

**Po co:** czytelnik (i promotor) widzi, co jest twoim kodem, a co tylko konfiguracją cudzych narzędzi. Wymaga tego zasada z `plan/README.md` §5 („w pracy widać, co zrobiłeś sam”).

**Treść do przekazania:**

- Trzy kategorie: kod własny, konfiguracja (twoje pliki dla cudzych narzędzi: Terraform, Kustomize, playbooki), cudze narzędzia.
- Kod własny z liczbą linii:
  - moduł Terraform `talos-node` (53 linie: aktualizacja węzła z bramką Longhorna);
  - wtyczka Traefika `authentik-challenge` w Go (107 linii + test 99 linii): klientom spoza przeglądarki zamienia przekierowanie do Authentika na odpowiedź `401`;
  - `scripts/`: 11 skryptów, 1177 linii;
  - playbook `setup-proxmox.yaml` (658 linii).
- Własne repozytoria [GitHub API]: `ThePhaseless/terraform-provider-jellyfin` (provider Terraform dla Jellyfina, nie fork, od 2026-03-27; commity: ty 246, Copilot 50, boty Renovate, Dependabot i GitHub Actions 165; pomiar 2026-12-24) i `ThePhaseless/renovate-config` (wspólny preset Renovate, od 2026-11-04, 3 commity, wszystkie twoje). Provider `ThePhaseless/terraform-provider-bazarr` powstał 2026-12-22, po dacie stanu pracy, więc go pomiń albo przesuń datę stanu. Copilot to agent AI, więc provider należy też do części o udziale AI.

**Rozkład na zdania:**

1. Granica: kod własny, konfiguracja, cudze narzędzia.
2. Przykłady kodu własnego z liczbą linii.
3. Konfiguracja: Terraform, Kustomize, Ansible jako twoje pliki dla cudzych narzędzi.

**Nie pisz:** „wszystko zrobiłem sam”; providera Jellyfina jako napisanego bez AI (50 commitów Copilota).

**Cytuj:** nic.

**Dowody:** [modules/talos-node/main.tf](../../../Terraform/modules/talos-node/main.tf), [authentik-challenge/main.go](../../../Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go), [main_test.go](../../../Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main_test.go), [scripts/](../../../scripts), [setup-proxmox.yaml](../../../Ansible/setup-proxmox.yaml), [Terraform/apps/versions.tf](../../../Terraform/apps/versions.tf)

### Akapit 2: co cudze i udział agentów AI (2–3 zdania, ~45 słów)

**Po co:** czytelnik wie, które narzędzia są gotowe i jaki udział w kodzie mieli agenci AI. Trailer = dopisek na końcu opisu commita, np. `Co-Authored-By:`; po nim widać w historii git, że commit powstał z pomocą narzędzia.

**Treść do przekazania:**

- Cudze: Talos, Kubernetes, Cilium, Argo CD, Longhorn, Traefik, Authentik, CrowdSec, ESO, Borg; 13 chartów Helm; providery Terraform (12 w głównym roocie, w `Terraform/apps` m.in. `devopsarr/*`, `gmichels/adguard`, `goauthentik/authentik`).
- Twój wkład: wybór, połączenie i konfiguracja tych narzędzi oraz automatyzacja budowy.
- Agenci AI w historii `main` (2580 commitów, stan `03ae9d40`, 2026-12-20): 27 commitów z `Co-Authored-By: Claude` (bez względu na wielkość liter; 24 dokładnie w tej pisowni; 2026-08-13 → 2026-10-27), 67 z trailerem `Claude-Session` (2026-08-21 → 2026-09-24), 3 z `Co-authored-by: Copilot`.
- Pliki obu listingów (`bitwarden.tf`, `modules/talos-node/main.tf`) nie mają w historii commitów z takimi trailerami; brak trailera nie dowodzi braku udziału [wniosek]. Bramka Longhorna była wcześniej w `talos.tf` (`feb2ee9`, 2026-10-02), a tam commit `8f6c950` (2026-10-27, ponawianie bramki przy restartach apiservera) ma trailer `Co-Authored-By: Claude`.
- [autor uzupełnia: jaki był udział agentów AI w kodzie i diagnozach, np. Claude, Copilot, OpenCode]

**Rozkład na zdania:**

1. Cudze narzędzia: wyliczenie albo kategorie.
2. Twój wkład: wybór, połączenie, konfiguracja, automatyzacja.
3. (opcjonalne) Agenci AI w części commitów, jawnie, z liczbami i zastrzeżeniem o braku trailera.

**Nie pisz:** użycia GSI przy pisaniu pracy, bo to `wstep.md`, część 1, akapit 4; „agenci napisali X” bez twojej odpowiedzi.

**Cytuj:** nic.

**Decyzja przed pisaniem:** czy i jak oznaczasz kod powstały z pomocą agentów AI ([PO9] §2–3: treść przejęta bez zmian w cudzysłowie z przypisem, przetworzona z odnośnikiem „Fragment powstał przy wykorzystaniu…”). Opcje: (a) jedno zdanie ogólne w tym akapicie i pozycja w wykazie GSI; (b) dodatkowo oznaczenie przy listingach. Rozstrzyga promotor (pytanie 3).

**Dowody:** [Terraform/backend.tf](../../../Terraform/backend.tf), [Terraform/apps/versions.tf](../../../Terraform/apps/versions.tf), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (§7, [PO9]), [ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md)

## Część 9: poprawki formalne (0 słów)

- Literówki: l.3 „projekt był […] tworzone”, „jesteśmy odtworzyć”, „- Dzięki”, „Infrastructure as a Code”; l.7 „przezemnie”, „w.w.”; l.11 „infrastrucktury”; l.12 „Aplikacji”; l.13 „oracle”; l.16 „AgroCD”; l.18, 20 „klustrze”; l.19 „boostrap”; l.25 „Github”; l.31, 74 „projektcie”; l.33 „zawierajacy”; l.34 „Głowny”, „clustrem”; l.35 „kube-lister”; l.38 „precommit”, „wymagać”; l.42 „idk”; l.59 „Hetzer”; l.70 „maszyne”; l.81, 91 „permisja”; l.87, 89 „Linux'a”, „git'em”; l.91 „zdeklarowane”; l.111 „maszyna […] który”; l.116 „wpasowywująca”; l.126 podwójna spacja.
- Nagłówki czwartego poziomu w wierszach 103 i 134 (`####`) → trzeci poziom albo zwykły akapit (`plan/README.md`, §5: czwartego poziomu unikasz).
- Cały tekst: jedna forma osoby (dziś mieszasz „my” z wierszy 3 i 91 z „ja” z wierszy 46 i 89; `plan/README.md`, §5).

## Pytania do autora

1. Jak `carbon` dostaje `tag:proxmox` przed pierwszym `apply`, skoro `tagOwners` w `Tailscale/policy.hujson` pozwala nadawać ten tag tylko `tag:ci`, a `SETUP.md` każe ręcznie zdefiniować tylko `tag:ci`? Otwarte (blokuje część 3, akapit 3).
2. Czy PR #824 (`backend_override.tf.example` zamiast heredoca w kroku A) wejdzie przed oddaniem? Otwarte; 2026-12-11 PR jest otwarty, niezmergowany (blokuje część 5, akapit 1).
3. Do promotora: czy kod, przy którym pomagali agenci AI, oznaczasz w pracy, a jeśli tak, to jak ([PO9] §2–3; `plan/README.md`, §1 pkt 4)? Otwarte (blokuje część 8, akapit 2).
4. Rozstrzygnięte 2026-12-12 z GitHub API: oba repozytoria są twoje (nie forki); w providerze Jellyfina 50 commitów Copilota.

## Rysunki i tabele

Listingi i tabela poza liczbą słów. Podpis każdego listingu: ścieżka pliku, hash commita ze stanu opisu, zakres linii. Każdy listing poniżej 20 linii. Numery linii niżej sprawdzone na `50b712c`; jeśli stan opisu będzie nowszy, sprawdź je ponownie.

- Listing 1 (część 3, akapit 4): `Terraform/bitwarden.tf`, l. 36–51 (16 linii). Pokazuje: jeden blok `data "bitwarden-secrets_secret" "manual"` z `for_each` po 17 kluczach; `precondition` (klucza nie ma w Bitwardenie) i `postcondition` (wartość pusta), oba z komunikatem z nazwą klucza i odesłaniem do `SETUP.md`. Co nieoczywiste: plan zatrzymuje się, zanim cokolwiek powstanie, a Terraform tych sekretów nigdy nie zapisuje. Autor: wzorzec własny w konfiguracji.
- Listing 2 (część 5, akapit 6): `Terraform/modules/talos-node/main.tf`, l. 35–53 (19 linii). Pokazuje: zasób `talos_machine.this` z `drain_on_upgrade = true` i blokiem `action_trigger` (`events = [before_update]`, `condition = var.upgrade_gate`, akcja `longhorn_healthy`). Co nieoczywiste: bramka działa tylko przed aktualizacją istniejącego węzła, nigdy przy tworzeniu; definicja samej akcji (zapytanie o wolumeny Longhorna) to l. 16–33, poza listingiem. Autor: kod własny, z zastrzeżeniem z części 8, akapit 2 (commit `8f6c950` z trailerem Claude w historii bramki).
- Tabela E1–E5 (część 7), kolumny: okres (daty) | słabość poprzedniego stanu | zmiana | commit.
  - E1 | 2024-01-01 → 2024-07-13 | stawianie ręczne, bez zapisu [autor, 2026-12-08] | skrypty i compose w gicie; VPS jako wejście zza CGNAT | `386f12a`, `511a120`
  - E2 | 2024-07-14 → 2025-07-25 | wdrażanie ręczne [wniosek] | CI → Tailscale SSH → `docker compose up`; Renovate | `9de8f42`, `5b2f015`
  - E3 | 2025-07-26 → 2026-01-31 | dryf (serwer commituje zmiany), brak IaC hosta i VPS, brak kopii [wniosek] | Terraform, Ansible; k3s w LXC z `kubectl apply` z CI | `6930efc`, `162b32c`, `06ecf16`
  - E4 | 2026-02-01 → 2026-07-31 | uprzywilejowany LXC, brak prune i wykrywania dryfu, dane bez replikacji, puste sekrety w repo [wniosek] | Talos w 3 VM, Argo CD, Longhorn, Bitwarden + ESO, stan w OCI, auto-apply | `bc91666` → `6757719` → `327eff3`, `e78ea0b`, `ffea00e`
  - E5 | 2026-08-01 → 2026-12-20 | wejście przez VPS z HAProxy, NetworkPolicy bez egzekwowania [wniosek] | wejście na domowym IP, egzekwowane NetworkPolicy, Cilium zamiast Flannela, kube-proxy i MetalLB; Cilium i Argo CD instaluje Terraform | `7158f21`, `5d7f26e`, `930e1e8`, `1b214f1`, `55ecd33`, `6781fa7`, `17aa020`
- Zapasowy listing (część 5, akapit 7): `Terraform/kubernetes.tf`, blok `resource "kustomization_resource" "bootstrap_protected"` (17 linii; numery linii sprawdź na commicie opisu). Pokazuje: `for_each` po obiektach z renderu Ciliuma i Argo CD, które należą do zbioru chronionego (DaemonSet Ciliuma, przestrzeń i CRD Argo CD, `app-of-apps`), `wait = true`, limity 15 minut, `depends_on` na API i oba Secrety ESO, `prevent_destroy`. Co nieoczywiste: Terraform wgrywa CNI i Argo CD, zanim Argo CD w ogóle istnieje, a `prevent_destroy` chroni tylko obiekty, których usunięcie kładzie klaster. Autor: konfiguracja.
