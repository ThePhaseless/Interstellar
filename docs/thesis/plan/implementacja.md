# Przewodnik: chapters/implementacja.md

Rola: jak projekt z [`../chapters/projekt.md`](../chapters/projekt.md) jest zrobiony w repo: układ repo, budowa od zera w kolejności z [`SETUP.md`](../../../SETUP.md), kroki ręczne z powodem, 1–2 listingi, wkład własny. Tekst autora w [`../chapters/implementacja.md`](../chapters/implementacja.md) (1676 słów, wiersze 1–134) zostaje; ten przewodnik mówi przy każdym akapicie: zostaje / popraw / wytnij, i czego brakuje.
Budżet: około 1400 słów (50 + 270 + 290 + 150 + 350 + 190 + 100), listingi poza liczbą słów ([minimum.md](minimum.md)).
Zastępuje w wersji minimum: [06-implementacja.md](06-implementacja.md) tematy 1, 2, 3, 6 (w skrócie); temat 4 (ewolucja) i 5 (problemy) to dodatki.

Oznaczenia: [wniosek] to rozumowanie, nie fakt z pliku; [nieznane] znaczy, że repo tego nie podaje; [relacja autora] to wiedza autora bez śladu w repo. Stan repo: `main` na [`f4bd626`](https://github.com/ThePhaseless/Interstellar/commit/f4bd626) (2026-12-11); poza `docs/` ostatnia zmiana kodu [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c). PR #824 (plik `backend_override.tf.example`) otwarty, nie scalony: krok A opisany według heredoca w `SETUP.md`. Zasada rozdziału: tylko stan dzisiejszy, bez historii; bez wersji narzędzi.

## Część 1: wejście do rozdziału (~50 słów)

### Akapit 1: wiersz 3, popraw

- Długość: 3 zdania, ~50 słów
- Co powiedzieć: powód IaC (wielokrotna odbudowa ręczna) → odtwarzalność w krótkim czasie, mniej wiedzy w głowie; odesłanie do wstępu po motywację, do `projekt.md` po architekturę
- Fakty: część chmurowa w tym samym kodzie: Oracle, Cloudflare, Hetzner, Tailscale w głównym roocie [`Terraform/`](../../../Terraform) ([`Terraform/oracle.tf`](../../../Terraform/oracle.tf), [`Terraform/cloudflare.tf`](../../../Terraform/cloudflare.tf), [`Terraform/hetzner.tf`](../../../Terraform/hetzner.tf), [`Terraform/tailscale.tf`](../../../Terraform/tailscale.tf))
- Literatura: [do uzupełnienia] — definicja IaC tylko jako odesłanie do przeglądu literatury we wstępie, bez drugiej definicji tutaj
- Nie pisz: „w stosunkowo niewielkim czasie” bez liczby (czas odbudowy od zera to RTO z testu odbudowy, w minimum od decyzji 2026-12-11, jeszcze niezmierzony: [`../chapters/odtwarzanie.md`](../chapters/odtwarzanie.md), przewodnik [odtwarzanie.md](odtwarzanie.md); tu najwyżej odesłanie); rozwinięcia skrótu IaC drugi raz, jeśli jest we wstępie

## Część 2: układ repozytorium (~270 słów; dziś 473 w wierszach 5–43)

### Akapit 1: wiersz 7, wprowadzenie, popraw i skróć

- Długość: 2 zdania, ~30 słów
- Co powiedzieć: podział repo według narzędzia i sposobu wdrożenia; zapowiedź listy katalogów
- Nie pisz: „Best Practices” w cudzysłowie, „niezależne bezpieczeństwo systemów” (bez treści); zasad nałożonych „przez autora” bez wskazania, gdzie są (lintery: akapit 5)

### Akapit 2: wiersze 9–14, Terraform i Ansible, popraw

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: dwa rooty Terraformu (infrastruktura / konfiguracja aplikacji przez ich API); stan obu w buckecie OCI; Ansible dla hosta Proxmox, czego Terraform nie deklaruje; wdrożenie: lokalnie albo GitHub Actions
- Fakty:
  - główny root: Proxmox, Talos, Oracle, Cloudflare, Tailscale, Bitwarden, Hetzner, GitHub; providery w [`Terraform/backend.tf`](../../../Terraform/backend.tf)
  - [`Terraform/apps/`](../../../Terraform/apps): Sonarr, Radarr, Prowlarr, AdGuard, Authentik, Jellyfin ([`Terraform/apps/versions.tf`](../../../Terraform/apps/versions.tf))
  - stan: bucket `tf-state` w OCI Object Storage, tworzony przez główny root ([`Terraform/oracle.tf`](../../../Terraform/oracle.tf) l. 20–22)
  - Ansible: [`setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml), [`maintenance.yaml`](../../../Ansible/maintenance.yaml), [`setup-personal.yaml`](../../../Ansible/setup-personal.yaml); inwentarz z tagów Tailscale ([`Ansible/inventory_tailscale.py`](../../../Ansible/inventory_tailscale.py))
- Nie pisz: definicji playbooka „jak w dokumentacji” (wiersz 14 ma jej za dużo); że Ansible konfiguruje klaster (tylko host `carbon`)

### Akapit 3: wiersze 16–20, Kubernetes, popraw

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: manifesty Kustomize, w nich charty Helm; `bootstrap/` = usługi platformy, `apps/` = aplikacje użytkownika; wdraża Argo CD z gita (GitOps, pull), nie pipeline CI/CD; Reloader tylko restartuje pody po zmianie ConfigMap/Secret
- Fakty:
  - root [`Kubernetes/kustomization.yaml`](../../../Kubernetes/kustomization.yaml) łączy `bootstrap/` i `apps/`
  - 15 komponentów w [`Kubernetes/bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml); 13 kustomizacji z `helmCharts:` w `Kubernetes/`: 12 w `bootstrap/`, 1 w `apps/pelican-k8s` [wniosek: `grep -rl helmCharts`]
  - Argo CD: `app-of-apps`, `path: Kubernetes`, `automated: prune, selfHeal` ([`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml))
  - Reloader: `autoReloadAll: true`, `ignoreJobs: true` ([`Kubernetes/bootstrap/reloader/kustomization.yaml`](../../../Kubernetes/bootstrap/reloader/kustomization.yaml))
- Literatura: [do uzupełnienia] — GitOps jako model pull, tylko jeśli we wstępie nie ma; inaczej odesłanie
- Nie pisz: „system CI/CD ArgoCD oraz Reloader” (nagłówek wiersza 16); nazwy katalogu `boostrap` (w repo `bootstrap`); architektury warstw (to `projekt.md`)

### Akapit 4: wiersze 22–25, skrypty i workflow, zostaje, skróć

- Długość: 2 zdania, ~35 słów
- Co powiedzieć: skrypty pomocnicze; workflow GitHub Actions: plan i apply Terraformu, Ansible, lintery; sekrety w CI z Bitwardena, nie z laptopa
- Fakty: 13 skryptów w [`scripts/`](../../../scripts) [wniosek: `ls scripts | wc -l`]; 5 workflow: `terraform.yaml`, `terraform-apps.yaml`, `ansible.yaml`, `ansible-lint.yaml`, `kubernetes-lint.yaml` ([`.github/workflows/`](../../../.github/workflows))

### Akapit 5: wiersze 27–38, pliki ważne, popraw i skróć do listy haseł

- Długość: 4 zdania, ~65 słów
- Co powiedzieć: narzędzia stacji roboczej deklaratywnie (mise, uv); jeden plik z sekretem lokalnie; kontrola przed commitem i lintery; Renovate; instrukcje dla agentów AI tylko z nazwy
- Fakty:
  - `.env` zawiera tylko `BWS_ACCESS_TOKEN` ([`.env.example`](../../../.env.example)); wiersz 33 („ścieżka do pliku `k8s`”) nieaktualny
  - [`scripts/setup-env.sh`](../../../scripts/setup-env.sh): eksport sekretów z Bitwardena i zmiennych Terraformu do powłoki, OCI CLI, adresy API Talosa; bez kubeconfigu i bez klastra (brak `kube` w pliku; zmiana w PR #820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)); kubeconfig robi [`scripts/setup-kubeconfig.sh`](../../../scripts/setup-kubeconfig.sh) w kroku D; wiersz 34 („kontakt z klastrem, `k9s`”) do poprawy
  - plik reguł kube-lintera to [`.kube-linter.yaml`](../../../.kube-linter.yaml), nie `.kube-lister.yaml` (wiersz 35)
  - [`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml): ruff, terraform fmt/validate/tflint, check-yaml/json, detect-private-key
  - [`renovate.json5`](../../../renovate.json5)
- Nie pisz: opisu każdego pliku po kolei (wiersze 29–38 to katalog, nie tekst pracy); wersji narzędzi z `.mise.toml`

### Wiersze 40–42 „Pozostałe pliki (?) TODO”: wytnij (0 słów)

## Część 3: konta zewnętrzne i wymagania wstępne (~290 słów; dziś 427 w wierszach 44–84)

### Akapit 1: wiersze 46–59, `SETUP.md` i konta zewnętrzne, popraw i skróć

- Długość: 3 zdania, ~50 słów
- Co powiedzieć: runbook w repo jako źródło kolejności; usługi zewnętrzne i jeden argument za nimi (zamiast wiersza 50, 68 słów)
- Fakty: konta z `SETUP.md` Prerequisites pkt 1: Cloudflare (domena), Oracle Cloud, Bitwarden SM, Tailscale, Hetzner Cloud, Google Cloud (OAuth), Proxmox VE z IOMMU ([`SETUP.md`](../../../SETUP.md) l. 61); do tego GitHub (repo, App, Renovate); rejestrator OVH: [relacja autora], w repo brak
- Nie pisz: „Hetzer Cloud” (wiersz 59); wersji Proxmoxa (także tej z `SETUP.md`); argumentu o prywatności tutaj (motyw: `wstep.md`; miara: inwentarz przepływu danych w `odtwarzanie.md`, [07-weryfikacja.md](07-weryfikacja.md) temat 1) — najwyżej odesłanie

### Akapit 2: wiersze 63–68, host Proxmox, popraw

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: co jest przed pierwszym narzędziem: instalacja Proxmoxa, pule ZFS, mapowania PCI i USB, token API; dlaczego ręcznie: przed jakimkolwiek narzędziem nie ma do czego się połączyć; mapowanie PCI celowo poza Terraformem
- Fakty:
  - pule `Storage` i `SSDStage`: playbook ich nie tworzy, tylko ustawia i zakłada datasety ([`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml))
  - mapowanie PCI `gpu` (`gpu_device = "gpu"`, [`Terraform/variables.tf`](../../../Terraform/variables.tf) l. 51); poza Terraformem, bo przypina numer grupy IOMMU zmienny ze sprzętem ([`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md), gotcha IOMMU)
  - mapowanie USB nazywa się `Zigbee`, nie `zigbee` (wiersz 68), dla VM Home Assistanta ([`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml) l. 250)
  - sekrety `proxmox-user`, `proxmox-token-id`, `proxmox-api-token`; token z wyłączonym Privilege Separation ([`SETUP.md`](../../../SETUP.md) l. 32–34)
- Nie pisz: listy uprawnień Proxmoxa w tekście (to tabela w `SETUP.md`, wystarczy odesłanie)

### Akapit 3: wiersze 70–71, Tailscale na hoście i router, popraw

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: `carbon` w tailnecie z `tag:proxmox` przed Terraformem; dlaczego ręcznie: Terraform nie ma klucza dla hosta, a Ansible znajduje host tylko po tagu; router: adres statyczny hosta, pula DHCP z dala od adresów statycznych, przekierowanie 80/443
- Fakty:
  - klucze Terraformu tylko `cluster` i `files` ([`Terraform/tailscale.tf`](../../../Terraform/tailscale.tf) l. 13, 34); grupa `proxmox` z `tag:proxmox` ([`Ansible/inventory_tailscale.py`](../../../Ansible/inventory_tailscale.py))
  - `tagOwners` w [`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson) l. 8 daje `tag:proxmox` tylko `tag:ci`; jak host dostaje tag przed pierwszym `apply`: [nieznane] (pytanie 1)
  - adres hosta `192.168.1.10` (serwer NFS w [`Kubernetes/apps/common/nfs-storage-config.yaml`](../../../Kubernetes/apps/common/nfs-storage-config.yaml) l. 6)
  - pula DHCP routera `192.168.1.180-253`, statyczne `.10–.12`, `.110–.112`, `.168` poza nią; forward 80/443 na `192.168.1.11` ([`CLAUDE.md`](../../../CLAUDE.md), gotche DHCP i Orange); router poza repo; wiersz 71 (wykluczenia `.10–.20`, `.100–.120`) nie zgadza się z tym stanem
- Nie pisz: „z ew. flagą `--ssh`” bez powodu
- Decyzja: zdanie „dlaczego ręcznie” o tagu zależy od odpowiedzi na pytanie 1 (ręcznie w konsoli, czy inaczej)

### Akapit 4: wiersze 72–82, Bitwarden, sekrety ręczne, GitHub App, popraw

- Długość: 5 zdań, ~95 słów
- Co powiedzieć: dwa projekty (ręczne / generowane); dwa konta maszynowe do założenia ręcznie (model dostępu: odesłanie do `projekt.md`); 17 sekretów ręcznych, każdy musi istnieć i nie być pusty, inaczej plan staje z nazwą klucza; dlaczego ręcznie: wartości z zewnętrznych kont; `tagOwners` dla `tag:ci` w konsoli przed pierwszym `apply`; GitHub App dla CI
- Fakty:
  - 17 kluczy w `local.manual_secret_keys`, w tym brakujące w wierszach 74–81 `discord-webhook-url` i `owner-email` ([`Terraform/bitwarden.tf`](../../../Terraform/bitwarden.tf) l. 15–33); `precondition` brak klucza, `postcondition` pusta wartość (l. 37–51)
  - jedno konto maszynowe Terraformu: token w `.env` jako `BWS_ACCESS_TOKEN` i w GitHubie jako `BW_ACCESS_TOKEN`; osobne konto tylko dla ESO, tylko odczyt ([`SETUP.md`](../../../SETUP.md) l. 9, 16–17); wiersz 82 („inny od poprzednio stworzonych”) nieaktualny
  - OCI: użytkownik w grupie `Administrators` tenancy, bo Terraform tworzy compartment ([`SETUP.md`](../../../SETUP.md) l. 26); wiersz 78 („lub ew. grupa”) do poprawy
  - Tailscale: `tagOwners` z `tag:ci` w konsoli, bo tag istnieje dopiero, gdy definiuje go `tagOwners`, a klient OAuth potrzebuje `tag:ci` ([`SETUP.md`](../../../SETUP.md) l. 44)
  - Google OAuth: dwa redirect URI, `auth.<domain>` i `grafana.<domain>` ([`SETUP.md`](../../../SETUP.md) l. 50–51); wiersz 81 ma jeden
  - `organizationID` i `projectID` wpisane na stałe w `bitwarden-store*.yaml` ([`SETUP.md`](../../../SETUP.md) l. 18)
- Nie pisz: pełnej listy uprawnień każdego tokenu (wiersze 75–81): wystarczy odesłanie do tabeli w `SETUP.md` albo do załącznika; „permisja”
- Listing: kandydat 1 z sekcji „Rysunki i tabele” pasuje tutaj albo do części 5, akapit 3

### Akapit 5: wiersz 83, Renovate, zostaje

- Długość: 1 zdanie, ~20 słów
- Co powiedzieć: automatyczne PR-y z aktualizacjami; bez niego środowisko działa, wersje stoją
- Fakty: [`renovate.json5`](../../../renovate.json5) dziedziczy po `ThePhaseless/renovate-config` ([06-implementacja.md](06-implementacja.md), temat 2 pkt 1)

## Część 4: środowisko deweloperskie (~150 słów; dziś 199 w wierszach 85–94)

### Akapit 1: wiersze 87–89, system i mise, popraw

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: system uniksopodobny; mise jako deklaracja narzędzi stacji roboczej; poza mise i gitem jeszcze trzy narzędzia systemowe
- Fakty: `tailscale`, `openssl`, `gh` poza repo ([`SETUP.md`](../../../SETUP.md) l. 63); narzędzia mise w [`.mise.toml`](../../../.mise.toml), blokada w `mise.lock`
- Literatura: [do uzupełnienia] — `\cite{mise}` jest w tekście (wiersz 89), ale klucza `mise` brak w `bibliography.bib`: dodać wpis
- Nie pisz: „jedynym wymaganiem” mise i git (wiersz 89, nieprawda); historii „wielu prób” (to dodatek, temat 4)

### Akapit 2: wiersze 91–93, instalacja i sekrety w powłoce, popraw

- Długość: 5 zdań, ~95 słów
- Co powiedzieć: `mise trust`, `mise install`, `mise run install`; `.env` z jednym tokenem; `source scripts/setup-env.sh` → sekrety jako zmienne tylko w tej powłoce; `GITHUB_TOKEN` z `gh auth token` dla providera GitHub
- Fakty:
  - kolejność poleceń: [`SETUP.md`](../../../SETUP.md) l. 67–85; `mise run install` = `uv sync --frozen` ([`.mise.toml`](../../../.mise.toml))
  - `GITHUB_TOKEN` wymaga administratora repo ([`SETUP.md`](../../../SETUP.md) l. 85)
  - mise ładuje tylko statyczne `.env` i `.venv`; `setup-env.sh` w każdej nowej powłoce ([`CLAUDE.md`](../../../CLAUDE.md), gotcha „Mise only auto-loads static repo env”)
- Nie pisz: `mise trust & mise install` (wiersz 91: `&` uruchamia w tle; w `SETUP.md` osobne polecenia); „z permisją do zapisu” bez nazwy konta (to konto Terraformu z części 3)

## Część 5: krok A i co tworzy Terraform (~350 słów; dziś 525 w wierszach 95–132)

### Akapit 1: wiersz 97, krok A, przepisz

- Długość: 4 zdania, ~75 słów
- Co powiedzieć: `backend_override.tf` z backendem lokalnym → `terraform init` → `terraform import tailscale_acl.main acl` → `terraform apply`; po co import; dlaczego ręcznie: stan lokalny, bo bucket na stan tworzy dopiero ten `apply`
- Fakty:
  - heredoc `backend "local" {}` w `backend_override.tf`, plik w `.gitignore`, stan lokalny do kroku C ([`SETUP.md`](../../../SETUP.md) l. 92–106)
  - import: polityka tailnetu zmieniona ręcznie dla `tagOwners`, provider Tailscale nie tworzy ACL na polityce innej niż domyślna ([`SETUP.md`](../../../SETUP.md) l. 106)
  - bucket `tf-state` z głównego roota ([`Terraform/oracle.tf`](../../../Terraform/oracle.tf) l. 20–22)
- Nie pisz: `terraform init -backend=false` (wiersz 97, nieaktualne; test z 2026-12-10 kończył się błędem „Backend initialization required”: [06-implementacja.md](06-implementacja.md), „Od ciebie” pkt 1)
- Decyzja: jeśli PR #824 wejdzie przed oddaniem, krok A to skopiowanie `Terraform/backend_override.tf.example` zamiast heredoca (pytanie 2)

### Akapit 2: wiersze 99–101, plan i apply, wytnij do minimum

- Długość: 2 zdania, ~30 słów
- Co powiedzieć: `plan` jako podgląd i późniejsza kontrola dryfu (odesłanie do `odtwarzanie.md`); jeden `apply` tworzy całość z listy niżej
- Nie pisz: listy akcji `CREATE, DESTROY, MODIFY, IMPORT` ani `-out=PLIK` (dokumentacja narzędzia, nie praca)

### Akapit 3: wiersz 105, sekrety generowane, popraw

- Długość: 2 zdania, ~35 słów
- Co powiedzieć: projekt `interstellar-generated` pisze tylko Terraform; klucze API *arr losuje Terraform; model dostępu do sekretów (kto czyta, kto pisze): odesłanie do `projekt.md`
- Fakty: `random_bytes` dla Sonarra, Radarra, Prowlarra ([`Terraform/secrets.tf`](../../../Terraform/secrets.tf) l. 101–132); „Nothing in the cluster writes to Bitwarden” ([`SETUP.md`](../../../SETUP.md) l. 17); brak `kind: PushSecret` w manifestach poza chartami [wniosek: `grep -rn 'kind: PushSecret' Kubernetes --exclude-dir=charts`, pusto]
- Nie pisz: „wygenerowane […] również przez same w sobie serwisy” (wiersz 105, nieaktualne)

### Akapit 4: wiersze 106–109, Tailscale, popraw

- Długość: 3 zdania, ~45 słów
- Co powiedzieć: ACL definiuje reguły, z pliku w repo; klucze dla węzłów i jednego poda; wyłączone wygasanie kluczy urządzeń infrastruktury; DNS tailnetu
- Fakty:
  - `tailscale_acl.main` = `file(".../Tailscale/policy.hujson")`, nakładany pierwszy ([`Terraform/tailscale.tf`](../../../Terraform/tailscale.tf) l. 8–11); w pliku `tagOwners`, `acls`, `ssh`, `grants` ([`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson) l. 3, 18, 103, 142)
  - klucz `cluster` z `tag:node` (węzły Talosa), `files` z `tag:files` (pod SFTP copyparty) ([`Terraform/tailscale.tf`](../../../Terraform/tailscale.tf) l. 13–34)
  - `tailscale_device_key.infra` z `key_expiry_disabled = true` (l. 119–124)
- Nie pisz: „ten krok nie definiuje reguł” (wiersz 106, nieprawda); punktu b) z wiersza 108 o blokadzie edycji w konsoli (w repo brak takiego ustawienia [nieznane], zdanie niedokończone) — wytnij; ręczna zmiana w konsoli wyjdzie najwyżej jako dryf w `plan` [wniosek]

### Akapit 5: wiersze 110–117, Oracle, Hetzner, GitHub, popraw

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: Oracle: sieć, VM `compute`, bucket stanu, wysyłka e-mail, budżet z alertem; Hetzner Storage Box na kopie poza domem; zmienne i sekret GitHub Actions dla CI
- Fakty:
  - budżet `free-tier-guard` = próg 1 + reguła alertu e-mail; usług nie zatrzymuje ([`Terraform/oracle.tf`](../../../Terraform/oracle.tf) l. 194–212); wiersz 115 do poprawy; kwota i koszty: `koszty.md`
  - VM `compute` ([`Terraform/oracle.tf`](../../../Terraform/oracle.tf) l. 124); wiersz 111 („wcześniej serwer pośredniczący”) to historia i myli VM: pośredniczyła osobna VM `proxy`, usunięta [`7158f21`](https://github.com/ThePhaseless/Interstellar/commit/7158f21) ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), §A, wiersz o Oracle) — wytnij
  - domena e-mail, DKIM, nadawca, poświadczenia SMTP ([`Terraform/email.tf`](../../../Terraform/email.tf))
  - Storage Box (rozmiar i harmonogram: `projekt.md`) ([`Terraform/hetzner.tf`](../../../Terraform/hetzner.tf))
  - zmienne `BWS_ID_*` i sekret `PROXMOX_VE_API_TOKEN` z Terraformu ([`Terraform/github.tf`](../../../Terraform/github.tf)); `BW_ACCESS_TOKEN` ręcznie
- Nie pisz: rozmiarów VM Oracle i kosztów (to `koszty.md`, w minimum od decyzji 2026-12-11; tu najwyżej odesłanie)

### Akapit 6: wiersze 118–128, Talos i Proxmox, popraw

- Długość: 5 zdań, ~85 słów
- Co powiedzieć: dwa schematy obrazu (bazowy, GPU); 3 VM z instalatorem; adresy z VMID; wspólny VIP; klaster i kubeconfig/talosconfig; węzły po kolei przy aktualizacji, z bramką Longhorna przed każdą aktualizacją
- Fakty:
  - rozszerzenia bazowe `iscsi-tools`, `qemu-guest-agent`, `util-linux-tools`, `tailscale`; GPU dodatkowo `mei`, `xe`, `i915` ([`Terraform/variables.tf`](../../../Terraform/variables.tf) l. 87–108); argumenty jądra GPU ([`Terraform/talos.tf`](../../../Terraform/talos.tf) l. 48)
  - VIP `192.168.1.100` ([`Terraform/variables.tf`](../../../Terraform/variables.tf) l. 19–22); IP `192.168.1.<vmid>` ([`Terraform/proxmox.tf`](../../../Terraform/proxmox.tf) l. 9), VMID 110–112 (`var.nodes` w [`Terraform/variables.tf`](../../../Terraform/variables.tf) l. 47, 54, 61)
  - łańcuch `module.talos_1` → `talos_2` → `talos_3`, bo `for_each` nie łańcuchuje instancji ([`Terraform/talos.tf`](../../../Terraform/talos.tf) l. 291–292, 318, 332)
  - łańcuch serializuje tylko aktualizacje systemu, nie zmiany konfiguracji: te trafiają na wszystkie węzły naraz ([`CLAUDE.md`](../../../CLAUDE.md), gotcha `shutdownGracePeriodByPodPriority`)
  - akcja `longhorn_healthy` przed aktualizacją (`before_update`), nigdy przy tworzeniu ([`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf) l. 16–19, 47–51)
- Nie pisz: „zapobiega przerwom” bez zastrzeżenia (wiersz 128); że łańcuch chroni przed złą konfiguracją
- Listing: kandydat 2 z sekcji „Rysunki i tabele”

### Akapit 7: wiersze 130–132, obiekty w klastrze, popraw

- Długość: 2 zdania, ~25 słów
- Co powiedzieć: jedyny sekret, który Terraform wkłada wprost do klastra: token ESO w namespace `external-secrets`; Secrety aplikacji tworzy ESO w ich namespace'ach
- Fakty: [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf) (namespace + Secret `bitwarden-access-token-kubernetes`); ExternalSecrety w `media`, `home`, `utilities`, `pelican`, `printing` [wniosek: `grep namespace:` w `Kubernetes/apps/*/externalsecret.yaml`]
- Nie pisz: „namespace, który będzie przechowywać sekrety z BWS” (wiersz 131, nieprawda)

## Część 6: kroki B–H (~190 słów; dziś brak, pusty nagłówek „Ansible” w wierszu 134)

### Akapit 1: krok B, Ansible (zastępuje pusty wiersz 134)

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: `ansible-playbook setup-proxmox.yaml` po kroku A; co ustawia na hoście (hasła: NFS, oszczędzanie energii, alerty dysków na Discord, parametry ZFS, passthrough drukarki); dlaczego po A: wymaga istniejących VM
- Fakty:
  - kolejność A → B ([`SETUP.md`](../../../SETUP.md) l. 108–113)
  - `assert` na `DISCORD_WEBHOOK_URL` z komunikatem o `setup-env.sh` ([`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml) l. 312–313); `qm config {{ printer_vmid }}` (l. 434), VM 111 ([`Ansible/vars/proxmox.yaml`](../../../Ansible/vars/proxmox.yaml))
  - zakres playbooka: [06-implementacja.md](06-implementacja.md), temat 1 pkt 1 (`Ansible/`)
- Nie pisz: wszystkich zadań playbooka (658 linii); override `nfs-server` jako części playbooka (go tam nie ma, [`CLAUDE.md`](../../../CLAUDE.md) gotcha NFS)
- Decyzja: akapit ~55 słów albo skasować nagłówek i dać jedno zdanie w części 2, akapit 2 ([minimum.md](minimum.md), pkt 5); budżet zakłada akapit

### Akapit 2: krok C, przeniesienie stanu

- Długość: 2 zdania, ~35 słów
- Co powiedzieć: `rm backend_override.tf` → `backend.auto.hcl` (bucket, namespace z Bitwardena) → `terraform init -migrate-state`; dlaczego dopiero teraz: bucket i `oci-namespace` z kroku A
- Fakty: [`SETUP.md`](../../../SETUP.md) l. 115–125; `oci-namespace` w [`Terraform/bitwarden.tf`](../../../Terraform/bitwarden.tf); `backend.auto.hcl` w `.gitignore` ([`Terraform/.gitignore`](../../../Terraform/.gitignore))

### Akapit 3: kroki D–E, kubeconfig, certyfikaty, Cilium i bootstrap

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: `setup-kubeconfig.sh` + certyfikaty TLS dla serwera SDK Bitwardena; faza 0: Cilium ręcznie ze stemplem Argo CD; dlaczego ręcznie: bez CNI węzły `NotReady`, a Argo CD nie wstanie bez sieci podów; fazy 1–4 przez `apply-kubernetes.sh`
- Fakty:
  - [`SETUP.md`](../../../SETUP.md) l. 127–135 (krok D), l. 137–148 (faza 0)
  - `cni.name = "none"`, `proxy.disabled = true` ([`Terraform/talos.tf`](../../../Terraform/talos.tf))
  - `yq` dopisuje `argocd.argoproj.io/tracking-id`, więc Argo CD przejmie obiekty w kroku H ([`SETUP.md`](../../../SETUP.md) l. 141)
- Nie pisz: list komponentów faz 1–4 (to `SETUP.md`, odesłanie); szczegółów `Prune=false` (dodatek)

### Akapit 4: kroki F–H, aplikacje, ich konfiguracja, Argo CD

- Długość: 3 zdania, ~45 słów
- Co powiedzieć: F aplikacje → G `Terraform/apps` przez port-forward → H Argo CD na końcu; po H zmiany tylko przez git; fazy ręczne jako świadome odstępstwo od czystego GitOps
- Fakty:
  - G po F, bo `Terraform/apps` konfiguruje działające aplikacje ([06-implementacja.md](06-implementacja.md), temat 2 pkt 10)
  - Argo CD tylko przez OIDC Authentika (`admin.enabled: "false"`, [`Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml) l. 9), a sekret klienta OIDC powstaje w kroku G ([`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf)); że to powód kolejności, `SETUP.md` nie mówi [wniosek]
- Nie pisz: walidacji z `SETUP.md` §3, odtwarzania z kopii, czasu odbudowy (RTO) ani liczby kroków ręcznych w teście S1/S2 (to `odtwarzanie.md`, [07-weryfikacja.md](07-weryfikacja.md) temat 3); ten rozdział daje kolejność kroków i „dlaczego ręcznie”, które test odbudowy przechodzi i liczy

## Część 7: wkład własny a cudze narzędzia (~100 słów; dziś brak)

### Akapit 1: co napisane samodzielnie

- Długość: 3 zdania, ~55 słów
- Co powiedzieć: granica: kod własny / konfiguracja cudzych narzędzi / cudze narzędzia; przykłady kodu własnego z liczbą linii
- Fakty:
  - moduł [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf) (53 l.); wtyczka Traefika [`authentik-challenge/main.go`](../../../Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go) (107 l.) z testem (99 l.); 13 skryptów w `scripts/` (1334 l.) [wniosek: `wc -l`]; playbook [`setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml) (658 l.); polecenie fazy 0
  - cała konfiguracja Terraform i Kustomize: konfiguracja, nie kod narzędzia
- Nie pisz: „wszystko zrobiłem sam”; provider `ThePhaseless/jellyfin` i preset Renovate jako własne bez potwierdzenia (to [wniosek] z nazwy konta, [06-implementacja.md](06-implementacja.md) temat 6 pkt 2)

### Akapit 2: co cudze

- Długość: 2 zdania, ~45 słów
- Co powiedzieć: platforma i aplikacje to gotowe projekty; wkład = wybór, połączenie, konfiguracja, automatyzacja odbudowy
- Fakty: Talos, Kubernetes, Cilium, Argo CD, Longhorn, Traefik, Authentik, CrowdSec, ESO, Borg; 13 chartów Helm; providery Terraformu ([06-implementacja.md](06-implementacja.md), temat 6 pkt 3)
- Nie pisz: udziału GSI (to [`../chapters/wstep.md`](../chapters/wstep.md), przewodnik [wstep.md](wstep.md)); tylko odesłanie
- Decyzja: tabela wkładu (element / własne / konfiguracja / cudze) zamiast akapitu 2, jeśli wolisz; liczy się wtedy poza słowami

## Część 8: błędy językowe i literówki do poprawy (0 słów, tylko lista)

- l.3: zgoda rodzaju „projekt był […] tworzone”; brak czasownika w „jesteśmy odtworzyć”; wielka litera po myślniku „- Dzięki”; nazwa „Infrastructure as a Code”
- l.7: „przezemnie”, „w.w.”
- l.11: „infrastrucktury”
- l.12: „Aplikacji” wielką literą
- l.13: „oracle OCI” małą literą
- l.16: „AgroCD”
- l.18, l.20: „klustrze”
- l.19: „boostrap”
- l.25: „Github”
- l.31: „projektcie”
- l.33: „zawierajacy”
- l.34: „Głowny”, „clustrem”
- l.35: „kube-lister”
- l.38: „precommit”, „wymagać”
- l.42: „idk”
- l.59: „Hetzer”
- l.70: „maszyne”
- l.74: „projektcie”
- l.81, l.91: „permisji”, „permisją” (anglicyzm)
- l.87, l.89: „Linux'a”, „Linux'em”, „git'em” (apostrof przy odmianie)
- l.91: „zdeklarowane”
- l.111: zgoda rodzaju „maszyna […] który wcześniej pełniła”
- l.116: „wpasowywująca”
- l.126: podwójna spacja przed „która”
- cały tekst: mieszane formy osoby („jesteśmy”, „opiszę”, „przezemnie”); jedna forma w całej pracy ([minimum.md](minimum.md), zasady)

## Pytania do autora

1. Jak `carbon` dostaje `tag:proxmox` przed pierwszym `terraform apply`, skoro ręczny krok w konsoli definiuje tylko `tag:ci`, a `tagOwners` z repo daje `tag:proxmox` tylko `tag:ci`? Od odpowiedzi zależy zdanie „dlaczego ręcznie” w części 3, akapit 3.
2. Czy PR #824 (plik `Terraform/backend_override.tf.example`) wejdzie przed oddaniem? Jeśli tak, krok A w części 5, akapit 1 to skopiowanie tego pliku zamiast heredoca.

## Rysunki i tabele

Listingi poza liczbą słów; podpis: plik, commit, zakres linii.

- Listing 1 (kandydat): [`Terraform/bitwarden.tf`](../../../Terraform/bitwarden.tf) l. 36–51 na [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c), 16 linii: `data "bitwarden-secrets_secret" "manual"` z `for_each`, `precondition` (brak klucza), `postcondition` (pusta wartość). Co nieoczywiste: Terraform sekretów ręcznych nie zapisuje, plan staje przed utworzeniem czegokolwiek i podaje nazwę klucza ([`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)). Własny wzorzec na cudzym providerze. Miejsce: część 3, akapit 4.
- Listing 2 (kandydat): [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf) l. 35–53 na [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c), 19 linii: `talos_machine` z `drain_on_upgrade` i `action_trigger` (`before_update`, `var.upgrade_gate`). Akcja z l. 19–33 osobno albo tylko opisana, bo razem ponad 20 linii. Co nieoczywiste: bramka tylko przy aktualizacji, nie przy tworzeniu (komentarz l. 16–18). Własne. Miejsce: część 5, akapit 6.
- Zapasowy: polecenie fazy 0 w [`SETUP.md`](../../../SETUP.md) l. 144–148 (5 linii): Cilium ze stemplem `tracking-id` przed Argo CD.
- Tabela (opcjonalnie): wkład własny / konfiguracja / cudze, część 7.
