# Przewodnik: chapters/implementacja.md

Rola: jak projekt jest zrobiony w repo: układ, budowa od zera według [`SETUP.md`](../../../SETUP.md), kroki ręczne z powodem, listingi, wkład własny. Tekst autora w [`../chapters/implementacja.md`](../chapters/implementacja.md) zostaje; przy akapicie: zostaje / popraw / wytnij.
Budżet: około 1400 słów (50 + 270 + 290 + 150 + 350 + 190 + 100), listingi poza liczbą słów ([minimum.md](minimum.md)).
Zastępuje w wersji minimum: [06-implementacja.md](06-implementacja.md) tematy 1, 2, 3, 6 (w skrócie); tematy 4 i 5 to dodatki.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [wniosek] rozumowanie; [nieznane] brak w repo; [relacja autora] bez śladu w repo. Stan: `main` na [`f4bd626`](https://github.com/ThePhaseless/Interstellar/commit/f4bd626). Tylko stan dzisiejszy, bez wersji narzędzi.

## Część 1: wejście do rozdziału (~50 słów)

### Akapit 1: wiersz 3, popraw (3 zdania, ~50 słów)
- Powiedz: powód IaC (odbudowa ręczna) → odtwarzalność, mniej wiedzy w głowie; odesłania do wstępu i `projekt.md`.
- Fakty: chmura (Oracle, Cloudflare, Hetzner, Tailscale) w tym samym roocie [`Terraform/`](../../../Terraform).
- Literatura: `morris-iac-3` (s. 2) — definicja IaC tylko jako odesłanie do wstępu.
- Nie pisz: „w stosunkowo niewielkim czasie” bez liczby (RTO z testu odbudowy, jeszcze niezmierzony: odesłanie do `odtwarzanie.md`).

## Część 2: układ repozytorium (~270 słów; dziś 473 w wierszach 5–43)

### Akapit 1: wiersz 7, popraw i skróć (2 zdania, ~30 słów)
- Powiedz: podział repo według narzędzia i sposobu wdrożenia; zapowiedź listy katalogów.
- Nie pisz: „Best Practices”, „niezależne bezpieczeństwo systemów”.

### Akapit 2: wiersze 9–14, Terraform i Ansible, popraw (4 zdania, ~70 słów)
- Powiedz: dwa rooty (infrastruktura / konfiguracja aplikacji przez API); stan w buckecie OCI; Ansible dla hosta Proxmox; wdrożenie lokalnie albo GitHub Actions.
- Fakty: providery w [`backend.tf`](../../../Terraform/backend.tf) i [`apps/versions.tf`](../../../Terraform/apps/versions.tf); bucket `tf-state` w [`oracle.tf`](../../../Terraform/oracle.tf); inwentarz Ansible z tagów Tailscale.
- Nie pisz: definicji playbooka (wiersz 14); że Ansible konfiguruje klaster (tylko host `carbon`).

### Akapit 3: wiersze 16–20, Kubernetes, popraw (4 zdania, ~70 słów)
- Powiedz: Kustomize z chartami Helm; `bootstrap/` = platforma, `apps/` = aplikacje; Argo CD z gita (pull), nie CI/CD; Reloader tylko restartuje pody.
- Fakty: 15 komponentów `bootstrap/`, 13 kustomizacji z `helmCharts:` [wniosek]; `app-of-apps` z `prune, selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)).
- Literatura: `opengitops-v1` (zasada 3) — GitOps jako model pull, jeśli nie ma we wstępie.
- Nie pisz: „system CI/CD ArgoCD oraz Reloader”; architektury warstw (to `projekt.md`).

### Akapit 4: wiersze 22–25, skrypty i workflow, zostaje, skróć (2 zdania, ~35 słów)
- Powiedz: skrypty pomocnicze; workflow: plan i apply Terraformu, Ansible, lintery; sekrety CI z Bitwardena.
- Fakty: 13 skryptów w [`scripts/`](../../../scripts) [wniosek]; 5 workflow w [`.github/workflows/`](../../../.github/workflows).

### Akapit 5: wiersze 27–38, pliki ważne, skróć do haseł (4 zdania, ~65 słów)
- Powiedz: mise, uv; jeden sekret lokalnie; pre-commit i lintery; Renovate; instrukcje dla agentów AI tylko z nazwy.
- Fakty: `.env` = tylko `BWS_ACCESS_TOKEN` ([`.env.example`](../../../.env.example); wiersz 33); `setup-env.sh` nie łączy z klastrem, robi to `setup-kubeconfig.sh` (wiersz 34); `.kube-linter.yaml` (wiersz 35).
- Nie pisz: opisu pliku po pliku (wiersze 29–38); wersji z `.mise.toml`.

### Wiersze 40–42 „Pozostałe pliki (?) TODO”: wytnij

## Część 3: konta zewnętrzne i wymagania wstępne (~290 słów; dziś 427 w wierszach 44–84)

### Akapit 1: wiersze 46–59, `SETUP.md` i konta, popraw i skróć (3 zdania, ~50 słów)
- Powiedz: runbook w repo jako źródło kolejności; usługi zewnętrzne, jeden argument (zamiast wiersza 50).
- Fakty: konta w `SETUP.md`, Prerequisites pkt 1, plus GitHub; rejestrator OVH [relacja autora].
- Nie pisz: „Hetzer”; argumentu o prywatności (motyw we wstępie, miara w `odtwarzanie.md`).

### Akapit 2: wiersze 63–68, host Proxmox, popraw (4 zdania, ~70 słów)
- Powiedz: instalacja, pule ZFS, mapowania PCI i USB, token API; ręcznie, bo przed narzędziami nie ma do czego się połączyć.
- Fakty: playbook pul nie tworzy; PCI poza Terraformem, bo grupa IOMMU zależy od sprzętu ([`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)); USB to `Zigbee`, nie `zigbee` (wiersz 68).
- Nie pisz: listy uprawnień Proxmoxa (odesłanie do `SETUP.md`).

