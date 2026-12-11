# Przewodnik: chapters/implementacja.md

Rola: jak projekt jest zrobiony w repo: układ, budowa od zera według [`SETUP.md`](../../../SETUP.md), kroki ręczne z powodem, listingi, ewolucja E1–E5, wkład własny. Tekst autora w [`../chapters/implementacja.md`](../chapters/implementacja.md) zostaje w rozdziale; przy akapicie: zostaje / popraw / wytnij. Materiał: [06-implementacja.md](06-implementacja.md) tematy 1–4, 6; temat 5 (problemy) to dodatek, awarie są w `odtwarzanie.md`.
Budżet: około 1400 słów (50 + 230 + 240 + 130 + 300 + 170 + 180 + 100), listingi i tabela poza liczbą słów. Dziś 1676 słów: skracasz o ok. 450 i dopisujesz części 7–8. Stan kodu: `main` na [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c).
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

## Część 1: wejście do rozdziału (~50 słów)

### Akapit 1: wiersz 3, popraw (3 zdania, ~50 słów)
- Powiedz: powód IaC (odbudowa ręczna) → odtwarzalność, mniej wiedzy w głowie; pełny kod w publicznym repo na podanym commicie; odesłania do wstępu i `projekt.md`.
- Fakty: chmura (Oracle, Cloudflare, Hetzner, Tailscale) w tym samym roocie [`Terraform/`](../../../Terraform).
- Literatura: `morris-iac-3` (s. 2) — tylko odesłanie do definicji we wstępie.
- Nie pisz: „w stosunkowo niewielkim czasie” bez liczby (RTO: [odtwarzanie.md](odtwarzanie.md), część 4).

## Część 2: układ repozytorium (~230 słów; dziś 473 w wierszach 5–43)

### Akapit 1: wiersz 7, popraw i skróć (2 zdania, ~25 słów)
- Powiedz: podział repo według narzędzia i sposobu wdrożenia; bez „Best Practices” i „niezależnego bezpieczeństwa systemów”.

### Akapit 2: wiersze 9–14, Terraform i Ansible, popraw (4 zdania, ~60 słów)
- Powiedz: dwa rooty (infrastruktura / konfiguracja aplikacji przez API); stan w buckecie OCI; Ansible tylko dla hosta Proxmox; wdrożenie lokalnie albo z GitHub Actions.
- Fakty: providery w [`backend.tf`](../../../Terraform/backend.tf) i [`apps/versions.tf`](../../../Terraform/apps/versions.tf); bucket `tf-state` w [`oracle.tf`](../../../Terraform/oracle.tf); inwentarz Ansible z tagów Tailscale.
- Nie pisz: definicji playbooka (wiersz 14); że Ansible konfiguruje klaster.

### Akapit 3: wiersze 16–20, Kubernetes, popraw (4 zdania, ~60 słów)
- Powiedz: Kustomize z chartami Helm; `bootstrap/` = platforma, `apps/` = aplikacje; Argo CD pobiera z gita (pull), to nie CI/CD; Reloader tylko restartuje pody.
- Fakty: 15 komponentów `bootstrap/`, 13 kustomizacji z `helmCharts:` [wniosek]; `app-of-apps` z `prune`, `selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)).
- Literatura: `opengitops-v1` (zasada 3) — odesłanie do wstępu.
- Nie pisz: „system CI/CD ArgoCD oraz Reloader”; warstw (to [projekt.md](projekt.md)).

### Akapit 4: wiersze 22–25, skrypty i workflow, zostaje, skróć (2 zdania, ~30 słów)
- Powiedz: skrypty pomocnicze; workflow: plan i apply Terraformu, Ansible, lintery; sekrety CI z Bitwardena.
- Fakty: 13 skryptów w [`scripts/`](../../../scripts); 5 workflow w [`.github/workflows/`](../../../.github/workflows).

### Akapit 5: wiersze 27–38, pliki ważne, skróć do haseł (3 zdania, ~55 słów)
- Powiedz: mise, uv; jeden sekret lokalnie; pre-commit i lintery; Renovate; instrukcje dla agentów AI tylko z nazwy.
- Fakty: `.env` = tylko `BWS_ACCESS_TOKEN` ([`.env.example`](../../../.env.example); wiersz 33); `setup-env.sh` nie łączy z klastrem, robi to `setup-kubeconfig.sh` (wiersz 34); `.kube-linter.yaml` (wiersz 35).
- Nie pisz: opisu plik po pliku (wiersze 29–38); wierszy 40–42 „Pozostałe pliki (?) TODO” (wytnij).

## Część 3: konta zewnętrzne i wymagania wstępne (~240 słów; dziś 427 w wierszach 44–84)

### Akapit 1: wiersze 46–59, `SETUP.md` i konta, popraw i skróć (2 zdania, ~40 słów)
- Powiedz: runbook w repo jako źródło kolejności; usługi zewnętrzne jednym zdaniem (zamiast wiersza 50).
- Fakty: konta w `SETUP.md`, Prerequisites pkt 1, plus GitHub; rejestrator OVH [autor].
- Nie pisz: argumentu o prywatności (to wstęp).

### Akapit 2: wiersze 63–68, host Proxmox, popraw (3 zdania, ~60 słów)
- Powiedz: instalacja, pule ZFS, mapowania PCI i USB, token API; ręcznie, bo przed narzędziami nie ma do czego się połączyć.
- Fakty: playbook pul nie tworzy; PCI poza Terraformem, bo grupa IOMMU zależy od sprzętu ([`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)); mapowanie USB to `Zigbee`, nie `zigbee` (wiersz 68).
- Nie pisz: listy uprawnień Proxmoxa (odesłanie do `SETUP.md`).

