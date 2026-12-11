# Przewodnik: chapters/projekt.md

Rola: architektura stanu obecnego (`main`), tylko „co i jak połączone”; „dlaczego” w `technologie.md`, „jak zbudowane” w `implementacja.md`. Jedyny opis F2, F3, N2 i podziału dom / chmura (miara N1 w `odtwarzanie.md`); F4, F5, N3 tylko jako mechanizm (test odbudowy z RTO w `odtwarzanie.md`).
Budżet: około 1000 słów (55–60 zdań) + 2 rysunki według [minimum.md](minimum.md): 250 + 250 + 250 + 250.
Zastępuje [05-projekt.md](05-projekt.md) tematy 2–7; reszta tamtego pliku to dodatki.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [wniosek] rozumowanie bazy wiedzy, nie Twój motyw; [nieznane] repo nie mówi; [pytanie do autora] odpowiadasz Ty albo zdanie wypada. Ścieżki plików tylko dla Ciebie, nie w tekście.

## Część 1: warstwy od sprzętu do aplikacji (~250 słów + rysunek 1)

### Akapit 1: układ warstw (3 zdania, ~55 słów)
- Powiedz: host → pamięć hosta → VM z Talosem → Kubernetes + platforma → aplikacje; co każda daje następnej; rysunek 1.
- Fakty: szkic w [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.1.
- Nie pisz: historii dojścia do układu.

### Akapit 2: host, pule ZFS, NFS (4 zdania, ~70 słów)
- Powiedz: jeden host `carbon` (Proxmox); pule: HDD dane masowe, lustro NVMe system i dyski VM, NVMe pobieranie; host serwuje NFS, statyczne PV.
- Fakty: `Storage` RAIDZ1 5 HDD, `rpool` 2 × NVMe, `SSDStage` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §A.1); PV ([`media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)); `/srv/downloads` = mergerfs NVMe + HDD ([komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.4).
- Nie pisz: parametrów ZFS, oszczędzania prądu.
- Decyzja: sprzęt: README (i5-12600K, 32 GB) czy commity (Ryzen 9 3950X, 64 GB, Arc B580); tu czy w `implementacja.md` [pytanie do autora].

### Akapit 3: VM, Talos, sieć klastra (4 zdania, ~70 słów)
- Powiedz: 3 VM, każda control plane + worker; VIP API; GPU i drukarka przypięte; bez CNI i kube-proxy → sieć daje Cilium; etcd i Longhorn na `rpool`.
- Fakty: `talos-1..3`, GPU na 1, drukarka na 2, VIP ([`variables.tf`](../../../Terraform/variables.tf)); `cni.name = "none"` ([`talos.tf`](../../../Terraform/talos.tf)); `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)); kworum przeżywa utratę VM, nie hosta [wniosek].
- Nie pisz: wersji, vCPU.
- Decyzja: motyw trzech control plane na jednym hoście [pytanie do autora].

### Akapit 4: platforma i aplikacje (3 zdania, ~55 słów)
- Powiedz: komponenty według tego, co dają (sieć, dane, sekrety, wejście, administracja, urządzenia, obserwowalność); przestrzenie nazw aplikacji.
- Fakty: [`bootstrap/kustomization.yaml`](../../../Kubernetes/bootstrap/kustomization.yaml); [`namespaces.yaml`](../../../Kubernetes/apps/namespaces.yaml); klasa `longhorn` 3 repliki [wniosek], reszta po 2 ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.1); role: [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §2.
- Nie pisz: opisu narzędzi (`technologie.md`).
- Decyzja: zakres aplikacji (*arr, Pelican, c-oop) [pytanie do autora].

## Część 2: przepływ zmiany git → CI / Argo CD → klaster (~250 słów + rysunek 2)

### Akapit 1: jedno źródło, dwa modele (3 zdania, ~55 słów)
- Powiedz: publiczne repo, `main`; pull dla Kubernetesa, push (CI) dla Terraformu i Ansible; rysunek 2.
- Fakty: `targetRevision: main` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); repo publiczne (`gh repo view`, 2026-12-11); pull / push ([technologie/02](../knowledge-base/technologie/02-iac-gitops-ci.md) §11).
- Literatura: `opengitops-v1` (zasada 3) — GitOps, model pull; odesłanie do `wstep.md`.
- Nie pisz: definicji GitOps i IaC.

