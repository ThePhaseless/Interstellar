# Przewodnik: chapters/podsumowanie.md

Rola: ostatni rozdział odpowiada na problem badawczy ze wstępu. Każdy cel szczegółowy (prywatność, dostępność, trwałość danych, bezpieczeństwo dostępu, koszt wobec subskrypcji, zgodność z gitem jako sprawdzenie IaC) dostaje wynik z `weryfikacja.md` albo `koszty.md` i ocenę: osiągnięty, nie osiągnięty albo nie zmierzono. Potem trzy ograniczenia (jeden host, łącze i router poza kodem, granice weryfikacji) i trzy kierunki dalszych prac (odbudowa od zera z pełnym odtworzeniem danych do PVC i baz, sonda dostępności spoza klastra, kopie danych, które dziś ich nie mają); żadnych nowych faktów, każda liczba stoi już wcześniej w pracy.
Budżet: około 445 słów (245 + 100 + 100), 25 zdań (13 + 6 + 6), plus tabela.
Kiedy: tydzień 6, 12–18.01.2027, razem z częścią 1 wstępu i streszczeniami; pod koniec tygodnia cała wersja idzie do promotora. Wcześniej muszą być gotowe: cele szczegółowe we wstępie (część 2, tydzień 1, 11–14.12.2026), inwentarz prywatności, inwentarz kopii i próbne odtworzenie z Borga (tydzień 2), drugi przebieg dryfu, eksport z Mimira oraz rozdziały `weryfikacja.md` i `koszty.md` (tydzień 5, 05–11.01.2027).

Nagłówek w pliku: `# Podsumowanie {-}` (bez numeru, bez podrozdziałów; uwaga promotora z 2026-12-29).

## Część 1: cele szczegółowe a wyniki (~245 słów + tabela)

Każdy akapit tej części ma trzy warstwy: co jest ustalone już dziś (progi, daty, awarie), reguła oceny i wynik, który wpisujesz po pomiarach. Wyników jeszcze nie ma: dryf, eksport z Mimira, oba inwentarze, próbne odtworzenie i faktura za prąd są przed tobą.

### Akapit 1: cel główny w skrócie (2 zdania, ~35 słów)

**Po co:** czytelnik od razu dostaje odpowiedź na problem: czy cel główny osiągnięto. Wnioski to osobny, obowiązkowy element pracy inżynierskiej ([Z100] §7 ust. 1 pkt 1); poradnik szablonu [DOD] wymaga, żeby odnosiły się wprost do celu, więc akapit wraca do celu tymi samymi słowami co wstęp.

**Treść do przekazania:**
- Cel główny: [autor uzupełnia: brzmienie celu głównego z `chapters/wstep.md`, część 2, akapit 2]. Robocza notatka autora z 2026-12-08 (nie tekst pracy): odtworzyć na własnych zasobach jakość i zaufanie chmury kosztem utrzymania (prąd, czas, zdalny magazyn kopii) jak najbliższym odpowiednikom.
- Problem badawczy: [autor uzupełnia: pytanie ze wstępu, część 2, akapit 1]; odpowiedź pada tymi samymi słowami.
- Ocena musi objąć oba człony tytułu: „częściowa repatriacja” (zdjęcia, pliki, DNS z blokowaniem reklam, serwer gry przeniesione do domu; kopie, DNS domeny, logowanie Google, Tailscale zostały w chmurze) i „Infrastructure as Code” (sprawdzane dryfem, akapit 6).
- Ocena ogólna: [autor uzupełnia po akapitach 2–6: osiągnięty, częściowo, nie]. Reguła: jeden wiersz tabeli z „nie zmierzono” (bezpieczeństwo dostępu) → ocena ogólna + zastrzeżenie o tej jednej cesze bez pomiaru, nigdy pełne „osiągnięty” [wniosek].

**Rozkład na zdania:**
1. Cel główny słowami wstępu + ocena ogólna z jednym zastrzeżeniem: bezpieczeństwo dostępu bez pomiaru.
2. Zapowiedź tabeli: jeden wiersz na cel szczegółowy, z wynikiem, miejscem w pracy i oceną.