### Akapit 3: wiersze 70–71, Tailscale na hoście i router, popraw (3 zdania, ~55 słów)
- Powiedz: `carbon` z `tag:proxmox` przed Terraformem (Terraform nie ma klucza dla hosta, Ansible szuka po tagu); router: IP statyczny, pula DHCP, forward 80/443.
- Fakty: klucze Terraformu tylko `cluster`, `files` ([`tailscale.tf`](../../../Terraform/tailscale.tf)); tag hosta: [nieznane]; pula `192.168.1.180-253`, forward na `.11` ([`CLAUDE.md`](../../../CLAUDE.md)), wiersz 71 nieaktualny.
- Decyzja: zdanie „dlaczego ręcznie” zależy od pytania 1.

### Akapit 4: wiersze 72–82, Bitwarden, sekrety, GitHub App, popraw (5 zdań, ~95 słów)
- Powiedz: dwa projekty, dwa konta maszynowe; 17 sekretów ręcznych, brak lub pusty → plan staje z nazwą klucza; ręcznie, bo wartości z zewnętrznych kont; `tag:ci` w konsoli; GitHub App.
- Fakty: brakuje `discord-webhook-url`, `owner-email` ([`bitwarden.tf`](../../../Terraform/bitwarden.tf)); w `SETUP.md`: konto ESO tylko do odczytu (wiersz 82), OCI w `Administrators` (wiersz 78), dwa redirect URI Google (wiersz 81).
- Nie pisz: uprawnień każdego tokenu (wiersze 75–81, odesłanie); „permisja”.
- Listing 1 tutaj albo w części 5, akapit 3.

### Akapit 5: wiersz 83, Renovate, zostaje (1 zdanie, ~20 słów)
- Powiedz: automatyczne PR-y z aktualizacjami; bez niego wersje stoją.

## Część 4: środowisko deweloperskie (~150 słów; dziś 199 w wierszach 85–94)

