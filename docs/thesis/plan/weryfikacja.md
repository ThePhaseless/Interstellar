# Przewodnik: chapters/weryfikacja.md

Rola: ten rozdział sprawdza, czy zbudowany system ma cechy z celu pracy, i robi to czterema pomiarami: inwentarzem prywatności (kto poza domem widzi dane), dwoma przebiegami dryfu (czy żywy stan zgadza się z kodem, czyli sprawdzenie członu „Infrastructure as Code” z tytułu), dostępnością policzoną z metryk w Mimirze wobec SLO 99% i dwiema awariami z historii repozytorium. Każdy wynik kończy się odwołaniem do ID wymagania z tabeli w `technologie.md` (F1, F4, N1, N3, N4). Odbudowy od zera, RTO, próbnego odtworzenia z Borga i liczenia kroków ręcznych tu nie ma: wypadły z celu decyzją autora z 2026-12-11.
Budżet: około 1020 słów (80 + 220 + 300 + 240 + 180), 56 zdań (5 + 11 + 16 + 14 + 10), plus tabele.
Kiedy: pomiary w trzech tygodniach harmonogramu: tydzień 1 (11–14.12) pierwszy przebieg dryfu; tydzień 2 (15–21.12) inwentarz prywatności; tydzień 5 (05–11.01) drugi przebieg dryfu, eksport z Mimira i pisanie całego rozdziału. Przed pisaniem muszą być gotowe wymagania F1–F5 i N1–N5 w `chapters/technologie.md` (tydzień 2), bo każdy wynik się do nich odwołuje. Twardy termin ma tylko eksport z Mimira: przed 2027-02-15.

## Część 1: przebieg pomiarów (~80 słów)

### Akapit 1: kiedy, na czym, w jakiej kolejności (5 zdań, ~80 słów)

**Po co:** czytelnik dowiaduje się, na jakim stanie systemu i w jakiej kolejności zrobiono pomiary, zanim zobaczy wyniki. Bez tego wyników nie da się powtórzyć ani porównać.

**Treść do przekazania:**
- Stan opisu całej pracy to jeden commit gałęzi `main`: ten, na którym robisz pierwszy przebieg dryfu. [autor uzupełnia: hash commita i data pierwszego przebiegu].
- Kolejność: dryf 1 (tydzień 1, 11–14.12) → inwentarz prywatności (tydzień 2, 15–21.12) → dryf 2 i eksport dostępności z Mimira (tydzień 5, 05–11.01). Awarie z historii: bez pomiaru, z commitów.
- Eksport z Mimira w tygodniu 5, bo Mimir trzyma dane 90 dni, a najstarsza próbka jest z 2026-11-17 (ok. 00:01 UTC) [pomiar 2026-12-11]; od ok. 2027-02-15 najstarsze próbki zaczną znikać [wniosek].
- Zapis sesji: każdy pomiar w terminalu nagrany (`script` albo asciinema), z `date -Is` przed i po kroku i `git rev-parse HEAD` na początku. Polecenia, które wypisują sekrety (`bws secret list`, `terraform state pull`), nie trafiają na ekran ani do logu.
- Surowe dane (JSON z Mimira i Hubble, wyjścia planów, logi sesji) idą poza tekst. [autor uzupełnia: dodatek czy katalog w repozytorium; zależy od pytania 6 do promotora w README §1].
- Układ każdej dalszej części: procedura → wynik → interpretacja z ID wymagania.

**Rozkład na zdania:**
1. Na jakim stanie: commit `main` z hashem i datą.
2. Kolejność pomiarów z tygodniami: dryf 1, inwentarz, dryf 2 z eksportem.
3. Dlaczego eksport w tygodniu 5: retencja 90 dni i data, od której giną najstarsze próbki.
4. Jak zapisano sesje: nagranie terminala, czasy kroków, gdzie leżą surowe dane.
5. Układ dalszych części: procedura, wynik, interpretacja z odwołaniem do wymagania.

**Nie pisz:** mapy wymaganie → pomiar, bo to tabela w `technologie.md` część 4; wyników, bo przyjdą w częściach 2–5; poleceń, bo to materiał do dodatku; wersji narzędzi, bo w tekście pracy ich nie podajesz (decyzja 2026-12-08).

**Cytuj:** nic. Luka 6 w `literatura.md`: brak źródła o testowaniu niezawodności (z SRE Book przeczytano tylko rozdz. 3–4); jeśli dobierzesz źródło, tu jest jego miejsce.

