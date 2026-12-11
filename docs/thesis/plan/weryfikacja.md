# Przewodnik: chapters/weryfikacja.md

Rola: weryfikacja minimum: inwentarz prywatności, dryf (sprawdzenie IaC z tytułu), dostępność z Mimira, awarie z historii; każdy wynik wraca do ID wymagania z tabeli w [technologie.md](technologie.md). Poza minimum: próbne odtworzenie z Borga, RPO, bezpieczeństwo ([07-weryfikacja.md](zrodla/07-weryfikacja.md), tematy 4, 5, 7). Poza pracą: odbudowa od zera ([07-weryfikacja.md](zrodla/07-weryfikacja.md), temat 3; decyzja 2026-12-11, [README.md](README.md), §0). Materiał: [07-weryfikacja.md](zrodla/07-weryfikacja.md), tematy 0–2, 6, 8; [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) B.2, B.6.
Budżet: około 1020 słów (80 + 220 + 300 + 240 + 180), około 55 zdań, plus tabele.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

## Część 1: przebieg pomiarów (~80 słów)

### Akapit 1: kiedy, na czym, w jakiej kolejności (5 zdań, ~80 słów)
- Powiedz: jeden commit `main` z datą; kolejność: dryf 1 w tygodniu 1 → dryf 2 i eksport Mimira w tygodniu 5; inwentarz osobno; wynik → procedura → interpretacja; zapis sesji.
- Fakty: zapis sesji ([07-weryfikacja.md](zrodla/07-weryfikacja.md), temat 0); eksport przed 2027-02-15, bo retencja 90 dni zaczyna wtedy zacierać najstarsze próbki [wniosek]; harmonogram ([README.md](README.md), §4).
- Literatura: [do uzupełnienia] (luka 6: testowanie niezawodności).
- Nie pisz: mapy wymaganie → test (to [technologie.md](technologie.md), część 4); wyników.

## Część 2: inwentarz prywatności (~220 słów + tabela)

Sprawdza N1. Źródło: [07-weryfikacja.md](zrodla/07-weryfikacja.md), temat 1.

### Akapit 1: pytanie i procedura (6 zdań, ~115 słów)
- Powiedz: kto poza domem czyta każdą kategorię danych jawnie, kto widzi szyfrogram, kto metadane; odniesienie: chmurowy odpowiednik; wiersz tabeli = polecenie; ruch wychodzący 24 h z Hubble.
- Fakty: kopie `repokey` ([`borg-backup.sh`](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)); CrowdSec do Central API [nieznane do pomiaru]; w logach CT tylko `nerine.dev` i `*.nerine.dev` [wniosek].
- Literatura: [do uzupełnienia] (luka 6: suwerenność danych, inwentarz przepływu).
- Nie pisz: poleceń w akapicie; wyniku przed pomiarem.

### Akapit 2: wynik i kryterium (5 zdań, ~105 słów + tabela)
- Powiedz: co jawnie i do kogo; co jako szyfrogram; ruch spoza inwentarza; wynik wobec kryterium N1.
- Fakty: jawnie: Google (logowanie), Gravatar ([`authentik.tf`](../../../Terraform/apps/authentik.tf)), Discord, Cloudflare DNS ([`adguard.tf`](../../../Terraform/apps/adguard.tf)), relay poczty w OCI; hasło Borga w stanie w OCI + klucz u Hetznera = kto ma oba, odszyfruje kopie [wniosek]; repo publiczne bez sekretów; Hubble nie widzi hosta `carbon` [wniosek].
- Nie pisz: „dane nie opuszczają domu”; nazw hostów i adresu domowego.
- Kryterium N1 (autor, 2026-12-11): żadne treści jawnie u obcych; metadane (Google przy logowaniu, Cloudflare przy DNS) dozwolone, spisane, w ograniczeniach.

## Część 3: dryf (~300 słów + tabela)

Sprawdza F4, N3 i IaC z tytułu. Dwa przebiegi: tydzień 1 i tydzień 5 ([README.md](README.md), §4).

