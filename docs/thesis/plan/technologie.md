# Przewodnik: chapters/technologie.md

Rola: założenia metodyczne: wymagania z cech celu (cel w `wstep.md`), założenia, wybór technologii z jedną alternatywą i powodem, tabela wymaganie → sprawdzenie. Tylko „dlaczego to, a nie tamto”. Materiał: [04-zalozenia-wymagania-technologie.md](zrodla/04-zalozenia-wymagania-technologie.md) (tematy 2–4, 6–7, 9); macierz kryteriów, licencje i wybór aplikacji to dodatki.
Budżet: około 1300 słów (250 + 100 + 800 + 150), 70–75 zdań, plus tabela.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu. W części 3 pierwszy klucz z wiersza narzędzia, reszta tylko pod konkretne zdanie (luka 9).

## Część 1: wymagania (~250 słów)

### Akapit 1: skąd wymagania (2 zdania, ~35 słów)
- Powiedz: wymagania ← cechy z celu (prywatność → dostępność i trwałość danych; bezpieczeństwo dostępu z podejścia) + kryterium kosztu.
- Fakty: repo bez dokumentu wymagań; jedyny cel spisany przed budową: plan migracji „immutable, API-driven”, „GitOps with ArgoCD” ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)).
- Nie pisz: definicji cech ani celu (odesłanie do `wstep.md`).
- Decyzja: czy przyznajesz, że wymagania spisano po budowie (pytanie 1).

### Akapit 2: wymagania funkcjonalne (1 + 5 zdań, ~105 słów)
- Powiedz: F1 zamienniki usług chmurowych w domu pod jedną domeną; F2 usługi z internetu tylko po zalogowaniu, wyjątki jawne; F3 administracja tylko przez sieć prywatną; F4 stan w repo, dryf wykrywany i cofany; F5 codzienna kopia danych poza domem.
- Fakty: F2 każda trasa za Authentikiem od 2026-08-21 ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)); F3 porty administracyjne tylko w ACL ([`policy.hujson`](../../../Tailscale/policy.hujson)); F4 `prune`/`selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); F5 CronJob `0 3 * * *` ([`cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml)).
- Nie pisz: jak zrealizowano (to [projekt.md](projekt.md)); nazw narzędzi w wymaganiu.
- Decyzja: usługi w F1 według zakresu ([wstep.md](wstep.md), pytanie 5).

