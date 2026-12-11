# Przewodnik: chapters/odtwarzanie.md

Rola: weryfikacja minimum: inwentarz prywatności, dryf, test odbudowy od zera z RTO, dostępność z Mimira, awarie z historii; każdy wynik wraca do ID wymagania z [technologie.md](technologie.md). Poza minimum: próbne odtworzenie z Borga poza testem odbudowy, RPO, bezpieczeństwo ([07-weryfikacja.md](07-weryfikacja.md), tematy 4, 5, 7).
Budżet: około 1500 słów (około 85 zdań), decyzja autora 2026-12-11 ([README.md](README.md), §0): 100 + 250 + 230 + 400 + 280 + 240.
Zastępuje w wersji minimum: [07-weryfikacja.md](07-weryfikacja.md), tematy 0, 1, 2, 3, 6, 8; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) B.2, B.6, B.8.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [wniosek] rozumowanie, nie fakt; [nieznane] repo nie mówi; [pomiar 2026-12-11] do powtórzenia, nie wynik pracy.

## Część 1: metoda (~100 słów)

### Akapit 1: co, kiedy, czym (6 zdań, ~100 słów)
- Powiedz: 2 nowe pomiary + 3 źródła istniejące; wymaganie → procedura → wynik → interpretacja; jeden commit `main` z datą; zapis sesji.
- Fakty: test odbudowy w minimum (decyzja 2026-12-11, [README.md](README.md), §0); Mimir zamiast sondy (decyzja 2026-12-08, [struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8); eksport z Mimira przed odbudową, bo PVC `mimir-data` ginie w S2 [wniosek]; kolejność: [07-weryfikacja.md](07-weryfikacja.md), temat 0.
- Literatura: [do uzupełnienia] — testowanie niezawodności (np. podręcznik SRE) (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: wyników; RPO; „system jest odtwarzalny” przed testem.

## Część 2: inwentarz prywatności (~250 słów + tabela)

Sprawdza N1. Źródło: [07-weryfikacja.md](07-weryfikacja.md), temat 1.

### Akapit 1: pytanie i procedura (7 zdań, ~130 słów)
- Powiedz: kto poza domem czyta każdą kategorię jawnie, kto widzi szyfrogram; odniesienie: chmurowy odpowiednik; wiersz = polecenie; ruch wychodzący 24 h (Hubble).
- Fakty: kopie `repokey` ([`borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)); CrowdSec do Central API [nieznane do pomiaru]; w logach CT tylko `nerine.dev` i `*.nerine.dev` [wniosek].
- Literatura: [do uzupełnienia] — suwerenność danych, inwentarz przepływu danych (tylko cytat) (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: poleceń w akapicie (dodatek); wyniku przed pomiarem.

### Akapit 2: wynik i kryterium (6 zdań, ~120 słów + tabela)
- Powiedz: co jawnie i do kogo; co jako szyfrogram; ruch spoza inwentarza; wynik wobec N1.
- Fakty: jawnie: Google (logowanie), Gravatar ([`authentik.tf`](../../../Terraform/apps/authentik.tf)), Discord, Cloudflare DNS ([`adguard.tf`](../../../Terraform/apps/adguard.tf)), relay poczty w OCI; hasło Borga w stanie w OCI + klucz u Hetznera = dostęp do obu odszyfrowuje kopie [wniosek]; repo publiczne [pomiar 2026-12-11], sekretów w nim nie ma; Hubble nie widzi hosta ani `carbon` [wniosek].
- Nie pisz: „dane nie opuszczają domu”; nazw hostów i adresu domowego.
- Decyzja: kryterium zaliczenia N1 [pytanie do autora].

## Część 3: dryf (~230 słów)

Sprawdza F4, N3. Dwa przebiegi: przed odbudową i po niej.

### Akapit 1: procedura (4–5 zdań, ~80 słów)
- Powiedz: dwa rooty, `plan -detailed-exitcode`, kod 0 = brak zmian; Argo CD: liczysz zasoby `app-of-apps`; żadnego `apply`.
- Fakty: flagi jak w CI ([`terraform.yaml`](../../../.github/workflows/terraform.yaml)); `prune`/`selfHeal` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); Degraded, gdy zasób nie-Synced ([`argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml)); polecenia: [07-weryfikacja.md](07-weryfikacja.md), temat 2.
- Literatura: `zajaczkowska-2025` (s. 37) (do lektury), `opengitops-v1` (zasada 4) — dryf w IaC; uzgadnianie stanu w GitOps (tylko cytat).
- Nie pisz: poleceń linijka po linijce; kroków budowy.

### Akapit 2: wynik (4 zdania, ~80 słów + tabela)
- Powiedz: kod per root i przebieg; add/change/destroy z przyczyną; zasoby nie-Synced; kryterium F4 (kandydat ze ściągi).
- Fakty: Degraded przy wszystkim Synced = zwykle nieudany CronJob, nie dryf ([`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)).
- Nie pisz: „brak dryfu” przed planem; liczb z [pomiar 2026-12-11].

### Akapit 3: przyczyny i interpretacja (4 zdania, ~70 słów)
- Powiedz: `Terraform/apps` raczej nie będzie czysty; wykryty dryf z przyczyną = F4 działa; wyjątki od GitOps: router, VM HA, host.
- Fakty: `pelican-sync` [nieznane po przypięciu providera], `adguard_config.main` nienaprawione ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 4); CI pada na blokadzie stanu, bez ponowienia ([`CLAUDE.md`](../../../CLAUDE.md)); 6 z 17 warstw poza kodem [wniosek] (B.2).
- Nie pisz: `apply` jako części testu; po teście sprawdź CI (plan trzyma blokadę).
- Decyzja: najpierw naprawić i mierzyć czysto, czy mierzyć teraz i raportować kod 2 [pytanie do autora].

## Część 4: test odbudowy od zera (~400 słów + tabela faz + oś czasu)

Sprawdza N3 (RTO, kroki ręczne); F5 tylko w S2 z odtworzeniem danych; F4 przez drugi dryf. Źródło: [07-weryfikacja.md](07-weryfikacja.md), temat 3; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8.

### Akapit 1: scenariusz i warunki (6 zdań, ~100 słów)
- Powiedz: S1 (węzeł) czy S2 (klaster) i dlaczego; co zostaje (pule, stan w OCI, Bitwarden); warunki wstępne.
- Fakty: rekomendacja S2 [wniosek] (B.8); S2 traci PVC bez kopii Borga (`pagewire-data`, serwery gier i in.); procedury przywracania z Borga w repo brak ([`SETUP.md`](../../../SETUP.md), „Restore from Backups”), w S2 trzeba ją napisać [wniosek]; czy `apply` przy zachowanym stanie powtórzy bootstrap etcd [nieznane].
- Literatura: `nist-sp800-34` (§3.2.1, s. 17) — definicja RTO; scenariusze testu odtworzenia: [do uzupełnienia] (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: warunków jako procedury (dodatek); nazw kont innych osób.
- Decyzja: S1 czy S2 i okno przestoju [pytanie do autora].

### Akapit 2: przebieg (6 zdań, ~110 słów)
- Powiedz: zniszczenie → nazwy w Tailscale → `apply` → Cilium → fazy 1–4 → `Terraform/apps` → Argo CD Synced/Healthy → (S2) dane → walidacja; każdy krok ręczny zapisany na bieżąco.
- Fakty: kroki A–H z [06-implementacja.md](06-implementacja.md), temat 2; rekord martwego węzła usuwasz ręcznie przed `apply` ([`tailscale-release-hostname.sh`](../../../scripts/tailscale-release-hostname.sh) zostawia najnowszy); walidacja: [`SETUP.md`](../../../SETUP.md), „3. Validation”.
- Nie pisz: poleceń linijka po linijce; kroków budowy (odesłanie do `implementacja.md`).

### Akapit 3: wynik (6 zdań, ~110 słów + tabela faz + oś czasu)
- Powiedz: RTO; czas faz; kroki ręczne (runbook / improwizacja); interwencje z przyczyną; (S2) kompletność danych; wynik wobec N3.
- Fakty: definicje wielkości (B.8, „Mierzone wielkości”); to pierwszy zmierzony przebieg (B.7).
- Nie pisz: RTO bez faz; liczby kroków bez definicji kroku ręcznego.
- Decyzja: wartości docelowe N3 albo „tylko pomiar” [pytanie do autora].

### Akapit 4: interpretacja (4 zdania, ~80 słów)
- Powiedz: luki runbooka a luki kodu; co wróciło samo z gita.
- Fakty: znane luki: wariant „stan w OCI istnieje”, `talos_upgrade_gates=false`, DNS bez AdGuarda (B.7).
- Nie pisz: „w pełni automatyczna” przy choć jednym kroku ręcznym; uogólnień z jednego przebiegu.

## Część 5: dostępność (~280 słów + tabela albo wykres)

Sprawdza N4, F1.

### Akapit 1: źródło i miara (4–5 zdań, ~80 słów)
- Powiedz: Mimir w tym samym klastrze; okres od pierwszej próbki do eksportu; SLI: odpowiedzi bez 5xx na Traefiku + gotowość podów/węzłów.
- Fakty: retencja 90 dni od 2026-12-01 ([`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc)); pierwsza próbka 2026-11-17 [pomiar 2026-12-11]; `up` poza listą Alloya ([`alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy)); zapytania i eksport: [07-weryfikacja.md](07-weryfikacja.md), temat 6.
- Literatura: `sre-workbook` (rozdz. 2, „What to Measure: Using SLIs”), `sre-book` (rozdz. 4) — SLI/SLO, dostępność z żądań (podręcznik SRE).
- Nie pisz: `up` jako miary; wartości z [pomiar 2026-12-11].

### Akapit 2: luki i okna wyłączone (4–5 zdań, ~80 słów)
- Powiedz: luka = brak próbki > 2 min [wniosek]; wynik dolny i górny; luka > 15 min wyjaśniona; okna planowe osobno.
- Fakty: restart routera, pon. 03:00 ([`CLAUDE.md`](../../../CLAUDE.md)); nocne zatrzymanie AdGuarda ([`home-backup/cronjob.yaml`](../../../Kubernetes/apps/home-backup/cronjob.yaml)), Traefik tego nie widzi; okno testu S2 bez metryk [wniosek].
- Nie pisz: luk pominiętych bez słowa.

### Akapit 3: wynik (4 zdania, ~75 słów + tabela albo wykres dzienny)
- Powiedz: dostępność dolna/górna per usługa; najdłuższa przerwa z przyczyną; wobec N4; SLA chmury tylko jako tło.
- Literatura: [do uzupełnienia] — SLA porównywalnej usługi chmurowej (tylko jeśli porównujesz) (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: „wysoka dostępność” bez liczby.
- Decyzja: SLO dla N4 albo „tylko pomiar”; które usługi w tabeli [pytanie do autora].

### Akapit 4: czego pomiar nie widzi (2–3 zdania, ~45 słów)
- Powiedz: awaria klastra = luka; Traefik nie widzi łącza, routera, rekordu A; brak ruchu ≠ dostępność; okres ~2 miesiące.
- Nie pisz: tego jako wniosku całej pracy (to `podsumowanie.md`).

## Część 6: awarie z historii (~240 słów)

Sprawdza N3, N4; F5 tylko negatywnie (żadna awaria nie zapisuje odtworzenia z kopii) [wniosek] (B.6).

### Akapit 1: zasada doboru (2 zdania, ~40 słów)
- Powiedz: 2–3 awarie; objaw → przyczyna → naprawa (kod / ręcznie) → czas → wymaganie; czas z commitów to górna granica.
- Nie pisz: historii zmian (to `implementacja.md`).

### Akapit 2: kubelet na wszystkich węzłach, 2026-08-19 (4 zdania, ~70 słów)
- Powiedz: jedna wartość → kubelet w pętli na 3 węzłach → klaster i DNS w dół → naprawa w kodzie + `apply` z obejściami; IaC = awaria wszędzie naraz.
- Fakty: [`ed3641f`](https://github.com/ThePhaseless/Interstellar/commit/ed3641f) 15:21 → [`59abe12`](https://github.com/ThePhaseless/Interstellar/commit/59abe12) 17:10, ok. 1 h 50 min górnej granicy [wniosek]; obejścia: [`CLAUDE.md`](../../../CLAUDE.md).
- Nie pisz: „przestój 1 h 50 min” jako pomiaru.

### Akapit 3: konflikt IP z DHCP, 2026-09-21/22 (4 zdania, ~65 słów)
- Powiedz: objawy na węźle, przyczyna poza kodem (dekoder TV z tym samym IP); naprawa ręczna na routerze; granica IaC.
- Fakty: [`9903e08`](https://github.com/ThePhaseless/Interstellar/commit/9903e08); potwierdzenie po restarcie ([`67466a5`](https://github.com/ThePhaseless/Interstellar/commit/67466a5)); ok. 32 h, przed okresem Mimira [wniosek].
- Nie pisz: modelu routera ani diagnostyki krok po kroku.

### Akapit 4: trzecia awaria (4 zdania, ~65 słów)
- Powiedz (A, CrowdSec 2026-12-02 → 12-06): scenariusze z logów milczały 3,5 dnia; naprawa w kodzie ([`f2d78ea`](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea)); monitoring musi widzieć ochronę.
- Powiedz (B, CI 2026-12-01): scalona zmiana ([`10dc12a`](https://github.com/ThePhaseless/Interstellar/commit/10dc12a)), CI padł na blokadzie, nikt nie ponowił; dryf wykrywa dopiero plan (F4); czas [nieznane].
- Nie pisz: wersji z tytułu PR; „CrowdSec nie działał” (LAPI i bouncer działały).
- Decyzja: A czy B [pytanie do autora].

## Pytania do autora

1. Dryf: najpierw naprawić `pelican-sync` i `adguard_config.main`, czy mierzyć teraz i opisać kod 2?
2. N4: SLO czy „tylko pomiar”? Które usługi w tabeli?
3. Trzecia awaria: CrowdSec (3,5 dnia, bezpieczeństwo) czy CI (F4, czas nieznany)?
4. Utrata danych po odtworzeniu `app-of-apps` przed 2026-03-07 ([`4f47a7b`](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b) ma tylko regułę): co i kiedy zginęło?
5. ~~Test odbudowy poza pracą?~~ Odpowiedź 2026-12-11: w minimum, RTO zmierzone ([README.md](README.md), §0).
6. S1 czy S2 i okno przestoju? S2 wymaga procedury odtworzenia z Borga, inaczej F5 bez testu.
7. N3: wartości docelowe RTO i kroków ręcznych, czy „tylko pomiar”?
8. N1: kryterium zaliczenia inwentarza?

## Rysunki i tabele

Inwentarz + ruch wychodzący (część 2); dryf (część 3); fazy odbudowy + oś czasu (część 4); dostępność + wykres dzienny SLI (część 5); awarie (część 6). Kolumny: [07-weryfikacja.md](07-weryfikacja.md).
