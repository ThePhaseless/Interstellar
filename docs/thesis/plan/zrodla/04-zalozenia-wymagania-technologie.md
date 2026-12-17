# Ściąga: Założenia metodyczne (wymagania, założenia, technologie, metoda weryfikacji)

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [technologie.md](../technologie.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): wymagania funkcjonalne i niefunkcjonalne wyprowadzone z cech i kryterium z części 02; założenia i ograniczenia; kryteria wyboru technologii; wybór technologii z alternatywami i powodem odrzucenia; metoda weryfikacji (który pomiar sprawdza które wymaganie).
- Granice z innymi częściami:
  - cel, cechy do odtworzenia, kryterium kosztu, zakres i wyłączenia: opisane w [plan/02](02-cel-i-zakres.md), sekcja „Ustalenia autora”; tu tylko jako wejście do wymagań;
  - definicje (IaC, GitOps, repatriacja, RTO/RPO, 3-2-1, zero trust, TCO, SLI/SLO): [plan/03](03-przeglad-literatury.md);
  - architektura (warstwy, droga żądania, przepływ zmiany): [plan/05](05-projekt.md);
  - jak narzędzia wdrożono, kolejność budowy, historia E1–E5: [plan/06](06-implementacja.md) (historia narzędzi: temat 4); tu tylko „dlaczego to, a nie tamto”;
  - procedury testów, tabele wyników, interpretacja: [plan/07](07-weryfikacja.md); wyliczenie kosztów: [plan/08](08-koszty.md).
- Wymagania formalne:
  - [Z100] §7 ust. 1 pkt 1: założenia metodyczne to osobny element pracy inżynierskiej [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2, wiersz 11];
  - [DOD]: założenia przed rozwiązaniem „nie są częścią opcjonalną”; wszystkie wybory uzasadnione; elementów nie mieszać ani nie powtarzać; rozdział nie ma jednego podrozdziału, bez 4. poziomu nagłówków [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2, §3];
  - [U1], [U2]: wymagania funkcjonalne i niefunkcjonalne, ograniczenia, wybór technologii z porównaniem, metoda weryfikacji; opis powszechnych narzędzi „jak w dokumentacji” to zbędna objętość; każdy test w weryfikacji wraca do wymagania z tej części [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4].
- Objętość: patrz [plan/README.md](../README.md) §2. Plik: dziś częściowo [`chapters/technologie.md`](../../chapters/technologie.md); osobny plik zależy od układu ustalonego z promotorem [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 1, §9].
- Stan repo: `main` na [`cf37e429`](https://github.com/ThePhaseless/Interstellar/commit/cf37e429) (2026-12-08); komponenty opisane na tym commicie [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md), nagłówek]. Temat 3 pkt 2 (sekrety) i temat 9 pomiar 2 uzupełnione o stan po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)), sprawdzony na drzewie roboczym gałęzi `repo-cleanup`.
- Oznaczenia jak w KB: [plik], [commit], [PR] sprawdzone w repo; [wniosek] to rozumowanie autora bazy, nie motyw autora projektu; [nieznane] repo nie mówi; [od autora] wartość albo motyw, który podajesz ty (lista „Od ciebie” na końcu).

## Tematy, w kolejności pisania

### Temat 1 — hasła: punkt wyjścia, cechy z części 02, wymagania odtworzone po fakcie

Punkty do napisania:

1. Wejście z [plan/02](02-cel-i-zakres.md) „Ustalenia autora” (2026-12-08), w kolejności ważności:
   - cecha 1 prywatność („przede wszystkim”);
   - cecha 2 odtwarzalność;
   - cechy 3 i 4: dostępność i trwałość danych („ważne do opanowania”);
   - cecha 5 bezpieczeństwo dostępu: według autora „daje już podejście” (architektura), ale dostaje test (pomiar 7) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 7];
   - kryterium K: koszt utrzymania nie większy niż 2 × suma subskrypcji o podobnym efekcie; składniki według autora: prąd, czas, zdalny magazyn kopii.
2. Zasada wyprowadzenia: każde wymaganie z tematów 2–3 ma kolumnę „z cechy” (1–5 albo K), kryterium akceptacji, źródło i test. Wymaganie bez cechy wypada albo przechodzi do opisu jako cecha systemu [U1].
3. Wymagania powstają po budowie (rekonstrukcja ex post): repo nie ma dokumentu wymagań; jedyne zapisane cele to plan migracji z [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666) (2025-12-17: „immutable, API-driven”, „GitOps with ArgoCD”) [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.6, §2.12]. Jak to zaznaczyć w pracy: „Od ciebie” pkt 1.
4. Wartości docelowe: z repo i od autora są tylko 2 × subskrypcje (K), dobowa kopia i próg alertu 36 h (N5), retencja 90 dni Mimira (N7). Reszta (RTO, kroki ręczne, RPO na klasę danych, SLO, kryterium prywatności) to [od autora]; nie wpisywać liczb z ściągi jako decyzji.
5. Literatura do tego tematu: [U1], [U2] (wymagania i ich test) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4]; motywy repatriacji (koszt, kontrola, prywatność i suwerenność danych, lock-in), dane rynkowe dotyczą firm, nie domów [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Motywy repatriacji”].

Tabela:
- Tab. „cecha z części 02 → wymagania (ID) → pomiar” (dane: tematy 2, 3, 9).

### Temat 2 — hasła: wymagania funkcjonalne (co system robi)

Kolumna „Test”: numer pomiaru z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6] i temat w [plan/07](07-weryfikacja.md) albo [plan/08](08-koszty.md). Źródła tylko ze sprawdzonej listy [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]; treści książki Morrisa i tekstu Walkera nie sprawdzono (tam samo), więc w tematach 2–3 to tylko kierunek do lektury.

| ID | Wymaganie (hasło) | Z cechy | Kryterium akceptacji | Źródło | Test |
| --- | --- | --- | --- | --- | --- |
| F1 | zamienniki wybranych usług chmurowych działają w domu | K, 1 | każda usługa z listy „w zakresie” ma działający zamiennik pod `*.nerine.dev`; lista [od autora] | Roslan i in. 2026, Tablan, Olariu 2025 (repatriacja częściowa) | §6 pkt 6, 7; [plan/08](08-koszty.md) temat 6; [plan/07](07-weryfikacja.md) temat 7 (tabela hostów) |
| F2 | dostęp z internetu tylko po uwierzytelnieniu, z jawną listą wyjątków | 5, 1 | każdy host poza listą wyjątków bez sesji: 401 (klient spoza przeglądarki) albo 302 do `auth.nerine.dev` (przeglądarka) | NIST SP 800-207 §2.1 | §6 pkt 7; [plan/07](07-weryfikacja.md) temat 7 pkt 1, 3 |
| F3 | dostęp do usług według grup użytkowników | 5, 1 | konto bez grupy nie dostaje dostępu do usługi grupy [wniosek: kryterium do zatwierdzenia] | NIST SP 800-207 §2.1 | §6 pkt 7; [plan/07](07-weryfikacja.md) temat 7 pkt 5 (konto spoza grup, potem w `watchers`) |
| F4 | administracja (API Kubernetesa, Talos, Proxmox, SSH) tylko przez tailnet | 5 | skan z zewnątrz pokazuje tylko porty 80, 443 i 25565–25600 [wniosek z przekierowań routera] | NIST SP 800-207 §2.1 | §6 pkt 7; [plan/07](07-weryfikacja.md) temat 7 pkt 1, 5 |
| F5 | odtworzenie platformy z repozytorium (VM, Talos, klaster, aplikacje, konfiguracja aplikacji) | 2 | odbudowa S2 (albo S1) kończy się walidacją z `SETUP.md` i działaniem usług kontrolnych | Morris, *Infrastructure as Code*; OpenGitOps v1.0.0; Humble, Farley 2010 | §6 pkt 1; [plan/07](07-weryfikacja.md) temat 3 |
| F6 | stan rzeczywisty zgodny z repo, dryf wykrywany i cofany | 2 | `terraform plan -detailed-exitcode` = 0 w obu rootach na czystym `main`; `app-of-apps` Synced/Healthy | OpenGitOps v1.0.0; Morris (dryf); Fowler „SnowflakeServer” | §6 pkt 4; [plan/07](07-weryfikacja.md) temat 2 |
| F7 | kopia danych użytkowników poza domem | 4, 2 | każda rodzina archiwów z listy „z kopią” ma archiwum młodsze niż próg (N5) | Ruggiero, Heckathorn 2012 (3-2-1) | §6 pkt 3; [plan/07](07-weryfikacja.md) temat 5 |
| F8 | odtworzenie danych aplikacji z kopii | 4, 2 | wartości kontrolne przed i po równe (liczba zdjęć Immicha, użytkowników Authentika) | Google SRE rozdz. 26 | §6 pkt 2; [plan/07](07-weryfikacja.md) temat 4 |
| F9 | powiadamianie o awariach kopii, dysków, węzłów | 3, 4 | [od autora]: wymaganie z testem czy cecha | brak | brak w §6 i w [plan/07](07-weryfikacja.md): alert opisany w temacie 5 pkt 5, bez testu (luka, temat 9) |