### Akapit 3: wymagania niefunkcjonalne (1 + 5 zdań, ~110 słów)
- Powiedz: N1 dane w domu, każdy przepływ na zewnątrz spisany; N2 sekrety poza repo, jedno źródło; N3 zmiany i naprawy tylko przez repo, kroki poza kodem spisane; N4 dostępność; N5 koszt ≤ 2 × subskrypcje o podobnym efekcie.
- Fakty: N1 co zostaje w chmurze ([technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2), miara: inwentarz przepływu; N5, miara N1 i N3 bez odbudowy od zera: decyzje 2026-12-11 ([README.md](README.md), §0); N4 metryki z 90 dni ([`mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml)).
- Literatura: [do uzupełnienia] (luka 6: podział na wymagania funkcjonalne i niefunkcjonalne, podręcznik).
- Nie pisz: wartości docelowych bez decyzji; N3 jako obietnicy odbudowy (sprawdza je dryf i awarie w `odtwarzanie.md`).
- Progi (autor, 2026-12-11): N1 — żadne treści (pliki, zdjęcia, bazy) jawnie u podmiotów zewnętrznych; metadane (logowanie, DNS) dozwolone, ale spisane; N4 — SLO 99%.

## Część 2: założenia i ograniczenia (~100 słów)

### Akapit 1: granice projektu (6 zdań, ~100 słów)
- Powiedz: jeden host fizyczny; jedno łącze z dynamicznym IP; router poza kodem; zaufani użytkownicy; korzenie zaufania u dostawców; budżet = N5.
- Fakty: trzy węzły na jednym lustrze NVMe ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)), repliki chronią przed utratą VM, nie hosta [wniosek]; łącze i router tylko w opisie ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas); „trusted users” ([`cb3c984`](https://github.com/ThePhaseless/Interstellar/commit/cb3c984)); korzenie zaufania ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.3).
- Nie pisz: historii CGNAT (to [implementacja.md](implementacja.md), część 7); szczegółów sieci (to [projekt.md](projekt.md)).
- Decyzja: liczba użytkowników poza tobą (pytanie 5).

## Część 3: wybór technologii (~800 słów)

Każdy akapit: warstwa → wybrane → jedna alternatywa → powód. [wniosek] tylko po twoim potwierdzeniu (pytanie 3).

### Akapit 1: kryteria (3 zdania, ~50 słów)
- Powiedz: deklaratywność (N3, F4), koszt i licencja (N5), nakład utrzymania przy jednej osobie, prywatność (N1); część narzędzi odziedziczona.
- Nie pisz: macierzy komponent × kryterium (dodatek).

### Akapit 2: hypervisor, Proxmox VE (5 zdań, ~95 słów)
- Powiedz: VM Talosa i Home Assistanta, NFS na ZFS na tym samym hoście → alternatywa: Talos bez hypervisora → powód.
- Fakty: VM z [`proxmox.tf`](../../../Terraform/proxmox.tf), host z [`setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml); bez hypervisora trzy węzły = trzy maszyny, a NFS, ZFS i HA i tak potrzebują hosta [wniosek].
- Literatura: `proxmox-intro` (Introduction) — KVM i LXC na jednym hoście; hypervisor typu 1: [do uzupełnienia] (luka 6).
- Nie pisz: licencji Broadcomu i ESXi jako faktu (źródła nie pobrano).

### Akapit 3: orkiestracja i system węzłów, Kubernetes na Talosie (5 zdań, ~95 słów)
- Powiedz: Kubernetes jako deklaratywna platforma (punkt wyjścia: compose z E2); Talos: system tylko pod Kubernetesa, sterowany API z Terraformu → alternatywa: k3s w LXC (stan E3) → ręczna konfiguracja a niezmienny system.
- Fakty: plan migracji „K3s … LXC; Manual configuration” → „immutable, API-driven” ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)); węzły z [`talos.tf`](../../../Terraform/talos.tf); słaba izolacja uprzywilejowanego LXC [wniosek].
- Literatura: `kubernetes-overview` (§ „What Kubernetes is not”) — pętle sterowania; `talos-what` (§ „API managed”), `talos-philosophy` (§ „Immutable”) — Talos; alternatywa `k3s-docs`; ogólna definicja niezmiennej infrastruktury: [do uzupełnienia] (luka 6).
- Nie pisz: rozszerzeń obrazów i VIP API (to [implementacja.md](implementacja.md)).

