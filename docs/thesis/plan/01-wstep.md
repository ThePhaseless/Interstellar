# Ściąga: Wstęp (element 8 w struktura-pracy.md §2)

- Rola tej części (hasła): tło i potrzeba; kontekst projektu; wkład własny; układ pracy; przy układzie z [Z100] §7 także przegląd literatury.
- Wymagania:
  - [Z100] §7 ust. 1 pkt 1: „wstęp z elementami przeglądu literatury” (układ do ustalenia z promotorem, struktura-pracy.md §8 pkt 1)
  - [DOD]: praca rozwiązuje problem postawiony we wstępie; elementów się nie powtarza
  - [PO9] §5: opis użycia GSI przy planie, wnioskowaniu lub analizie trafia do wstępu
  - wzór [WII]: wstęp zaczyna się na stronie nieparzystej (struktura-pracy.md §2 poz. 8, §9)
  - [U17]: wstęp na 1–3 strony
- Orientacyjna objętość: patrz plan/README.md §2
- Uwaga do objętości: [U17] podaje normę dla wstępu; wstęp rośnie, jeśli przegląd literatury wchodzi do wstępu (układ [Z100]).

## Tematy, w kolejności

### Temat 1 — hasła: homelab, początki, usługi, okresy
Pytania:
- Od kiedy działał serwer przed pierwszym commitem i jakie usługi na nim były? Brak w KB, [KB pytania-do-autora.md §Stan sprzed repo i początki: „Od kiedy działał serwer…”]
- Jaki był punkt wyjścia: ręcznie postawiony serwer, skrypty, docker-compose?
- Ile historii projektu potrzeba we wstępie, a co zostaje na część projektową / implementacyjną? (unikać powtórzeń, [DOD])

Fakty:
- pierwszy commit 2024-01-01: 21 plików, 807 linii działających skryptów; katalogi `host/`, `proxy/`, `general/`; Traefik + Authelia na maszynie proxy [KB historia/01 §1 Dowody]
- ślady wcześniejszej wersji: nazwy „litwave”, „Fireword”, domena `fireword.xyz` → `nerine.dev` 2024-02-11 [KB historia/01 §1], [KB os-czasu.md §Kamienie milowe]
- usługi trafiły do repo 2024-01-15 od razu jako kompletne pliki compose (10 usług w stosie mediów) [KB historia/01 §1 Wnioski, wniosek]
- okresy E1–E5: compose ręcznie (E1) → push-to-deploy przez GitHub Actions + Tailscale SSH (E2) → Terraform, Ansible, k3s w LXC (E3) → Talos, ArgoCD, Longhorn, Bitwarden + ESO (E4) → publiczne wystawienie, Cilium, Pelican (E5) [KB os-czasu.md §Okresy]
- skala: 2231 commitów na `main`, z tego 686 od Renovate [KB os-czasu.md §Okresy]
- słabe punkty ery compose widoczne w repo (ręczne kroki, dryf konfiguracji, brak IaC dla hosta i VPS, brak kopii i monitoringu, jeden host) [KB historia/02 §5 „Co skłoniło do E3”], oznaczone jako [wniosek]
- brak kopii zapasowych w repo od 2024-02-26 do 2026-02-24 [KB os-czasu.md §Kamienie milowe, 2024-02-26 i 2026-02-24]

Nie podawać jako faktu:
- CGNAT na łączu w latach 2024–2025: README to twierdzi, ale w 2026-08 łącze Orange przyjmowało 80/443; otwarte [KB pytania-do-autora.md §Sieć i dostęp: „Czy łącze domowe w latach 2024-2025 naprawdę było za CGNAT?”]
- sprzęt z 2024 i i5-12600K z README: sprzeczne z Ryzen 9 3950X z planu migracji [KB os-czasu.md §Sprzęt w czasie], [KB pytania-do-autora.md §Najpierw: „Na jakim sprzęcie działa `carbon`?”]

### Temat 2 — hasła: motyw, repatriacja, IaC, abonamenty
Pytania:
- Co przesądziło o przejściu na Terraform, Ansible i Kubernetes w 2025-07? Brak w KB, [KB pytania-do-autora.md §Platforma: „Co w lipcu 2025 przesądziło…”]
- Które płatne usługi były przed homelabem, ile kosztowały, z których i kiedy autor zrezygnował? Brak w KB: repo nie dowodzi ani abonamentu, ani rezygnacji [KB technologie/05 §4], [KB pytania-do-autora.md §Najpierw: „Które płatne usługi miałeś…”]
- Który motyw jest główny: koszt, kontrola, prywatność danych, nauka, uzależnienie od dostawcy? Jak każdy z nich odnieść do literatury?
- Dlaczego „częściowa”: co wróciło do domu, co świadomie zostało w chmurze i z jakiego powodu?