**Nie pisz:** streszczenia rozdziałów, bo ten rozdział ocenia, a nie streszcza; „w pełni osiągnięty”, gdy któryś wiersz ma „nie zmierzono”; nowego brzmienia celu, bo cel jest jeden, we wstępie.

**Cytuj:** nic.

**Dowody:** [main.tex](../main.tex) (\title), [02-cel-i-zakres.md](zrodla/02-cel-i-zakres.md) („Ustalenia autora (2026-12-08)”), [README.md](README.md) (§0, decyzja 3), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (§2, wiersz 13)

### Akapit 2: prywatność (2 zdania, ~40 słów)

**Po co:** odpowiedź na najważniejszą cechę celu: kto poza domem widzi dane i w jakiej postaci. Ocena wobec kryterium N1 ustalonego przed pomiarem.

**Treść do przekazania:**
- Kryterium N1 (autor, 2026-12-11): żadne treści (pliki, zdjęcia, bazy) jawnie u podmiotów zewnętrznych; metadane (logowanie, DNS) dozwolone, ale spisane.
- Trzy kategorie z inwentarza: jawne (podmiot czyta treść), szyfrogram (podmiot trzyma dane bez klucza), metadane (kto, kiedy, jaka nazwa).
- Przepływy znane z repo, kategoria do potwierdzenia pomiarem 24 h ruchu wychodzącego: Google (jedyna metoda logowania do Authentika, commit `2b33dec` z 2026-02-24 na gałęzi migracyjnej, na `main` od 2026-02-26; resolver 8.8.8.8 dla podów); Cloudflare (upstream DNS AdGuarda `https://1.1.1.1/dns-query`, resolver 1.1.1.1 dla podów i publiczne rekordy `nerine.dev` z `proxied = false`, więc ruch HTTP omija Cloudflare); Hetzner Storage Box (kopie Borg w trybie `repokey`, czyli szyfrogram); Tailscale (serwer koordynacji jako usługa); Gravatar (awatary w Authentiku), Discord (powiadomienia), relay poczty w OCI.
- Hasło Borga (stan Terraformu w OCI) + klucz repozytorium (u Hetznera) = możliwość odszyfrowania kopii [wniosek].
- Wynik: [autor uzupełnia: tabela z `weryfikacja.md`, część 2: co jawnie i do kogo, ruch spoza inwentarza].
- Reguła oceny: N1 spełnione, gdy w kolumnie „jawne” są tylko metadane, a każde ma nazwany podmiot.

**Rozkład na zdania:**
1. Kto widzi co: wyliczenie trzech kategorii z nazwami podmiotów.
2. Ocena wobec N1 + które metadane zostają u stron trzecich.

**Nie pisz:** „prywatność spełniona” bez kryterium; [wniosek] o haśle Borga jako wyniku pomiaru; „dane nie opuszczają domu”, bo kopie i metadane wychodzą.

**Cytuj:** nic.

**Decyzja przed pisaniem:** powiadomienia na Discordzie (nazwy kont, tytuły mediów) i maile przez relay w OCI: „treści” czy metadane w sensie N1 (pytanie 5 w przewodniku `weryfikacja.md`). Od tego zależy, czy N1 jest spełnione.

**Dowody:** [authentik.tf](../../../Terraform/apps/authentik.tf) (Google, Gravatar), [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec), [adguard.tf](../../../Terraform/apps/adguard.tf), [cloudflare.tf](../../../Terraform/cloudflare.tf), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: resolvery podów 1.1.1.1 i 8.8.8.8), [borg-backup.sh](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh), [05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) (§4.2), [weryfikacja.md](weryfikacja.md) (część 2), [technologie.md](technologie.md) (część 1, akapit 3)

### Akapit 3: dostępność i awarie (3 zdania, ~60 słów)

**Po co:** odpowiedź na cechę „dostępność”: jaki odsetek czasu usługi działały w okresie pomiaru wobec progu i jak skończyły się dwie awarie z historii. SLO (service level objective) = docelowa wartość wskaźnika; SLI = tu odsetek dobrych odpowiedzi.

