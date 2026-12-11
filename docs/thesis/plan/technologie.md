# Przewodnik: chapters/technologie.md

Rola: wymagania z cech celu (cel w `wstep.md`), założenia, wybór technologii z jedną alternatywą i powodem, tabela wymaganie → sprawdzenie w `odtwarzanie.md` (N5 w `koszty.md`). Tylko „dlaczego to, a nie tamto”.
Budżet: około 1400 słów (75–80 zdań) według [minimum.md](minimum.md): 250 + 100 + 900 + 150.
Zastępuje w minimum: [04-zalozenia-wymagania-technologie.md](04-zalozenia-wymagania-technologie.md) (tematy 2–4, 6–7, 9); macierz kryteriów, licencje, wybór aplikacji i drobne komponenty zostają tam jako dodatki.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [wniosek] rozumowanie bazy wiedzy, nie Twój motyw; [nieznane] repo nie mówi; [pytanie do autora] wpisujesz Ty albo zdanie wypada.

## Część 1: wymagania (~250 słów)

### Akapit 1: skąd wymagania (2 zdania, ~35 słów)
- Powiedz: wymagania ← cechy z celu (prywatność → odtwarzalność → dostępność i trwałość danych; bezpieczeństwo dostępu z podejścia) + kryterium kosztu.
- Fakty: repo bez dokumentu wymagań; jedyny cel przed budową: plan migracji „immutable, API-driven”, „GitOps with ArgoCD” ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)).
- Nie pisz: definicji cech ani celu (odesłanie do `wstep.md`).
- Decyzja: czy przyznajesz, że wymagania odtworzono po budowie [pytanie do autora].