Fakty:
- zamienniki działające w domu: Jellyfin + *arr (zamiast VOD), Immich (zamiast Zdjęć Google / iCloud), copyparty + clips-sftp, AdGuard Home (zamiast NextDNS), Home Assistant + ZHA, Pelican (serwery gier) [KB technologie/05 §4.1]
- co zostało w chmurze: logowanie przez Google, poczta, OCI (VPS, stan Terraform, wysyłka e-mail), Hetzner Storage Box, Cloudflare DNS, Tailscale, Bitwarden SM, GitHub, Discord [KB technologie/05 §4.2]
- podział „dane i aplikacje w domu, to co musi przeżyć awarię domu lub potrzebuje reputacji IP w chmurze” to [wniosek] KB [KB technologie/05 §4.2, ostatni akapit]; motyw do potwierdzenia przez autora
- ceny katalogowe usług jako punkt odniesienia, nie koszty autora [KB technologie/05 §3]
- *arr: sposób przedstawienia do decyzji [KB pytania-do-autora.md §Najpierw: „Jak przedstawić w pracy Sonarr, Radarr…”]

Co cytować (struktura-pracy.md §5, wiersze „Repatriacja” i „Motywy repatriacji”):
- IDC: Saroff 2024 (8–9% firm planuje pełną repatriację); Roslan i in. 2026, doi:10.14569/ijacsa.2026.0170737; Tablan, Olariu 2025, doi:10.1109/inista68122.2025.11249515
- Wang, Casado 2021 (a16z, szacunki); 37signals „Cloud exit” (blog firmowy); Flexera 2026; Opara-Martins i in. 2016, doi:10.1186/s13677-016-0054-z; Data Act (UE) 2023/2854; TSUE C-311/18
- zastrzeżenie z §5: dane rynkowe dotyczą firm, nie gospodarstw domowych; Barclays CIO Survey nie cytować
- IaC jako tło: Morris (wyd. 3, 2025), Fowler „SnowflakeServer” (serwer stawiany ręcznie = stan z E1)

### Temat 3 — hasła: wkład własny, autorstwo, narzędzia
Pytania:
- Co jest pracą autora, a co cudzym narzędziem użytym zgodnie z dokumentacją? [U12], [U13]
- Czy kod IaC spełnia wymóg [DOD], że oprogramowanie jest „głównym elementem pracy”? (struktura-pracy.md §8 pkt 4, do promotora)
- Jaki był udział asystentów AI w kodzie i diagnozach? Brak w KB, [KB pytania-do-autora.md §Narzędzia: „Jakich asystentów AI używałeś od 2026-02…”]

Kandydaci (z odnośnikami, do wyboru przez autora):
- architektura całości i podział dom / chmura [KB technologie/05 §4]
- dwa rooty Terraform (`Terraform/`, `Terraform/apps/`) i moduł `talos-node` z bramką zdrowia Longhorna [KB os-czasu.md §Kamienie milowe, 2026-02-16 i 2026-10-02]
- provider Terraform `ThePhaseless/jellyfin`, napisany przez autora [KB technologie/02 §3 Rola]
- obrazy z przestrzeni nazw autora: Byparr, Pagewire, c-oop, Renamer; autorstwo to [wniosek] z nazwy przestrzeni [KB technologie/05 §1.1, §2.6, §2.8]
- wspólny preset Renovate `ThePhaseless/renovate-config` [KB technologie/02 §8]
- diagnozy incydentów jako materiał inżynierski (np. kolizja IP talos-3, ZFS a etcd) [KB historia/05 §5.3, §5.4]

### Temat 4 — hasła: GSI, oświadczenie, zasady
Uwaga: wymóg formalny.
Pytania:
- Czy GSI pomagało w planie pracy, wnioskowaniu lub analizie? Jeśli tak, opis tu ([PO9] §5)
- Jakie zasady uzgodniono z promotorem? ([Z93] §4 ust. 3)
- Jakie narzędzia, modele, wersje i daty? (potrzebne też do wykazu GSI, zob. plan/10)
- Jak oddzielić GSI użyte w projekcie (agenci w repo) od GSI użytego przy pracy pisemnej?