**Dowody:** [plan/README.md](README.md) (harmonogram, §4 pomiary z terminem, §5 jeden commit), [mimir.yaml](../../../Kubernetes/bootstrap/observability/config/mimir.yaml) (`compactor_blocks_retention_period: 90d`), [ba035dc](https://github.com/ThePhaseless/Interstellar/commit/ba035dc) (retencja 90 dni od 2026-12-01), [142f214](https://github.com/ThePhaseless/Interstellar/commit/142f214) (wcześniej 14 dni), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 0: zapis sesji i sekrety w logu)

## Część 2: inwentarz prywatności (~220 słów + tabela)

Sprawdza N1 (dane w domu, każdy przepływ na zewnątrz spisany). Kryterium autora z 2026-12-11: żadne treści (pliki, zdjęcia, bazy) jawnie u podmiotów zewnętrznych; metadane (Google przy logowaniu, Cloudflare przy DNS) dozwolone, ale spisane i podane w ograniczeniach.

Pomiar (tydzień 2; polecenia nie trafiają do tekstu):
1. Każdy wiersz inwentarza potwierdzasz poleceniem `git grep` na commicie z części 1 (pliki w „Dowody” poniżej).
2. Szyfrowanie kopii: zmienne `BORG_*` jak w `SETUP.md`, „Restore from Backups”, Prerequisites, potem `borg info "$BORG_REPO"`; oczekiwane `Encrypted: Yes (repokey)`.
3. CrowdSec: `kubectl -n crowdsec exec deploy/crowdsec-lapi -- cscli capi status` (czy silnik wysyła dane do Central API).
4. Certyfikaty: wyszukiwarka logów Certificate Transparency (np. crt.sh) dla domeny; oczekiwane tylko `nerine.dev` i `*.nerine.dev`.
5. Ruch wychodzący z podów przez 24 h: w każdym agencie Cilium `hubble observe --to-identity world -f -o json` do pliku, potem zestawienie przestrzeń nazw, pod, adres docelowy, port; właściciel adresu z `dig -x` albo whois. Pełne polecenie: `zrodla/07-weryfikacja.md`, temat 1, pkt 3.4 (link w „Dowody” akapitu 1).

### Akapit 1: pytanie i procedura (6 zdań, ~115 słów)

**Po co:** czytelnik dowiaduje się, jak sprawdzono prywatność, czyli główny motyw pracy, pomiarem zamiast deklaracji „dane są w domu”. Inwentarz przepływu danych to tabela: każda kategoria danych i każdy podmiot poza domem, który ją widzi, z rodzajem dostępu.

**Treść do przekazania:**
- Pytanie testu: kto poza autorem i użytkownikami może przeczytać każdą kategorię danych jawnie, kto widzi tylko szyfrogram, a kto tylko metadane.
- Punkt odniesienia: chmurowy odpowiednik usługi czyta treść jawnie (np. Zdjęcia Google czytają zdjęcia).
- Trzy rodzaje dostępu w tabeli: jawnie (treść), szyfrogram (dostawca przechowuje, ale nie odczyta), metadane (kto, kiedy, jaka domena, bez treści).
- Źródło wierszy: konfiguracja w repozytorium; każdy wiersz potwierdzony poleceniem na commicie testu, nie z pamięci.
- Dodatkowe sprawdzenia: szyfrowanie kopii w Borgu (tryb `repokey`, szyfrowanie po stronie klienta, serwer Hetznera nie zna hasła), zgłaszanie do Central API CrowdSec [nieznane do pomiaru], logi Certificate Transparency (oczekiwane tylko `nerine.dev` i `*.nerine.dev`, bo wszystkie trasy proszą o ten sam certyfikat wildcard [wniosek]).
- Pomiar ruchu: 24 h ruchu wychodzącego z podów z Hubble (narzędzie Cilium do podglądu przepływów sieciowych), zestawione z inwentarzem: każdy cel spoza tabeli to znalezisko.
- Granice pomiaru ruchu [wniosek]: Hubble widzi ruch podów, nie widzi hosta `carbon` ani usług systemowych Talosa (np. rozszerzenia Tailscale); bez polityk L7 podaje adresy IP, nie nazwy domen; 24 h pomija zadania tygodniowe (odświeżanie huba CrowdSec we wtorek o 02:15).

**Rozkład na zdania:**
1. Pytanie testu: kto widzi każdą kategorię danych jawnie, kto szyfrogram, kto metadane.
2. Punkt odniesienia: chmurowy odpowiednik czyta treść jawnie.
3. Skąd tabela: konfiguracja w repo, każdy wiersz potwierdzony poleceniem na commicie testu.
4. Sprawdzenia dodatkowe: szyfrowanie kopii, Central API CrowdSec, logi CT (wyliczenie trzech).
5. Pomiar ruchu: 24 h z Hubble, porównanie z tabelą.
6. Czego pomiar ruchu nie widzi: host, adresy zamiast nazw, zadania tygodniowe.

**Nie pisz:** poleceń w akapicie, bo to dodatek; wyniku przed pomiarem; motywów prywatności z literatury, bo to `wstep.md` część 1.

**Cytuj:** nic z listy. Luka 6 w `literatura.md`: brak źródła o suwerenności danych i inwentarzu przepływu; kandydaci (RODO, `nist-privacy-framework`) w `zrodla/03-przeglad-literatury.md`, temat 12, niesprawdzeni.

**Dowody:** [borg-backup.sh](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh) (`borg init --encryption=repokey`), [crowdsec values.yaml](../../../Kubernetes/bootstrap/crowdsec/values.yaml), [hub-refresh-cronjob.yaml](../../../Kubernetes/bootstrap/crowdsec/hub-refresh-cronjob.yaml) (`15 2 * * 2`), [traefik kustomization.yaml](../../../Kubernetes/bootstrap/traefik/kustomization.yaml), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 1, pkt 3 i 4)

### Akapit 2: wynik i kryterium (5 zdań, ~105 słów + tabela)

**Po co:** czytelnik widzi, co faktycznie wychodzi z domu i do kogo, oraz czy N1 jest spełnione. To główny wynik dla motywu prywatności.

**Treść do przekazania:**
- Jawnie u podmiotów zewnętrznych (stan repo, do potwierdzenia pomiarem):
  - Google: każde logowanie (jedyne źródło logowania w Authentiku) → metadane;
  - Gravatar: skrót adresu e-mail użytkowników bez zdjęcia z Google (`avatars = "attributes.avatar,gravatar,initials"`) → metadane [wniosek: obrazek pobiera przeglądarka];
  - Discord: zdarzenia kont Authentika (utworzenie, usunięcie, zmiana hasła, nieudane logowanie) z nazwą konta i błędy systemowe Authentika, powiadomienia Sonarra i Radarra z tytułami pobranych pozycji, stan zdrowia Prowlarra, alerty Grafany, komunikaty smartd i ZED z hosta;
  - Cloudflare: każda domena odpytywana przez domowników (AdGuard pyta `https://1.1.1.1/dns-query` i `https://1.0.0.1/dns-query`), a pody pytają 1.1.1.1 i 8.8.8.8 (Google) → metadane;
  - Oracle: treść maili wychodzących (Grafana, Immich, Authentik; wszystkie przez Postfix w `utilities`) przechodzi przez relay OCI Email Delivery [wniosek];
  - Oracle: stan Terraformu w buckecie OCI zawiera jawnie wygenerowane sekrety, w tym hasło repozytorium Borg; runnery GitHuba czytają go przy `plan` w CI [wniosek];
  - Tailscale: lista urządzeń, nazwy, tagi, adresy; logi klientów idą domyślnie do `log.tailscale.com`, repo tego nie wyłącza [wniosek]; treść ruchu szyfrowana WireGuardem;
  - wszyscy: publiczne repozytorium (nazwy hostów, układ sieci, schemat kopii; bez sekretów, te są w Bitwardenie) i publiczne rekordy A z domowym IP.