### Akapit 3: wiersze 70–71, Tailscale na hoście i router, popraw (3 zdania, ~45 słów)
- Powiedz: `carbon` z `tag:proxmox` przed Terraformem (Terraform nie ma klucza dla hosta, Ansible szuka po tagu); router: IP statyczny, pula DHCP, przekierowanie 80/443.
- Fakty: klucze Terraformu tylko `cluster`, `files` ([`tailscale.tf`](../../../Terraform/tailscale.tf)); pula `192.168.1.180-253`, przekierowanie na `.11` ([`CLAUDE.md`](../../../CLAUDE.md)), wiersz 71 nieaktualny.
- Decyzja: zdanie „dlaczego ręcznie” przy tagu zależy od pytania 1.

### Akapit 4: wiersze 72–82, Bitwarden, sekrety, GitHub App, popraw (4 zdania, ~80 słów)
- Powiedz: dwa projekty, dwa konta maszynowe (Terraform, ESO); 17 sekretów ręcznych, brak albo pusty → plan staje z nazwą klucza; ręcznie, bo wartości z zewnętrznych kont; `tag:ci` w konsoli; GitHub App.
- Fakty: brakuje `discord-webhook-url`, `owner-email` ([`bitwarden.tf`](../../../Terraform/bitwarden.tf)); w `SETUP.md`: konto ESO tylko do odczytu (wiersz 82), OCI w `Administrators` (wiersz 78), dwa redirect URI Google (wiersz 81).
- Nie pisz: uprawnień każdego tokenu (wiersze 75–81, odesłanie do `SETUP.md`).

### Akapit 5: wiersz 83, Renovate, zostaje (1 zdanie, ~15 słów)
- Powiedz: automatyczne PR-y z aktualizacjami.

## Część 4: środowisko deweloperskie (~130 słów; dziś 199 w wierszach 85–94)

### Akapit 1: wiersze 87–89, system i mise, popraw (3 zdania, ~50 słów)
- Powiedz: system uniksopodobny; mise deklaruje narzędzia; poza mise i gitem trzy narzędzia systemowe.
- Fakty: `tailscale`, `openssl`, `gh` poza repo (`SETUP.md`); [`.mise.toml`](../../../.mise.toml).
- Literatura: [do uzupełnienia] (luka 6: `\cite{mise}` bez wpisu w `bibliography.bib`).
- Nie pisz: „jedynym wymaganiem” (wiersz 89); historii „wielu prób”.

### Akapit 2: wiersze 91–93, instalacja i sekrety, popraw (4 zdania, ~80 słów)
- Powiedz: `mise trust`, `mise install`, `mise run install`; `.env` z tokenem; `source scripts/setup-env.sh` → sekrety tylko w tej powłoce; `GITHUB_TOKEN` z `gh auth token`.
- Fakty: kolejność i wymóg admina repo dla `GITHUB_TOKEN` w `SETUP.md`; `setup-env.sh` w każdej nowej powłoce.
- Nie pisz: `mise trust & mise install` (wiersz 91, `&` = w tle).

