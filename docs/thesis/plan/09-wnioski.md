# Ściąga: Wnioski (element 13 w struktura-pracy.md §2)

- Rola tej części (hasła): stopień realizacji celu; wynik pomiaru a wymaganie; ograniczenia; dalsze prace.
- Wymagania:
  - [Z100] §7: wnioski jako osobny element pracy
  - [DOD]: wnioski odnoszą się wprost do celu
  - [U1], [U2]: stopień realizacji celu, ograniczenia, dalsze prace, krytyczna ocena
  - [U12]: wyniki z interpretacją, nie same liczby
- Orientacyjna objętość: patrz plan/README.md §2

Wnioski pisze się po pomiarach. Żaden pomiar z struktura-pracy.md §6 jeszcze nie istnieje, więc tabela niżej jest pusta.

## Tematy, w kolejności

### Temat 1 — hasła: cel, realizacja, problem
Pytania:
- Który punkt celu (plan/02) został osiągnięty w całości, który częściowo, który wcale? Na podstawie którego wyniku?
- Czy odpowiedź na problem badawczy jest jednoznaczna? Jeśli była hipoteza: potwierdzona czy odrzucona?
- Co z zakresu nie zostało zweryfikowane i dlaczego?

### Temat 2 — hasła: wyniki, wymagania, macierz
Macierz do wypełnienia (jeden wiersz na pomiar z struktura-pracy.md §6):

| # §6 | Pomiar | Wymaganie, które weryfikuje | Wynik | Kryterium spełnione? | Interpretacja |
| --- | --- | --- | --- | --- | --- |
| 1 | odbudowa klastra z gita (S1/S2), czasy faz, kroki ręczne | | | | |
| 2 | odtworzenie danych z Borga (np. Immich, Authentik) | | | | |
| 3 | RPO każdej rodziny archiwów | | | | |
| 4 | dryf: `terraform plan -detailed-exitcode`, ArgoCD Synced/Healthy | | | | |
| 5 | pobór mocy (≥ 30 dni) | | | | |
| 6 | koszty, wrażliwość, próg opłacalności | | | | |
| 7 | bezpieczeństwo: skan portów, żądania bez logowania, NetworkPolicy | | | | |
| 8 | dostępność z sondy zewnętrznej (opcjonalnie) | | | | |

Pytania do każdego wiersza:
- Co wynik znaczy dla użytkownika homelabu, a co dla tezy o IaC?
- Czy wynik da się porównać z czymś (stan sprzed IaC, chmura, literatura)? [U2]
- Ile interwencji naprawczych było w teście i co mówią o projekcie? [KB odtwarzanie-i-koszty.md B.8, tabela mierzonych wielkości]

### Temat 3 — hasła: repatriacja, abonamenty, podział dom / chmura
Pytania:
- Które abonamenty zniknęły, a które zostały mimo zamiennika? Brak w KB [KB pytania-do-autora.md §Najpierw: „Które płatne usługi miałeś…”]
- Czy podział dom / chmura z części projektowej się sprawdził? Fakty: [KB technologie/05 §4.1, §4.2]
- Jak wynik ma się do literatury o repatriacji częściowej (Saroff 2024, Roslan i in. 2026)? [KB struktura-pracy.md §5]

### Temat 4 — hasła: ograniczenia, jeden host, kopie, korzenie zaufania
Uwaga: fakty z KB, ocena należy do autora.
- jeden host fizyczny: trzy węzły Talosa, etcd i repliki Longhorna na tym samym lustrze NVMe `rpool`; repliki chronią przed utratą VM, nie hosta [KB odtwarzanie-i-koszty.md B.1], [KB technologie/04 §4 „Ważne zastrzeżenie architektoniczne”]
- monitoring działa w klastrze, który monitoruje: przy awarii klastra alerty Grafany nie wyjdą; niezależne są tylko smartd/ZED na hoście [KB technologie/04 §9 „Ograniczenia napotkane w repo”, wniosek]
- brak sondy spoza klastra (blackbox-exporter, Uptime Kuma) [KB struktura-pracy.md §6 pkt 8]
- warstwy odtwarzane ręcznie: instalacja Proxmoxa i pule ZFS, VM Home Assistanta, router; bootstrap fundamentu klastra półautomatyczny [KB odtwarzanie-i-koszty.md B.2]
- korzenie zaufania poza repo (`BWS_ACCESS_TOKEN`, stan w OCI, passphrase Borga); bez nich nic się nie odtworzy [KB odtwarzanie-i-koszty.md B.3]
- kopie: ocena „raczej 2-2-1” to [wniosek] KB, do sprawdzenia pomiarem 3; bez kopii m.in. biblioteka mediów, serwery gier Pelican, clips-sftp, Pagewire, VM HA [KB technologie/04 §7 „Ocena względem 3-2-1”, „Czego nie ma w kopii”]
- kopie wolumenów poza bazami Postgres są crash-consistent (SQLite *arr) [KB technologie/04 §7 „Ocena względem 3-2-1”]
- brak runbooka DR i zmierzonej odbudowy przed testem z pracy [KB odtwarzanie-i-koszty.md B.7]
- odstępstwa od GitOps: ręczny bootstrap Ciliuma, Terraform w CI w modelu push [KB struktura-pracy.md §5, wiersz „GitOps”]
- CI Terraform na `main` może paść na blokadzie stanu OCI i nic go nie ponawia (Talos v1.14.7 / K8s 1.37.3, 2026-12-01) [KB odtwarzanie-i-koszty.md B.6]
- zależność od usług SaaS, które zostały w chmurze (Tailscale, Bitwarden, GitHub, Cloudflare, Google) [KB technologie/05 §4.2]
- brak split-horizon: przy awarii łącza usługi niedostępne po nazwie także z LAN [KB historia/05 §3.6], [plik `CLAUDE.md`, Key Gotchas: „There is no split-horizon DNS”]
- Oracle: VM 4 OCPU / 24 GB powyżej limitu Always Free 2 OCPU / 12 GB od 2026-06-15; status konta otwarty [KB odtwarzanie-i-koszty.md C.2]
- koszty pominięte w porównaniu: czas pracy autora, ryzyko utraty danych [KB odtwarzanie-i-koszty.md C.4]
- diagnozy poprawiane po czasie: co najmniej cztery wpisy gotcha sprostowane [KB historia/05 §8], [KB historia/04 §11]; czy to ograniczenie, a jeśli tak, czego dotyczy?