- Tylko szyfrogram: Hetzner Storage Box trzyma archiwa Borg (zdjęcia, pliki osobiste z `personal-pvc`, zrzuty baz Authentika i Immicha, wolumeny aplikacji, Traefika, CrowdSec i obserwowalności, w tym Lokiego z logami); widzi rozmiar, czasy i adres źródła [wniosek].
- Przecięcie dwóch wierszy [wniosek]: hasło Borga leży w stanie Terraformu w OCI, a klucz `repokey` w repozytorium u Hetznera; kto ma dostęp do obu, odszyfruje kopie.
- Telemetria: Traefik ma ją wyłączoną jawnie (`--global.sendAnonymousUsage=false`); reszty aplikacji repo nie ustawia, odpowiedź daje pomiar ruchu.
- Poza repo: telefony (kopie zdjęć do Google lub iCloud?), urządzenia Tuya i Aqara, skrzynki pocztowe [autor uzupełnia: pytanie 7].
- Ruch spoza inwentarza z pomiaru 24 h [autor uzupełnia po pomiarze: cel, właściciel, który pod].
- Wynik wobec N1 [autor uzupełnia po pomiarze i po decyzji niżej]: spełnione, gdy żadne treści nie są jawnie u obcych; metadane spisane trafiają do ograniczeń w `podsumowanie.md`.

**Rozkład na zdania:**
1. Co jest jawnie i u kogo: wyliczenie podmiotów z rodzajem danych.
2. Co jest tylko szyfrogramem i u kogo.
3. Słaby punkt: hasło Borga w stanie Terraformu razem z kluczem u Hetznera.
4. Ruch spoza inwentarza z pomiaru albo stwierdzenie, że go nie było.
5. Wynik wobec N1: spełnione albo nie, z tym, co przesądza.

**Nie pisz:** „dane nie opuszczają domu”, bo inwentarz pokazuje, że część wychodzi; nazw hostów ani domowego adresu IP (w `Terraform/cloudflare.tf` jest adres z dnia zapisu), bo to dane wrażliwe; rozwiązania problemu hasła Borga (wartości ulotne Terraformu), bo to dalsze prace w `podsumowanie.md`.

**Cytuj:** nic.

**Decyzja przed pisaniem:** czy powiadomienia na Discordzie (nazwy kont, tytuły mediów) i maile przez relay Oracle to „treści” w sensie N1 (wtedy N1 niespełnione albo wymaga zmiany), czy metadane (wtedy tylko spisane). Pytanie 5.