### Akapit 4: sieć klastra, Cilium (5 zdań, ~95 słów)
- Powiedz: CNI + zastąpienie kube-proxy + NetworkPolicy → alternatywa: Flannel + kube-proxy + kube-network-policies → powód z tabeli „Before/After”.
- Fakty: PR [#791](https://github.com/ThePhaseless/Interstellar/pull/791) (2026-12-01): SNAT → DSR z prawdziwym IP klienta, Hubble; kube-network-policies ok. 8,4 GiB logów dziennie ([`e7ae5da`](https://github.com/ThePhaseless/Interstellar/commit/e7ae5da)); IP gracza po UDP dla serwerów gier [wniosek].
- Literatura: `cilium-kpr` (§ „Client Source IP Preservation”) — adres klienta; `cilium-intro` (§ „Why Cilium & Hubble?”) — tożsamość zamiast IP.
- Nie pisz: przebiegu migracji (to [implementacja.md](implementacja.md), część 7).

### Akapit 5: IaC, Terraform (5 zdań, ~95 słów)
- Powiedz: jedno narzędzie dla VM, Talosa, chmur, sekretów i aplikacji → alternatywa: OpenTofu → dwie próby, dwa powroty; licencja nie przeważyła.
- Fakty: [`6930efc`](https://github.com/ThePhaseless/Interstellar/commit/6930efc) → [`75e604b`](https://github.com/ThePhaseless/Interstellar/commit/75e604b) (2025-07-26); [`afad10b`](https://github.com/ThePhaseless/Interstellar/commit/afad10b) → [`06e540f`](https://github.com/ThePhaseless/Interstellar/commit/06e540f) (2026-02-01); backend `oci` ([`backend.tf`](../../../Terraform/backend.tf)), jego brak w OpenTofu jako powód [wniosek].
- Literatura: `terraform-intro` (§ „Track your infrastructure”) — stan i plan; `terraform-license` (nagłówek pliku) — zmiana licencji; alternatywa `opentofu-backends` (luka 8); komunikat o licencji: [do uzupełnienia] (luka 6).
- Nie pisz: dwóch rootów i kolejności apply (to [implementacja.md](implementacja.md)).

### Akapit 6: dostarczanie, Argo CD (5 zdań, ~90 słów)
- Powiedz: klaster pobiera stan z gita (pull) → alternatywa: push z CI (`kubectl apply`, stan E3) → zapisany cel GitOps, ciągłe wykrywanie dryfu.
- Fakty: „Will eventually be automated by ArgoCD on Git push”, ten sam commit usuwa workflow `kubernetes.yaml` ([`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666)); `prune`/`selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); CI bez kubeconfigu [wniosek].
- Literatura: `argocd-docs` (§ „Architecture”) — kontroler porównuje stan z gitem; `argocd-auto-sync` (§ „Automated Sync Policy”) — CI bez dostępu do klastra; `opengitops-v1` (zasada 3) — odesłanie do wstępu.
- Nie pisz: Fluxa jako drugiej alternatywy.

### Akapit 7: sekrety, Bitwarden SM + ESO (5 zdań, ~95 słów)
- Powiedz: jedno źródło poza repo dla Terraformu, CI i klastra → alternatywa: SOPS → powód (pytanie 3).
- Fakty: CI przez `bitwarden/sm-action` ([`terraform.yaml`](../../../.github/workflows/terraform.yaml)); magazyny ESO ([`bitwarden-store.yaml`](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml)); Terraform losuje hasła do Bitwardena ([`secrets.tf`](../../../Terraform/secrets.tf)); brak zaszyfrowanych blobów w publicznym repo [wniosek].
- Literatura: `eso-bitwarden` (§ Prerequisites) — dostawca ESO; `bitwarden-sm` — szyfrowanie po stronie klienta; alternatywa `sops-docs`.
- Nie pisz: listy sekretów i kont maszynowych (to [implementacja.md](implementacja.md)).

### Akapit 8: kopie, Borg + Hetzner Storage Box (5 zdań, ~90 słów)
- Powiedz: kopia plikowa z deduplikacją i szyfrowaniem poza domem → alternatywa: kopie Longhorna (próba z MinIO cofnięta) → różnica deduplikacji.
- Fakty: próba MinIO cofnięta ([`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8)), powód z commita przeczy dokumentacji (luka 7); Storage Box od [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec); szyfrowanie `repokey` ([`borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)).
- Literatura: `borg-docs` (§ „What is BorgBackup?”) — deduplikacja, szyfrowanie po stronie klienta; alternatywa `longhorn-concepts` (§ 3.1); `krogh-dpbestflow` — odesłanie do wstępu.
- Nie pisz: powodu z commita `59a11a8` („full volume data”); archiwów, retencji, oceny 3-2-1 (to [projekt.md](projekt.md)).

### Akapit 9: dostęp, Tailscale + Authentik (5 zdań, ~95 słów)
- Powiedz: administracja przez tailnet, usługi publicznie za logowaniem → alternatywa: tylko LAN i tailnet (ograniczenie po IP do 2026-08) → dostęp według tożsamości; definicja zero trust tutaj, w `projekt.md` odesłanie.
- Fakty: „Access is enforced by Authentik alone”, koszt: `argocd login` tylko przez port-forward ([`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)); logowanie tylko Google ([`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec)); ACL jako kod ([`policy.hujson`](../../../Tailscale/policy.hujson)).
- Literatura: `nist-sp800-207` (§2, s. 4; §2.1, s. 6) — zero trust; `tailscale-acl` — domyślna odmowa; `authentik-proxy` — forward-auth.
- Nie pisz: drogi żądania przez Traefika (to [projekt.md](projekt.md)); Authelii i WireGuarda jako alternatyw.

## Część 4: metoda weryfikacji (~150 słów + tabela)

### Akapit 1: zasada (5 zdań, ~80 słów)
- Powiedz: inwentarz przepływu danych; dryf w dwóch przebiegach jako sprawdzenie IaC; dostępność z metryk; awarie z historii; koszt w `koszty.md`; każdy wynik → ID wymagania.
- Fakty: inwentarz, dryf i kryterium kosztu w minimum, odtwarzalność poza celem ([README.md](README.md), §0); dostępność z Grafany i Mimira zamiast sondy [autor, 2026-12-08].
- Literatura: `sre-workbook` (rozdz. 2, „What to Measure: Using SLIs”) — SLI z żądań (opcjonalnie).
- Nie pisz: poleceń, dat i kolejności testów (to [odtwarzanie.md](odtwarzanie.md), część 1).

### Akapit 2: czego metoda nie sprawdza (4 zdania, ~70 słów)
- Powiedz: F2, F3, F5, N2 bez pomiaru, F5 bez próbnego odtworzenia z Borga; metryki nie widzą łącza i routera; tylko 90 dni wstecz.
- Fakty: brak śladu próbnego odtworzenia z kopii ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5).
- Nie pisz: obietnicy testu, którego nie zrobisz.
- Decyzja: F2, F3, F5, N2 jako wymagania bez testu czy cechy projektu (pytanie 4).

## Pytania do autora

1. Czy w tekście zaznaczasz, że wymagania spisano po budowie?
2. ~~Progi N1 i N4~~ ustalone 2026-12-11: N1 bez jawnych treści u obcych (metadane spisane), N4 SLO 99%.
3. Jakie były twoje motywy: Kubernetes zamiast compose, Proxmox (i jaka alternatywa), powrót z OpenTofu, moment przejścia na Cilium, Bitwarden zamiast SOPS, Hetzner zamiast S3, tożsamość zamiast IP, logowanie tylko przez Google?
4. Czy F2, F3, F5 i N2 to wymagania bez testu, czy cechy opisane tylko w projekcie?
5. Ilu użytkowników poza tobą korzysta z usług?

## Tabela wymaganie → sprawdzenie (część 4, hasła)

| ID | Sprawdzenie | Część `odtwarzanie.md` | Źródło |
| --- | --- | --- | --- |
| F1 | dostępność per usługa | 4 | Mimir ([07](zrodla/07-weryfikacja.md), temat 6) |
| F2, F3, N2 | brak w minimum | — | opis w `projekt.md` |
| F4 | `terraform plan` bez zmian; `app-of-apps` Synced i Healthy | 3 | [07](zrodla/07-weryfikacja.md), temat 2 |
| F5 | brak w minimum; żadna awaria nie zapisuje odtworzenia z kopii | 5 | opis w `projekt.md`; [07](zrodla/07-weryfikacja.md), temat 8 |
| N1 | inwentarz: kto widzi jawnie, kto szyfrogram; zaliczone, gdy żadnych treści jawnie u obcych | 2 | [07](zrodla/07-weryfikacja.md), temat 1 |
| N3 | dryf; awarie: naprawa w kodzie czy ręcznie | 3, 5 | [07](zrodla/07-weryfikacja.md), tematy 2, 8 |
| N4 | dostępność wobec SLO 99%, luki w danych | 4 | Mimir, 90 dni |
| N5 | koszt roczny wobec 2 × koszyk | `koszty.md` | [08](zrodla/08-koszty.md), tematy 1–3, 6, 7 |
