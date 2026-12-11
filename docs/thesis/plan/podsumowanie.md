# Przewodnik: chapters/podsumowanie.md

Rola: zamknięcie pracy: każdy cel szczegółowy z `wstep.md` → osiągnięty albo nie, na podstawie wyniku z `odtwarzanie.md` i `koszty.md`; 2–3 ograniczenia; 2–3 kierunki dalszych prac. Bez nowych faktów: każdy fakt stoi najpierw w innym pliku, tu tylko odesłanie i ocena ([09-wnioski.md](09-wnioski.md), „Granice”).
Budżet: około 550 słów (350 + 100 + 100), 30–35 zdań (decyzje autora 2026-12-11: cel obejmuje odtwarzalność od zera, prywatność i koszt; [README.md](README.md), sekcja 0).
Zastępuje w wersji minimum: [09-wnioski.md](09-wnioski.md) tematy 1–3 (tylko wybrane punkty); temat 4 (zalecenia, złożoność, porównanie z innym homelabem) i pełne tabele C1–C8 to dodatki.

Oznaczenia: [wniosek] to rozumowanie bazy wiedzy, nie pomiar; [nieznane] — ani repo, ani relacja tego nie podają; [pytanie do autora] — zależy od twojej decyzji.

Kiedy pisać: po `odtwarzanie.md` i `koszty.md`; przed resztą `wstep.md` i streszczeniami ([README.md](README.md), sekcja 0, tydzień 6).

## Część 1: cele szczegółowe a wyniki (~350 słów)

Cele szczegółowe jeszcze nie mają brzmienia ([wstep.md](wstep.md), część 2, akapit 2); zakres rozstrzygnięty 2026-12-11 ([wstep.md](wstep.md), pytania 5–7). Wiersze niżej idą za miarami z minimum: odbudowa od zera (RTO), dryf, dostępność, awarie z historii, inwentarz prywatności, kryterium kosztu. Po ustaleniu celów przepisz nazwy wierszy słowo w słowo z `wstep.md`.

### Akapit 1: odpowiedź na cel główny w skrócie

- Długość: 3 zdania, ~50 słów
- Co powiedzieć: cel główny tymi samymi słowami co we wstępie → ocena ogólna (osiągnięty / częściowo) → zapowiedź zestawienia w tabeli; cel jako zadanie, ocena oparta na wynikach z `odtwarzanie.md` i `koszty.md`, nie na opisie zrobionej pracy
- Fakty: tytuł z oboma członami ([`../main.tex`](../main.tex), wiersz 12, `\title`); kolejność cech autora: prywatność → odtwarzalność → dostępność i trwałość danych → bezpieczeństwo dostępu, kryterium kosztu ≤ 2 × subskrypcje ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora”)
- Nie pisz: streszczenia całej pracy rozdział po rozdziale; innych nazw cech i problemu niż we wstępie; „cel został w pełni osiągnięty”, jeśli któryś wiersz tabeli ma „nie zmierzono” albo „kryterium nieustalone”

### Akapit 2: odtwarzalność od zera (test odbudowy)

- Długość: 3–4 zdania, ~60 słów
- Co powiedzieć: cel szczegółowy o odbudowie z kodu → wariant testu (S1 albo S2) i data → RTO całkowite + liczba kroków ręcznych i interwencji → ocena wobec progu (jeśli ustalony przed testem) → jedno zdanie o głównym źródle kroków ręcznych; liczby z `odtwarzanie.md`, część o teście odbudowy, tu tylko odesłanie i ocena
- Fakty:
  - procedura, fazy i tabela czasów: [07-weryfikacja.md](07-weryfikacja.md), temat 3 (punkt 3 „Co zapisać”, wiersz „RTO całkowite”); scenariusze S1–S4 ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8)
  - kryterium: RTO i kroki ręczne mają wartości docelowe nieustalone ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 4; „Od ciebie” pkt 1)
  - wynik (wariant, RTO, kroki ręczne, data): [do uzupełnienia z `odtwarzanie.md`]