### Akapit 2: pull, Argo CD (4 zdania, ~70 słów)
- Powiedz: jedna `app-of-apps`; usuwanie spoza gita, cofanie ręcznych zmian (F4), ponowienia; wyjątki: sieć, dane gier.
- Fakty: `prune`, `selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); `Prune=false` na Cilium ([`cilium/kustomization.yaml`](../../../Kubernetes/bootstrap/cilium/kustomization.yaml)) i `pelican-servers`; usunięcie Ciliuma = brak sieci ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas).
- Nie pisz: fazy 0 (`implementacja.md`).

### Akapit 3: push, Terraform i Ansible (4 zdania, ~75 słów)
- Powiedz: plan w PR, apply na `main` tylko przy zmianach; lokalny plan przed pushem, CI potwierdza; osobno konfiguracja aplikacji przez API; Ansible przez tailnet; dryf widać tylko przy planie.
- Fakty: apply przy `has_changes` ([`terraform.yaml`](../../../.github/workflows/terraform.yaml)); [`terraform-apps.yaml`](../../../.github/workflows/terraform-apps.yaml); [`ansible.yaml`](../../../.github/workflows/ansible.yaml); reguła lokalnego planu ([`CLAUDE.md`](../../../CLAUDE.md), Workflow).
- Nie pisz: kroków CI (`implementacja.md`); wyników planu (`odtwarzanie.md`).

### Akapit 4: aktualizacje i słabe miejsce (3 zdania, ~50 słów)
- Powiedz: Renovate; non-major scalane same, Cilium minor/major, Kubernetes, bouncer czekają; nieudany CI na `main` bez ponowienia.
- Fakty: [`renovate.json5`](../../../renovate.json5); reguły ([technologie/02](../knowledge-base/technologie/02-iac-gitops-ci.md) §8); blokada stanu OCI ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas).
- Nie pisz: konkretnej aktualizacji z datą.

## Część 3: sieć i dostęp (~250 słów)

### Akapit 1: z internetu do Traefika (4 zdania, ~70 słów)
- Powiedz: DNS → dynamiczne domowe IP; router 80/443 → adres Traefika ogłaszany przez Cilium; TLS kończy się na Traefiku; LAN tą samą drogą.
- Fakty: `proxied = false` ([`cloudflare.tf`](../../../Terraform/cloudflare.tf)), bo proxy podmieniłoby IP klienta ([`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e)); `192.168.1.11` ([`traefik/kustomization.yaml`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml)); przekierowania routera tylko w opisie; hairpin NAT ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas).
- Nie pisz: ruchu gier (dodatek); HTTP/3.

### Akapit 2: filtr i tożsamość, F2 (5 zdań, ~90 słów)
- Powiedz: każda trasa: CrowdSec + limit; logowanie: forward-auth Authentika, tylko Google, grupy; bez polityki = zamknięte; wyjątki Jellyfin, Immich, c-oop; LAN i pody omijają bouncer.
- Fakty: łańcuchy ([`middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml)); `clientTrustedIPs` ([`crowdsec-middleware.yaml`](../../../Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml)); Google, grupy ([`authentik.tf`](../../../Terraform/apps/authentik.tf)); odmowa bez polityki ([`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)).
- Literatura: `nist-sp800-207` (§2, s. 4; §2.1, s. 6; ograniczenie do usług nie-publicznych: §2.1, s. 7) — zero trust.
- Nie pisz: tabeli tras (dodatek).
- Decyzja: rejestracja dowolnym kontem Google zamierzona czy luka [pytanie do autora].