### Akapit 2: wymagania funkcjonalne (1 + 5 zdań, ~105 słów)
- Powiedz: F1 zamienniki usług chmurowych w domu pod jedną domeną; F2 usługi z internetu tylko po zalogowaniu, wyjątki jawne; F3 administracja tylko przez sieć prywatną; F4 stan w repo, dryf wykrywany i cofany; F5 codzienna kopia danych poza domem.
- Fakty: F2 każda trasa za Authentikiem od 2026-08-21 ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)); F3 porty administracyjne tylko w ACL ([`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)); F4 `prune`/`selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); F5 CronJob `0 3 * * *` ([`cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml)).
- Nie pisz: jak zrealizowano (`projekt.md`); nazw narzędzi w wymaganiu.
- Decyzja: usługi w F1 (*arr, Pelican, Home Assistant, c-oop) według zakresu w `wstep.md`.

### Akapit 3: wymagania niefunkcjonalne (1 + 5 zdań, ~110 słów)
- Powiedz: N1 dane w domu, każdy przepływ na zewnątrz spisany; N2 sekrety poza repo, jedno źródło; N3 odbudowa od zera (RTO, kroki ręczne); N4 dostępność; N5 koszt ≤ 2 × subskrypcje o podobnym efekcie.
- Fakty: N1 co zostaje w chmurze ([technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2), miara: inwentarz przepływu, kryterium otwarte; N3 odbudowa od zera i N5 zostają (decyzje 2026-12-11, [README.md](README.md) §0); N4 metryki 90 dni ([`mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml)).
- Literatura: [do uzupełnienia] — podział na wymagania funkcjonalne i niefunkcjonalne (podręcznik) (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: wartości docelowych bez decyzji; RTO to wynik w `odtwarzanie.md`.
- Decyzja: wartości docelowe N3, N4 i kryterium N1 albo jawne „bez wartości” [pytanie do autora].

## Część 2: założenia i ograniczenia (~100 słów)

### Akapit 1: granice projektu (6 zdań, ~100 słów)
- Powiedz: jeden host fizyczny; jedno łącze z dynamicznym IP; router poza kodem; zaufani użytkownicy; korzenie zaufania u dostawców; budżet = N5.
- Fakty: trzy węzły na jednym lustrze NVMe ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)), repliki chronią przed utratą VM, nie hosta [wniosek]; łącze i router tylko w opisie ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas); „trusted users” ([`cb3c984`](https://github.com/ThePhaseless/Interstellar/commit/cb3c984)); korzenie zaufania ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.3).
- Literatura: [do uzupełnienia] — założenia jako granica zakresu (opcjonalnie) (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: historii CGNAT (`wstep.md`); szczegółów sieci (`projekt.md`).
- Decyzja: liczba użytkowników poza Tobą [pytanie do autora].

## Część 3: wybór technologii (~900 słów)

Każdy akapit: warstwa → wybrane → jedna alternatywa → powód. [wniosek] tylko po Twoim potwierdzeniu.

### Akapit 1: kryteria (3–4 zdania, ~60 słów)
- Powiedz: deklaratywność (N3, F4), koszt i licencja (N5), nakład utrzymania przy jednej osobie, prywatność (N1); część narzędzi odziedziczona.
- Nie pisz: macierzy komponent × kryterium (dodatek).
- Decyzja: które kryteria naprawdę rozstrzygały [pytanie do autora].

### Akapit 2: hypervisor — Proxmox VE (5–6 zdań, ~105 słów)
- Powiedz: VM Talosa i Home Assistanta, NFS na ZFS na tym samym hoście → alternatywa: Talos bez hypervisora → powód.
- Fakty: VM z [`Terraform/proxmox.tf`](../../../Terraform/proxmox.tf), host z [`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml); bez hypervisora trzy węzły = trzy maszyny, a NFS/ZFS/HA i tak potrzebują hosta [wniosek].
- Literatura: [do uzupełnienia] — hypervisor typu 1 (jeśli definiujesz) (luka, patrz [literatura.md](literatura.md)).
- Dokumentacja: `proxmox-intro` (Introduction) (do lektury).
- Nie pisz: licencji Broadcomu/ESXi jako faktu (źródła nie pobrano).
- Decyzja: alternatywa (bez hypervisora czy ESXi) i motyw [pytanie do autora].

### Akapit 3: system węzłów — Talos Linux (5–6 zdań, ~105 słów)
- Powiedz: system tylko pod Kubernetesa, sterowany API z Terraformu → alternatywa: k3s w LXC (stan poprzedni) → ręczna konfiguracja vs niezmienny system.
- Fakty: plan migracji „K3s … LXC; Manual configuration” → „immutable, API-driven” ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)); węzły z [`Terraform/talos.tf`](../../../Terraform/talos.tf); słaba izolacja uprzywilejowanego LXC [wniosek].
- Literatura: `talos-philosophy` (§ „Immutable”) (do lektury) — niezmienna infrastruktura, tylko jako cecha Talosa; definicja ogólna: [do uzupełnienia] (luka, patrz [literatura.md](literatura.md)).
- Dokumentacja: `talos-what` (§ „API managed”), `talos-philosophy` (§ „Immutable”, § „Minimal”); alternatywa: `k3s-docs` (strona główna); wszystkie do lektury.
- Nie pisz: rozszerzeń obrazów, VIP API (`implementacja.md`).

### Akapit 4: sieć klastra — Cilium (5–6 zdań, ~105 słów)
- Powiedz: CNI + zastąpienie kube-proxy + NetworkPolicy → alternatywa: Flannel + kube-proxy + kube-network-policies → powód z tabeli „Before/After”.
- Fakty: PR [#791](https://github.com/ThePhaseless/Interstellar/pull/791) (2026-12-01): SNAT → DSR z prawdziwym IP klienta, zalew logów → tożsamość, Hubble; kube-network-policies ok. 8,4 GiB logów/dzień ([`e7ae5da`](https://github.com/ThePhaseless/Interstellar/commit/e7ae5da)); IP gracza po UDP dla serwerów gier [wniosek].
- Literatura: `cilium-intro` (§ „Why Cilium & Hubble?”) (do lektury) — eBPF albo model sieci Kubernetesa (CNI).
- Dokumentacja: `cilium-kpr` (§ „Client Source IP Preservation”), `cilium-intro` (§ „Why Cilium & Hubble?”, § „What is Hubble?”); opcjonalnie: `cilium-l2` (funkcja Beta); wszystkie do lektury.
- Nie pisz: przebiegu migracji (`implementacja.md`).
- Decyzja: dlaczego zmiana w 2026-12 [pytanie do autora] (repo: [nieznane]).

### Akapit 5: IaC — Terraform (5–6 zdań, ~105 słów)
- Powiedz: jedno narzędzie dla VM, Talosa, chmur, sekretów, aplikacji → alternatywa: OpenTofu → dwie próby, dwa powroty; licencja nie przeważyła.
- Fakty: [`6930efc`](https://github.com/ThePhaseless/Interstellar/commit/6930efc) → [`75e604b`](https://github.com/ThePhaseless/Interstellar/commit/75e604b) (2025-07-26); [`afad10b`](https://github.com/ThePhaseless/Interstellar/commit/afad10b) → [`06e540f`](https://github.com/ThePhaseless/Interstellar/commit/06e540f) (2026-02-01); backend `oci` ([`Terraform/backend.tf`](../../../Terraform/backend.tf)), jego brak w OpenTofu jako powód [wniosek].
- Literatura: `terraform-license` (nagłówek pliku) (do lektury) — zmiana licencji Terraformu; komunikat o zmianie i fork OpenTofu: [do uzupełnienia] (luka, patrz [literatura.md](literatura.md)).
- Dokumentacja: `terraform-intro` (§ „Track your infrastructure”), `terraform-license` (nagłówek pliku); alternatywa: `opentofu-backends` (lista backendów bez `oci`, stan 2026-12-11, patrz luka 8 w [literatura.md](literatura.md)); wszystkie do lektury.
- Nie pisz: dwóch rootów i kolejności apply (`implementacja.md`).
- Decyzja: powód powrotów [pytanie do autora] (commity go nie podają).

### Akapit 6: dostarczanie — Argo CD (5–6 zdań, ~105 słów)
- Powiedz: klaster pobiera stan z gita (pull) → alternatywa: push z CI (`kubectl apply`, stan k3s) → zapisany cel GitOps, ciągłe wykrywanie dryfu.
- Fakty: „Will eventually be automated by ArgoCD on Git push”, ten sam commit usuwa workflow `kubernetes.yaml` ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)); `prune`/`selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); CI bez kubeconfigu [wniosek].
- Literatura: `opengitops-v1` (zasada 3) — zasady GitOps (definicja we `wstep.md`, tu odesłanie).
- Dokumentacja: `argocd-docs` (§ „Architecture”); alternatywa push z CI: `argocd-auto-sync` (§ „Automated Sync Policy”); oba do lektury.
- Nie pisz: Fluxa jako drugiej alternatywy.

### Akapit 7: sekrety — Bitwarden SM + ESO (5–6 zdań, ~105 słów)
- Powiedz: jedno źródło poza repo dla Terraformu, CI i klastra → alternatywa: SOPS → powód [pytanie do autora].
- Fakty: CI przez `bitwarden/sm-action` ([`terraform.yaml`](../../../.github/workflows/terraform.yaml)); magazyny ESO ([`bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml)); Terraform losuje hasła do Bitwardena ([`Terraform/secrets.tf`](../../../Terraform/secrets.tf)); brak zaszyfrowanych blobów w publicznym repo [wniosek].
- Dokumentacja: `eso-docs`, `eso-bitwarden` (§ Prerequisites), `bitwarden-sm`; alternatywa: `sops-docs`; wszystkie do lektury.
- Nie pisz: listy sekretów i kont maszynowych (`implementacja.md`).
- Decyzja: motyw Bitwardena zamiast SOPS [pytanie do autora] (repo: [nieznane]).

### Akapit 8: kopie — Borg + Hetzner Storage Box (5–6 zdań, ~105 słów)
- Powiedz: kopia plikowa z deduplikacją i szyfrowaniem poza domem → alternatywa: natywne kopie Longhorna (próba z MinIO cofnięta) → rozmiar kopii.
- Fakty: „chunk-level deduplication … compared to Longhorn native snapshots” ([`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8)); Storage Box od [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec); szyfrowanie `repokey` ([`borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)).
- Literatura: `krogh-dpbestflow` — reguła 3-2-1 (definicja we `wstep.md`, tu odesłanie).
- Dokumentacja: `borg-docs` (§ „What is BorgBackup?”); alternatywa: `longhorn-concepts` (§ 3.1 „How Backups Work”), przeczy powodowi z commita `59a11a8`, patrz luka 7 w [literatura.md](literatura.md); oba do lektury.
- Nie pisz: archiwów, retencji, oceny 3-2-1 (`projekt.md`).
- Decyzja: Hetzner zamiast S3 [pytanie do autora] (repo: [nieznane]).

### Akapit 9: dostęp — Tailscale + Authentik (5–6 zdań, ~105 słów)
- Powiedz: administracja przez tailnet, usługi publicznie za logowaniem → alternatywa: tylko LAN/tailnet (ograniczenie po IP do 2026-08) → dostęp według tożsamości.
- Fakty: „Access is enforced by Authentik alone”, koszt: `argocd login` tylko przez port-forward ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)); logowanie tylko Google ([`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec)); ACL jako kod ([`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)).
- Literatura: `nist-sp800-207` (§2, s. 4; §2.1, s. 6) — zero trust.
- Dokumentacja: `tailscale-how` (§ „The control plane: key exchange and coordination”), `tailscale-acl`, `authentik-proxy`; wszystkie do lektury.
- Nie pisz: drogi żądania przez Traefika (`projekt.md`); Authelii i WireGuarda jako alternatyw.
- Decyzja: motyw dostępu według tożsamości i logowania tylko Google [pytanie do autora].

## Część 4: metoda weryfikacji (~150 słów + tabela)

### Akapit 1: zasada (5 zdań, ~80 słów)
- Powiedz: test odbudowy (S1 albo S2) z RTO i krokami ręcznymi; inwentarz przepływu danych; dryf, dostępność z metryk, awarie z historii; koszt w `koszty.md`; każdy wynik → ID wymagania.
- Fakty: test odbudowy, inwentarz i kryterium kosztu w minimum ([README.md](README.md) §0); S1/S2 ([07-weryfikacja.md](07-weryfikacja.md), temat 3), baza wiedzy zaleca oba, S2 najbliższy tematowi [wniosek]; dostępność z Grafany/Mimira zamiast sondy [autor, 2026-12-08].
- Literatura: `sre-workbook` (rozdz. 2, „What to Measure: Using SLIs”) — SLI/dostępność z żądań (opcjonalnie).
- Nie pisz: poleceń, PromQL, wyników (`odtwarzanie.md`).

### Akapit 2: czego metoda nie sprawdza (4 zdania, ~70 słów)
- Powiedz: F2, F3, N2 bez pomiaru; F5 bez próbnego odtworzenia, chyba że w teście odbudowy; kryterium N1 otwarte; metryki nie widzą łącza i routera; 90 dni wstecz.
- Fakty: brak śladu próbnego odtworzenia z kopii ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) §B.5).
- Nie pisz: obietnicy testu, którego nie zrobisz.
- Decyzja: F2, F3, N2 jako wymagania bez testu czy cechy w `projekt.md`; czy test obejmuje odtworzenie z Borga [pytanie do autora].

## Pytania do autora

1. Wymagania spisane po budowie: zaznaczasz w tekście?
2. Wartości docelowe N3, N4, kryterium N1 albo „bez wartości”.
3. Usługi w F1 (*arr, Pelican, Home Assistant, c-oop).
4. Motywy: Proxmox (i alternatywa), powrót z OpenTofu, moment Cilium, Bitwarden zamiast SOPS, Hetzner zamiast S3, tożsamość zamiast IP, tylko Google.
5. F2, F3, N2: wymaganie bez testu czy cecha projektu.
6. Test odbudowy: S1 czy S2, okno przestoju, czy z odtworzeniem z Borga (F5).
7. Liczba użytkowników poza Tobą.

## Tabela wymaganie → sprawdzenie (część 4, hasła)

| ID | Sprawdzenie | Część `odtwarzanie.md` | Źródło |
| --- | --- | --- | --- |
| F1 | dostępność per usługa | dostępność | Mimir ([07](07-weryfikacja.md), temat 6) |
| F2, F3, N2 | brak w minimum | — | opis w `projekt.md` |
| F4 | `terraform plan` bez zmian; `app-of-apps` Synced | dryf | [07](07-weryfikacja.md), temat 2 |
| F5 | odtworzenie z Borga w teście (jeśli wchodzi); inaczej awarie z historii | test odbudowy, awarie | [07](07-weryfikacja.md), temat 3 |
| N1 | inwentarz: kto widzi jawnie, kto szyfrogram | inwentarz prywatności | [07](07-weryfikacja.md), temat 1 |
| N3 | test S1/S2: RTO, kroki ręczne; dryf, awarie | test odbudowy, dryf, awarie | [07](07-weryfikacja.md), tematy 2, 3, 8 |
| N4 | dostępność, luki w danych | dostępność | Mimir, 90 dni |
| N5 | koszt roczny wobec 2 × koszyk | `koszty.md` | [08](08-koszty.md), tematy 1–3, 6, 7 |