### Akapit 1: procedura (4 zdania, ~80 słów)
- Powiedz: dwa rooty, `plan -detailed-exitcode`, kod 0 = brak zmian; Argo CD: `app-of-apps` Synced i Healthy, zasoby poza Synced; żadnego `apply`.
- Fakty: flagi jak w CI ([`terraform.yaml`](../../../.github/workflows/terraform.yaml)); Degraded, gdy zasób nie-Synced ([`argocd-cm.yaml`](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml)); polecenia ([07-weryfikacja.md](zrodla/07-weryfikacja.md), temat 2).
- Literatura: `zajaczkowska-2025` (s. 37) — dryf w IaC; `opengitops-v1` (zasada 4) — ciągłe uzgadnianie.
- Nie pisz: poleceń linijka po linijce.

### Akapit 2: wynik (5 zdań, ~90 słów + tabela)
- Powiedz: kod wyjścia per root i przebieg; dodane / zmienione / usunięte z przyczyną; zasoby nie-Synced albo nie-Healthy; co zmieniło się między przebiegami.
- Fakty: Degraded przy wszystkim Synced to zwykle nieudany CronJob, nie dryf ([`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)).
- Nie pisz: „brak dryfu” przed planem.

### Akapit 3: przyczyny i interpretacja (3 zdania, ~60 słów)
- Powiedz: `Terraform/apps` może nie być czysty; wykryty dryf z przyczyną = F4 działa; wyjątki od GitOps: router, VM HA, host.
- Fakty: `pelican-sync` [nieznane po przypięciu providera], `adguard_config.main` nienaprawione ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 4); CI pada na blokadzie stanu, bez ponowienia ([`CLAUDE.md`](../../../CLAUDE.md)); 6 z 17 warstw poza kodem [wniosek] (B.2).
- Nie pisz: `apply` jako części pomiaru.
- Decyzja: naprawić przed pomiarem czy raportować kod 2 (pytanie 1).

### Akapit 4: co dryf mówi o IaC z tytułu (4 zdania, ~70 słów)
- Powiedz: kod 0 i Synced/Healthy w obu przebiegach = żywy stan opisany w repo; to jedyne sprawdzenie IaC w pracy; zgodność nie dowodzi, że kod zbuduje system od nowa; warstwy poza kodem dryf pomija.
- Fakty: odbudowa poza celem, IaC sprawdza dryf (decyzja 2026-12-11, [README.md](README.md), §0); warstwy z „nie” w kolumnie „Automatycznie?” (B.2) [wniosek].
- Literatura: `opengitops-v1` (zasada 4) — odesłanie do akapitu 1.
- Nie pisz: dryfu jako dowodu odbudowy; czasu odbudowy.

## Część 4: dostępność (~240 słów + tabela albo wykres)

Sprawdza N4, F1.

### Akapit 1: źródło i miara (4 zdania, ~70 słów)
- Powiedz: Mimir w tym samym klastrze; okres od pierwszej próbki do eksportu; SLI: odpowiedzi bez 5xx na Traefiku + gotowość podów i węzłów.
- Fakty: retencja 90 dni od 2026-12-01 ([`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc)); pierwsza próbka 2026-11-17 [pomiar 2026-12-11]; metryka `up` poza listą Alloya ([`alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy)); zapytania i eksport ([07-weryfikacja.md](zrodla/07-weryfikacja.md), temat 6).
- Literatura: `sre-workbook` (rozdz. 2, „What to Measure: Using SLIs”) — SLI jako stosunek dobrych żądań; `sre-book` (rozdz. 4) — SLO.
- Nie pisz: `up` jako miary.

### Akapit 2: luki i okna wyłączone (4 zdania, ~70 słów)
- Powiedz: luka = brak próbki ponad 2 min [wniosek]; wynik dolny i górny; luka ponad 15 min wyjaśniona; okna planowe osobno.
- Fakty: restart routera w poniedziałek 03:00 ([`CLAUDE.md`](../../../CLAUDE.md)); nocne zatrzymanie AdGuarda ([`home-backup/cronjob.yaml`](../../../Kubernetes/apps/home-backup/cronjob.yaml)), Traefik tego nie widzi.
- Nie pisz: luk pominiętych bez słowa.

### Akapit 3: wynik (4 zdania, ~65 słów + tabela albo wykres dzienny)
- Powiedz: dostępność dolna i górna per usługa; najdłuższa przerwa z przyczyną; wynik wobec N4; SLA chmury tylko jako tło.
- Literatura: [do uzupełnienia] (luka 6: SLA porównywalnej usługi, tylko jeśli porównujesz).
- Nie pisz: „wysoka dostępność” bez liczby.
- Decyzja: które usługi w tabeli (pytanie 3).

### Akapit 4: czego pomiar nie widzi (2 zdania, ~35 słów)
- Powiedz: awaria klastra = luka w danych; Traefik nie widzi łącza, routera, rekordu A; brak ruchu ≠ dostępność; okres ok. 2 miesięcy.
- Nie pisz: tego jako wniosku całej pracy (to [podsumowanie.md](podsumowanie.md), część 2).

## Część 5: awarie z historii (~180 słów)

Sprawdza N3, N4; F5 tylko negatywnie: żadna awaria nie zapisuje odtworzenia z kopii [wniosek] (B.6).

### Akapit 1: zasada doboru (2 zdania, ~30 słów)
- Powiedz: dwie awarie: objaw → przyczyna → naprawa (kod / ręcznie) → czas → wymaganie; czas z commitów to górna granica.
- Nie pisz: historii zmian (to [implementacja.md](implementacja.md), część 7).
- Decyzja: trzecia awaria tylko kosztem innej części (pytanie 2).

### Akapit 2: kubelet na wszystkich węzłach, 2026-08-19 (4 zdania, ~75 słów)
- Powiedz: jedna wartość w konfiguracji → kubelet w pętli na 3 węzłach → klaster i DNS w dół → naprawa w kodzie + `apply` z obejściami; IaC = awaria wszędzie naraz.
- Fakty: [`ed3641f`](https://github.com/ThePhaseless/Interstellar/commit/ed3641f) 15:21 → [`59abe12`](https://github.com/ThePhaseless/Interstellar/commit/59abe12) 17:10, ok. 1 h 50 min górnej granicy [wniosek]; obejścia ([`CLAUDE.md`](../../../CLAUDE.md)).
- Nie pisz: „przestój 1 h 50 min” jako pomiaru.

### Akapit 3: konflikt IP z DHCP, 2026-09-21/22 (4 zdania, ~75 słów)
- Powiedz: objawy na węźle, przyczyna poza kodem (dekoder TV z tym samym IP); naprawa ręczna na routerze; granica IaC.
- Fakty: [`9903e08`](https://github.com/ThePhaseless/Interstellar/commit/9903e08); potwierdzenie po restarcie ([`67466a5`](https://github.com/ThePhaseless/Interstellar/commit/67466a5)); ok. 32 h, przed okresem Mimira [wniosek].
- Nie pisz: modelu routera ani diagnostyki krok po kroku.

## Pytania do autora

1. Dryf: czy przed pomiarem naprawiasz `pelican-sync` i `adguard_config.main`, czy mierzysz stan obecny i opisujesz kod 2?
2. Czy dodajesz trzecią awarię: CrowdSec 2026-12-02 → 12-06 ([`f2d78ea`](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea), scenariusze z logów milczały 3,5 dnia) albo CI 2026-12-01 ([`10dc12a`](https://github.com/ThePhaseless/Interstellar/commit/10dc12a), apply nie ponowiony)?
3. Które usługi pokazujesz w tabeli dostępności?
4. Co zginęło przy odtworzeniu `app-of-apps` przed 2026-03-07 i kiedy ([`4f47a7b`](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b) zapisuje tylko regułę)?

## Rysunki i tabele

Inwentarz (część 2); dryf, dwa przebiegi (część 3); dostępność per usługa albo wykres dzienny SLI (część 4). Kolumny: [07-weryfikacja.md](zrodla/07-weryfikacja.md), „Rysunki i tabele do przygotowania”.