### Akapit 1: wiersze 87–89, system i mise, popraw (3 zdania, ~55 słów)
- Powiedz: system uniksopodobny; mise deklaruje narzędzia; poza mise i gitem trzy narzędzia systemowe.
- Fakty: `tailscale`, `openssl`, `gh` poza repo (`SETUP.md`); [`.mise.toml`](../../../.mise.toml).
- Literatura: [do uzupełnienia] — `\cite{mise}` bez wpisu w `bibliography.bib` (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: „jedynym wymaganiem” (wiersz 89); historii „wielu prób”.

### Akapit 2: wiersze 91–93, instalacja i sekrety, popraw (5 zdań, ~95 słów)
- Powiedz: `mise trust`, `mise install`, `mise run install`; `.env` z tokenem; `source scripts/setup-env.sh` → sekrety tylko w tej powłoce; `GITHUB_TOKEN` z `gh auth token`.
- Fakty: kolejność i wymóg admina repo dla `GITHUB_TOKEN` w `SETUP.md`; `setup-env.sh` w każdej nowej powłoce.
- Nie pisz: `mise trust & mise install` (wiersz 91, `&` = w tle).

## Część 5: krok A i co tworzy Terraform (~350 słów; dziś 525 w wierszach 95–132)

### Akapit 1: wiersz 97, krok A, przepisz (4 zdania, ~75 słów)
- Powiedz: `backend_override.tf` (lokalny backend) → `init` → `import tailscale_acl.main acl` → `apply`; po co import; stan lokalny, bo bucket tworzy dopiero ten `apply`.
- Fakty: heredoc i powód importu: `SETUP.md`, krok A.
- Nie pisz: `terraform init -backend=false` (wiersz 97, nie działa).
- Decyzja: PR #824 przed oddaniem → kopiowanie `backend_override.tf.example` (pytanie 2).

### Akapit 2: wiersze 99–101, plan i apply, wytnij do minimum (2 zdania, ~30 słów)
- Powiedz: `plan` jako podgląd i kontrola dryfu (odesłanie do `odtwarzanie.md`); jeden `apply` tworzy całość.
- Nie pisz: `CREATE, DESTROY…`, `-out=PLIK`.

### Akapit 3: wiersz 105, sekrety generowane, popraw (2 zdania, ~35 słów)
- Powiedz: `interstellar-generated` pisze tylko Terraform; klucze *arr losuje Terraform; model dostępu: odesłanie do `projekt.md`.
- Fakty: `random_bytes` w [`secrets.tf`](../../../Terraform/secrets.tf); w klastrze nic nie pisze do Bitwardena (`SETUP.md`).
- Nie pisz: że klucze generują też serwisy (wiersz 105).

### Akapit 4: wiersze 106–109, Tailscale, popraw (3 zdania, ~45 słów)
- Powiedz: ACL z pliku w repo; klucze dla węzłów i jednego poda; bez wygasania kluczy infrastruktury; DNS tailnetu.
- Fakty: ACL z [`policy.hujson`](../../../Tailscale/policy.hujson); `tailscale_device_key.infra` w `tailscale.tf`.
- Nie pisz: „ten krok nie definiuje reguł” (wiersz 106); punktu b) z wiersza 108 (blokada w konsoli [nieznane]) — wytnij.

### Akapit 5: wiersze 110–117, Oracle, Hetzner, GitHub, popraw (3 zdania, ~55 słów)
- Powiedz: Oracle: sieć, VM `compute`, bucket stanu, e-mail, budżet z alertem; Storage Box na kopie; zmienne CI.
- Fakty: budżet `free-tier-guard` tylko alarmuje, wiersz 115 (`oracle.tf`); [`email.tf`](../../../Terraform/email.tf), [`hetzner.tf`](../../../Terraform/hetzner.tf), [`github.tf`](../../../Terraform/github.tf); wiersz 111 to historia innej VM — wytnij.
- Nie pisz: rozmiarów VM i kosztów (to `koszty.md`).

### Akapit 6: wiersze 118–128, Talos i Proxmox, popraw (5 zdań, ~85 słów)
- Powiedz: dwa schematy obrazu (bazowy, GPU); 3 VM; IP z VMID; VIP; kubeconfig/talosconfig; węzły po kolei przy aktualizacji, z bramką Longhorna.
- Fakty: rozszerzenia i VIP w [`variables.tf`](../../../Terraform/variables.tf); łańcuch `talos_1` → `talos_3` ([`talos.tf`](../../../Terraform/talos.tf)) serializuje tylko aktualizacje, nie konfigurację (`CLAUDE.md`); `longhorn_healthy` tylko przy aktualizacji.
- Nie pisz: „zapobiega przerwom” bez zastrzeżenia (wiersz 128).
- Listing 2 tutaj.

### Akapit 7: wiersze 130–132, obiekty w klastrze, popraw (2 zdania, ~25 słów)
- Powiedz: Terraform wkłada do klastra tylko token ESO w `external-secrets`; resztę Secretów tworzy ESO.
- Fakty: [`Terraform/kubernetes.tf`](../../../Terraform/kubernetes.tf).
- Nie pisz: wiersza 131 („namespace […] sekrety z BWS”).

## Część 6: kroki B–H (~190 słów; dziś pusty nagłówek w wierszu 134)