- Nie pisz: „odtwarzalna od zera” po S1 bez zastrzeżenia — S1 odbudowuje jeden węzeł, nie cały klaster; RTO jako cechy platformy na podstawie jednej próby bez słowa o tym (część 2, akapit 3)
- Decyzja: wariant S1 czy S2 (rekomendacja S2) i okno przestoju ([07-weryfikacja.md](07-weryfikacja.md), „Od ciebie” pkt 2) — od tego zależy brzmienie oceny [pytanie do autora]

### Akapit 3: stan zgodny z gitem (dryf)

- Długość: 2–3 zdania, ~40 słów
- Co powiedzieć: cel szczegółowy o stanie opisanym w repo → wynik dryfu: plan Terraformu bez zmian + app-of-apps zsynchronizowane → ocena; data pomiaru i commit z `odtwarzanie.md`, tu tylko odesłanie
- Fakty:
  - CI uruchamia `terraform plan -detailed-exitcode` ([`../../../.github/workflows/terraform.yaml`](../../../.github/workflows/terraform.yaml), l. 204; [`../../../.github/workflows/terraform-apps.yaml`](../../../.github/workflows/terraform-apps.yaml), l. 227)
  - app-of-apps: `targetRevision: main`, `automated`, `prune: true`, `selfHeal: true` ([`../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), l. 13, 21–23)
  - wynik (kod wyjścia, stan ArgoCD, data): [do uzupełnienia z `odtwarzanie.md`]
- Nie pisz: dryfu jako dowodu odbudowy od zera — dryf pokazuje zgodność stanu z gitem; odbudowę ocenia akapit 2

### Akapit 4: dostępność usług

- Długość: 3 zdania, ~45 słów
- Co powiedzieć: wynik procentowy za okres z datami → porównanie z progiem (jeśli próg ustalony przed pomiarem) → luki w danych i okno testu odbudowy (wyłączone czy opisane osobno); interpretacja, nie sama liczba
- Fakty:
  - źródło: `traefik_service_requests_total` na liście dozwolonych metryk ([`../../../Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../Kubernetes/bootstrap/observability/config/alloy.alloy), l. 182)
  - retencja Mimira 90 dni (`compactor_blocks_retention_period: 90d`, [`../../../Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), l. 46)
  - SLO nie ustalono ([technologie.md](technologie.md), część 1, akapit 3, „Decyzja” przy N3/N4)
  - okno testu S2 do wyłączenia albo osobnego opisu ([07-weryfikacja.md](07-weryfikacja.md), temat 6 pkt 7)
  - wynik i okres: [do uzupełnienia z `odtwarzanie.md`]
- Nie pisz: „wysoka dostępność” bez liczby i progu; wyniku bez wzmianki o lukach (Mimir w tym samym klastrze, część 2 tego przewodnika)
- Decyzja: jest próg (SLO) czy wynik bez wartości docelowej → od tego zależy, czy wiersz ma „osiągnięty”, czy tylko „zmierzono” [pytanie do autora]

### Akapit 5: awarie z historii, wykrycie i naprawa

- Długość: 3 zdania, ~45 słów
- Co powiedzieć: 2–3 awarie wybrane w `odtwarzanie.md` → co pokazują o celu: które naprawiono zmianą w repo i ponownym zastosowaniem (kubelet, CrowdSec), które ręcznie poza repo (pula DHCP w routerze) → zastrzeżenie: czasu przestoju historia nie mierzy
- Fakty (tylko te, które wybierzesz w `odtwarzanie.md`):
  - 2026-08-19 kubelet w pętli restartów na trzech węzłach, poprawka konfiguracji ([`59abe12`](https://github.com/ThePhaseless/Interstellar/commit/59abe12))
  - 2026-09-21/22 konflikt IP z DHCP po restarcie routera → zawężenie puli w routerze, ręcznie; commit zmienia tylko dokumentację ([`9903e08`](https://github.com/ThePhaseless/Interstellar/commit/9903e08); [odtwarzanie.md](odtwarzanie.md), część 4, akapit 3)
  - 2026-12-02 → 12-06 CrowdSec bez odczytu logu Traefika przez 3,5 dnia ([`f2d78ea`](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea))
  - poza CrowdSec żaden wpis nie podaje czasu przestoju ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.6, zdanie pod tabelą)
- Nie pisz: RTO z historii (go nie ma; RTO daje tylko test z akapitu 2); awarii, której nie opisano w `odtwarzanie.md`

### Akapit 6: prywatność (inwentarz przepływu danych)

- Długość: 3 zdania, ~45 słów
- Co powiedzieć: cel szczegółowy o prywatności → wynik inwentarza: które kategorie danych ktoś poza domem czyta jawnie, które widzi tylko jako szyfrogram lub metadane → ocena wobec kryterium (jeśli ustalone przed pomiarem); liczby i strony trzecie z `odtwarzanie.md`, część o inwentarzu prywatności
- Fakty:
  - procedura i inwentarz z repo: [07-weryfikacja.md](07-weryfikacja.md), temat 1 (pkt 1 tabela, pkt 3 procedura); status: inwentarz z repo gotowy, pomiar ruchu wychodzącego niewykonany (tamże, pkt 7)
  - kryterium nieustalone ([07-weryfikacja.md](07-weryfikacja.md), temat 1 pkt 6; [wstep.md](wstep.md), pytanie 6)
  - wynik: [do uzupełnienia z `odtwarzanie.md`]
- Nie pisz: „prywatność spełniona” bez kryterium; wierszy inwentarza oznaczonych [wniosek] jako zmierzonych
- Decyzja: kryterium prywatności przed pomiarem (np. które kategorie nie mogą być jawne dla nikogo poza domem) — bez niego wiersz tabeli ma „zmierzono, bez oceny” [pytanie do autora]

### Akapit 7: koszt wobec kryterium ≤ 2 × subskrypcje

- Długość: 2–3 zdania, ~40 słów
- Co powiedzieć: kryterium z celu → wskaźnik `r = K_utrz / K_sub` z `koszty.md` → spełnione / niespełnione i pod jakim warunkiem (który składnik decyduje); tu tylko wynik i ocena
- Fakty:
  - rachunek i sprawdzenie kryterium: [08-koszty.md](08-koszty.md), tematy 1, 6, 7; pomiar mocy jest ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.1)
  - koszyk subskrypcji [nieznane] — lista z cenami od autora ([wstep.md](wstep.md), pytanie 1)
  - wynik `r`: [do uzupełnienia z `koszty.md`]
- Nie pisz: „taniej niż chmura” bez koszyka i bez warunków; nowych liczb, których nie ma w `koszty.md`

### Akapit 8: cechy bez wyniku w minimum

- Długość: 2 zdania, ~25 słów
- Co powiedzieć: jawne „nie zmierzono” z powodem dla trwałości danych, jeśli test odbudowy nie obejmował odtworzenia z Borga (S1); odesłanie do części 3
- Fakty:
  - S2 ma fazę „odtworzenie danych” z Borga, S1 jej nie potrzebuje ([07-weryfikacja.md](07-weryfikacja.md), temat 3 pkt 3; temat 4 poza minimum, [README.md](README.md), sekcja 0)
  - brak śladu próbnego odtworzenia z Borga; polecenia odtwarzania usunięte z `SETUP.md` 2026-12-11 ([`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a); [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5); w [`../../../SETUP.md`](../../../SETUP.md) od l. 213 zostały wymagania wstępne, `borg list` i rodziny archiwów
  - pozostałe wymagania bez pomiaru: wiersze „brak w minimum” w tabeli wymaganie → sprawdzenie ([technologie.md](technologie.md), „Rysunki i tabele”)
- Nie pisz: „2-2-1” albo RPO ~24 h jako wyniku — w bazie wiedzy to [wniosek], nie pomiar ([09-wnioski.md](09-wnioski.md), temat 1 pkt 4)

## Część 2: ograniczenia (~100 słów)

Każde ograniczenie musi już stać w `projekt.md`, `technologie.md` albo `odtwarzanie.md`; tu tylko skutek dla celu.

### Akapit 1: jeden host fizyczny

- Długość: 2–3 zdania, ~40 słów
- Co powiedzieć: trzy węzły, etcd i repliki Longhorna na jednym lustrze NVMe → repliki chronią przed utratą VM, nie hosta ani dysku → przed utratą hosta tylko git + kopie Borg; świadoma decyzja (budżet, jeden serwer) czy brak
- Fakty:
  - `proxmox_node` domyślnie `carbon` ([`../../../Terraform/variables.tf`](../../../Terraform/variables.tf), l. 7–11)
  - „etcd's WAL and the Longhorn data disks are both zvols on the rpool NVMe mirror” ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1))
  - repliki chronią tylko przed utratą VM [wniosek] ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.1)