Fakty:
- baza wiedzy i struktura-pracy.md powstały z pomocą GSI (agenci Claude); jeśli wpływają na plan pracy lub analizę, dotyczy ich [PO9] §5 [KB struktura-pracy.md §7, ostatni punkt]
- w repo: workflowy Claude Code od 2025-10-31 [KB os-czasu.md §Kamienie milowe], PR agenta Copilot (Dependabot → Renovate, 2026-04-06), trailery `Claude-Session` w commitach od 2026-08 [KB historia/05 §8]; skala udziału [nieznane]
- plan migracji k3s → Talos w `.github/prompts/` (2025-12-17): czy pisany z AI, otwarte [KB pytania-do-autora.md §Narzędzia: „Czy plan … pisałeś z asystentem AI?”]
- do publicznych narzędzi GSI nie wolno przekazywać danych osobowych ani tajemnic ([Z93] §3 ust. 2)

### Temat 5 — hasła: układ, rozdziały, kolejność
Pytania:
- Który układ: [Z100] §7 (przegląd literatury we wstępie) czy wzór [WII] (osobny przegląd, potem „materiał i metodyka”)? Do promotora (struktura-pracy.md §8 pkt 1)
- Jaka jest kolejność części po decyzji i jedno zdanie roli na każdą? Pisać dopiero po ustaleniu spisu treści

## Rysunki i tabele do przygotowania
- oś czasu okresów E1–E5 (źródło: [KB os-czasu.md §Okresy]); do decyzji, czy we wstępie, czy w części projektowej
- ewentualnie wykres aktywności commitów [KB os-czasu.md §Wykres aktywności]
- tabela „dom / chmura” lepiej w projekcie niż we wstępie (unikać powtórzeń)

## Czego brakuje (pomiary, odpowiedzi autora)
- stan sprzed repo [KB pytania-do-autora.md §Stan sprzed repo i początki: „Od kiedy działał serwer przed pierwszym commitem…”]; sprzęt w 2024 [KB pytania-do-autora.md §Najpierw: „Na jakim sprzęcie działa `carbon`?” (część o 2024)]
- abonamenty i daty rezygnacji [KB pytania-do-autora.md §Najpierw]
- motyw przejścia na IaC w 2025-07 [KB pytania-do-autora.md §Platforma]
- CGNAT 2024–2025 [KB pytania-do-autora.md §Sieć i dostęp]
- użycie AI w projekcie [KB pytania-do-autora.md §Narzędzia]
- literatura: baza wiedzy jej nie ma, `bibliography.bib` ma 5 wpisów, same kursy i dokumentacja (Terraform, Kubernetes, GitHub Actions, Ansible) [plik `docs/thesis/bibliography.bib`], [KB struktura-pracy.md §5]

## Pułapki
- wstęp dłuższy niż 3 strony, gdy przegląd literatury jest osobną częścią [U17]
- historia projektu opowiedziana tu i powtórzona w implementacji [DOD]
- motyw autora wyprowadzony z [wniosek] w KB (KB README, „Jak czytać oznaczenia”)
- dane rynkowe o firmach podane jako argument dla gospodarstwa domowego [KB struktura-pracy.md §5]
- brak opisu GSI mimo użycia ([PO9] §5, [Z93] §5)
- README repo jako źródło sprzętu (nieaktualne) [KB README.md §Znane rozbieżności]

## Checklista przed oddaniem tej części
- [ ] problem, który rozwiązuje praca, jest nazwany we wstępie i powtórzony w celu ([DOD])
- [ ] każdy motyw ma potwierdzenie autora, nie tylko [wniosek] z KB
- [ ] liczby rynkowe mają źródło z §5 i zastrzeżenie, że dotyczą firm
- [ ] wkład własny wyraźnie oddzielony od cudzych narzędzi [U12], [U13]
- [ ] akapit o GSI zgodny z [PO9] §5 i ustaleniami z promotorem
- [ ] opis układu zgodny z ostatecznym spisem treści
- [ ] wstęp zaczyna się na stronie nieparzystej (`\startchapterfromoddpage`, struktura-pracy.md §9)
- [ ] objętość 1–3 s. (lub uzasadnione więcej przy przeglądzie we wstępie)
