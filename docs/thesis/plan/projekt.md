# Przewodnik: chapters/projekt.md

Rola: architektura stanu obecnego (`main`), tylko „co i jak połączone”; „dlaczego” w `technologie.md`, „jak zbudowane” w `implementacja.md`. Jedyny opis F2, F3, N2 i podziału dom / chmura (miara N1 w `weryfikacja.md`); F4, F5, N3 tylko jako mechanizm. Materiał: [05-projekt.md](zrodla/05-projekt.md) tematy 2–7; reszta to dodatki.
Budżet: około 1000 słów (250 + 250 + 250 + 250), 55–60 zdań, plus 2 rysunki. Ścieżki plików tylko dla ciebie, nie w tekście.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

## Część 1: warstwy od sprzętu do aplikacji (~250 słów + rysunek 1)

### Akapit 1: układ warstw (3 zdania, ~55 słów)
- Powiedz: host → pamięć hosta → VM z Talosem → Kubernetes + platforma → aplikacje; co każda daje następnej; rysunek 1.
- Fakty: szkic w [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.1.
- Nie pisz: historii dojścia do układu (to [implementacja.md](implementacja.md), część 7).

### Akapit 2: host, pule ZFS, NFS (4 zdania, ~70 słów)
- Powiedz: jeden host `carbon` z Proxmoxem, sprzęt jednym zdaniem; pule: HDD na dane masowe, lustro NVMe na system i dyski VM, NVMe na pobieranie; host serwuje NFS, statyczne PV.
- Fakty: `Storage` RAIDZ1 5 HDD, `rpool` 2 × NVMe, `SSDStage` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), A.1); PV ([`media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)); `/srv/downloads` = mergerfs NVMe + HDD ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.4).
- Nie pisz: parametrów ZFS, oszczędzania prądu.
- Decyzja: który sprzęt jest prawdziwy (pytanie 1); opis sprzętu tylko tutaj.

### Akapit 3: VM, Talos, sieć klastra (4 zdania, ~70 słów)
- Powiedz: 3 VM, każda control plane + worker; VIP API; GPU i drukarka przypięte do węzłów; bez CNI i kube-proxy, sieć daje Cilium; etcd i Longhorn na `rpool`.
- Fakty: `talos-1..3`, GPU na 1, drukarka na 2, VIP ([`variables.tf`](../../../Terraform/variables.tf)); `cni.name = "none"` ([`talos.tf`](../../../Terraform/talos.tf)); `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)); kworum przeżywa utratę VM, nie hosta [wniosek].
- Nie pisz: wersji, vCPU.
- Decyzja: motyw trzech control plane na jednym hoście (pytanie 2).

### Akapit 4: platforma i aplikacje (3 zdania, ~55 słów)
- Powiedz: komponenty według tego, co dają (sieć, dane, sekrety, wejście, administracja, urządzenia, obserwowalność); przestrzenie nazw aplikacji.
- Fakty: [`bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml); [`namespaces.yaml`](../../../Kubernetes/apps/namespaces.yaml); role: [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.
- Nie pisz: opisu narzędzi (to [technologie.md](technologie.md)); aplikacji spoza zakresu ([wstep.md](wstep.md), pytanie 5).

## Część 2: przepływ zmiany git → CI / Argo CD → klaster (~250 słów + rysunek 2)

### Akapit 1: jedno źródło, dwa modele (3 zdania, ~55 słów)
- Powiedz: publiczne repo, gałąź `main`; pull dla Kubernetesa, push (CI) dla Terraformu i Ansible; rysunek 2.
- Fakty: `targetRevision: main` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); repo publiczne (`gh repo view`, 2026-12-11); pull i push ([technologie/02](../knowledge-base/technologie/02-iac-gitops-ci.md) §11).
- Literatura: `opengitops-v1` (zasada 3) — model pull, odesłanie do wstępu.
- Nie pisz: definicji GitOps i IaC.

### Akapit 2: pull, Argo CD (4 zdania, ~70 słów)
- Powiedz: jedna `app-of-apps`; usuwanie zasobów spoza gita i cofanie ręcznych zmian (F4); wyjątki: sieć, dane gier.
- Fakty: `prune`, `selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); `Prune=false` na Cilium ([`cilium/kustomization.yaml`](../../../Kubernetes/bootstrap/cilium/kustomization.yaml)) i `pelican-servers`; usunięcie Ciliuma = brak sieci ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas).
- Nie pisz: fazy 0 bootstrapu (to [implementacja.md](implementacja.md), część 6).