## Część 5: krok A i co tworzy Terraform (~300 słów; dziś 525 w wierszach 95–132)

### Akapit 1: wiersz 97, krok A, przepisz (4 zdania, ~70 słów)
- Powiedz: `backend_override.tf` (lokalny backend) → `init` → `import tailscale_acl.main acl` → `apply`; po co import; stan lokalny, bo bucket tworzy dopiero ten `apply`.
- Fakty: heredoc i powód importu: `SETUP.md`, krok A.
- Nie pisz: `init -backend=false` (wiersz 97).
- Decyzja: PR #824 przed oddaniem → kopiowanie `backend_override.tf.example` (pytanie 2).

### Akapit 2: wiersze 99–101, plan i apply, wytnij do minimum (2 zdania, ~25 słów)
- Powiedz: `plan` jako podgląd i kontrola dryfu (odesłanie); jeden `apply` tworzy całość; bez `CREATE, DESTROY…` i `-out=PLIK`.

### Akapit 3: wiersz 105, sekrety generowane, popraw (2 zdania, ~30 słów)
- Powiedz: projekt `interstellar-generated` pisze tylko Terraform; klucze *arr losuje Terraform; model dostępu: odesłanie do `projekt.md`.
- Fakty: `random_bytes` w [`secrets.tf`](../../../Terraform/secrets.tf); w klastrze nic nie pisze do Bitwardena (`SETUP.md`).
- Nie pisz: że klucze generują też serwisy (wiersz 105).

### Akapit 4: wiersze 106–109, Tailscale, popraw (2 zdania, ~35 słów)
- Powiedz: ACL z pliku w repo; klucze dla węzłów i jednego poda, bez wygasania; DNS tailnetu.
- Fakty: ACL z [`policy.hujson`](../../../Tailscale/policy.hujson); `tailscale_device_key.infra` w `tailscale.tf`.
- Nie pisz: „ten krok nie definiuje reguł” (wiersz 106); punktu b) z wiersza 108 [nieznane].

### Akapit 5: wiersze 110–117, Oracle, Hetzner, GitHub, popraw (3 zdania, ~45 słów)
- Powiedz: Oracle: sieć, VM `compute`, bucket stanu, e-mail, budżet z alertem; Storage Box na kopie; zmienne CI.
- Fakty: budżet `free-tier-guard` tylko alarmuje (wiersz 115, `oracle.tf`); wiersz 111 to historia innej VM (wytnij).
- Nie pisz: rozmiarów VM i kosztów (to [koszty.md](koszty.md), część 3).

### Akapit 6: wiersze 118–128, Talos i Proxmox, popraw (4 zdania, ~75 słów)
- Powiedz: dwa schematy obrazu (bazowy, GPU); 3 VM; IP z VMID; VIP; kubeconfig i talosconfig; aktualizacja węzłów po kolei z bramką Longhorna.
- Fakty: rozszerzenia i VIP w [`variables.tf`](../../../Terraform/variables.tf); łańcuch `talos_1` → `talos_3` ([`talos.tf`](../../../Terraform/talos.tf)) serializuje tylko aktualizacje, nie zmianę konfiguracji ([`CLAUDE.md`](../../../CLAUDE.md)).
- Nie pisz: „zapobiega przerwom” bez zastrzeżenia (wiersz 128).
- Listing 2 tutaj.

### Akapit 7: wiersze 130–132, obiekty w klastrze, popraw (1–2 zdania, ~20 słów)
- Powiedz: Terraform wkłada do klastra tylko token ESO; resztę Secretów tworzy ESO.
- Fakty: [`kubernetes.tf`](../../../Terraform/kubernetes.tf).
- Nie pisz: wiersza 131.

## Część 6: kroki B–H (~170 słów; dziś pusty nagłówek w wierszu 134)