Pytania:
- Które ograniczenia wynikają ze świadomej decyzji (koszt, jeden serwer), a które są brakiem do usunięcia?
- Które ograniczenia ujawnił dopiero test z pracy?

### Temat 5 — hasła: dalsze prace, kandydaci
Kandydaci z KB (do wyboru):
- niezrealizowane punkty planu migracji: Longhorn na iSCSI z zvoli ZFS, osobny VLAN klastra, ApplicationSets [KB historia/04 §10]; powód: [KB pytania-do-autora.md §Platforma: „Dlaczego nie zrealizowano…”]
- sonda dostępności spoza klastra [KB struktura-pracy.md §6 pkt 8]
- trzecia kopia / kopie danych dziś bez kopii [KB technologie/04 §7]
- jeden spójny runbook DR [KB odtwarzanie-i-koszty.md B.7]
- migracja z Promtaila (koniec wsparcia 2026-03-02) [KB pytania-do-autora.md §Dane i kopie: „Czy planujesz migrację z Promtaila…”]
- drugi host fizyczny lub odtworzenie S3 na zapasowym sprzęcie [KB odtwarzanie-i-koszty.md B.8]

Pytania:
- Które z nich wynikają z wyników pomiarów, a które z listy życzeń? Zostawić tylko pierwsze.

### Temat 6 — hasła: ocena, złożoność, przenośność
Pytania:
- Co autor zrobiłby inaczej, zaczynając od zera?
- Czy złożoność (3 węzły na jednym hoście, ArgoCD, dwa rooty Terraform) jest uzasadniona dla gospodarstwa domowego? Motyw 3 węzłów: [KB pytania-do-autora.md §Platforma: „Dlaczego trzy węzły control-plane…”]
- Dla kogo wynik jest przenośny (inny homelab, mała firma)?

## Rysunki i tabele do przygotowania
- macierz z sekcji 2 (cel / wymaganie / wynik / ocena)
- ewentualnie tabela ograniczeń: ograniczenie, skutek, czy świadome, możliwa poprawa

## Czego brakuje (pomiary, odpowiedzi autora)
- wszystkie wyniki z struktura-pracy.md §6
- ostateczne brzmienie celu i zakresu (plan/02)
- abonamenty, faktury, ceny sprzętu [KB pytania-do-autora.md §Najpierw, §Sprzęt i koszty]
- decyzja o zewnętrznym monitoringu [KB pytania-do-autora.md §Dane i kopie]

## Pułapki
- wnioski niepowiązane z celem [DOD]
- nowe fakty lub wyniki, których nie było w części z wynikami
- streszczenie pracy zamiast oceny
- tylko zalety; brak ograniczeń i krytycznej oceny [U1], [U2]
- „dalsze prace” jako lista wszystkiego, co nie zostało zrobione
- obalone twierdzenia z dokumentacji repo podane jako fakt [KB historia/04 §11], [KB README.md §Znane rozbieżności]

## Checklista przed oddaniem tej części
- [ ] każdy punkt celu ma ocenę realizacji
- [ ] każdy pomiar z §6 wykonany w pracy ma wiersz w macierzy z interpretacją
- [ ] hipoteza (jeśli była) rozstrzygnięta
- [ ] ograniczenia z odnośnikami do części z wynikami
- [ ] dalsze prace wynikają z wyników
- [ ] brak faktów, których nie ma wcześniej w pracy
- [ ] spójność z wstępem i celem (te same nazwy, ten sam problem)