### Akapit 1: krok B, Ansible (3 zdania, ~55 słów)
- Powiedz: `setup-proxmox.yaml` po kroku A; hasła: NFS, energia, alerty dysków na Discord, ZFS, drukarka; po A, bo wymaga VM.
- Fakty: kolejność A → B w `SETUP.md`; [`setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml).
- Nie pisz: wszystkich zadań (658 linii); override `nfs-server` (nie ma go w playbooku).
- Decyzja: akapit albo jedno zdanie w części 2, akapit 2 ([minimum.md](minimum.md), pkt 5); budżet zakłada akapit.

### Akapit 2: krok C, przeniesienie stanu (2 zdania, ~35 słów)
- Powiedz: `rm backend_override.tf` → `backend.auto.hcl` → `init -migrate-state`; dopiero teraz, bo bucket i `oci-namespace` z kroku A.
- Fakty: `SETUP.md`, krok C.

### Akapit 3: kroki D–E, kubeconfig, Cilium, bootstrap (3 zdania, ~55 słów)
- Powiedz: kubeconfig + certyfikaty SDK Bitwardena; faza 0: Cilium ręcznie ze stemplem Argo CD, bo bez CNI węzły `NotReady`; fazy 1–4 przez `apply-kubernetes.sh`.
- Fakty: `cni.name = "none"` (`talos.tf`); `tracking-id` przez `yq` (`SETUP.md`).
- Nie pisz: komponentów faz 1–4 (odesłanie); `Prune=false`.

### Akapit 4: kroki F–H, aplikacje i Argo CD (3 zdania, ~45 słów)
- Powiedz: F aplikacje → G `Terraform/apps` przez port-forward → H Argo CD; potem tylko git; fazy ręczne jako świadome odstępstwo od GitOps.
- Fakty: Argo CD tylko przez OIDC ([`argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml)), sekret klienta z kroku G; że to powód kolejności: [wniosek].
- Nie pisz: walidacji, RTO, liczby kroków ręcznych (to `odtwarzanie.md`).

## Część 7: wkład własny a cudze narzędzia (~100 słów; dziś brak)

### Akapit 1: co napisane samodzielnie (3 zdania, ~55 słów)
- Powiedz: granica kod własny / konfiguracja / cudze narzędzia; przykłady z liczbą linii.
- Fakty: moduł `talos-node` (53 l.); wtyczka [`authentik-challenge`](../../../Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go) (107 l. + test 99 l.); `scripts/` (1334 l.) [wniosek]; playbook (658 l.).
- Nie pisz: „wszystko zrobiłem sam”; providera `ThePhaseless/jellyfin` i presetu Renovate jako własnych bez potwierdzenia [wniosek].

### Akapit 2: co cudze (2 zdania, ~45 słów)
- Powiedz: platforma i aplikacje gotowe; wkład = wybór, połączenie, konfiguracja, automatyzacja odbudowy.
- Fakty: lista w [06-implementacja.md](06-implementacja.md), temat 6 pkt 3.
- Nie pisz: udziału GSI (odesłanie do wstępu).
- Decyzja: tabela wkładu zamiast akapitu, jeśli wolisz (poza słowami).

## Część 8: literówki do poprawy (0 słów)

- l.3: „projekt był […] tworzone”, „jesteśmy odtworzyć”, „- Dzięki”, „Infrastructure as a Code”; l.7: „przezemnie”, „w.w.”; l.11: „infrastrucktury”; l.12: „Aplikacji”; l.13: „oracle”; l.16: „AgroCD”; l.18, 20: „klustrze”; l.19: „boostrap”; l.25: „Github”; l.31, 74: „projektcie”; l.33: „zawierajacy”; l.34: „Głowny”, „clustrem”; l.35: „kube-lister”; l.38: „precommit”, „wymagać”; l.42: „idk”; l.59: „Hetzer”; l.70: „maszyne”; l.81, 91: „permisja”; l.87, 89: „Linux'a”, „git'em”; l.91: „zdeklarowane”; l.111: „maszyna […] który”; l.116: „wpasowywująca”; l.126: podwójna spacja.
- Cały tekst: jedna forma osoby ([minimum.md](minimum.md)).

## Pytania do autora

1. Jak `carbon` dostaje `tag:proxmox` przed pierwszym `apply`, skoro `tagOwners` daje go tylko `tag:ci`? (część 3, akapit 3)
2. Czy PR #824 (`backend_override.tf.example`) wejdzie przed oddaniem? (część 5, akapit 1)

## Rysunki i tabele

Listingi poza liczbą słów; podpis: plik, commit, zakres linii.

- Listing 1: [`Terraform/bitwarden.tf`](../../../Terraform/bitwarden.tf) l. 36–51 na [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c): `precondition` / `postcondition` dla sekretów ręcznych; plan staje z nazwą klucza.
- Listing 2: [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf) l. 35–53 na [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c): `drain_on_upgrade` i bramka `before_update`, nie przy tworzeniu.
- Zapasowy: polecenie fazy 0 w [`SETUP.md`](../../../SETUP.md) (5 linii).
- Tabela (opcjonalnie): wkład, część 7.