### Akapit 3: push, Terraform i Ansible (4 zdania, ~75 słów)
- Powiedz: plan w PR, apply na `main` tylko przy zmianach; lokalny plan przed pushem, CI potwierdza; osobny root konfiguracji aplikacji przez API; Ansible przez tailnet; dryf widać tylko przy planie.
- Fakty: apply przy `has_changes` ([`terraform.yaml`](../../../.github/workflows/terraform.yaml)); [`terraform-apps.yaml`](../../../.github/workflows/terraform-apps.yaml); [`ansible.yaml`](../../../.github/workflows/ansible.yaml); reguła lokalnego planu ([`CLAUDE.md`](../../../CLAUDE.md), Workflow).
- Nie pisz: kroków CI; wyników planu (to [weryfikacja.md](weryfikacja.md), część 3).

### Akapit 4: aktualizacje i słabe miejsce (3 zdania, ~50 słów)
- Powiedz: Renovate; drobne aktualizacje scalane same, Cilium, Kubernetes i bouncer czekają na człowieka; nieudany CI na `main` nikt nie ponawia.
- Fakty: [`renovate.json5`](../../../renovate.json5); reguły ([technologie/02](../knowledge-base/technologie/02-iac-gitops-ci.md) §8); blokada stanu OCI ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas).
- Nie pisz: konkretnej aktualizacji z datą.

## Część 3: sieć i dostęp (~250 słów)

### Akapit 1: z internetu do Traefika (4 zdania, ~70 słów)
- Powiedz: DNS → dynamiczne domowe IP; router 80/443 → adres Traefika ogłaszany przez Cilium; TLS kończy się na Traefiku; LAN tą samą drogą.
- Fakty: `proxied = false` ([`cloudflare.tf`](../../../Terraform/cloudflare.tf)), bo proxy podmieniłoby IP klienta ([`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e)); `192.168.1.11` ([`traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml)); hairpin NAT, przekierowania routera tylko w opisie ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas).
- Nie pisz: ruchu gier (dodatek); HTTP/3.

### Akapit 2: filtr i tożsamość, F2 (5 zdań, ~90 słów)
- Powiedz: każda trasa: CrowdSec + limit; logowanie: forward-auth Authentika, tylko Google, grupy; bez polityki = zamknięte; wyjątki Jellyfin, Immich, c-oop; LAN i pody omijają bouncer.
- Fakty: łańcuchy ([`middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml)); `clientTrustedIPs` ([`crowdsec-middleware.yaml`](../../../Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml)); Google, grupy ([`authentik.tf`](../../../Terraform/apps/authentik.tf)); odmowa bez polityki ([`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)).
- Literatura: `nist-sp800-207` (§2.1, s. 7: ograniczenie do usług niepublicznych) — odesłanie do definicji w `technologie.md`.
- Nie pisz: tabeli tras (dodatek).
- Decyzja: rejestracja dowolnym kontem Google (pytanie 3).