Punkty do napisania (fakty do każdego wiersza):

1. F1, zamienniki [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1], [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §3]:
   - VOD i Plex Pass → Jellyfin + *arr + Seerr (od [`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5), 2024-01-15); Zdjęcia Google / iCloud+ → Immich (od [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719), 2026-02-01); udostępnianie z Google Drive / Dropbox → copyparty, clips-sftp (bez klienta synchronizacji [wniosek]); NextDNS → AdGuard Home; chmury Tuya/Aqara, Nabu Casa → Home Assistant + ZHA; hosting gier / Realms → Pelican (od [`4c6442c`](https://github.com/ThePhaseless/Interstellar/commit/4c6442c), 2026-12-01);
   - c-oop zastępuje edytory online (Replit, OnlineGDB) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.21];
   - bez odpowiednika w chmurze: Pagewire (druk i skan), *arr pomocnicze (Prowlarr, Byparr, Recyclarr, Decluttarr) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §3];
   - które usługi są w zakresie, w tym *arr: decyzja w [plan/02](02-cel-i-zakres.md) temat 3; zastrzeżenie prawne o stosie mediów: [plan/02](02-cel-i-zakres.md), [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md)].
2. F2, F3, droga żądania i wyjątki [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1, §12.2]:
   - forward-auth (`authentik`): 15 hostów `add`, `argocd`, `bans`, `bazarr`, `dns`, `files`, `games`, `grafana`, `longhorn`, `print`, `prowlarr`, `qbittorrent`, `radarr`, `sonarr`, `traefik`; klient spoza przeglądarki dostaje od 2026-12-06 `401` z `WWW-Authenticate: Basic realm="authentik"` (wtyczka [`authentik-challenge`](../../../../Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go)) [plan/07](07-weryfikacja.md) temat 7;
   - wyjątki: `auth.nerine.dev` i apeks (z definicji), `watch` (Jellyfin) i `photos` (Immich) tylko własne OIDC, `c-oop` publiczny [plik [`Kubernetes/apps/c-oop/ingress.yaml`](../../../../Kubernetes/apps/c-oop/ingress.yaml)], anonimowy odczyt `/public`, `/personal/public` w copyparty (`skip_path_regex`) [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)], trasy `games` dla `ClientIP(10.244.0.0/16)`, `scan` jako przekierowanie na `print`;
   - od 2026-08-21 brak ograniczeń po IP (`private-chain`, `tailscale-only` usunięte), dostęp zależy tylko od tożsamości [commit [`cf4cbd6`](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6)];
   - grupy: `admins`, `vips`, `watchers`, `writers`, `photos`, `gamers`; panele wspólnego `private-proxy` dla `vips` i `admins`, panel banów tylko `admins`; kafelki w bibliotece Authentika z powiązań polityk [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §8.4, §12.3];
   - logowanie tylko kontem Google („Google-only authentication flow”) [commit [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec), 2026-02-24]; tożsamość zostaje w chmurze (wiersz w inwentarzu N1).
3. F4, dostęp administracyjny [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.3]: przez Tailscale API Kubernetesa (API-proxy operatora), API Talosa (50000), Proxmox (22, 8006), SSH, DNS [plik [`Tailscale/policy.hujson`](../../../../Tailscale/policy.hujson)]; panele WWW (Argo CD, Longhorn, Grafana, Traefik, AdGuard) idą drogą publiczną za Authentikiem, nie przez tailnet (pytanie „Od ciebie” pkt 6); router przekazuje 80/443 na `192.168.1.11` i 25565–25600 TCP/UDP na `192.168.1.13` [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1].
4. F5, warstwy odtwarzane z gita i ręczne [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.2]: automatycznie: VM i Talos, Cilium i Argo CD (ten sam `terraform apply` [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)]), Tailscale, Cloudflare, sekrety generowane, Oracle, Hetzner, zmienne GitHub, aplikacje (Argo CD), konfiguracja aplikacji (`Terraform/apps`, krok E uruchamiany ręcznie); ręcznie: instalacja Proxmoxa, pule ZFS, mapowania PCI/USB, 17 sekretów ręcznych, VM Home Assistanta, router. Kroki budowy: [plan/06](06-implementacja.md) temat 2 (nie powtarzać tutaj).
5. F6, mechanizmy: `app-of-apps` z `automated: {prune: true, selfHeal: true}` i ponawianiem bez limitu (`retry: {limit: -1, refresh: true}`) [plik [`Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)]; Terraform w CI: plan, a na `main` apply niepustego planu [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §1.3 pkt 5]. Odstępstwa od GitOps: Terraform w CI w modelu push, także dla Ciliuma i Argo CD, które instaluje i aktualizuje Terraform [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „GitOps”]. Dryfu hosta (Ansible) pomiar 4 nie obejmuje; `ansible-playbook --check` jako dodatek: pytanie w [plan/02](02-cel-i-zakres.md) temat 3.
6. F7, F8, zakres kopii [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.5]: 9 CronJobów borg (03:00–04:45) do jednego repozytorium na Hetznerze: zdjęcia Immicha, `personal-pvc`, dumpy Postgresa Immicha i Authentika, PVC obserwowalności, Traefika (z `acme.json`), CrowdSec, *arr i Jellyfina, AdGuarda, panelu Pelicana; retencja 7/4/6, migawki Storage Boxa w niedzielę, maks. 10. Bez kopii: `/Storage/Media`, `clips-sftp-state`, `pagewire-data`, `crowdsec-web-ui-data`, PVC serwerów gier, VM HA, `/etc/pve`, router. Repo nie ma śladu próbnego odtworzenia [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.5].
7. F9, mechanizmy: 22 reguły alertów Grafany, m.in. „Backup Not Succeeding” (`(time() - kube_cronjob_status_last_successful_time{cronjob=~".*backup.*"}) / 3600 > 36`), „Node Not Ready”, „Longhorn Volume Degraded”, „Certificate Expiring Soon”, „Traefik High 5xx Error Rate”; punkty kontaktu Discord i e-mail [plik [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml)]; niezależne od klastra tylko smartd/ZED → Discord [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §9].

### Temat 3 — hasła: wymagania niefunkcjonalne (jakie mają być cechy)

Kolumny jak w temacie 2: „§6” i „§5” to sekcje [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md)].