### Akapit 1: krok B, Ansible (3 zdania, ~50 słów)
- Powiedz: `setup-proxmox.yaml` po kroku A; hasła: NFS, energia, alerty dysków na Discord, ZFS, drukarka; po A, bo wymaga VM.
- Fakty: kolejność A → B w `SETUP.md`; [`setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml) (658 linii).
- Nie pisz: wszystkich zadań; override `nfs-server` (nie ma go w playbooku).

### Akapit 2: krok C, przeniesienie stanu (2 zdania, ~30 słów)
- Powiedz: `rm backend_override.tf` → `backend.auto.hcl` → `init -migrate-state`; dopiero teraz, bo bucket i `oci-namespace` powstały w kroku A.
- Fakty: `SETUP.md`, krok C.

### Akapit 3: kroki D–E, kubeconfig, Cilium, bootstrap (3 zdania, ~50 słów)
- Powiedz: kubeconfig + certyfikaty SDK Bitwardena; faza 0: Cilium ręcznie ze stemplem Argo CD, bo bez CNI węzły są `NotReady`; fazy 1–4 przez `apply-kubernetes.sh`.
- Fakty: `cni.name = "none"` (`talos.tf`); `tracking-id` przez `yq` (`SETUP.md`).
- Nie pisz: komponentów faz 1–4.

### Akapit 4: kroki F–H, aplikacje i Argo CD (2–3 zdania, ~40 słów)
- Powiedz: F aplikacje → G `Terraform/apps` przez port-forward → H Argo CD; dalej tylko git; fazy ręczne jako świadome odstępstwo od GitOps.
- Fakty: Argo CD tylko przez OIDC, sekret klienta z kroku G ([`argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml)); to powód kolejności [wniosek].
- Nie pisz: walidacji, RTO, liczby kroków ręcznych (to [odtwarzanie.md](odtwarzanie.md), część 4).

## Część 7: ewolucja E1–E5 (~180 słów + tabela; dziś brak)

Jedyne miejsce na historię repo (wstęp kończy się przed nim). Okres: słabość poprzednika → zmiana → commit. Daty: [os-czasu.md](../knowledge-base/os-czasu.md), „Okresy”; commity: [06-implementacja.md](06-implementacja.md), temat 4 pkt 1–5.