- Nie pisz: faktu, którego nie ma w `projekt.md` ani `technologie.md` (założenia: jeden host — [technologie.md](technologie.md), część 2)

### Akapit 2: jedno łącze domowe i router poza kodem

- Długość: 2 zdania, ~30 słów
- Co powiedzieć: jedno łącze, dynamiczny publiczny IP → bez łącza brak dostępu z zewnątrz i po nazwie także w LAN (brak split-horizon) → router konsumencki konfigurowany ręcznie, poza repo, więc poza testem odbudowy
- Fakty:
  - adres domowy dynamiczny, rekordy A aktualizuje `cloudflare-ddns`; przy awarii łącza klienci w LAN nie dojdą do usług po nazwie ([`../../../CLAUDE.md`](../../../CLAUDE.md), l. 66 i 71, Key Gotchas)
  - router: ręcznie przez panel WWW, poza repo ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), A.3 i B.2)
- Nie pisz: diagnozy „Orange blokuje 80/443” — obalona ([`../../../CLAUDE.md`](../../../CLAUDE.md), l. 66)

### Akapit 3: granice samej weryfikacji

- Długość: 2 zdania, ~30 słów
- Co powiedzieć: test odbudowy to jedna próba w jednym wariancie → RTO to jeden pomiar, nie rozkład [wniosek]; monitoring w tym samym klastrze, który mierzy → awaria klastra = luka w danych, nie zarejestrowana niedostępność; metryki Traefika nie widzą łącza, routera, DNS
- Fakty:
  - ograniczenia pomiaru z Mimira ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8)
  - niezależne od klastra tylko alerty dyskowe hosta: smartd + ZED → Discord ([`dc32b4e`](https://github.com/ThePhaseless/Interstellar/commit/dc32b4e)) — najpierw dopisz do `odtwarzanie.md` (część o dostępności, ograniczenia metody), tu tylko odesłanie
- Nie pisz: ograniczenia jako wymówki; tylko skutek dla wiersza tabeli z części 1

## Część 3: dalsze prace (~100 słów)

Tylko pozycje, które wynikają z ograniczenia albo wiersza „nie zmierzono” w części 1 ([09-wnioski.md](09-wnioski.md), temat 3, zasada).

### Akapit 1: powtórzony test odbudowy i próbne odtworzenie z kopii

- Długość: 2 zdania, ~35 słów
- Co powiedzieć: wariant, którego nie wykonano (S2 po S1, S3 na zapasowych dyskach) → drugi pomiar RTO i kroków ręcznych; odtworzenie danych z Borga, jeśli test go nie objął → procedura sprawdzona próbą w `SETUP.md`; łącznik z akapitem 3 części 2
- Fakty:
  - scenariusze S1–S4 ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.8)
  - braki `SETUP.md`: wariant ze stanem w OCI, DNS bez AdGuarda, host, router, HA, przywracanie do PVC i baz, pomiar czasu ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.7); po teście zostają tylko te, których test nie zamknął