**Dowody:** [authentik.tf](../../../Terraform/apps/authentik.tf) (`avatars`, `authentik_event_transport.discord`), [2b33dec](https://github.com/ThePhaseless/Interstellar/commit/2b33dec) (logowanie tylko przez Google), [servarr.tf](../../../Terraform/apps/servarr.tf), [grafana-alerting.yaml](../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml) (`contactPoints`), [setup-proxmox.yaml](../../../Ansible/setup-proxmox.yaml) (smartd, ZED), [adguard.tf](../../../Terraform/apps/adguard.tf) (`upstream_dns`), [postfix deployment.yaml](../../../Kubernetes/apps/postfix/deployment.yaml) (`RELAYHOST`), [immich deployment.yaml](../../../Kubernetes/apps/immich/deployment.yaml) i [authentik kustomization.yaml](../../../Kubernetes/bootstrap/authentik/kustomization.yaml) (SMTP przez `postfix.utilities`), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.5: zakres archiwów Borg), [email.tf](../../../Terraform/email.tf), [hetzner.tf](../../../Terraform/hetzner.tf) (`random_password.borg_passphrase`), [oracle.tf](../../../Terraform/oracle.tf) (bucket stanu), [terraform.yaml](../../../.github/workflows/terraform.yaml), [tailscale.tf](../../../Terraform/tailscale.tf), [cloudflare.tf](../../../Terraform/cloudflare.tf) (`proxied = false`), [traefik kustomization.yaml](../../../Kubernetes/bootstrap/traefik/kustomization.yaml) (`sendAnonymousUsage=false`), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 1, tabela i pkt 2)

## Część 3: dryf (~300 słów + tabela)

Sprawdza F4 (stan w repo, dryf wykrywany i cofany), N3 (zmiany i naprawy tylko przez repo, kroki poza kodem spisane) i człon „Infrastructure as Code” z tytułu. Dwa przebiegi: tydzień 1 i tydzień 5.

Pomiar (w obu przebiegach tak samo, bez `apply`; polecenia nie trafiają do tekstu):
1. `git switch main && git pull`, czysty `git status`, `git rev-parse HEAD`.
2. `source scripts/setup-env.sh`, `export GITHUB_TOKEN="$(gh auth token)"`; w `Terraform/`: `terraform init -backend-config=backend.auto.hcl`, potem `terraform plan -detailed-exitcode -lock-timeout=10m`.
3. `./scripts/port-forward-apps.sh &`, sprawdzenie `ss -tlnp | grep -E "8989|7878|9696|8096|3000|9000"`; w `Terraform/apps/`: `terraform init -backend-config=../backend.auto.hcl`, potem ten sam `plan`.
4. Argo CD: `kubectl -n argocd get application app-of-apps -o json | jq -r '.status.sync.status, .status.health.status'` i lista zasobów z `.status.resources[]`, których `status` nie jest `Synced`.
5. Po pomiarze sprawdzić, czy równoległy job CI nie padł na blokadzie stanu (`plan` ją trzyma).

### Akapit 1: procedura (4 zdania, ~80 słów)

**Po co:** czytelnik dowiaduje się, co znaczy „dryf” i jak go zmierzono. Dryf to różnica między stanem opisanym w kodzie a stanem, który faktycznie działa (ktoś zmienił coś ręcznie albo zmiana z kodu nie weszła).

**Treść do przekazania:**
- Porównanie kodu w repo z żywym stanem w dwóch miejscach: Terraform (infrastruktura) i Argo CD (aplikacje w Kubernetesie).
- Dwa rooty Terraformu (root = osobny katalog z własnym stanem): `Terraform/` (maszyny wirtualne i Talos, Tailscale, Cloudflare, Oracle, Hetzner, GitHub, sekrety generowane) i `Terraform/apps/` (konfiguracja aplikacji: Authentik, Sonarr, Radarr, Prowlarr, Jellyfin, AdGuard, CrowdSec).
- `terraform plan -detailed-exitcode`: kod 0 = brak zmian, 1 = błąd, 2 = plan ma zmiany; te same flagi co CI (`-detailed-exitcode -lock-timeout=10m`).
- Argo CD: w repo jest jedna aplikacja, `app-of-apps`, która wdraża resztę; mierzysz jej stan (Synced/Healthy) i listę zasobów poza Synced. Reguła zdrowia w Lua w `argocd-cm` oznacza `app-of-apps` jako Degraded, gdy którykolwiek zasób (poza czekającymi na usunięcie) nie jest Synced.
- Pomiar tylko czyta: żadnego `apply`, oba przebiegi tą samą procedurą.

**Rozkład na zdania:**
1. Co to dryf i jakie dwa miejsca porównujesz (Terraform, Argo CD).
2. Terraform: dwa rooty, `plan` z kodem wyjścia i znaczenie kodów 0/1/2.
3. Argo CD: jedna aplikacja nadrzędna, jej stan i zasoby poza Synced.
4. Zastrzeżenie: pomiar tylko czyta, bez `apply`, dwa przebiegi tak samo.

**Nie pisz:** poleceń linijka po linijce, bo to dodatek; liczby „aplikacji Synced”, bo aplikacja jest jedna, liczy się zasoby.

**Cytuj:** `zajaczkowska-2025` (s. 37): definicja dryfu konfiguracji w IaC, gdy stan rzeczywisty odbiega od kodu przez ręczne zmiany albo aktualizacje z zewnątrz; `opengitops-v1` (zasada 4): agenty stale obserwują stan i próbują doprowadzić go do pożądanego, czyli to, co robi Argo CD.

**Dowody:** [terraform.yaml](../../../.github/workflows/terraform.yaml) (`-detailed-exitcode -lock-timeout=10m`), [terraform-apps.yaml](../../../.github/workflows/terraform-apps.yaml), [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [argocd-cm.yaml](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml) (reguła zdrowia `app-of-apps`), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 2, pkt 1)

### Akapit 2: wynik (5 zdań, ~90 słów + tabela)

**Po co:** czytelnik widzi liczby z obu przebiegów: czy kod i rzeczywistość się zgadzały i co się zmieniło między tygodniem 1 a 5.

**Treść do przekazania:**
- Kod wyjścia `plan` dla każdego rootu w każdym przebiegu [autor uzupełnia po pomiarze].
- Dla kodu 2: liczby dodanych, zmienionych i usuniętych zasobów z `plan` i przyczyna każdej zmiany [autor uzupełnia].
- Argo CD: stan `app-of-apps` i zasoby poza Synced albo poza Healthy, z nazwą i przyczyną [autor uzupełnia].
- Różnica między przebiegami: co doszło, co zniknęło [autor uzupełnia].
- Pułapka przy odczycie: `app-of-apps` Degraded przy wszystkich zasobach Synced → zwykle nieudany CronJob (Argo CD ocenia CronJob jako niezdrowy, gdy ostatnie uruchomienie się nie udało); nieudany Job znika po 120 s, stan czyści dopiero udane uruchomienie; → nie dryf.

**Rozkład na zdania:**
1. Kody wyjścia w pierwszym przebiegu, per root.
2. Zmiany z planu z liczbami i przyczynami (albo brak zmian).
3. Stan Argo CD i zasoby poza Synced/Healthy.
4. Drugi przebieg: kody i stan Argo CD.
5. Co zmieniło się między przebiegami.

**Nie pisz:** „brak dryfu” przed wykonaniem planu; Degraded od CronJoba jako dryfu, bo to wynik kopii, nie rozjazd kodu ze stanem.

**Cytuj:** nic.

**Dowody:** [Kubernetes/AGENTS.md](../../../Kubernetes/AGENTS.md) (Degraded przez CronJob, `ttlSecondsAfterFinished: 120`), [argocd-cm.yaml](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml)

### Akapit 3: przyczyny i interpretacja (3 zdania, ~60 słów)

**Po co:** czytelnik dowiaduje się, skąd brały się znalezione różnice i czego dryf w ogóle nie widzi. Sens dla oceny: wykryty i wyjaśniony dryf = F4 działa, nie porażka.

**Treść do przekazania:**
- Znane przyczyny w `Terraform/apps` (stan z 2026-12-11, przed PR porządków #820): `plan` kończył się błędem providera Authentika na tokenie konta `pelican-sync` (`no value given for required property date_joined`) i pokazywał stałą zmianę `adguard_config.main` (`dns.allowed_clients`/`disallowed_clients` `[] -> null` oraz blok `tls`). PR #820 przypiął provider Authentika do wersji serwera; czy błąd zniknął, nikt nie sprawdził [nieznane]. Stałej zmiany AdGuarda PR nie naprawia.
- Inne znane źródła dryfu: CI na `main` pada na blokadzie stanu w OCI (`412`/`404`) i nic go nie ponawia, więc scalona zmiana może zostać niezastosowana (tak było 2026-12-01 z podbiciem Talosa, #788); po aktualizacji Talosa przerwanej przez timeout providera następny `plan` pokazuje zmianę `talos_machine` w miejscu.
- Interpretacja: dryf wykryty i wyjaśniony przyczyną = F4 działa [wniosek].
- Czego dryf nie widzi: warstw poza kodem. Z 17 warstw systemu 10 odtwarza się z kodu automatycznie, 1 półautomatycznie (fundament klastra), 6 wcale: instalacja Proxmoxa i pule ZFS, sekrety ręczne w Bitwardenie, dane aplikacji, biblioteka mediów, VM Home Assistanta, router [wniosek: policzone z tabeli B.2].

**Rozkład na zdania:**
1. Przyczyny znalezionych różnic, nazwane (pelican-sync, AdGuard, CI albo to, co wyjdzie).
2. Co to mówi o F4: wykryty i wyjaśniony dryf.
3. Czego dryf nie obejmuje: liczba warstw poza kodem i ich nazwy.

**Nie pisz:** `apply` jako części pomiaru, bo pomiar tylko czyta; historii dawnych dryfów (np. „recovery” z 2026-06-23), bo to `implementacja.md` część 7.

**Cytuj:** nic.

**Decyzja przed pisaniem:** czy przed pierwszym przebiegiem naprawiasz `pelican-sync` i `adguard_config.main`, czy mierzysz stan obecny i opisujesz kod 2 (albo 1) z przyczyną. Pytanie 1.

**Dowody:** [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (§6 pkt 4: błąd `date_joined` i stała zmiana AdGuarda), [459b17a](https://github.com/ThePhaseless/Interstellar/commit/459b17a) (PR #820, przypięcie providera), [Terraform/apps/.terraform.lock.hcl](../../../Terraform/apps/.terraform.lock.hcl), [CLAUDE.md](../../../CLAUDE.md) (CI na blokadzie stanu), [10dc12a](https://github.com/ThePhaseless/Interstellar/commit/10dc12a) (#788), [Terraform/AGENTS.md](../../../Terraform/AGENTS.md) (`talos_machine` i timeout), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (tabela B.2)

### Akapit 4: co dryf mówi o IaC z tytułu (4 zdania, ~70 słów)

**Po co:** czytelnik dowiaduje się, w jakim zakresie praca sprawdziła drugi człon tytułu. To jedyne sprawdzenie IaC w pracy, więc trzeba uczciwie powiedzieć, co dowodzi, a czego nie.

**Treść do przekazania:**
- Kod 0 w obu rootach i `app-of-apps` Synced/Healthy w obu przebiegach = żywy stan w tych dwóch chwilach jest opisany w repozytorium.
- To jedyne sprawdzenie IaC w pracy: odbudowa od zera wypadła z celu (decyzja autora 2026-12-11).
- Granica: zgodność stanu z kodem ≠ dowód, że kod zbuduje system od nowa (`plan` porównuje z istniejącym stanem, nic nie buduje).
- Warstw poza kodem (6 z 17, akapit 3) dryf nie sprawdza [wniosek].

**Rozkład na zdania:**
1. Co znaczy wynik zgodny w obu przebiegach.
2. Że to jedyne sprawdzenie IaC i dlaczego (odbudowa poza celem).
3. Czego zgodność nie dowodzi: odbudowy od zera.
4. Czego dryf nie obejmuje: warstwy poza kodem.

**Nie pisz:** dryfu jako dowodu odtwarzalności; czasu odbudowy ani RTO, bo tego nie mierzysz (decyzja 2026-12-11); oceny całego celu, bo to `podsumowanie.md`.

**Cytuj:** `opengitops-v1` (zasada 4), tylko odesłanie do akapitu 1, bez nowego cytatu.

**Dowody:** [plan/README.md](README.md) (§0, decyzja 3), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.2, kolumna „Automatycznie?”)

## Część 4: dostępność (~240 słów + tabela albo wykres)

Sprawdza N4 (dostępność, SLO 99%; próg autora z 2026-12-11) i F1 (zamienniki usług chmurowych działają w domu pod jedną domeną).

Pomiar (tydzień 5, przed 2027-02-15; polecenia nie trafiają do tekstu):
1. `kubectl -n observability port-forward svc/mimir 9009:9009` (dostęp sprawdzony 2026-12-11).
2. Zapytania `query_range` do `http://localhost:9009/prometheus/api/v1/query_range`, krok 60 s, paczki po 7 dni (10 080 punktów, poniżej limitu 11 000 na serię [wniosek]): SLI żądań `sum(increase(traefik_service_requests_total{service=~"<usługi>", code!~"5.."}[1d])) / sum(increase(traefik_service_requests_total{service=~"<usługi>"}[1d]))`; minuty z próbkami `count_over_time(count(kube_node_status_condition)[1d:1m])` (oczekiwane 1440 na dobę); gotowość `avg_over_time(kube_pod_status_ready{namespace="<ns>", condition="true"}[1d])`.
3. Albo Grafana, Explore → Inspect → Data → CSV.

### Akapit 1: źródło i miara (4 zdania, ~70 słów)

**Po co:** czytelnik dowiaduje się, skąd pochodzą liczby dostępności i co dokładnie znaczy „dostępny”. SLI (service level indicator) to zmierzona wielkość, np. udział udanych żądań; SLO (service level objective) to jej cel, tu 99%.

**Treść do przekazania:**
- Źródło: Mimir (baza metryk) w tym samym klastrze; Alloy zbiera metryki co 60 s (repo nie ustawia `scrape_interval`, więc obowiązuje domyślna wartość); Mimir trzyma dane 90 dni.
- Okres: od pierwszej próbki (2026-11-17, ok. 00:01 UTC [pomiar 2026-12-11]) do eksportu w tygodniu 5 [autor uzupełnia: data eksportu].
- SLI 1: udział żądań na Traefiku bez błędu 5xx (`traefik_service_requests_total`, per usługa).
- SLI 2: gotowość podów aplikacji (`kube_pod_status_ready`) i węzłów (`kube_node_status_condition`, Ready).
- Metryka `up` odpada: Alloy przepuszcza do Mimira tylko metryki z listy, a `up` na niej nie ma; w Mimirze brak jej serii [pomiar 2026-12-11].

**Rozkład na zdania:**
1. Skąd dane: Mimir w klastrze, interwał zbierania, retencja.
2. Okres pomiaru z datami.
3. Definicja SLI z żądań na Traefiku.
4. Drugi SLI: gotowość podów i węzłów.

**Nie pisz:** `up` jako miary, bo jej nie ma w Mimirze; nazw paneli Grafany ani zapytań PromQL w tekście, bo to dodatek.

**Cytuj:** `sre-workbook` (rozdz. 2, „What to Measure: Using SLIs”): SLI jako stosunek dobrych zdarzeń do wszystkich; `sre-book` (rozdz. 4): definicje SLI i SLO.

**Dowody:** [mimir.yaml](../../../Kubernetes/bootstrap/observability/config/mimir.yaml) (`90d`), [alloy.alloy](../../../Kubernetes/bootstrap/observability/config/alloy.alloy) (reguła `keep_dashboard_and_alert_metrics`, lista metryk bez `up`), [grafana-datasources.yaml](../../../Kubernetes/bootstrap/observability/config/grafana-datasources.yaml) (adres Mimira), [ba035dc](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 6, pkt 1–3)

### Akapit 2: luki i okna wyłączone (4 zdania, ~70 słów)

**Po co:** czytelnik dowiaduje się, jak potraktowano chwile, w których brak danych, i przerwy planowe. Bez tego wynik byłby albo zawyżony (luki pominięte), albo niejasny.

**Treść do przekazania:**
- Luka = brak próbki dłużej niż dwa interwały zbierania, czyli ponad 2 min [wniosek]; przyczyny: awaria klastra, restart Mimira albo Alloya, pełny wolumen.
- Dwa wyniki: dolny (luka liczona jako niedostępność) i górny (luka wyłączona z okresu).
- Każda luka dłuższa niż 15 min wyjaśniona z logów jądra w Lokim (`{app="talos-kmsg-shipper"}`, Loki trzyma 720 h) albo z historii awarii.
- Okna planowe: cotygodniowy restart routera w poniedziałek o 03:00; codzienne zatrzymanie AdGuarda od 04:30 na czas kopii `home-backup` (wolumen RWO, kopia nie zamontuje go przy działającym AdGuardzie). Traefik tego drugiego nie widzi, bo DNS w LAN idzie poza nim.

**Rozkład na zdania:**
1. Definicja luki (próg 2 min) i jej przyczyny.
2. Dwa wyniki: dolny i górny.
3. Wyjaśnianie luk powyżej 15 min i skąd.
4. Okna planowe: router i AdGuard, i jak je potraktowano.

**Nie pisz:** luk pominiętych bez słowa; modelu routera, bo to nieistotne dla wyniku.

**Cytuj:** nic.

**Decyzja przed pisaniem:** czy restart routera i nocne zatrzymanie AdGuarda liczysz jako przestój planowy wyłączony z dostępności, czy jako niedostępność. Pytanie 6.

**Dowody:** [CLAUDE.md](../../../CLAUDE.md) (restart routera, poniedziałek 03:00; Loki `talos-kmsg-shipper`), [home-backup cronjob.yaml](../../../Kubernetes/apps/home-backup/cronjob.yaml) (`30 4 * * *`), [home-backup.sh](../../../Kubernetes/apps/home-backup/scripts/home-backup.sh) (skalowanie AdGuarda do 0), [loki.yaml](../../../Kubernetes/bootstrap/observability/config/loki.yaml) (`720h`), [6046838](https://github.com/ThePhaseless/Interstellar/commit/6046838) (Mimir zabijający się sam)

### Akapit 3: wynik (4 zdania, ~65 słów + tabela albo wykres dzienny)

**Po co:** czytelnik widzi dostępność per usługa wobec SLO 99% i najdłuższą przerwę z przyczyną. To wynik dla N4 i F1.

**Treść do przekazania:**
- Dostępność dolna i górna per usługa [autor uzupełnia po eksporcie].
- Najdłuższa przerwa z czasem i przyczyną [autor uzupełnia].
- SLO 99% oznacza dopuszczalne 1% czasu bez usługi, ok. 7,2 h na 30 dni [wniosek: rachunek].
- Usługi z metrykami Traefika w Mimirze (24 dni wstecz od 2026-12-11) [pomiar 2026-12-11]: Authentik (i jego outpost), AdGuard, Bazarr, Jellyfin, qBittorrent, Radarr, Seerr, Sonarr, Pelican (4 trasy), Pagewire, c-oop, copyparty, Immich.
- Dla AdGuarda i Pelicana Traefik widzi tylko panel: zapytania DNS i ruch serwerów gier (UDP na osobnym adresie `192.168.1.13`) idą obok Traefika, więc dla nich liczy się gotowość podów [wniosek].
- SLA usługi chmurowej tylko jako tło, jeśli w ogóle.

**Rozkład na zdania:**
1. Wynik dla wybranych usług: zakres dolny–górny (odesłanie do tabeli).
2. Najdłuższa przerwa: kiedy, ile, dlaczego.
3. Wynik wobec SLO 99% (N4) i co to mówi o F1.
4. Zastrzeżenie dla usług, których ruch omija Traefika, albo tło SLA.

**Nie pisz:** „wysoka dostępność” bez liczby; porównania z SLA bez źródła.

**Cytuj:** nic z listy. Luka 6 w `literatura.md`: SLA porównywalnej usługi niepobrane; potrzebne tylko, jeśli porównujesz.

**Decyzja przed pisaniem:** które usługi idą do tabeli. Propozycja [wniosek]: te, które zastępują usługi chmurowe z tytułu (Immich, copyparty, AdGuard, Pelican) plus Authentik, bo bez niego nie działa żadna. Pytanie 3.

**Dowody:** [plan/technologie.md](technologie.md) (N4, SLO 99%), [adguard.tf](../../../Terraform/apps/adguard.tf), [pelican-panel ingress.yaml](../../../Kubernetes/apps/pelican-panel/ingress.yaml), [CLAUDE.md](../../../CLAUDE.md) (`games.nerine.dev`: panel na Traefiku, gry UDP na `192.168.1.13`)

### Akapit 4: czego pomiar nie widzi (2 zdania, ~35 słów)

**Po co:** czytelnik dowiaduje się o granicach pomiaru, zanim przeczyta wnioski. Krótko, bo pełne ograniczenia są w podsumowaniu.

**Treść do przekazania:**
- Monitoring w tym samym klastrze → awaria klastra = luka w danych, brak zapisu niedostępności.
- Poza zasięgiem Traefika: awarie przed nim (łącze, router, rekord A, `cloudflare-ddns`).
- Brak żądań w danej godzinie ≠ dowód dostępności.
- Okres to ok. 2 miesiące (od 2026-11-17 do eksportu w styczniu) [wniosek].

**Rozkład na zdania:**
1. Ślepe miejsca: monitoring w monitorowanym klastrze i wszystko przed Traefikiem.
2. Brak ruchu i krótki okres.

**Nie pisz:** tego jako wniosku całej pracy, bo to `podsumowanie.md` część 2.

**Cytuj:** nic.

**Dowody:** [CLAUDE.md](../../../CLAUDE.md) (brak split-horizon, rekordy A z `cloudflare-ddns`), [07-weryfikacja.md](zrodla/07-weryfikacja.md) (temat 6, tabela kandydatów: kolumna „Czego nie widzi”)

## Część 5: awarie z historii (~180 słów)

Sprawdza N3 (naprawy przez repo czy ręcznie) i N4. F5 (codzienna kopia poza domem) tylko negatywnie: żadna awaria w historii nie zapisuje odtworzenia danych z kopii [wniosek z tabeli B.6].

### Akapit 1: zasada doboru (2 zdania, ~30 słów)

**Po co:** czytelnik dowiaduje się, dlaczego te dwie awarie i jak je opisano. Rola wobec części 4: uzupełnienie pomiaru dostępności, obie sprzed okresu Mimira.

**Treść do przekazania:**
- Dwie awarie, każda w tym samym układzie: objaw → przyczyna → naprawa (w kodzie czy ręcznie) → czas → wymaganie.
- Czas ze znaczników commitów: górna granica, nie pomiar [wniosek]; obie awarie sprzed 2026-11-17 → brak metryk.
- Dobór: jedna pokazuje słabość IaC (zmiana trafia wszędzie naraz), druga jego granicę (przyczyna poza kodem) [wniosek].

**Rozkład na zdania:**
1. Ile awarii, po co i czym się różnią.
2. Układ opisu i zastrzeżenie o czasie z commitów.

**Nie pisz:** historii zmian i pozostałych awarii, bo to `implementacja.md` część 7.

**Cytuj:** nic.

**Decyzja przed pisaniem:** trzecia awaria tylko kosztem innej części (ustalenie planu z 2026-12-11). Pytanie 2.

**Dowody:** [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (tabela B.6), [plan/README.md](README.md) (§0, ustalenia planu)

### Akapit 2: kubelet na wszystkich węzłach, 2026-08-19 (4 zdania, ~75 słów)

**Po co:** czytelnik widzi na przykładzie, że IaC rozsyła błąd na wszystkie węzły naraz, ale też naprawia go jedną zmianą w kodzie. Znaczenie: dowód dla N3, lekcja o ryzyku.

**Treść do przekazania:**
- Zmiana: dodanie do konfiguracji kubeleta pasm `shutdownGracePeriodByPodPriority` (kolejność zamykania podów, żeby magazyn danych wyłączał się po swoich klientach).
- Przyczyna: domyślnie w Talosie `shutdownGracePeriod` 30 s i `shutdownGracePeriodCriticalPods` 10 s; kubelet odrzuca konfigurację z pasmami, gdy któraś z tych wartości > 0.
- Objaw: kubelet w pętli restartów na wszystkich trzech węzłach; klaster w dół, z nim AdGuard → `terraform apply` bez rozwiązywania nazw backendu stanu w OCI i hosta `carbon`.
- Naprawa w kodzie: obie wartości na `0s`, potem `apply` z obejściem niedostępnego providera Proxmoxa (`-refresh=false -target=talos_machine_configuration_apply.controlplane`, stan z tamtego dnia; dzisiejszy wpis w `CLAUDE.md` podaje wariant dla modułów per węzeł, wprowadzonych dopiero 2026-10-02).
- Czas: od commita zmiany 15:21 do commita poprawki 17:10, ok. 1 h 50 min górnej granicy [wniosek].
- Wniosek: ani `-parallelism=1` (wtedy), ani dzisiejszy łańcuch modułów per węzeł nie rozkłada w czasie zmiany konfiguracji (`apply` kończy się przed restartem kubeleta) → jedna wartość kładzie wszystkie węzły naraz; bezpieczniej `-target` na jeden węzeł [wniosek z wpisów `40f9ca2` i `CLAUDE.md`].

**Rozkład na zdania:**
1. Jaka zmiana i po co.
2. Co się stało: kubelet na trzech węzłach, klaster i DNS w dół.
3. Naprawa: w kodzie, plus `apply` z obejściami; czas jako górna granica.
4. Co to mówi o IaC i o N3: błąd wszędzie naraz, naprawa przez repo.

**Nie pisz:** „przestój 1 h 50 min” jako pomiaru, bo to odstęp między commitami; pełnych poleceń `apply`.

**Cytuj:** nic.

**Dowody:** [ed3641f](https://github.com/ThePhaseless/Interstellar/commit/ed3641f) (2026-08-19 15:21, pasma), [59abe12](https://github.com/ThePhaseless/Interstellar/commit/59abe12) (17:10, wartości na zero), [40f9ca2](https://github.com/ThePhaseless/Interstellar/commit/40f9ca2) (zapis wpisu: `-parallelism=1`, `-target=talos_machine_configuration_apply.controlplane`), [feb2ee9](https://github.com/ThePhaseless/Interstellar/commit/feb2ee9) (2026-10-02, łańcuch modułów per węzeł), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.6, wiersz 2026-08-19), [CLAUDE.md](../../../CLAUDE.md) (wpis o `shutdownGracePeriodByPodPriority` i obejściach), [talos.tf](../../../Terraform/talos.tf)

### Akapit 3: konflikt IP z DHCP, 2026-09-21/22 (4 zdania, ~75 słów)

**Po co:** czytelnik widzi awarię, której przyczyna leżała poza kodem, więc IaC jej nie wykrył ani nie naprawił. Znaczenie: granica podejścia; router poza repo jako realne ryzyko.

**Treść do przekazania:**
- Objawy na węźle talos-3: znikanie stanu Ready mniej więcej co godzinę, timeouty etcd, nieudane odnowienia dzierżaw kubeleta, burze odbudów replik Longhorna, zawieszony klient NFSv4; wyglądało na awarię węzła albo hypervisora.
- Przyczyna: pula DHCP routera obejmowała prawie całą podsieć (`192.168.1.2-253`); po zaplanowanym restarcie routera w poniedziałek 2026-09-21 o 03:00 dekoder TV dostał ten sam adres co talos-3. Ruch powrotny z internetu → dekoder: 100% utraty odpowiedzi DNS na talos-3, brak wychodzącego TCP, sieć lokalna sprawna.
- Doraźne gaszenie skutków w trakcie incydentu (2026-09-21 i noc na 22): wygaszenie klienta NFSv4 talos-3 po stronie serwera (bez restartu węzła), pauza odbudów Longhorna.
- Naprawa ręczna na routerze, poza kodem: zawężenie puli DHCP do `192.168.1.180-253` i drugi restart routera, bo zmiana puli nie odbiera wydanej dzierżawy. Potwierdzenie 2026-09-22 11:21: jedna odpowiedź ARP, utrata DNS 100% → 0%, TCP 0/5 → 5/5.
- Czas: od restartu routera (poniedziałek 03:00) do potwierdzenia (wtorek 11:21), ok. 32 h górnej granicy [wniosek]; przed okresem Mimira.
- Wniosek dla N3: router jest jedną z 6 warstw poza kodem; ta awaria to krok poza repo, który trzeba spisać [wniosek].

**Rozkład na zdania:**
1. Objawy na węźle i dlaczego myliły.
2. Przyczyna: ten sam adres u dekodera po restarcie routera.
3. Naprawa ręczna na routerze i czas jako górna granica.
4. Co to mówi o granicy IaC i o N3.

**Nie pisz:** modelu routera, adresów MAC ani diagnostyki krok po kroku, bo to szczegóły bez wpływu na wynik; czasu jako zmierzonego przestoju.

**Cytuj:** nic.

**Dowody:** [9903e08](https://github.com/ThePhaseless/Interstellar/commit/9903e08) (przyczyna, start o 03:00 w poniedziałek), [67466a5](https://github.com/ThePhaseless/Interstellar/commit/67466a5) (potwierdzenie po drugim restarcie), [1b7ad54](https://github.com/ThePhaseless/Interstellar/commit/1b7ad54) (wygaszenie klienta NFSv4 na talos-3), [f75a932](https://github.com/ThePhaseless/Interstellar/commit/f75a932) (pauza odbudów Longhorna), [CLAUDE.md](../../../CLAUDE.md) (wpis o puli DHCP), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.2: router „nie”; B.6)

## Pytania do autora

1. Dryf: czy przed pierwszym przebiegiem naprawiasz `pelican-sync` (błąd `date_joined`) i stałą zmianę `adguard_config.main`, czy mierzysz stan obecny i opisujesz kod 2 z przyczyną? Otwarte. Planu `Terraform/apps` po przypięciu providera w #820 nikt nie zapisał.
2. Czy dodajesz trzecią awarię (kosztem innej części)? Kandydaci: CrowdSec 2026-12-02 → 12-06 (po rotacji logu Traefika agent przestał go czytać, przez 3,5 dnia nie zadziałał żaden scenariusz oparty na logach; naprawa `poll_without_inotify`, [f2d78ea](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea)); CI 2026-12-01 (podbicie Talosa #788 scalone, `apply` padł na blokadzie stanu i nikt go nie ponowił, [10dc12a](https://github.com/ThePhaseless/Interstellar/commit/10dc12a)). Otwarte.
3. Które usługi pokazujesz w tabeli dostępności? Metryki Traefika są dla 13 aplikacji, czyli 17 usług Traefika (Authentik 2, Pelican 4) [pomiar 2026-12-11]; lista w części 4, akapit 3. Otwarte.
4. Co przepadło przy odtworzeniu `app-of-apps` przed 2026-03-07 i kiedy ([4f47a7b](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b) zapisuje tylko regułę „nigdy nie odtwarzaj zasobów Argo CD”)? Otwarte; potrzebne tylko, jeśli to ma być trzecia awaria.
5. Czy powiadomienia na Discordzie (nazwy kont, tytuły mediów) i maile przez relay Oracle to „treści” w sensie N1, czy metadane? Otwarte.
6. Czy restart routera (poniedziałek 03:00) i nocne zatrzymanie AdGuarda (od 04:30) to przestój planowy wyłączony z dostępności? Otwarte.
7. Poza repo: czy telefony domowników robią kopie zdjęć do Google lub iCloud, czy urządzenia Tuya i Aqara są nadal połączone z chmurą producentów, u kogo są skrzynki pocztowe z domeną? Otwarte; bez odpowiedzi wiersz inwentarza zostaje „[nieznane]”.
8. ~~Kryterium N1~~ ustalone 2026-12-11: żadne treści jawnie u obcych; metadane (Google przy logowaniu, Cloudflare przy DNS) dozwolone, spisane, w ograniczeniach.
9. ~~Próg N4~~ ustalony 2026-12-11: SLO 99%.
10. ~~Wariant testu odbudowy (S1, S2) i RTO~~ rozstrzygnięte 2026-12-11: odbudowa, RTO i kroki ręczne wypadają z pracy.

## Rysunki i tabele

1. Inwentarz prywatności (część 2, akapit 2). Kolumny: kategoria danych | gdzie leży | kto poza domem czyta jawnie | kto widzi szyfrogram albo metadane | potwierdzone poleceniem (tak/nie). Wiersze znane dziś:
   - zdjęcia (Immich) | dom, NFS | nikt | Hetzner: szyfrogram Borg;
   - bazy aplikacji (Authentik, Immich, *arr) | dom, Longhorn | nikt | Hetzner: szyfrogram;
   - hasło Borga i klucz SSH do Storage Boxa | Bitwarden, stan Terraformu w OCI | Oracle, runnery GitHuba [wniosek] | Bitwarden: szyfrowanie end-to-end;
   - logowanie | Authentik w domu | Google (metadane), Gravatar (skrót e-maila) | brak;
   - zdarzenia kont i powiadomienia | dom | Discord | brak;
   - poczta wychodząca | Postfix w domu | Oracle (relay) [wniosek] | brak;
   - zapytania DNS | AdGuard, CoreDNS | Cloudflare, Google (metadane) | brak;
   - logi dostępu i przepływy | Loki w domu | nikt | Hetzner: szyfrogram;
   - dane CrowdSec | dom | Central API [nieznane do pomiaru] | brak;
   - sieć administracyjna | Tailscale | Tailscale: lista urządzeń, logi klientów [wniosek] | treść ruchu: WireGuard;
   - nazwy usług i domowe IP | Cloudflare DNS, logi CT, repo publiczne | każdy | brak;
   - poza repo (telefony, Tuya, Aqara, poczta) | [nieznane] | [autor uzupełnia] | [autor uzupełnia].
   Obok druga, mniejsza tabela z pomiaru 24 h: źródło (przestrzeń nazw, pod) | cel (IP, właściciel) | port | liczba przepływów | jest w inwentarzu?
2. Dryf (część 3, akapit 2). Kolumny: przebieg (tydzień 1 / tydzień 5, data, commit) | root (`Terraform/`, `Terraform/apps/`) | kod wyjścia | dodane / zmienione / usunięte | przyczyna każdej zmiany. Pod nią albo w tej samej tabeli dwa wiersze Argo CD: przebieg | `app-of-apps` sync | health | zasoby poza Synced (rodzaj, nazwa, przyczyna).
3. Dostępność (część 4, akapit 3). Kolumny: usługa | SLI (żądania bez 5xx albo gotowość podów) | okres | dostępność dolna [%] | górna [%] | luki [min] | najdłuższa przerwa [min] | przyczyna. Zamiast tabeli albo obok: wykres dzienny SLI z linią 99%.