### Akapit 1: od skryptów do CI, E1–E2 (3 zdania, ~55 słów)
- Powiedz: E1 konfiguracja pierwszy raz w gicie (skrypty, compose), wdrażanie ręczne, VPS jako wejście zza CGNAT; E2 CI → Tailscale SSH → `docker compose up`, Renovate; zostaje dryf (fakt we wstępie) i brak kopii.
- Fakty: „to bypass CGNAT” w README ([`511a120`](https://github.com/ThePhaseless/Interstellar/commit/511a120)); CI ([`9de8f42`](https://github.com/ThePhaseless/Interstellar/commit/9de8f42)).

### Akapit 2: IaC i pierwszy Kubernetes, E3 (2 zdania, ~40 słów)
- Powiedz: Terraform i Ansible dla hosta i VPS; k3s w LXC, `kubectl apply` z CI; zostaje: uprzywilejowany LXC, brak prune i wykrywania dryfu, puste sekrety w repo.
- Fakty: [`6930efc`](https://github.com/ThePhaseless/Interstellar/commit/6930efc), [`06ecf16`](https://github.com/ThePhaseless/Interstellar/commit/06ecf16); słabości [wniosek] ([historia/03](../knowledge-base/historia/03-iac-i-pierwszy-kubernetes.md) §6).

### Akapit 3: przebudowa i wystawienie, E4–E5 (3 zdania, ~55 słów)
- Powiedz: E4 Talos w 3 VM, Argo CD (pull), Longhorn, Bitwarden + ESO, stan w OCI, auto-apply na `main`; E5 koniec VPS, wejście na domowym IP, egzekwowane NetworkPolicy, Cilium w trzech krokach.
- Fakty: [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666) → [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719) → [`327eff3`](https://github.com/ThePhaseless/Interstellar/commit/327eff3); koniec VPS [`7158f21`](https://github.com/ThePhaseless/Interstellar/commit/7158f21); Cilium od [`1b214f1`](https://github.com/ThePhaseless/Interstellar/commit/1b214f1).
- Nie pisz: motywów przejść jako faktów ([technologie.md](technologie.md), pytanie 3).

### Akapit 4: co z tego zostało (2 zdania, ~30 słów)
- Powiedz: każdy okres usuwał słabość poprzedniego; to, co nadal ręczne, wraca jako kroki ręczne w części 6 i w teście odbudowy.
- Nie pisz: historii commit po commicie.

## Część 8: wkład własny, cudze narzędzia, agenci AI (~100 słów; dziś brak)

### Akapit 1: co napisane samodzielnie (3 zdania, ~55 słów)
- Powiedz: granica: kod własny / konfiguracja / cudze narzędzia; przykłady z liczbą linii.
- Fakty: moduł `talos-node` (53 l.); wtyczka [`authentik-challenge`](../../../Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go) (107 l. + test 99 l.); [`scripts/`](../../../scripts) (13 plików, 1334 l.); playbook (658 l.).
- Nie pisz: „wszystko zrobiłem sam”; providera `ThePhaseless/jellyfin` i presetu Renovate jako własnych bez potwierdzenia [wniosek].

### Akapit 2: co cudze i udział agentów AI (2–3 zdania, ~45 słów)
- Powiedz: platforma i aplikacje gotowe; wkład = wybór, połączenie, konfiguracja, automatyzacja odbudowy; agenci AI w części commitów, jawnie.
- Fakty: lista cudzych narzędzi ([06-implementacja.md](06-implementacja.md), temat 6 pkt 3); na 2266 commitach `main`: 27 z `Co-Authored-By: Claude` (2026-08-13 → 2026-10-27), 67 z `Claude-Session`, 3 z `Co-authored-by: Copilot`; pliki obu listingów bez takich trailerów (`git log --grep`, 2026-12-11); brak trailera nie dowodzi braku udziału [wniosek].
- Nie pisz: GSI przy pisaniu pracy (to [wstep.md](wstep.md), część 1, akapit 4).
- Decyzja: oznaczenie kodu powstałego z GSI (pytanie 3).

## Część 9: poprawki formalne (0 słów)

- Literówki: l.3 „projekt był […] tworzone”, „jesteśmy odtworzyć”, „- Dzięki”, „Infrastructure as a Code”; l.7 „przezemnie”, „w.w.”; l.11 „infrastrucktury”; l.12 „Aplikacji”; l.13 „oracle”; l.16 „AgroCD”; l.18, 20 „klustrze”; l.19 „boostrap”; l.25 „Github”; l.31, 74 „projektcie”; l.33 „zawierajacy”; l.34 „Głowny”, „clustrem”; l.35 „kube-lister”; l.38 „precommit”, „wymagać”; l.42 „idk”; l.59 „Hetzer”; l.70 „maszyne”; l.81, 91 „permisja”; l.87, 89 „Linux'a”, „git'em”; l.91 „zdeklarowane”; l.111 „maszyna […] który”; l.116 „wpasowywująca”; l.126 podwójna spacja.
- Nagłówki czwartego poziomu w wierszach 103 i 134 (`####`) → trzeci poziom albo akapit ([README.md](README.md), §5).
- Cały tekst: jedna forma osoby ([README.md](README.md), §5).

## Pytania do autora

1. Jak `carbon` dostaje `tag:proxmox` przed pierwszym `apply`, skoro `tagOwners` daje go tylko `tag:ci`?
2. Czy PR #824 (`backend_override.tf.example`) wejdzie przed oddaniem?
3. Do promotora: czy kod, przy którym pomagali agenci AI, oznaczasz w pracy, a jeśli tak, to jak ([PO9] §7)?

## Rysunki i tabele

Listingi poza liczbą słów; podpis: plik, commit, zakres linii.

- Listing 1 (część 3, akapit 4): [`Terraform/bitwarden.tf`](../../../Terraform/bitwarden.tf) l. 36–51 na [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c): `precondition` / `postcondition` dla sekretów ręcznych; plan staje z nazwą klucza.
- Listing 2 (część 5, akapit 6): [`Terraform/modules/talos-node/main.tf`](../../../Terraform/modules/talos-node/main.tf) l. 35–53 na [`50b712c`](https://github.com/ThePhaseless/Interstellar/commit/50b712c): `drain_on_upgrade` i bramka `before_update`, nie przy tworzeniu.
- Tabela (część 7): okres → słabość poprzedniego stanu → zmiana → commit, wiersze E1–E5; dane z [06-implementacja.md](06-implementacja.md), temat 4 pkt 1–5.
- Zapasowy listing: polecenie fazy 0 w [`SETUP.md`](../../../SETUP.md) (5 linii).