- Nie pisz: listy wszystkich braków runbooka; jedna linia celu prac wystarczy

### Akapit 2: pomiar dostępności spoza klastra

- Długość: 2 zdania, ~30 słów
- Co powiedzieć: sonda z zewnątrz (np. na VPS `compute`) → widzi łącze, router i DNS, działa przy awarii klastra → usuwa ograniczenie z akapitu 3 części 2
- Fakty:
  - w repo brak blackbox-exportera i Uptime Kuma (`git grep -il 'blackbox\|uptime-kuma'` w `Kubernetes/`, `Terraform/`: brak wyników, sprawdzone 2026-12-11; [struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8)
  - VM `compute` w Oracle ([`../../../Terraform/oracle.tf`](../../../Terraform/oracle.tf); [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), A.4)
- Nie pisz: nazwy konkretnego narzędzia jako decyzji; autor wybrał 2026-12-08 pomiar z Mimira, sonda to tylko kierunek

### Akapit 3: kopie danych, które ich nie mają

- Długość: 2 zdania, ~35 słów
- Co powiedzieć: dane bez kopii poza domem → kopia albo świadome wyłączenie z uzasadnieniem; brak migawek ZFS i kopii Longhorna z harmonogramem → kandydat na brakującą trzecią kopię z reguły 3-2-1 (pojęcie z `wstep.md`)
- Fakty:
  - bez kopii poza domem: `/Storage/Media` (BX11 1 TB przy puli ok. 10,77 TiB), PVC serwerów gier w `pelican-servers`, VM Home Assistanta, `/etc/pve`, router ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5)
  - w repo brak `kind: RecurringJob` Longhorna oraz sanoid/zrepl (`git grep`, brak wyników, sprawdzone 2026-12-11; [technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md), §7) — najpierw w `projekt.md`, część o danych, obok oceny 2-2-1