**Treść do przekazania:**
- Wymagania: N4 (dostępność, SLO 99%, próg autora z 2026-12-11) i F1 (zamienniki usług działają w domu).
- SLI: odpowiedzi Traefika bez błędu 5xx + gotowość podów i węzłów; źródło: Mimir w tym samym klastrze, retencja 90 dni, pierwsza próbka 2026-11-17 [pomiar 2026-12-11]; eksport w tygodniu 5, najpóźniej przed 2027-02-15. Okres ok. 7–8 tygodni [wniosek].
- Wynik: [autor uzupełnia: dostępność dolna (luki = niedostępność) i górna (luki pominięte), za okres z datami, per usługa; najdłuższa przerwa z przyczyną].
- Reguła oceny: dolna granica ≥ 99% → N4 spełnione; ≥ 99% tylko górna → wynik zależy od luk i trzeba to powiedzieć [wniosek].
- Luka = brak próbki dłużej niż 2 min [wniosek]; awaria całego klastra → luka zamiast zapisanej niedostępności; poza wzrokiem Traefika: łącze, router, rekord DNS. Okna planowe (restart routera w poniedziałek 03:00, nocne zatrzymanie AdGuarda od 04:30): wyłączone czy nie, pytanie 6 w przewodniku `weryfikacja.md`.
- Awaria 1, 2026-08-19: jedno ustawienie kubeleta (`shutdownGracePeriodByPodPriority` bez wyzerowania dwóch starszych pól) → kubelet w pętli restartów na wszystkich 3 węzłach, z klastrem padł AdGuard (DNS) → naprawa w kodzie i `terraform apply` z obejściami; commity 15:21 → 17:10, ok. 1 h 50 min jako górna granica [wniosek]. Wniosek dla IaC: jedna wartość w kodzie → wszystkie węzły naraz [wniosek].
- Awaria 2, 2026-09-21/22: niestabilny węzeł talos-3, burze odbudów Longhorna, zawieszony klient NFS; przyczyna poza kodem: po cotygodniowym restarcie routera (poniedziałek 03:00) dekoder TV dostał z DHCP ten sam adres IP co węzeł → naprawa ręczna na routerze: pula DHCP zawężona do 192.168.1.180–253 i drugi restart routera, bo zmiana puli nie odbiera wydanej dzierżawy; potwierdzenie 2026-09-22 11:21. Od restartu do potwierdzenia ok. 32 h górnej granicy [wniosek].
- Obie awarie sprzed pierwszej próbki Mimira → przestój niezmierzony; czas z commitów = tylko górna granica [wniosek].

**Rozkład na zdania:**
1. Wynik: dostępność dolna i górna za okres z datami, wobec SLO 99%.
2. Luki: ile, skąd, jak policzone, i co to zmienia w ocenie N4.
3. Dwie awarie: jedna naprawiona w kodzie, druga ręcznie poza kodem; historia nie mierzy przestoju.

**Nie pisz:** „wysoka dostępność” bez liczby; czasu z commitów jako zmierzonego przestoju; przebiegu awarii krok po kroku, bo to `weryfikacja.md`, część 4; modelu routera.

**Cytuj:** nic (SLI i SLO z `sre-book` definiujesz wcześniej).