### Akapit 3: administracja i ruch w klastrze, F3 (5 zdań, ~90 słów)
- Powiedz: administracja tylko przez tailnet; reguły jako kod: właściciel, CI, goście; `kubectl` przez operatora Tailscale; panele za Authentikiem; domyślna odmowa w przestrzeniach aplikacji.
- Fakty: [`policy.hujson`](../../../Tailscale/policy.hujson); proxy API ([`tailscale-operator/kustomization.yaml`](../../../Kubernetes/bootstrap/tailscale-operator/kustomization.yaml)); [`networkpolicies/`](../../../Kubernetes/apps/networkpolicies/kustomization.yaml), powód: płaska sieć podów, *arr bez uwierzytelniania ([`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281)).
- Nie pisz: macierzy NetworkPolicy; skanu portów (dodatek); motywu „tożsamość zamiast IP” (to [technologie.md](technologie.md), część 3, akapit 9).

## Część 4: dane, kopie i sekrety (~250 słów)

### Akapit 1: gdzie leżą dane, podział dom / chmura, N1 (5 zdań, ~85 słów)
- Powiedz: dane masowe na ZFS przez NFS; stan aplikacji na Longhornie w `rpool`; repliki ≠ ochrona hosta; co zostaje w chmurze i dlaczego, jednym zdaniem; pary usługa ↔ odpowiednik w `koszty.md`; inwentarz w `weryfikacja.md`.
- Fakty: repliki nie chronią przed utratą hosta [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.1); usługi poza domem i zasada podziału [wniosek] ([technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2); tabela kategorii ([05-projekt.md](zrodla/05-projekt.md), temat 5).
- Nie pisz: replik jako kopii; oceny prywatności (to [weryfikacja.md](weryfikacja.md), część 2).

### Akapit 2: co jest kopiowane, F5 (5 zdań, ~90 słów)
- Powiedz: co noc Borg (deduplikacja, kompresja, szyfrowanie u klienta) do Hetznera w Niemczech; Postgres jako zrzut; retencja; migawki skrzynki poza zasięgiem klucza klienta; bez kopii: media, pobierane; ocena 3-2-1.
- Fakty: 9 CronJobów, `pg_dump` ([`cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml)); retencja 7/4/6 ([`borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)); migawki ([`hetzner.tf`](../../../Terraform/hetzner.tf), [`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81)); „raczej 2-2-1”, media 1 TB wobec ok. 10,77 TiB [wniosek] ([technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7).
- Literatura: `krogh-dpbestflow` — odesłanie do wstępu.
- Nie pisz: czasu odbudowy (poza pracą, [README.md](README.md), §0); RPO i odtwarzania z kopii jako wyniku.
- Decyzja: które dane celowo bez kopii (pytanie 4).

### Akapit 3: sekrety, N2 (4 zdania, ~75 słów)
- Powiedz: Bitwarden poza repo, projekty ręczny i generowany; odbiorcy: ESO, CI, stacja robocza; token klastra tylko do odczytu; repo bez wartości, hook na klucze prywatne.
- Fakty: [`bitwarden.tf`](../../../Terraform/bitwarden.tf); [`bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml); konta maszynowe ([`SETUP.md`](../../../SETUP.md)); `detect-private-key` ([`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml)).
- Nie pisz: listy sekretów (to [implementacja.md](implementacja.md), część 3); motywu wyboru (to [technologie.md](technologie.md)).
- Decyzja: miejsce `BWS_ACCESS_TOKEN` i hasła Borga (pytanie 5).

## Pytania do autora

1. Jaki sprzęt ma dziś `carbon`: ten z README (i5-12600K, 32 GB) czy ten z commitów (Ryzen 9 3950X, 64 GB, Arc B580)?
2. Dlaczego trzy węzły control plane na jednym hoście?
3. Czy rejestracja dowolnym kontem Google jest zamierzona, czy to luka?
4. Które dane są celowo bez kopii poza domem: media, światy gier, Pagewire, clips-sftp?
5. Gdzie leżą `BWS_ACCESS_TOKEN` i hasło Borga, czy klucz Borga jest wyeksportowany, i czy wspominasz o tym w pracy?

## Rysunki i tabele

- Rysunek 1, warstwy (szkic: [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.1): od dołu `carbon`, pule ZFS, NFS + mergerfs, trzy VM (GPU, USB), platforma, przestrzenie aplikacji; strzałki `rpool` → dyski VM, pule → NFS → PV. Bez sprzętu i wersji.
- Rysunek 2, przepływ zmiany (kroki: [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.3): autor + Renovate → PR → `main`; Argo CD → klaster (pull, ciągle); CI → Terraform, Terraform-apps, Ansible (push); Bitwarden → CI i ESO.