- Literatura: [do uzupełnienia] — tylko jeśli powołujesz 3-2-1 inaczej niż odesłaniem do definicji w `wstep.md`
- Nie pisz: „2-2-1” jako zmierzonego stanu ([wniosek] w [technologie/04](../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md), §7)
- Decyzja: które dane są celowo bez kopii (media do ponownego pobrania?) — od tego zależy, czy to dalsza praca, czy świadome wyłączenie ([09-wnioski.md](09-wnioski.md), „Od ciebie” pkt 9) [pytanie do autora]

## Pytania do autora

1. Brzmienie celów szczegółowych w `wstep.md` — bez nich wiersze tabeli zostają roboczymi nazwami miar ([wstep.md](wstep.md), część 2, akapit 2).
2. Wariant testu odbudowy (S1 czy S2, rekomendacja S2) i dopuszczalne okno przestoju ([07-weryfikacja.md](07-weryfikacja.md), „Od ciebie” pkt 2).
3. Progi ustalone przed pomiarem: RTO, dopuszczalna liczba kroków ręcznych, SLO dostępności i okres, kryterium prywatności — albo jawne „bez wartości docelowej” ([07-weryfikacja.md](07-weryfikacja.md), „Od ciebie” pkt 1; [technologie.md](technologie.md), pytanie 2).
4. Lista subskrypcji z cenami do koszyka — bez niej wiersz kosztu ma „kryterium niesprawdzone” ([wstep.md](wstep.md), pytanie 1).
5. Które ograniczenia to świadoma decyzja (jeden serwer, budżet), a które brak do usunięcia ([09-wnioski.md](09-wnioski.md), „Od ciebie” pkt 15)?

## Rysunki i tabele

Tabela w części 1 (szkielet do wypełnienia; nazwy wierszy zależą od pytania 1):

| Cel szczegółowy | Wynik | Gdzie w pracy | Osiągnięty? |
| --- | --- | --- | --- |
| [brzmienie z `wstep.md`: odtwarzalność od zera] | [wariant S1/S2, RTO, kroki ręczne, data] | `odtwarzanie.md`, część o teście odbudowy | |
| [brzmienie z `wstep.md`: stan zgodny z gitem] | [kod wyjścia planu, stan ArgoCD, data] | `odtwarzanie.md`, część o dryfie | |
| [brzmienie z `wstep.md`: dostępność] | [% za okres, luki] | `odtwarzanie.md`, część o dostępności | |
| [brzmienie z `wstep.md`: wykrycie i naprawa awarii] | [2–3 awarie, naprawa kodem / ręcznie] | `odtwarzanie.md`, część o awariach z historii | |
| [brzmienie z `wstep.md`: prywatność] | [kategorie jawne / szyfrogram / metadane dla stron trzecich] | `odtwarzanie.md`, część o inwentarzu prywatności | [zależy od kryterium] |
| [brzmienie z `wstep.md`: koszt ≤ 2 × subskrypcje] | [`r`, warunki] | `koszty.md` | |
| [trwałość danych, jeśli test bez odtworzenia z Borga] | nie zmierzono — [powód] | `projekt.md` (opis) | nie oceniono |

Bez nowych wykresów: wykresy wyników są w `odtwarzanie.md` i `koszty.md`.