**Dowody:** [mimir.yaml](../../../Kubernetes/bootstrap/observability/config/mimir.yaml) (`compactor_blocks_retention_period: 90d`), [alloy.alloy](../../../Kubernetes/bootstrap/observability/config/alloy.alloy), [`ed3641f`](https://github.com/ThePhaseless/Interstellar/commit/ed3641f), [`59abe12`](https://github.com/ThePhaseless/Interstellar/commit/59abe12), [`9903e08`](https://github.com/ThePhaseless/Interstellar/commit/9903e08), [`67466a5`](https://github.com/ThePhaseless/Interstellar/commit/67466a5), [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: kubelet, pula DHCP), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.6), [technologie.md](technologie.md) (pytanie 2)

### Akapit 4: trwałość danych i bezpieczeństwo dostępu (2 zdania, ~40 słów)

**Po co:** odpowiedź na dwie cechy celu w kolejności ze wstępu: trwałość danych ma od 2026-12-12 wynik i ocenę (decyzja 10), bezpieczeństwo dostępu jako jedyna cecha dostaje „nie zmierzono” z powodem.

**Treść do przekazania:**
- Trwałość danych (F5, codzienna kopia poza domem). Próg (decyzja 10): dane osobiste spełniają 3-2-1 albo luka jest nazwana, a próbka odtworzona z Borga zgadza się z oryginałem bajt w bajt.
- Ustalone przed pomiarem: kopie powstają co noc (CronJob `borgbackup` o 03:00 UTC i dziewięć kolejnych, do `games-backup` o 05:00 UTC) do Hetzner Storage Box; dane osobiste mają dziś 2 kopie, w tym 1 poza domem [wniosek z konfiguracji]; biblioteka mediów, VM Home Assistanta i `/etc/pve` nie mają kopii poza domem; światy gier i skany Pagewire mają ją od 2026-12-12.
- Wynik: [autor uzupełnia po pomiarze: z `weryfikacja.md`, część 5: wynik 3-2-1 dla danych osobistych z nazwaną luką, jeśli jest; liczba plików w próbce i zgodnych; czy zrzut bazy dał się odczytać].
- Reguła oceny: osiągnięty, gdy cała próbka zgodna i dane osobiste spełniają 3-2-1 albo luka jest nazwana; zastrzeżenie: to próbka, nie odtworzenie całych danych do PVC i baz [wniosek].
- Bezpieczeństwo dostępu (F2, F3, N2): tylko opis architektury w `projekt.md` (część 3: F2, F3; część 4: N2), bez skanu portów i testu żądań bez sesji.

**Rozkład na zdania:**
1. Trwałość: wynik inwentarza i próbki, ocena wobec progu z zastrzeżeniem, że to próbka.
2. Bezpieczeństwo dostępu: „nie zmierzono”, powód i gdzie jest opis.

**Nie pisz:** „2-2-1” przed inwentarzem z `weryfikacja.md`, część 5; RPO ani czasu próby jako RTO, bo ich nie mierzysz; „kopie działają” bez zastrzeżenia o próbce; „bezpieczne”, bo nic tego nie mierzy.

**Cytuj:** nic.

**Dowody:** [cronjob.yaml](../../../Kubernetes/apps/borgbackup/cronjob.yaml), [weryfikacja.md](weryfikacja.md) (część 5), [README.md](README.md) (§0, decyzja 10), [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a), [`171f04b`](https://github.com/ThePhaseless/Interstellar/commit/171f04b), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.5), [technologie.md](technologie.md) (część 4, akapit 2; tabela wymaganie → sprawdzenie)

### Akapit 5: koszt (2 zdania, ~35 słów)

**Po co:** odpowiedź na kryterium kosztu z celu: czy utrzymanie domu kosztuje najwyżej dwa razy tyle co subskrypcje dające podobny efekt. Liczby bierzesz wyłącznie z `koszty.md`.

**Treść do przekazania:**
- Kryterium N5: `K_utrz ≤ 2 × K_sub`, czyli `r = K_utrz / K_sub ≤ 2`.
- Koszyk A (autor, 2026-12-11), ceny brutto [do sprawdzenia: strona G-Portal nie podaje VAT; cena Google tylko z artykułu Telepolis]: Google AI Plus 2 TB 469,99 zł + NextDNS Pro 88,32 zł + G-Portal Valheim 628,81 zł = `K_sub` 1187,12 zł/rok; próg 2 × = 2374,24 zł.
- `K_utrz` bez czasu autora: prąd ok. 997,7 kWh/rok (113,9 W z licznika, 31 dni XI–XII 2026) → 971,8–1096,9 zł/rok + Storage Box ≈ 209,63 zł/rok = 1181,4–1306,5 zł/rok → r ≈ 1,00–1,10, kryterium zachodzi [wniosek, wstępnie do faktury za prąd].
- Z domeną (49,91 zł/rok): r ≈ 1,04–1,14, nadal zachodzi [wniosek].
- Z czasem autora (242–285 h w 12 miesiącach, szacunek z sesji commitów, nie pomiar) wycenionym stawką minimalną 31,40 zł/h kryterium nie zachodzi; budżet godzin do progu `h_max` ≈ 34–38 h/rok; o wyniku decyduje wycena czasu [wniosek].
- Wynik: [autor uzupełnia: `K_utrz`, r i tak / nie z `koszty.md`, część 5, po fakturze; czy czas liczony w kwocie, czy osobno].

**Rozkład na zdania:**
1. Wartość r (bez czasu i z czasem) wobec progu 2.
2. Tak / nie + który składnik decyduje (czas autora).

**Nie pisz:** „taniej niż chmura” bez koszyka i r; liczb spoza `koszty.md`; uzasadnienia mnożnika 2, bo to nie ocena [do sprawdzenia: żaden przewodnik nie planuje dziś miejsca na to uzasadnienie].

**Cytuj:** nic.

**Decyzja przed pisaniem:** czas autora i amortyzacja w kwocie czy osobno (pytanie 2 w przewodniku `koszty.md`); od tego zależy, czy akapit podaje jedno r, czy dwa.

**Dowody:** [koszty.md](koszty.md) (części 4–5, pytanie 2), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (C.1, C.3), [08-koszty.md](zrodla/08-koszty.md) (tematy 5, 7), [README.md](README.md) (§0, decyzja 9)

### Akapit 6: zgodność z gitem (2 zdania, ~35 słów)

**Po co:** odpowiedź na człon tytułu „Infrastructure as Code”: czy działający system zgadza się z kodem w repozytorium. Jedyne sprawdzenie IaC w pracy (test odbudowy od zera poza celem, decyzja autora z 2026-12-11).

**Treść do przekazania:**
- Wymagania: F4 (stan w repo, dryf wykrywany i cofany) i N3 (zmiany i naprawy tylko przez repo, kroki poza kodem spisane).
- Dryf = różnica między stanem żywym a kodem. Miara: `terraform plan -detailed-exitcode` w obu rootach, `Terraform/` i `Terraform/apps/` (kod 0 = brak zmian, 2 = są zmiany, 1 = błąd), oraz aplikacja `app-of-apps` w Argo CD w stanie Synced i Healthy.
- Dwa przebiegi: tydzień 1 (11–14.12.2026) i tydzień 5 (05–11.01.2027); commit pierwszego przebiegu = stan opisany w całej pracy. Przebieg 1: `191ce85f`, 2026-12-12; `Terraform/` kod 0, `Terraform/apps/` kod 2 (`adguard_config.main`, ustawienia DHCP); `app-of-apps` Synced i Healthy. [autor uzupełnia: przebieg 2].
- Reguła oceny: kod 0 w obu rootach i Synced/Healthy w obu przebiegach → F4 spełnione; kod 2 z wyjaśnioną przyczyną → dryf wykryty, mechanizm z F4 działa, ale stan nie jest czysty [wniosek].
- Znane przed pomiarem: plan `Terraform/apps` z 2026-12-11 (sprzed zmian PR #820) nie był czysty: błąd providera Authentika na tokenie `pelican-sync` (`date_joined`) i stała zmiana `adguard_config.main`. PR #820 przypiął provider Authentika do wersji serwera; w przebiegu 1 błąd nie wystąpił [pomiar 2026-12-12]. Zmiana AdGuarda to znany błąd providera (decyzja autora 2026-12-12: nie błąd projektu, bez naprawy).
- Granica: zgodność z kodem ≠ dowód odbudowy od zera; poza zasięgiem dryfu: host Proxmox, router, VM Home Assistanta.

**Rozkład na zdania:**
1. Wynik obu przebiegów: kody wyjścia dwóch rootów + stan Argo CD, z datami.
2. Ocena F4 i członu IaC z tytułu, z jednym zastrzeżeniem: zgodność to nie odbudowa.

**Nie pisz:** dryfu jako dowodu odbudowy, bo odbudowy nie testujesz; poleceń i flag, bo są w `weryfikacja.md`, część 6; „brak dryfu” bez kodu wyjścia.

**Cytuj:** nic (definicja dryfu z `zajaczkowska-2025` jest we wstępie i w weryfikacji).

**Decyzja (2026-12-12):** raportujesz kod 2 z przyczyną: jedyna różnica to znany błąd providera AdGuarda, nie zmiana poza kodem. Akapit mówi „dryf wykryty i wyjaśniony”.

**Dowody:** [terraform.yaml](../../../.github/workflows/terraform.yaml) (`-detailed-exitcode`), [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [argocd-cm.yaml](../../../Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (§6 pkt 4), [weryfikacja.md](weryfikacja.md) (część 6), [README.md](README.md) (§0, decyzja 3)

## Część 2: ograniczenia (~100 słów)

Tylko ograniczenia, które już stoją w `technologie.md`, `projekt.md` albo `weryfikacja.md`; tu ich skutek dla celu.

### Akapit 1: jeden host (2 zdania, ~40 słów)

**Po co:** czytelnik dowiaduje się, przed czym system nie chroni: trzy węzły Kubernetesa → odporność na utratę VM, nie fizycznego serwera.

**Treść do przekazania:**
- Jeden host fizyczny `carbon` z Proxmoxem; trzy VM z Talosem, etcd i dyski Longhorna: wszystko na jednym lustrze dwóch dysków NVMe (`rpool`).
- Repliki Longhorna: ochrona przed utratą jednej VM, nie hosta ani jego dysków [wniosek].
- Ochrona przed utratą hosta: tylko konfiguracja w gicie + kopie Borg u Hetznera [wniosek].
- Skutek dla celu: dostępność i trwałość danych zależne od jednej maszyny [wniosek].

**Rozkład na zdania:**
1. Fakt: wszystko na jednym hoście i jednym lustrze NVMe → co to znaczy dla replik.
2. Skutek dla celu: co zostaje przy utracie hosta (git + Borg).

**Nie pisz:** replik jako kopii zapasowej; sprzętu hosta, bo to `projekt.md`, część 1.

**Cytuj:** nic.

**Decyzja przed pisaniem:** świadoma decyzja (koszt, jeden serwer) czy brak do naprawy (pytanie 1); od tego zależy ton akapitu.

**Dowody:** [`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1) („etcd's WAL and the Longhorn data disks are both zvols on the rpool NVMe mirror”), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.1)

### Akapit 2: łącze i router (2 zdania, ~30 słów)

**Po co:** pokazuje, która część drogi do usług leży poza kodem i poza pomiarem: łącze domowe i router.

**Treść do przekazania:**
- Jedno łącze domowe [wniosek: żadne źródło nie wymienia drugiego] z dynamicznym publicznym IP; rekordy A aktualizuje `cloudflare-ddns`.
- Router konfigurowany ręcznie, poza repo: przekierowanie portów 80/443 na adres Traefika `192.168.1.11` i portów gier `25565-25600` na `192.168.1.13`, pula DHCP `192.168.1.180–253`, restart co poniedziałek o 03:00.
- Brak split-horizon DNS: łącze w dół → usługi niedostępne po nazwie także z LAN.
- Skutek dla celu: awarie łącza i routera → niższa dostępność, poza IaC i poza metrykami [wniosek].

**Rozkład na zdania:**
1. Jedno łącze z dynamicznym IP + router poza kodem.
2. Skutek: przy awarii łącza usługi niedostępne także w domu, a pomiar tego nie widzi.

**Nie pisz:** „Orange blokuje 80/443”, bo obalone 2026-08-21 pomiarem z VPS; modelu routera; adresu domowego IP.

**Cytuj:** nic.

**Decyzja przed pisaniem:** router poza kodem i jedno łącze: świadoma decyzja czy brak (pytanie 1).

**Dowody:** [CLAUDE.md](../../../CLAUDE.md) (Key Gotchas: Orange, pula DHCP, split-horizon), [`ca9a652`](https://github.com/ThePhaseless/Interstellar/commit/ca9a652) (Orange sprostowane 2026-08-21), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (A.3: router, porty gier), [deployment.yaml](../../../Kubernetes/apps/cloudflare-ddns/deployment.yaml), [cloudflare.tf](../../../Terraform/cloudflare.tf)

### Akapit 3: granice weryfikacji (2 zdania, ~30 słów)

**Po co:** krytyczna ocena własnej metody: czego wyniki z części 1 nie mówią. Poradniki pisania prac dyplomowych z PW (Chrząszcz, Kraśniewski; nie akty SGGW) wymieniają we wnioskach ograniczenia i krytyczną ocenę, nie same zalety.

**Treść do przekazania:**
- Brak testu odbudowy od zera: decyzja autora z 2026-12-11 (odtwarzalność poza celem); dryf pokazuje tylko zgodność stanu z kodem.
- Brak sondy spoza klastra: decyzja autora z 2026-12-08 (dostępność z Grafany i Mimira); monitoring w mierzonym klastrze → awaria klastra = luka w danych zamiast zapisanej niedostępności; poza wzrokiem Traefika: łącze, router, DNS.
- Krótki okres pomiaru dostępności: ok. 7–8 tygodni od pierwszej próbki 2026-11-17 [wniosek].
- F2, F3 i N2 bez pomiaru (akapit 4 części 1); F5 sprawdzone tylko na próbce, bez odtwarzania całych danych do PVC i baz.

**Rozkład na zdania:**
1. Dwie decyzje o metodzie (bez odbudowy, bez sondy zewnętrznej) i co każda zostawia niesprawdzone.
2. Skutek dla dostępności: luka zamiast niedostępności, krótki okres.

**Nie pisz:** ograniczeń jako wymówki; RTO ani liczby kroków ręcznych, bo wypadły z pracy.

**Cytuj:** nic.

**Decyzja przed pisaniem:** które ograniczenia nazywasz świadomą decyzją (pytanie 1). Ustalone: brak testu odbudowy i brak sondy zewnętrznej. Otwarte: jeden host, jedno łącze, router poza kodem, media bez kopii.

**Dowody:** [README.md](README.md) (§0, decyzje 3 i 7), [04-dane-kopie-sekrety-monitoring.md](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) (§9, „Ograniczenia napotkane w repo”), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (§4 wiersz „Wnioski”, §6 pkt 8)

## Część 3: dalsze prace (~100 słów)

Tylko z ograniczenia z części 2 albo wiersza „nie zmierzono”.

### Akapit 1: odbudowa i pełne odtworzenie z kopii (2 zdania, ~35 słów)

**Po co:** pierwszy kierunek wynika wprost z ograniczenia „brak testu odbudowy” i z granicy próbki z `weryfikacja.md`, część 5: odtworzono próbkę danych do katalogu tymczasowego, nie całe dane do działających usług.

**Treść do przekazania:**
- Próbna odbudowa klastra z gita z pomiarem czasu; kandydaci ze starego planu testu: S1 utrata jednego węzła, S2 utrata klastra przy zdrowym hoście.
- Pełne odtworzenie danych z Borga do PVC i baz, z działającą usługą na końcu; dziś brak procedury (polecenia z `SETUP.md` usunięte 2026-12-11, PR #820, bo nie działały); w tej pracy tylko próbka (decyzja 10).
- `SETUP.md` nie obejmuje: wariantu z istniejącym stanem w OCI, DNS bez AdGuarda, hosta Proxmox, routera, VM Home Assistanta, kolejności odtwarzania danych względem `Terraform/apps`.

**Rozkład na zdania:**
1. Odbudowa z pomiarem czasu jako odpowiedź na ograniczenie z części 2.
2. Pełne odtworzenie z Borga do PVC i baz jako rozszerzenie próbki z weryfikacji.

**Nie pisz:** RTO jako wyniku tej pracy; listy braków `SETUP.md` w całości, wystarczy hasło.

**Cytuj:** nic.

**Dowody:** [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a), [SETUP.md](../../../SETUP.md), [weryfikacja.md](weryfikacja.md) (część 5), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (B.5, B.7, B.8)

### Akapit 2: dostępność spoza klastra (2 zdania, ~30 słów)

**Po co:** drugi kierunek wynika z ograniczenia „monitoring w mierzonym klastrze”: sonda z zewnątrz widziałaby łącze, router i DNS.

**Treść do przekazania:**
- Sonda zewnętrzna, np. na VPS `compute` w Oracle Cloud [wniosek]: widzi łącze, router, rekord DNS i awarię całego klastra.
- Stan dziś: w repo brak sondy (ani blackbox-exportera, ani Uptime Kuma); poza klastrem tylko alerty dyskowe hosta (smartd i ZED → Discord, od 2026-10-26).

**Rozkład na zdania:**
1. Sonda z zewnątrz i co by widziała.
2. Stan dziś: poza klastrem tylko alerty dyskowe hosta.

**Nie pisz:** konkretnego narzędzia jako decyzji, bo autor wybrał Mimira 2026-12-08 i nowy wybór to osobna praca.

**Cytuj:** nic.

**Dowody:** [`dc32b4e`](https://github.com/ThePhaseless/Interstellar/commit/dc32b4e), [setup-proxmox.yaml](../../../Ansible/setup-proxmox.yaml) (smartd, ZED), [oracle.tf](../../../Terraform/oracle.tf) (`compute`), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (§6 pkt 8)

### Akapit 3: dane bez kopii (2 zdania, ~35 słów)

**Po co:** trzeci kierunek wynika z trwałości danych: część danych bez kopii poza domem, brak migawek w domu.

**Treść do przekazania:**
- Bez kopii poza domem: biblioteka `/Storage/Media` (Storage Box BX11 ma 1 TB, pula ok. 10,77 TiB), PVC `pagewire-data` (konfiguracja wraca z szablonu w repo), `crowdsec-web-ui-data`, VM Home Assistanta, `/etc/pve`, konfiguracja routera.
- Brak migawek w domu: ani ZFS (sanoid, zrepl), ani Longhorna (`RecurringJob`, backup target), ani `talosctl etcd snapshot`. Jedyne migawki: Storage Box, co tydzień w niedzielę 06:00, maks. 10; chronią repozytorium Borga, nie dane w domu.
- Kierunek: kopia albo jawne wyłączenie danej klasy danych. [autor uzupełnia: które dane są bez kopii celowo, pytanie 4 w przewodniku `projekt.md`].

**Rozkład na zdania:**
1. Które dane nie mają kopii poza domem (wyliczenie kilku nazw, bez pełnej listy).
2. Kierunek: kopia albo świadome wyłączenie + migawki.

**Nie pisz:** oceny 3-2-1 od nowa, bo jest w `weryfikacja.md`, część 5; nazw PVC w tekście, wystarczą klasy danych.

**Cytuj:** `krogh-dpbestflow` (reguła 3-2-1), tylko gdy samo odesłanie do wstępu nie wystarczy.

**Dowody:** [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md) (A.4, B.5), [variables.tf](../../../Terraform/variables.tf) (`bx11`), [04-dane-kopie-sekrety-monitoring.md](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) (§7), [projekt.md](projekt.md) (pytanie 4)

## Pytania do autora

1. Które ograniczenia (jeden host, jedno łącze, router poza kodem, media bez kopii) to twoja świadoma decyzja, a które brak do naprawy? Częściowo rozstrzygnięte: brak testu odbudowy (decyzja 3, 2026-12-11) i brak sondy spoza klastra (decyzja 7, 2026-12-08) to twoje decyzje.

## Rysunki i tabele

Tabela w części 1, jeden wiersz na cel szczegółowy; słowa w kolumnie „Cel szczegółowy” takie same jak we wstępie.

| Cel szczegółowy | Wynik | Gdzie w pracy | Osiągnięty? |
| --- | --- | --- | --- |
| prywatność (N1) | jawne / szyfrogram / metadane, z podmiotami [autor uzupełnia] | `weryfikacja.md`, część 2 | tak, gdy jawne tylko metadane |
| dostępność (N4, F1) | % dolny i górny za okres od 2026-11-17 do eksportu, liczba luk [autor uzupełnia] | `weryfikacja.md`, części 3–4 | tak, gdy dolny ≥ 99% |
| trwałość danych (F5) | wynik 3-2-1 dla danych osobistych (z nazwaną luką, jeśli jest) i zgodność próbki z Borga: pliki zgodne / wszystkie, zrzut bazy odczytany [autor uzupełnia po pomiarze] | `weryfikacja.md`, część 5 | tak, gdy cała próbka zgodna bajt w bajt, a dane osobiste spełniają 3-2-1 albo luka jest nazwana |
| bezpieczeństwo dostępu (F2, F3, N2) | nie zmierzono: tylko opis | `projekt.md`, części 3–4 | nie oceniono |
| koszt ≤ 2 × subskrypcje (N5) | r wobec 2; `K_sub` 1187,12 zł, próg 2374,24 zł [autor uzupełnia: `K_utrz`] | `koszty.md`, część 5 | zależy od wyceny czasu |
| zgodność z gitem (F4, N3) | kody wyjścia `Terraform/` i `Terraform/apps/` + `app-of-apps` Synced/Healthy, 2 przebiegi z datami [autor uzupełnia] | `weryfikacja.md`, część 6 | tak, gdy kod 0 i Synced/Healthy w obu |