| ID | Wymaganie (hasło) | Z cechy | Kryterium akceptacji | Źródło | Test |
| --- | --- | --- | --- | --- | --- |
| N1 | dane użytkowników przechowywane i przetwarzane w domu; to, co wychodzi, jest spisane i szyfrowane albo ograniczone do metadanych | 1 | inwentarz przepływów: dla każdego przepływu poza dom znane dane, odbiorca, kraj, szyfrowanie; wyjątki zaakceptowane przez autora [od autora] | Data Act (UE) 2023/2854; TSUE C-311/18 (Schrems II); Opara-Martins i in. 2016 | brak w §6; [plan/07](07-weryfikacja.md) temat 1 |
| N2 | żadna wartość sekretu w repozytorium; sekrety z jednego źródła poza klastrem | 1, 5, 2 | skan historii gita bez sekretów od daty [od autora]; brak `kind: Secret` z wartościami w `Kubernetes/` [wniosek: kryterium do zatwierdzenia] | brak w §5 | częściowo [plan/07](07-weryfikacja.md) temat 1 pkt 3.3 (sekrety w stanie Terraformu); skan historii gita: luka, temat 9 |
| N3 | czas odtworzenia platformy (RTO) | 2 | RTO całkowite ≤ [od autora]; czasy faz zmierzone | NIST SP 800-34 Rev. 1 §3.2.1 | §6 pkt 1; [plan/07](07-weryfikacja.md) temat 3 |
| N4 | mało kroków ręcznych przy odbudowie | 2 | liczba kroków ręcznych ≤ [od autora], z podziałem „z runbooka” / „improwizacja” | Morris; Fowler „SnowflakeServer” | §6 pkt 1, 4; [plan/07](07-weryfikacja.md) tematy 2, 3 |
| N5 | ograniczona utrata danych (RPO) dla każdej klasy danych | 4 | wiek najnowszego archiwum ≤ RPO klasy [od autora]; w repo: kopia co dobę, alert po 36 h | NIST SP 800-34 Rev. 1 §3.2.1 | §6 pkt 3; [plan/07](07-weryfikacja.md) temat 5 |
| N6 | strategia kopii oceniona względem 3-2-1 | 4 | tabela kryterium / stan zmierzony / odstępstwo z uzasadnieniem | Ruggiero, Heckathorn 2012 | §6 pkt 3; [plan/07](07-weryfikacja.md) temat 5 |
| N7 | dostępność usług | 3 | SLO [od autora]; dostępność z danych Grafany/Mimira za okres pomiaru | Google SRE rozdz. 4 | §6 pkt 8; [plan/07](07-weryfikacja.md) temat 6 |
| N8 | segmentacja w klastrze: do podów aplikacji tylko Traefik i wymienione pody | 5 | każdy wiersz `netpol-matrix.sh` zgodny z oczekiwanym | NIST SP 800-207 §2.1 | §6 pkt 7; [plan/07](07-weryfikacja.md) temat 7 pkt 4 |
| N9 | koszt utrzymania ≤ 2 × suma subskrypcji o podobnym efekcie | K | `K_dom ≤ 2 × K_chmura`, składniki [od autora] | Walker 2009; Kashef, Altmann 2011 | §6 pkt 5, 6; [plan/08](08-koszty.md) tematy 1, 2, 5–7 |
| N10 | utrzymywalność: wersje przypięte, aktualizacje automatyczne i testowane | 2 | [od autora]: wymaganie czy cecha | brak w §5 | brak w §6; pośrednio pomiar 4 |

Punkty do napisania:

1. N1, prywatność (cecha 1; autor 2026-12-08: wymaganie, najważniejsze). Fakty do inwentarza przepływów:
   - w domu: media, zdjęcia, pliki, zapytania DNS (AdGuard), automatyka (HA + ZHA), bazy aplikacji na Longhornie [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1];
   - kopie: Borg `--encryption=repokey` [plik [`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)], cel Storage Box w lokalizacji `fsn1` [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf), `hetzner_storagebox_location`] (kod `fsn1` to Falkenstein, Niemcy: „DE Falkenstein `fsn1`” na stronie lokalizacji Hetzner Cloud [źródło: https://docs.hetzner.com/cloud/general/locations/, dostęp 2026-12-08]; że Storage Box używa tych samych kodów [wniosek]); do odczytu wystarcza passphrase z Bitwardena [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.3 pkt 4];
   - tożsamość: logowanie wyłącznie kontem Google [commit [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec)]; motyw [od autora];
   - sekrety: Bitwarden SM pod `https://api.bitwarden.com` [plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf), l. 2–3]; Bitwarden ma regiony US i UE, region UE używa `api.bitwarden.eu` [źródło: https://bitwarden.com/help/server-geographies/, dostęp 2026-12-08], więc sekrety są w regionie US [wniosek];
   - stan Terraformu i VPS: OCI, region w sekrecie `oci-config`, w repo go nie ma [nieznane] [plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf), l. 225];
   - DNS publiczny: rekordy w Cloudflare `proxied = false`, ruch nie przechodzi przez Cloudflare [commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), 2026-08-21];
   - koordynacja tailnetu: serwer Tailscale zamknięty, SaaS [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §7, tabela alternatyw];
   - powiadomienia: webhooki Discorda z *arr, Authentika i Grafany [plik [`Terraform/apps/servarr.tf`](../../../../Terraform/apps/servarr.tf)], [plik [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml)]; poczta wychodząca przez OCI Email Delivery [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2];
   - konfiguracja: repozytorium publiczne (`visibility: PUBLIC`) [wniosek: `gh repo view` 2026-12-08]; sekrety poza repo (N2);
   - otwarte: czy telefony robią kopię zdjęć też do Google/iCloud, czy urządzenia Tuya/Aqara są nadal w chmurze producenta (patrz „Od ciebie”).