### Akapit 3: administracja i ruch w klastrze, F3 (5 zdań, ~90 słów)
- Powiedz: administracja tylko przez tailnet; reguły jako kod: właściciel, CI, goście; `kubectl` przez operatora; panele za Authentikiem; default-deny w przestrzeniach aplikacji.
- Fakty: [`policy.hujson`](../../../Tailscale/policy.hujson); proxy API ([`tailscale-operator/kustomization.yaml`](../../../Kubernetes/bootstrap/tailscale-operator/kustomization.yaml)); [`networkpolicies/`](../../../Kubernetes/apps/networkpolicies/kustomization.yaml), powód: płaska sieć podów, *arr bez uwierzytelniania ([`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281)).
- Nie pisz: macierzy NetworkPolicy; skanu portów.
- Decyzja: motyw „tożsamość zamiast IP”; jeśli jest w `technologie.md`, tu odesłanie.

## Część 4: dane, kopie i sekrety (~250 słów)

### Akapit 1: gdzie leżą dane, N1 (5 zdań, ~85 słów)
- Powiedz: dane masowe na ZFS przez NFS; stan aplikacji na Longhornie w `rpool`; repliki ≠ ochrona hosta; usługi poza domem jednym zdaniem; inwentarz w `odtwarzanie.md`.
- Fakty: repliki nie chronią przed utratą hosta [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.1); lista usług i zasada podziału [wniosek] ([technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2); tabela kategorii ([05-projekt.md](05-projekt.md) temat 5).
- Nie pisz: replik jako kopii; oceny prywatności (`odtwarzanie.md`).

### Akapit 2: co jest kopiowane, F5 (5 zdań, ~90 słów)
- Powiedz: co noc Borg (deduplikacja, kompresja, szyfrowanie u klienta) do Hetznera w Niemczech; Postgres jako zrzut; retencja; migawki nieusuwalne kluczem klienta; bez kopii: media, pobierane; 3-2-1.
- Fakty: 9 CronJobów, `pg_dump` ([`borgbackup/cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml)); retencja 7/4/6 ([`borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)); migawki ([`hetzner.tf`](../../../Terraform/hetzner.tf), [`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81)); brak kopii mediów: 1 TB wobec ok. 10,77 TiB [wniosek]; „raczej 2-2-1” [wniosek] ([technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7).
- Literatura: `krogh-dpbestflow` — reguła 3-2-1; odesłanie do `wstep.md`.
- Nie pisz: RTO (`odtwarzanie.md`); RPO i odtwarzania z kopii (ograniczenie w `podsumowanie.md`).
- Decyzja: celowo bez kopii: media, światy gier, Pagewire, clips-sftp? [pytanie do autora]

### Akapit 3: sekrety, N2 (4 zdania, ~75 słów)
- Powiedz: Bitwarden poza repo, projekty ręczny i generowany; odbiorcy: ESO, CI, stacja; token klastra tylko do odczytu; repo bez wartości, hook na klucze.
- Fakty: [`bitwarden.tf`](../../../Terraform/bitwarden.tf); [`bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml); konta maszynowe ([`SETUP.md`](../../../SETUP.md)); `detect-private-key` ([`.pre-commit-config.yaml`](../../../.pre-commit-config.yaml)).
- Nie pisz: listy sekretów (`implementacja.md`); motywu wyboru (`technologie.md`).
- Decyzja: gdzie leżą `BWS_ACCESS_TOKEN` i hasło Borga, czy klucz Borga wyeksportowany; wspomnieć czy pominąć [pytanie do autora].

## Rysunki

Rysunek 1, warstwy (szkic: [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.1): od dołu `carbon`, pule ZFS, NFS + mergerfs, trzy VM (GPU, USB), platforma, przestrzenie aplikacji; strzałki `rpool` → dyski VM, pule → NFS → PV, Cilium → wszystko. Bez sprzętu i wersji.

Rysunek 2, przepływ zmiany (kroki: [komponenty-platforma.md](../knowledge-base/komponenty-platforma.md) §1.3): autor + Renovate → PR → `main`; Argo CD → klaster (pull, ciągle); CI → Terraform, Terraform-apps, Ansible → cele (push, przy uruchomieniu); Bitwarden → CI i ESO.

Tabele: brak w minimum.