2. N2, sekrety: dwa projekty Bitwarden SM, ESO z `ClusterSecretStore` `bitwarden-store` i `bitwarden-store-generated`, hasła losowane w Terraformie [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §8]; od PR porządków z 2026-12-11 także klucze API Sonarra, Radarra i Prowlarra (`random_bytes`), a 17 sekretów ręcznych Terraform tylko czyta; ESO ma własne konto maszynowe z samym odczytem [plik [`Terraform/secrets.tf`](../../../../Terraform/secrets.tf)], [plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf)], [plik [`SETUP.md`](../../../../SETUP.md)]; pre-commit `detect-private-key` [plik [`.pre-commit-config.yaml`](../../../../.pre-commit-config.yaml)]; dwa wycieki do gita w historii: pliki `DMZ/Docker/Compose/envs/.env.*` (Authelia, LDAP, Traefik, bot Discord) usunięte tego samego dnia, 2024-02-26 („remove currently set envs”) [commit [`d68685f`](https://github.com/ThePhaseless/Interstellar/commit/d68685f)] oraz dane uwierzytelniające i hasło AdGuarda usunięte w [`c3bd45f`](https://github.com/ThePhaseless/Interstellar/commit/c3bd45f) (2026-08-13) [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §8 „Co zastąpił”]. Usunięcie z `main` nie usuwa z historii publicznego repo [wniosek]; czy wartości zrotowano: [od autora].
3. N3, N4: definicje RTO/RPO z NIST SP 800-34 Rev. 1 §3.2.1, s. 17 (cytować w [plan/03](03-przeglad-literatury.md), tu tylko wartość docelowa); scenariusze S1–S4 i rekomendacja „S1 i S2 naprawdę, S3 na zapasowych dyskach albo opisowo, S4 analitycznie” [wniosek KB] [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.8]; statyczna liczba kroków runbooka (kroki A–E, w klastrze ręcznie tylko krok E z `Terraform/apps`, 17 sekretów ręcznych, kroki ręczne hosta): [plan/06](06-implementacja.md) temat 2 pkt 3–8, 10.
4. N5, N6: RPO do ~24 h dla danych z kopią [wniosek, KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.5]; biblioteka mediów bez kopii (BX11 1 TB wobec ok. 10,77 TiB puli), RPO = cała biblioteka [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.5]; strefa czasowa CronJobów nieustawiona [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.5]; ocena „raczej 2-2-1” to [wniosek] [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §7 „Ocena względem 3-2-1”]; lokalnie ZFS RAIDZ1 na `Storage` i 3 repliki Longhorna (PVC używają tylko klasy `longhorn`), ale wszystkie repliki i etcd na jednym `rpool` [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.1].
5. N7, dostępność (cecha 3, pomiar nie jest już opcjonalny): autor wybrał pomiar z Grafany zamiast osobnej sondy (2026-12-08) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8]; Mimir trzyma metryki 90 dni (`compactor_blocks_retention_period: 90d`) [plik [`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../../Kubernetes/bootstrap/observability/config/mimir.yaml)], Loki 720 h [plik [`Kubernetes/bootstrap/observability/config/loki.yaml`](../../../../Kubernetes/bootstrap/observability/config/loki.yaml)]; ograniczenia metody: brak próbek przy awarii klastra, metryki Traefika nie widzą łącza, routera ani DNS, eksport przed upływem 90 dni, okna testów odbudowy poza wynikiem [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8]; cotygodniowy restart routera w poniedziałek 03:00 [plik [`CLAUDE.md`](../../../../CLAUDE.md), gotcha DHCP].
6. N8: default-deny ingress w `media`, `utilities`, `home`, `printing`, `pelican` [plik [`Kubernetes/apps/networkpolicies/`](../../../../Kubernetes/apps/networkpolicies/media.yaml)]; panele w innych przestrzeniach nazw (Argo CD, Longhorn, Grafana) tylko z politykami z chartów albo bez [wniosek KB] [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12.1 krok 8]; płaska sieć podów pozwalała z dowolnego poda ustawić w qBittorrencie program uruchamiany po pobraniu i podszyć się pod grupę `admins` w copyparty [commit [`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281)], [commit [`d390292`](https://github.com/ThePhaseless/Interstellar/commit/d390292)] [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.24]; egzekwowanie wprowadził [PR #563](https://github.com/ThePhaseless/Interstellar/pull/563); egzekwuje Cilium (od 2026-12-01).
7. N9, koszt (kryterium K): metoda `K_dom = K_e + K_a + K_u` wobec `K_chmura` [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.4]; pomiar mocy (2026-11-07 → 2026-12-08: 84,85 kWh, 113,9 W z licznika, ok. 998 kWh/rok; czerwcowe 147,4 W i 130,2 W to wcześniejszy pomiar innej encji, `sensor.serwer_current_consumption`) jest wejściem do `K_e` i nie dostaje osobnego wymagania [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1]; wyliczenie, ceny, wrażliwość: [plan/08](08-koszty.md). Rozbieżność składników: zob. „Sprzeczności” w temacie 9.
8. N10: Renovate scala grupę non-major automatycznie po 3 dniach od wydania (preset autora `ThePhaseless/renovate-config`: `minimumReleaseAge: 3 days`) [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §8]; minor i major Kubernetesa, Ciliuma i wtyczki bouncera czekają na człowieka [plik [`renovate.json5`](../../../../renovate.json5)]; wersje narzędzi przypięte w [`mise.lock`](../../../../mise.lock) poza `kustomize = "latest"` [plan/06](06-implementacja.md) temat 1 pkt 3; wersje chartów przypięte w `kustomization.yaml`; podbicie Talosa z Renovate nie zastosowane przez CI (blokada stanu, 2026-12-01) [plik [`CLAUDE.md`](../../../../CLAUDE.md), gotcha „Terraform CI on `main` can fail”].

Pytania przekrojowe (do decyzji, nie do tekstu): które wiersze bez testu (F9, N2 poza stanem Terraformu, N10) dostają test, a które przechodzą do opisu jako cecha.

### Temat 4 — hasła: założenia, ograniczenia, granice

| Założenie / ograniczenie | Fakt | Skutek dla wymagań | Do decyzji |
| --- | --- | --- | --- |
| jeden host fizyczny | 3 węzły Talos, etcd i wszystkie repliki Longhorna na jednym lustrze `rpool` [commit [`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.1] | N7: awaria sprzętu wyłącza wszystko; repliki chronią przed utratą VM, nie hosta | 3 control-plane na jednym hoście: „Od ciebie” |
| ochrona przed utratą hosta tylko przez git + Borg | [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.1] | F5, F7: S3 tylko opisowo albo na zapasowych dyskach, S4 analitycznie [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.8] | wariant testu: [plan/02](02-cel-i-zakres.md) |
| łącze domowe z publicznym, dynamicznym IP | 80/443 osiągalne z zewnątrz (sprawdzone 2026-08-21 z `compute`); `cloudflare-ddns` aktualizuje rekordy A [plik [`CLAUDE.md`](../../../../CLAUDE.md), gotcha Orange; data pomiaru od PR porządków z 2026-12-11 już nie w gotchy, tylko w [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §3.2]] | F2, N7: awaria łącza = niedostępność, której Grafana nie widzi | CGNAT w 2024: tło dla [plan/01](01-wstep.md) |
| router konsumencki poza IaC | przekierowania, pula DHCP `.180–.253`, restart w poniedziałki 03:00 tylko w opisie [plik [`CLAUDE.md`](../../../../CLAUDE.md)] | F5: warstwa ręczna | czy zapisana poza repo: „Od ciebie” |
| brak split-horizon DNS | od 2026-12-02 LAN też przez hairpin NAT; bez internetu LAN nie rozwiąże nazw [commit [`5765f4f`](https://github.com/ThePhaseless/Interstellar/commit/5765f4f)], [plik [`CLAUDE.md`](../../../../CLAUDE.md)] | N7: dostępność w LAN zależy od łącza | |
| korzenie zaufania w chmurze | `BWS_ACCESS_TOKEN`, konto Bitwarden, bucket stanu OCI, passphrase Borg, GitHub [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.3] | F5, F8: bez nich brak odbudowy; N1: część danych dostępowych u dostawców | kopia offline: „Od ciebie” |
| co świadomie zostaje w chmurze | Google (tożsamość), poczta, OCI, Hetzner, Cloudflare, Tailscale, Bitwarden, GitHub, Discord [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2] | N1: lista wyjątków; „częściowa” w tytule | motyw Google: „Od ciebie” |
| biblioteka mediów bez kopii | BX11 1 TB wobec ok. 10,77 TiB [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.5] | N5: RPO = cała biblioteka | „Od ciebie” |
| darmowe plany dostawców | Always Free OCI 2 OCPU / 12 GB od 2026-06-15 [niepotwierdzone: strony Oracle tej daty nie podają], a `compute` ma 4 OCPU / 24 GB [KB [technologie/01](../../knowledge-base/technologie/01-platforma-i-orkiestracja.md) §7], [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2] | N9: koszt usług; ryzyko dostawcy | tryb konta: „Od ciebie” |
| użytkownicy zaufani | brak limitów zasobów serwerów gier, bo „jeden węzeł i zaufani użytkownicy” [commit [`cb3c984`](https://github.com/ThePhaseless/Interstellar/commit/cb3c984)]; większość podów BestEffort [plik [`.kube-linter.yaml`](../../../../.kube-linter.yaml)] | F3: model zagrożeń bez złośliwego użytkownika [wniosek] | liczba użytkowników: „Od ciebie” |

Co cytować: NIST SP 800-34 Rev. 1 §3.2.1 (RTO/RPO); Ruggiero, Heckathorn 2012 (3-2-1) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

### Temat 5 — hasła: kryteria wyboru technologii

Punkty do napisania:

1. Kryteria i wymaganie, z którego wynikają:
   - L licencja (otwarta, bez opłat, bez zmiany warunków przez jednego dostawcę) ← K, cecha 1 (kontrola); literatura: Opara-Martins i in. 2016 (vendor lock-in);
   - D deklaratywność (stan opisany w gicie, sterowanie z Terraformu lub Argo CD) ← F5, F6, cecha 2; literatura: Morris (deklaratywne a imperatywne; treści książki nie sprawdzono [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5]), OpenGitOps;
   - K koszt (opłaty licencyjne i usług, zużycie zasobów jednego hosta) ← N9;
   - U nakład utrzymania (osobny serwer do utrzymania, stan projektu, czas autora) ← N10, składnik „czas” w N9;
   - P prywatność (gdzie leżą dane, kto je widzi) ← N1;
   - dodatkowe z tabel alternatyw KB: O działanie przy awarii domu (dla usług zewnętrznych) ← F5; R ryzyko dostawcy ← L.
2. Fakty o ryzyku dostawcy (materiał do L i R): Broadcom zakończył licencje wieczyste VMware (2023-12-11; komunikat znany z wyniku wyszukiwania, strony nie pobrano) [KB [technologie/01](../../knowledge-base/technologie/01-platforma-i-orkiestracja.md) §3]; HashiCorp przeszedł na BSL 1.1 (2023-08-10), IBM zamknął przejęcie 2025-02-27 [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §3]; Oracle obciął Always Free (2026-06); Yardi Systems kupiła Sidero Labs, twórcę Talosa (2026-09) [KB [technologie/01](../../knowledge-base/technologie/01-platforma-i-orkiestracja.md) §4, §9 pkt 5]; Weaveworks (sponsor Fluxa) ogłosił zamknięcie 2024-02-05 [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §6]; OpenAI ogłosiło zamiar przejęcia Astral (uv) 2026-03-19 [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.40].
3. Które kryterium rozstrzygało, wiadomo tylko z zapisów w repo (typ dowodu „commit”, „PR”, „repo” w tematach 6–8). Licencja nie przeważyła co najmniej raz: dwa epizody OpenTofu, za każdym razem powrót na Terraform (BUSL) tego samego dnia [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.31]; czy L było twarde czy miękkie: „Od ciebie”.
4. Odziedziczone, nie wybrane na nowo [wniosek KB]: Traefik od compose (2024) i k3s [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.15]; Cloudflare od pierwszego commita [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.43]; Jellyfin, Sonarr, AdGuard od 2024-01-15 [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.1, §2.3, §2.16].

Tabela:
- Tab. kryteriów: kryterium, definicja, wymaganie źródłowe, jak oceniane (fakt / [wniosek]).
- Macierz komponent × kryterium (temat 6, tabela licencji; komórki D, K, U, P tylko z faktem z KB, reszta puste albo [wniosek]).

### Temat 6 — hasła: wybór technologii platformy (host, klaster, sieć, dostęp)

Kolumna „Dowód” dotyczy powodu odrzucenia danej alternatywy: commit / PR / repo (zapisany powód), KB (ustalenie z bazy), [wniosek] (nikt nie zapisał; kompromis z dokumentacji), [nieznane]. Każdy wiersz z samym [wniosek] wymaga twojego motywu („Od ciebie” pkt 13). Kolumna „Kryt.”: litery z tematu 5, przypisanie ściągi [wniosek], do potwierdzenia.

| Warstwa | Wybrane | Alternatywa | Powód odrzucenia | Dowód | Kryt. |
| --- | --- | --- | --- | --- | --- |
| hypervisor | Proxmox VE [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.1] | XCP-ng + XO | brak LXC, osobny interfejs; Proxmox ma ZFS i NFS na tym samym hoście | [wniosek] | U |
| | | ESXi | licencje Broadcomu, darmowy ESXi z limitem 8 vCPU na VM, brak darmowej wersji 9.0 | [wniosek] | L, K, R |
| | | bez hypervisora | 3 control-plane = 3 maszyny; NFS, ZFS, HA i tak potrzebują hosta | [wniosek] | K |
| system węzłów | Talos Linux [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.6] | k3s w LXC | plan migracji: „Manual configuration” → „immutable, API-driven” | commit [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666) | D, U |
| | | kubeadm, Flatcar, RKE2 | system pod spodem do utrzymania; Flatcar bez Kubernetesa; RKE2 wyższe minimum RAM | [wniosek] | U, K |
| orkiestracja | Kubernetes [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.7] | docker-compose | motyw przejścia [nieznane]; jeden host, brak samonaprawiania na poziomie klastra | [wniosek] | D |
| | | Swarm, Nomad | mały ekosystem (Swarm); BUSL 1.1 i brak operatorów/CSI (Nomad) | [wniosek] | L, U |
| CNI, kube-proxy, NetworkPolicy | Cilium [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.8] | Flannel + kube-network-policies + kube-proxy | tabela „Before/After”: utrata IP klienta przy SNAT, zalew logów `--v=2`, brak widoczności ruchu (PR); ok. 8,4 GiB logów dziennie [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §10] | PR [#791](https://github.com/ThePhaseless/Interstellar/pull/791); moment zmiany [nieznane] | U, K |
| | | Calico | atut BGP, a repo BGP na routerze nie konfiguruje | [wniosek] | U |
| adresy LoadBalancer | Cilium LB-IPAM + L2 [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.9] | MetalLB | migracja przetestowana na żywym klastrze; motyw nie wprost | PR [#796](https://github.com/ThePhaseless/Interstellar/pull/796), [#797](https://github.com/ThePhaseless/Interstellar/pull/797) + [wniosek] | U |
| | | kube-vip | VIP dla API daje Talos | commit [`066701e`](https://github.com/ThePhaseless/Interstellar/commit/066701e) + [wniosek] | U |
| wolumeny aplikacji | Longhorn [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.14] | Rook-Ceph, OpenEBS, `local-path` | wybór [nieznane]; `local-path` wiąże wolumen z węzłem; Ceph wymaga surowych urządzeń i kilku hostów | [wniosek] | U, K |
| dane hosta | ZFS [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.2] | mdadm + ext4 | commit „Update RAID10 setup script to use ZFS” bez motywu; md nie sumuje kontrolnie danych | commit [`d68bcf6`](https://github.com/ThePhaseless/Interstellar/commit/d68bcf6) + [wniosek] | — |
| | | btrfs, SnapRAID/Unraid | RAID5/6 „unstable”; parzystość na żądanie; Unraid wyklucza Proxmoxa | [wniosek] | U |
| udziały dla podów | NFS 4.2 + statyczne PV [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.3] | `nfs-csi` | katalogi z UUID zamiast stałych ścieżek biblioteki | commit [`a338df4`](https://github.com/ThePhaseless/Interstellar/commit/a338df4) | U |
| reverse proxy | Traefik [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.15] | ingress-nginx, Caddy | pierwotny wybór [nieznane]; ingress-nginx wycofany (ogłoszenie 2025-11-11), kontroler Caddy WIP | [wniosek] | U, R |
| tożsamość, SSO | Authentik [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.16] | Authelia | „refactor and migrate to authentik” bez opisu | commit [`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd); motyw [nieznane] | — |
| | | oauth2-proxy | zastąpiony po 19 dniach, powód [nieznane]; tego dnia OIDC dla Grafany, Immicha i polityka VIP | commit [`bee6057`](https://github.com/ThePhaseless/Interstellar/commit/bee6057) | — |
| | | Keycloak, Pocket ID | Pocket ID bez forward-auth; Authentik łączy forward-auth, OIDC, grupy, provider Terraform | [wniosek] | D, U |
| ochrona HTTP | CrowdSec + AppSec [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.17] | Cloudflare WAF | wymaga rekordów proxied, a proxy podmienia IP klienta, na którym działa CrowdSec | commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e) | P |
| | | rate limit Traefika | dodany i usunięty tego samego dnia; „Rate limiting comes from the CrowdSec bouncer” | commit [`0429288`](https://github.com/ThePhaseless/Interstellar/commit/0429288) | U |
| | | fail2ban | per host, bez wspólnej reputacji | [wniosek] | — |
| sieć administracyjna | Tailscale [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.44] | własny WireGuard (E1) | ACL i klucze jako kod, Tailscale SSH, API-proxy | [wniosek]; motyw [nieznane] | D |
| | | Headscale | własny serwer koordynacji do utrzymania | [wniosek] | U (wbrew P) |
| `kubectl` przez tailnet | operator Tailscale [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.18] | Traefik wystawiony przez operator | proxy L3 w przestrzeni użytkownika: ok. 57 MB/s wobec 276 MB/s, bez IP klienta | commit [`905ab74`](https://github.com/ThePhaseless/Interstellar/commit/905ab74) | U |
| DNS publiczne, DNS-01 | Cloudflare [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.43] | proxy Cloudflare | podmiana IP klienta | commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e) | P |
| | | deSEC, rejestrator | Cloudflare od pierwszego commita; DNS w darmowym planie | [wniosek] | K |
| certyfikaty | Let's Encrypt [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.47] | ZeroSSL, cert-manager | wildcard tylko przez DNS-01 (LE FAQ); wybór CA [nieznane] | [wniosek] | K |

Drobne komponenty platformy (jeden wiersz w pracy albo tylko w tabeli zbiorczej) [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §3]: mergerfs (pobieranie na HDD: 32–37 ms opóźnienia zapisu, spadek ze 128 MB/s do < 2 MB/s [commit [`b4744b4`](https://github.com/ThePhaseless/Interstellar/commit/b4744b4)]; osobny dataset z przenoszeniem zastąpiony dzień później [commit [`0bdd584`](https://github.com/ThePhaseless/Interstellar/commit/0bdd584)]); hd-idle (TLP dawał ok. 36 tys. cykli start/stop [commit [`73d06cc`](https://github.com/ThePhaseless/Interstellar/commit/73d06cc)]); CoreDNS + `hostAliases` (reguła w [`CLAUDE.md`](../../../../CLAUDE.md), [commit [`e42d919`](https://github.com/ThePhaseless/Interstellar/commit/e42d919)]); Reloader (zmiany „never reached the running pod” [commit [`700a268`](https://github.com/ThePhaseless/Interstellar/commit/700a268)]); metrics-server („so metrics.k8s.io is available” [commit [`fe74ed3`](https://github.com/ThePhaseless/Interstellar/commit/fe74ed3)]); wtyczka GPU Intela z NFD („removing the cert-manager dependency” [commit [`9d423ce`](https://github.com/ThePhaseless/Interstellar/commit/9d423ce)]); generic-device-plugin, descheduler ([wniosek] / [nieznane]).

Licencje (kolumna L macierzy; tylko tam, gdzie są kryterium; sprawdzić ponownie przed oddaniem):

| Komponent | Licencja | Źródło |
| --- | --- | --- |
| Proxmox VE | AGPLv3, subskrypcja opcjonalna | [KB [technologie/01](../../knowledge-base/technologie/01-platforma-i-orkiestracja.md) §3] |
| Talos Linux | MPL-2.0 | [KB [technologie/01](../../knowledge-base/technologie/01-platforma-i-orkiestracja.md) §4] |
| Kubernetes | Apache-2.0 | [źródło: GitHub API `repos/kubernetes/kubernetes`, dostęp 2026-12-08]; KB ma [nieznane] |
| Cilium, Argo CD, Longhorn, ESO | Apache-2.0 | [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §10.3], [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §6], [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §4, §8] |
| Traefik | MIT; WAF, OIDC, rozproszony rate limit tylko w płatnym Hub | [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §2] |
| Authentik | MIT poza `authentik/enterprise/` | [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §8.4] |
| CrowdSec | MIT (silnik); plan Community: 3 blocklisty | [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §9] |
| Tailscale | klient BSD-3-Clause; serwer koordynacji i GUI zamknięte | [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §7] |
| OpenZFS | CDDL (poza jądrem jako moduł) | [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §1] |

### Temat 7 — hasła: wybór technologii IaC, dostarczania zmian, sekretów, kopii, obserwowalności

Kolumny i oznaczenia jak w temacie 6.

| Warstwa | Wybrane | Alternatywa | Powód odrzucenia | Dowód | Kryt. |
| --- | --- | --- | --- | --- | --- |
| IaC: VM, Talos, chmury | Terraform [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.31] | OpenTofu | dwa epizody (2025-07-26, 2026-02-01), powrót tego samego dnia; powód [nieznane]; przy drugim brak backendu `oci` | commity [`6930efc`](https://github.com/ThePhaseless/Interstellar/commit/6930efc), [`afad10b`](https://github.com/ThePhaseless/Interstellar/commit/afad10b) + KB [wniosek] | O (wbrew L) |
| | | Pulumi, Crossplane | Crossplane nie postawi klastra, w którym działa; Pulumi w językach ogólnych | [wniosek] | D |
| konfiguracja aplikacji | osobny root `Terraform/apps` [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.33] | jeden root | provider aplikacji zależny od zasobu z tego samego planu | KB [wniosek] | D |
| | | stan w sekrecie Kubernetesa | porzucony: stan ginął z klastrem | commit [`eefc9d7`](https://github.com/ThePhaseless/Interstellar/commit/eefc9d7) + [wniosek] | O |
| | | UI aplikacji, ConfigMap | UI nie odtworzy się z gita; AdGuard nadpisywał plik | commit [`81c3675`](https://github.com/ThePhaseless/Interstellar/commit/81c3675) (tylko mechanizm) + [wniosek] | D |
| konfiguracja hosta | Ansible [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.34] | Salt, Puppet, cloud-init | bezagentowy przez SSH, jeden host | [wniosek] | U |
| render manifestów | Kustomize + `helmCharts:` [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.35] | Helm jako warstwa główna, Jsonnet | łaty na wyjściu chartów w jednym pliku | [wniosek] | D, U |
| GitOps | Argo CD (`app-of-apps`) [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.12] | push z CI (`kubectl apply`) | plan: „will eventually be automated by ArgoCD on Git push” | commit [`bc91666`](https://github.com/ThePhaseless/Interstellar/commit/bc91666) | D |
| | | Flux CD | GUI z SSO w Argo CD; sponsor Fluxa zamknięty 2024 | [wniosek]; motyw [nieznane] | U, R |
| CI | GitHub Actions [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.36] | Forgejo Actions, Woodpecker | CI poza domem działa przy awarii serwera; runnery darmowe dla repo publicznego | [wniosek] | O, K |
| repozytorium | GitHub [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.46] | Forgejo u siebie | repo poza domem do odtwarzania; Forgejo w klastrze = zależność cykliczna | [wniosek] | O (wbrew P) |
| aktualizacje | Renovate [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.37] | Dependabot | „was only watching devcontainers” | PR [#311](https://github.com/ThePhaseless/Interstellar/pull/311), commit [`bd423ac`](https://github.com/ThePhaseless/Interstellar/commit/bd423ac) | U |
| sekrety | Bitwarden SM + ESO [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.41, §2.13] | SOPS, Sealed Secrets | jedno źródło dla Terraformu, CI i klastra; brak zaszyfrowanych blobów w publicznym repo | [wniosek]; motyw [nieznane] | D, O |
| | | Vault, OpenBao | własny serwer; w klastrze ginąłby z klastrem | [wniosek] | U, O |
| | | `sm-operator` Bitwardena | ESO niezależny od dostawcy; operator instalowany z `--devel` | [wniosek] | R |
| stan Terraformu, VPS | OCI [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.42] | HCP Terraform, `s3` | konto Oracle już było; natywny backend `oci` od Terraform 1.12.0 | [wniosek] | K |
| kopie | Borg + Hetzner Storage Box [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.45] | natywne kopie Longhorna | „store full volume data per backup”; Borg deduplikuje i kompresuje | commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8) | K |
| | | restic, Kopia do B2/S3 | Storage Box obsługuje Borga przez SSH; BX11 3,20 EUR/mies. za 1 TB wobec B2 6,95 USD/TB | [wniosek]; ceny [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §6] | K |
| metryki | Mimir + Alloy [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.25, §2.26] | Prometheus | przy jednej replice brak przewagi skali; spójność ze stosem Grafana Labs | [wniosek]; motyw [nieznane] | U |
| | | VictoriaMetrics | Apache-2.0, ale downsampling w Enterprise | [wniosek] | L |
| logi | Loki + Promtail [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.24, §2.27] | VictoriaLogs, OpenSearch; Alloy zamiast Promtaila | Loki indeksuje tylko etykiety; Promtail po końcu wsparcia (2026-03-02), migracja niezrobiona | [wniosek] | U |
| dashboardy, alerty | Grafana [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.23] | Perses, Netdata | Netdata z zamkniętym UI; Grafana ma alerty wbudowane | [wniosek] | L, U |
| log jądra | talos-kmsg-shipper [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.30] | ręczne `talosctl dmesg` | „every future investigation was a manual 'talosctl dmesg' session” | commit [`70fb7b4`](https://github.com/ThePhaseless/Interstellar/commit/70fb7b4) | U |
| poczta wychodząca | OCI Email Delivery + Postfix [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.48] | SES, Brevo, własny serwer | „No self-hosting” tylko dla skrzynek; konto Oracle już było, 3000 e-maili/mies. bez opłat | plik [`docs/email-provider-research.md`](../../../email-provider-research.md) + [wniosek] | K |

Licencje do macierzy: Terraform BUSL 1.1 od 2023-08-10, każda wersja na MPL 2.0 po 4 latach; OpenTofu MPL-2.0 [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §3]; Ansible GPL-3.0-or-later [KB [technologie/02](../../knowledge-base/technologie/02-iac-gitops-ci.md) §4]; Bitwarden SDK własna licencja (nie OSI), plan Free: 3 projekty [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §8]; BorgBackup BSD-3-Clause [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §6]; Grafana, Loki, Mimir AGPL-3.0, Alloy Apache-2.0 [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §9].

Drobne (bez tabeli w pracy): pre-commit, mise (Nix flake zastąpiony bez motywu [commit [`80cebb2`](https://github.com/ThePhaseless/Interstellar/commit/80cebb2)]), uv; providery Terraform: 18 różnych w dwóch rootach, motyw w większości [nieznane] [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.32].

### Temat 8 — hasła: wybór aplikacji (repatriacja)

Kolumny jak w temacie 6, plus usługa chmurowa, którą aplikacja zastępuje (wiąże się z F1 i N9) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §3].

| Funkcja | Wybrane | Zastępuje w chmurze | Alternatywa self-hosted | Powód odrzucenia | Dowód | Kryt. |
| --- | --- | --- | --- | --- | --- | --- |
| media | Jellyfin [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.1] | VOD, Plex Pass | Plex, Emby | płatny zdalny dostęp (Plex), płatne transkodowanie GPU (Emby) | [wniosek] | L, K |
| zdjęcia | Immich [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.13] | Zdjęcia Google / Google One, iCloud+ | PhotoPrism, Nextcloud Memories, Ente | brak natywnej aplikacji kopii z telefonu; Memories wymaga Nextclouda | [wniosek] | U |
| pliki | copyparty [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.14] | Google Drive, Dropbox, OneDrive (udostępnianie) | Nextcloud, Seafile, Syncthing | jeden proces bez bazy, tożsamość z nagłówków Authentika | [wniosek] | U, K |
| DNS z filtrem | AdGuard Home [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.16] | NextDNS | Pi-hole, Technitium | wbudowany DoH/DoT, provider Terraform | [wniosek] | D |
| automatyka | Home Assistant (VM) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.26] | chmury Tuya/Aqara, Nabu Casa | openHAB, Domoticz | add-ony tylko w HA OS | [wniosek] | P |
| gry | Pelican + pelican-k8s [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.20] | hosting gier, Realms | Pterodactyl, Agones | Wings wymaga Dockera; Agones bez panelu | [nieznane] + [wniosek] | — |
| łańcuch *arr | Sonarr, Radarr, Prowlarr, qBittorrent, Bazarr, Seerr, Recyclarr, Decluttarr, Byparr [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.2–§2.10] | katalog VOD, seedbox, napisy | Medusa, CouchPotato, Jackett, Transmission, Ombi, Configarr, FlareSolverr | reszta łańcucha pisana pod API Sonarra/Radarra; alternatywy nierozwijane; FlareSolverr „temp fix” w 07.2024 | [wniosek]; Byparr częściowo [commit [`6c0c661`](https://github.com/ThePhaseless/Interstellar/commit/6c0c661)] | U |
| konfiguracja aplikacji | Terraform `apps/*.tf` [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.12] | — | ustawienia w UI, ConfigMap | UI nie odtworzy się z gita | [wniosek] | D |
| wyszukiwanie po pozycji | arr-coverage-search [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.11] | — | masowe wyszukiwanie Radarra | równoległe, po cichu pomija indeksy w backoffie | commit [`f07d1ad`](https://github.com/ThePhaseless/Interstellar/commit/f07d1ad) | U |

Drobne: clips-sftp (Tailscale SSH bez otwartego portu [wniosek]), Pagewire, c-oop ([nieznane]), cloudflare-ddns (częściowo zapisane [commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e)]), Postfix (częściowo), descheduler, NetworkPolicies (zapisane, [commit [`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281)], [commit [`d390292`](https://github.com/ThePhaseless/Interstellar/commit/d390292)]) [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §3].

Do zakresu łańcucha *arr i oceny prawnej: [plan/02](02-cel-i-zakres.md) i [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md)]; w tej części tylko jeden wiersz, bez opisu źródeł treści.

### Temat 9 — hasła: metoda weryfikacji (który pomiar sprawdza które wymaganie)

Procedury, tabele wyników i interpretacja: [plan/07](07-weryfikacja.md), [plan/08](08-koszty.md). Tutaj tylko przypisanie i uzasadnienie metody.

| Pomiar ([KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6]) | Metoda (hasło) | Sprawdza | Gdzie szczegóły |
| --- | --- | --- | --- |
| 1 | odbudowa S2 (albo S1) z gita, `date -Is`, `script -T` lub asciinema, licznik kroków ręcznych | F5, N3, N4 | [plan/07](07-weryfikacja.md) temat 3 |
| 2 | `borg extract` + `pg_restore` (Immich albo Authentik), wartości kontrolne przed / po; polecenia trzeba napisać, bo [`SETUP.md`](../../../../SETUP.md) od 2026-12-11 nie ma już procedury odtworzenia (usunięte jako błędne), tylko przygotowanie i listę archiwów | F8 | [plan/07](07-weryfikacja.md) temat 4 |
| 3 | `borg list --last 1 --format '{time}'` per rodzina, lista danych bez kopii, tabela 3-2-1 | F7, N5, N6 | [plan/07](07-weryfikacja.md) temat 5 |
| 4 | `terraform plan -detailed-exitcode` w obu rootach, stan `app-of-apps`, udział warstw z [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.2] | F6, N4 | [plan/07](07-weryfikacja.md) temat 2 |
| 5 | eksport `sensor.gabinet_serwer_power` i licznika `sensor.gabinet_serwer_summation_delivered` za 31 dni (wykonany: 2026-11-07 → 2026-12-08, [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.1]); kontrola 24 h watomierzem otwarta | N9 (`K_e`) | [plan/08](08-koszty.md) temat 2 |
| 6 | tabele kosztów, wrażliwość, próg opłacalności według [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.4] | N9, F1 | [plan/08](08-koszty.md) tematy 1, 3–8 |
| 7 | skan portów z `compute`, żądania bez sesji w dwóch wariantach, `netpol-matrix.sh`, tabela wobec NIST SP 800-207 | F2, F3, F4, N8; F1 (hosty odpowiadają) | [plan/07](07-weryfikacja.md) temat 7 |
| 8 | dostępność z Grafany/Mimira za okres pomiaru (decyzja autora 2026-12-08) | N7 | [plan/07](07-weryfikacja.md) temat 6 |
| brak | inwentarz przepływu danych, ruch wychodzący z podów przez 24 h (Hubble) | N1, N2 (częściowo) | [plan/07](07-weryfikacja.md) temat 1 |

Punkty do napisania:

1. Dlaczego te metody: S2 najlepiej odpowiada IaC + GitOps, S3/S4 tylko opisowo (ryzyko dla jedynego serwera) [wniosek KB] [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.8]; test bezpieczeństwa zamiast samego opisu architektury, bo dla bezpieczeństwa KB wymaga: „Sprawdzony testem, nie samym opisem” [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Bezpieczeństwo”]; kolejność testów (dryf przed odbudową, Borg na odbudowanym klastrze) [plan/README.md](../README.md) §4.
2. Metoda dla N1: inwentarz i pomiar ruchu wychodzącego w [plan/07](07-weryfikacja.md) temat 1 (tabela „kategoria danych → gdzie leży → kto czyta jawnie → kto widzi szyfrogram lub metadane → dowód”); kolumny „kraj” i „uzasadnienie” z kryterium N1 tam brak; źródła wierszy: [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §B.3, §B.5], fakty z tematu 3 pkt 1; dla N2 skan historii gita narzędziem do wykrywania sekretów (wybór narzędzia [od autora]).
3. Porównanie z innym rozwiązaniem [U2]: [khuedoan/homelab](https://github.com/khuedoan/homelab), jedyny sprawdzony przykład; prac dyplomowych o homelabie z IaC nie znaleziono [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].
4. Odtwarzalność pomiarów przez osobę spoza projektu [U12]: commit `main`, na którym robiono testy; zapis sesji; polecenia w dodatku.
5. Luki do zgłoszenia przy pisaniu [plan/07](07-weryfikacja.md) (nie poprawiać tutaj):
   - N2: skan historii gita bez tematu w [plan/07](07-weryfikacja.md) (temat 1 sprawdza tylko sekrety w stanie Terraformu);
   - F9: brak testu alertu (np. wymuszony nieudany CronJob kopii i odczyt powiadomienia) [wniosek];
   - N10: brak pomiaru.

Sprzeczności między plikami (rozstrzygnąć przed pisaniem):
- Składniki kosztu: autor wymienia prąd, czas, zdalny magazyn kopii ([plan/02](02-cel-i-zakres.md)); metoda [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) §C.4] liczy energię, amortyzację i usługi, a czas autora zalicza do kosztów pominiętych; pomiaru czasu brak, sposoby szacowania w [plan/08](08-koszty.md) temat 5.

## Rysunki i tabele do przygotowania

- Tab. wymagań F i N: ID, hasło, z cechy, kryterium akceptacji, źródło, pomiar (tematy 2–3; wartości [od autora] uzupełnić przed testami).
- Tab. założeń i ograniczeń (temat 4).
- Tab. kryteriów wyboru (temat 5).
- Tab. wyboru technologii po warstwach: wybrane, 1–2 alternatywy, powód, dowód, kryterium (tematy 6–8, okrojone do komponentów ważnych dla pracy; drobne w jednym zdaniu albo w dodatku).
- Macierz komponent × kryterium L/D/K/U/P (tylko komórki z faktem).
- Macierz wymaganie × pomiar (temat 9), z zaznaczeniem luk.

## Pułapki

- Opis narzędzi jak w dokumentacji: zbędny [U2], sztuczna objętość [U1]; licencje i ceny tylko jako kryterium [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4].
- [wniosek] z KB to rozumowanie autora bazy, nie twój motyw; nie przypisywać go sobie bez potwierdzenia [KB [README.md](../../knowledge-base/README.md)]; to samo dotyczy kolumny „Powód odrzucenia” z dowodem [wniosek].
- Wymaganie bez pomiaru albo pomiar bez wymagania [U12].
- Wartości docelowe ustalone po pomiarze: ustalić je przed testami ([plan/02](02-cel-i-zakres.md) checklista „kryteria sukcesu ustalone przed pomiarami”).
- Powtarzanie architektury ([plan/05](05-projekt.md)), kroków budowy ([plan/06](06-implementacja.md)) albo historii E1–E5 [DOD]; tu tylko „dlaczego”.
- Licencje, ceny, statusy projektów i przejęcia firm się zmieniają: sprawdzić ponownie przed oddaniem, z datą dostępu.
- Sprzęt i rozmiary węzłów: nie cytować `README.md` repo, jest nieaktualny [KB [README.md](../../knowledge-base/README.md), „Znane rozbieżności”].
- Dane rynkowe o repatriacji dotyczą firm, nie domów [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].
- Źródła spoza sprawdzonej listy §5 (ISO/IEC 27031, Barclays CIO Survey): nie cytować; treści Morrisa i Walkera nie sprawdzono [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5].

## Checklista przed oddaniem tej części

- [ ] Każde wymaganie ma cechę z części 02, kryterium akceptacji z wartością albo jawne „bez wartości docelowej” z powodem.
- [ ] Każde wymaganie ma pomiar z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6] i temat w [plan/07](07-weryfikacja.md) albo [plan/08](08-koszty.md); każdy pomiar wraca do wymagania.
- [ ] Prywatność (cecha 1) ma wymaganie i metodę sprawdzenia.
- [ ] Założenia (jeden host, łącze, korzenie zaufania, co zostaje w chmurze) nazwane jako granice zakresu.
- [ ] Każda warstwa ma alternatywy, kryterium i motyw potwierdzony przez ciebie albo jawnie oznaczony jako nieznany.
- [ ] Brak akapitów opisujących, czym jest narzędzie.
- [ ] Cytowania przy RTO/RPO, 3-2-1, zero trust, IaC, GitOps, koszcie, repatriacji.
- [ ] Licencje i ceny sprawdzone ponownie, z datą dostępu.
- [ ] Co najmniej dwa podrozdziały, bez 4. poziomu nagłówków.

## Od ciebie

Tylko pytania, na które odpowiedź znasz ty. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) albo w sekcjach „Od autora” plików komponentów.

1. Czy wymagania istniały przed budową, czy odtwarzasz je teraz, i jak to zaznaczyć w pracy? *Brak w pytania-do-autora.md.*
2. Wartości docelowe: RTO (N3), dopuszczalna liczba kroków ręcznych (N4), RPO dla zdjęć, baz, konfiguracji, mediów (N5), SLO i okres pomiaru (N7). *Brak w pytania-do-autora.md; otwarte w [plan/02](02-cel-i-zakres.md) „Ustalenia autora”; wariant testu: sekcja „Najpierw”, „Który wariant testu odtworzenia…”.*
3. Kryterium prywatności (N1): które dane nie mogą opuścić domu, a które przepływy akceptujesz (logowanie Google, Bitwarden pod `api.bitwarden.com`, koordynacja Tailscale, publiczne repo, Discord); dlaczego logowanie tylko kontem Google. *Brak w pytania-do-autora.md.*
4. Czy telefony robią kopię zdjęć tylko do Immicha i czy urządzenia Tuya/Aqara są jeszcze w chmurze producenta (oba wpływają na N1)? *Sekcja „Aplikacje i repatriacja”, „Czy telefony domowników…” i „Czy urządzenia Tuya i Aqara…”.*
5. Sekrety (N2): czy wartości z wycieków z 2024-02-26 i sprzed 2026-08-13 zrotowano? *Brak w pytania-do-autora.md.*
6. Czy panele WWW (Argo CD, Longhorn, Grafana) za Authentikiem zamiast tylko w tailnecie to świadomy wyjątek od F4? *Brak w pytania-do-autora.md.*
7. Koszt (N9): czy amortyzacja wchodzi do kosztu, jak wyceniasz czas (stawka i źródło), skąd mnożnik 2, lista subskrypcji „o podobnym efekcie”. *Otwarte w [plan/02](02-cel-i-zakres.md) „Ustalenia autora”; abonamenty: sekcja „Najpierw”, „Które płatne usługi miałeś…”.*
8. F9 i N10: wymaganie z testem czy cecha systemu? *Brak w pytania-do-autora.md.*
9. Zakres F1: *arr, Pelican, HA, c-oop. *Sekcja „Najpierw”, „Jak przedstawić w pracy Sonarr…”; sekcja „Aplikacje i repatriacja”, „Jakie gry działają na Pelicanie…”, „Do czego służy c-oop…”.*
10. Dane celowo bez kopii (N5): *sekcja „Dane i kopie”, „Które dane są celowo bez kopii…” i „Czy dane serwerów gier…”.*
11. Założenia: konto Oracle Free Tier czy PAYG (*„Najpierw”, „Czy konto Oracle Cloud…”*); kopia offline korzeni zaufania (*„Najpierw”, „Na wypadek utraty domu…”*); konfiguracja routera (*„Sieć i dostęp”, „Czy konfiguracja routera Mercusys…”*); trzy control-plane na jednym hoście (*„Platforma”, „Dlaczego trzy węzły control-plane…”*); liczba użytkowników (*„Aplikacje i repatriacja”, „Ile osób poza Tobą…”*).
12. Kryteria: czy licencja była twarda czy miękka (OpenTofu), czy liczyło się ryzyko dostawcy. *Brak w pytania-do-autora.md; materiał: sekcja „IaC i CI”, „Dlaczego 2026-02-01 przeszedłeś na OpenTofu…”.*
13. Motywy wyborów z dowodem [wniosek] albo [nieznane] w tematach 6–8, najpierw te ważne dla pracy:
    - Proxmox: *„Platforma”, „Kiedy (między 2024-01 a 2025-03) i dlaczego serwer przeszedł…”*;
    - Kubernetes zamiast compose: *„Platforma”, „Co w lipcu 2025 przesądziło…”*; Talos: *„Platforma”, „Co skłoniło do przejścia z k3s w LXC…”*;
    - Cilium (moment zmiany): *„Sieć i dostęp”, „Dlaczego w 2026-12 przeszedłeś na Cilium…”*;
    - Argo CD zamiast Flux: *„IaC i CI”, „Dlaczego Argo CD, a nie Flux CD?”*;
    - Longhorn: *„Dane i kopie”, „Dlaczego Longhorn, a nie Rook-Ceph…”*; ZFS: *„Dane i kopie”, „Dlaczego w 2024-03 zastąpiłeś mdadm…”*;
    - Traefik: *„Sieć i dostęp”, „Dlaczego pierwotnie wybrałeś Traefika…”*; Authentik: *„Uwierzytelnianie”, „Dlaczego 2025-02-12 Authelię i LLDAP zastąpił Authentik…”* i *„Dlaczego w nowym klastrze 2026-02-01 najpierw postawiłeś oauth2-proxy…”*;
    - Tailscale: *„Sieć i dostęp”, „Dlaczego zrezygnowałeś z własnego tunelu WireGuard…”*;
    - Bitwarden: *„Dane i kopie”, „Dlaczego Bitwarden Secrets Manager, a nie SOPS…”*; Borg + Hetzner: *„Dane i kopie”, „Dlaczego Borg z Hetzner Storage Box…”*;
    - Mimir i Alloy: *„Dane i kopie”, „Jak monitorowałeś serwer przed 2026-02?…”*;
    - Jellyfin: *„Aplikacje i repatriacja”, „Dlaczego Jellyfin, a nie Plex albo Emby?”*; Pelican: *„Aplikacje i repatriacja”, „Dlaczego wybrałeś Pelicana…”*;
    - CrowdSec, Kustomize + Helm, Ansible, GitHub i GitHub Actions (u siebie czy w chmurze, przy temacie repatriacji), Cloudflare DNS, stan w OCI, ESO, Loki: *[KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §4, „Nowe”]*;
    - Seerr, qBittorrent, Recyclarr, Decluttarr, Postfix, Pagewire, clips-sftp, cloudflare-ddns, descheduler: *[KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §5, „Nowe pytania”]*; Immich (wybór): brak, jest tylko pytanie o wyłączenie w 2024 (*„Aplikacje i repatriacja”, „Dlaczego 2024-02-11 wyłączyłeś Immicha…”*);
    - AdGuard Home, copyparty, Grafana, Let's Encrypt (wybór narzędzia): brak pytania w pytania-do-autora.md i w sekcjach „Od autora” plików komponentów.
