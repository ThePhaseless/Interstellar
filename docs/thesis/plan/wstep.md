# Przewodnik: chapters/wstep.md

Rola: wstęp mówi, skąd wziął się projekt (domowe usługi w chmurze z danymi u dostawcy, domowy serwer stawiany ręcznie i kilka razy tracony), na jakie pytanie odpowiada praca, jaki ma cel, jak go sprawdzisz i czego nie obejmuje. W minimum ten plik mieści też cel i zakres oraz krótki przegląd literatury: definicje repatriacji, IaC, GitOps i reguły 3-2-1 oraz porównanie z dwoma podobnymi repozytoriami ([Z100] §7 ust. 1 pkt 1 nazywa to „wstęp z elementami przeglądu literatury”). Opisu własnego systemu i okresów E1–E5 tu nie ma.
Budżet: około 1550 słów (podniesiony 2026-12-15 do stanu tekstu po recenzji; budżety akapitów bez zmian), 65–70 zdań.
Kiedy: część 2 w tygodniu 1 (11–14.12) jako wersja robocza, razem z pierwszym przebiegiem dryfu, bo z niego bierzesz commit do części 2, akapit 4. Część 3 w tygodniu 5 (05–11.01), po lekturze źródeł z bloków „Cytuj”. Część 1 w tygodniu 6 (12–18.01), po wnioskach i po odpowiedziach na pytania 1–4 i 6; w tym tygodniu cała praca idzie do promotora. Jeśli praca wyjdzie za długa, tniesz najpierw część 3.
Literatura: klucze z `plan/literatura.md`; cytujesz dopiero po przeczytaniu.

## Część 1: tło, problem, układ, GSI (~350 słów)

### Akapit 1: tło, abonamenty, prywatność jako motyw (5 zdań, ~90 słów)

**Po co:** czytelnik widzi sytuację, z której wyrasta praca: domowe usługi w chmurze kosztują abonament i trzymają dane u dostawcy, a self-hosting i repatriacja to nazwy na przeniesienie ich do siebie. Akapit otwiera pracę, więc idzie od ogółu (ludzie, firmy) do twojego przypadku.

**Treść do przekazania:**
- Self-hosting, Gröber i in. 2023, s. 2492, §2: „Self-hosting refers to running and maintaining services or software under one's own control for personal or organizational use, rather than relying on shared services from third parties.” = usługi utrzymywane pod własną kontrolą zamiast usług współdzielonych od stron trzecich.
- Motyw, Gröber 2023, s. 2496, §5.1: „Prominent motivational factors are privacy and autonomy, which often co-occur” = prywatność i autonomia, często razem.
- Spór, Gröber 2024, s. 6057, streszczenie: „we find that self-hosters are not more privacy-sensitive than the general population.” = wrażliwość self-hosterów na prywatność nie wyższa niż u ogółu. Prywatność jako motyw wymaga obu prac (luka 4 w literatura.md).
- Repatriacja w firmach, Roslan i in. 2026, s. 410: przeniesienie obciążeń z chmury publicznej do chmury prywatnej, własnej infrastruktury albo chmury hybrydowej; przykład częściowej: GEICO („partial workload repatriation”). Zakres przeglądu: firmy i sektor publiczny.
- Twoje zamienniki z datą w repo: Jellyfin (zamiast VOD [wniosek bazy wiedzy]) i AdGuard Home (filtr DNS, zamiast NextDNS) od 2024-01-15 (commit ba47ea5); Immich (zdjęcia, zamiast Zdjęć Google) i copyparty (pliki, zamiast Google Drive) od 2026-02-01 na gałęzi migracyjnej (6757719), na `main` od 2026-02-26 (327eff3); Pelican (serwery gier, zamiast płatnego hostingu) od 2026-12-01 (4c6442c).
- Immich miał wcześniej krótki epizod: w compose od 2024-01-15 (8f3e37d), usunięty 2024-02-26 (06b7e79); 2026-02-01 to powrót, nie pierwsze wdrożenie.
- Repo pokazuje, że zamiennik działa, ale nie dowodzi, że miałeś abonament ani że z niego zrezygnowałeś: Usługi, z których korzystałeś [autor, 2026-12-12]: Google One, Netflix, Amazon Prime, serwer gry na Aternosie. Aternos to darmowy hosting Minecrafta utrzymywany z reklam (support.aternos.org, „Creating a free Minecraft server”), więc to nie abonament, tylko serwer gry u obcego. Kiedy i czy zrezygnowałeś: [autor uzupełnia, opcjonalnie].
- Twój szkic w `chapters/wstep.md` mówi o „odzyskaniu kontroli nad danymi”; to bliżej „autonomii” niż „prywatności” u Gröbera [wniosek].

**Rozkład na zdania:**
1. Sytuacja wyjściowa: domowe usługi (zdjęcia, pliki, DNS, gry) w chmurze, za abonament, z danymi u dostawcy; nazwy usług albo same kategorie, według decyzji niżej.
2. Self-hosting: co to znaczy, za Gröberem 2023.
3. Prywatność i autonomia jako motyw (Gröber 2023) razem z zastrzeżeniem z Gröbera 2024.
4. Repatriacja jako ruch w firmach, często częściowa (Roslan), z dopiskiem, że dane dotyczą firm.
5. Most do twojego przypadku: 2–3 usługi przeniesione do domu z jedną datą, bez porównywania domu z firmą.

**Nie pisz:**
- liczb rynkowych (IDC 8–9%, Flexera, a16z) jako argumentu za domem: dotyczą firm i nie ma ich w liście minimum;
- prywatności jako motywu bez Gröbera 2024, bo literatura się spiera;
- że zrezygnowałeś z abonamentu, jeśli nadal go masz albo nie pamiętasz kiedy: repo tego nie pokazuje; Aternosa jako abonamentu, bo był darmowy;
- definicji repatriacji pełnej i częściowej, bo to część 3, akapit 1;
- koszyka subskrypcji i cen (Google AI Plus 2 TB, NextDNS Pro, G-Portal Valheim, 1187,12 zł/rok), bo to `koszty.md`, część 4;
- Jellyfina w zdaniu 5 bez decyzji o stosie mediów (pytanie 5).

**Cytuj:** `grober-2023` (s. 2492, §2: definicja self-hostingu; s. 2496, §5.1: prywatność i autonomia; wymaga twojej lektury); `grober-2024` (s. 6057, streszczenie: self-hosterzy nie bardziej wrażliwi na prywatność; przeczytane tylko streszczenie); `roslan-2026` (s. 410: repatriacja w firmach i przykład częściowej; przeczytane w pełni).

**Decyzja przed pisaniem:** rozstrzygnięte 2026-12-12: zdanie 1 może podać nazwy (Google One, Netflix, Amazon Prime, Aternos).

**Dowody:** [literatura.md](literatura.md), [ba47ea5](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5), [6757719](https://github.com/ThePhaseless/Interstellar/commit/6757719), [327eff3](https://github.com/ThePhaseless/Interstellar/commit/327eff3), [4c6442c](https://github.com/ThePhaseless/Interstellar/commit/4c6442c), [8f3e37d](https://github.com/ThePhaseless/Interstellar/commit/8f3e37d), [06b7e79](https://github.com/ThePhaseless/Interstellar/commit/06b7e79), [05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), [pytania-do-autora.md](../knowledge-base/pytania-do-autora.md), [README.md](README.md), [chapters/wstep.md](../chapters/wstep.md)

### Akapit 2: skąd problem u ciebie (6 zdań, ~110 słów)

**Po co:** z ogólnego tła przechodzisz do twojego problemu: serwer domowy był konfigurowany ręcznie, a błędy kończyły się utratą danych. To uzasadnia oba człony tytułu: kod zamiast ręcznej konfiguracji i dane pod własną kontrolą z kopią [wniosek]. Okres sprzed repozytorium opisujesz tylko tu; dalsza historia należy do `implementacja.md`.

**Treść do przekazania:**
- Potrzeba na początku: własne pliki dostępne z każdego miejsca (prace domowe, instalatory programów), tylko dla ciebie [autor, 2026-12-08].
- Etapy sprzed repo [autor, 2026-12-08]:
  - pendrive w porcie USB routera, wystawiony do internetu, FTP/SMB; od 2. klasy liceum, czyli roku szkolnego 2020/21 [wniosek: rachunek przy założeniu, że nie było roku przerwy]; zmiana, bo zabrakło miejsca;
  - dysk USB w routerze; zmiana, bo pojemność i wystawiony router to według ciebie „proszenie się o problem”; incydentu nie było;
  - mini PC w DMZ routera, bez firewalla, w poprzednim mieszkaniu: Intel Core i3, 8 GB RAM, SSD 128 GB, HDD 512 GB na USB; pliki oraz Jellyfin, Sonarr, Radarr.
- Zarządzanie [autor, 2026-12-08]: najpierw ręcznie, potem Portainer (panel WWW do kontenerów); według ciebie trudniejszy w utrzymaniu, bo konfiguracja przez UI, mniej wygodna i niedeklaratywna. W repo: `host/run_portainer.sh` w pierwszym commicie (386f12a, 2024-01-01); Portainer znika 2025-02-12 (c8dccdd).
- Utrata danych [autor, 2026-12-08]: serwer wielokrotnie stawiany od zera, bo błędy konfiguracji kończyły się utratą danych, a kopii zgodnej z regułą 3-2-1 nie było. Około 3 razy; za każdym razem przepadała kolekcja i wszystkie konfiguracje, stawiane potem od zera [autor, 2026-12-12].
- Motyw IaC [autor, 2026-12-12]: głównie zapominanie ręcznych zmian (po czasie nie wiesz, co i gdzie zmieniłeś ręcznie, więc nie odtworzysz tego po awarii).
- Repo od 2024-01-01 (386f12a): konfiguracja w gicie, wdrażanie dalej ręczne, skryptami `install.sh` uruchamianymi na maszynach [wniosek].
- Brak kopii w repo przez prawie dwa lata: od 2024-02-26 (06b7e79 usuwa stos z Immichem i Duplicati) do 2026-02-24 (16fdd8f dodaje BorgBackup na Hetzner Storage Box). Poza repo też nie było kopii [autor, 2026-12-12], więc to prawie dwa lata bez żadnej kopii.
- Dryf = rozjazd rzeczywistego stanu z kodem. Ślad: od 2025-04-23 serwer sam commituje zmiany z powrotem do repo, komunikat „Synced latest changes” (a0ed77e), czyli stan zmieniał się na serwerze i dopiero potem trafiał do gita [wniosek].
- „Snowflake server” (Fowler 2012) = serwer konfigurowany ręcznie, trudny do odtworzenia; twój stan sprzed repo to taki serwer [wniosek].

**Rozkład na zdania:**
1. Potrzeba: dostęp do własnych plików z każdego miejsca, oznaczony jako twoja relacja.
2. Sprzęt przed repo: wyliczenie trzech etapów (pendrive, dysk USB, mini PC), bez dokładnych dat.
3. Sposób zarządzania: ręcznie, potem przez UI Portainera, bez opisu w kodzie.
4. Skutek: błąd konfiguracji → utrata kolekcji i konfiguracji → stawianie od zera, około 3 razy, bez kopii 3-2-1.
5. Zmiana od 2024: konfiguracja w gicie, ale prawie dwa lata bez kopii w repo (dwie daty).
6. Zakończenie na dryfie: zapominanie ręcznych zmian (twój główny motyw IaC), jako przejście do problemu w części 2.

**Nie pisz:**
- okresów E1–E5, przeprowadzki do Warszawy, CGNAT i VPS, bo to `implementacja.md`, część 7;
- roku 2020/21 jako pewnego, bo to rachunek [wniosek];
- Sonarra i Radarra z mini PC bez decyzji o stosie mediów (pytanie 5); wystarczy „pliki i media”;
- utraty danych po odtworzeniu `app-of-apps` przed 2026-03-07 (4f47a7b): zdarzyła się już przy IaC, więc nie jest źródłem problemu;
- słabych punktów ery compose z bazy wiedzy (ręczne kroki, brak monitoringu, jeden host) jako twoich motywów: to [wniosek] bazy, motyw podajesz ty (pytanie 2).

**Cytuj:** nic z listy minimum. Do „snowflake server” jest kandydat `fowler-snowflake` (Fowler, „SnowflakeServer”, 2012: „The first problem with a snowflake server is that it's difficult to reproduce.”), sprawdzony 2026-12-08, z wpisem BibTeX tylko w `zrodla/03-przeglad-literatury.md`, poza listą minimum (luka 6).

**Decyzja przed pisaniem:** zdanie 6 kończy na dryfie (rozstrzygnięte 2026-12-12, pytanie 2). Otwarte: dodajesz `fowler-snowflake` do bibliografii czy piszesz o ręcznym serwerze bez tego pojęcia.

**Dowody:** [01-start-docker-compose.md](../knowledge-base/historia/01-start-docker-compose.md), [os-czasu.md](../knowledge-base/os-czasu.md), [386f12a](https://github.com/ThePhaseless/Interstellar/commit/386f12a), [c8dccdd](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd), [06b7e79](https://github.com/ThePhaseless/Interstellar/commit/06b7e79), [16fdd8f](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f), [a0ed77e](https://github.com/ThePhaseless/Interstellar/commit/a0ed77e), [4f47a7b](https://github.com/ThePhaseless/Interstellar/commit/4f47a7b), [01-wstep.md](zrodla/01-wstep.md), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md)

### Akapit 3: układ pracy (5 zdań, ~80 słów)

**Po co:** czytelnik dostaje mapę: co jest w każdym rozdziale i w jakiej kolejności. Kolejność wyznaczają linie `\include` w `main.tex`.

**Treść do przekazania:**
- Kolejność w `main.tex`: wstęp, technologie, projekt, implementacja, weryfikacja, koszty, podsumowanie. Rozdział „odtwarzanie” od 2026-12-11 nazywa się „weryfikacja” (decyzja 2).
- Rola każdego rozdziału po wstępie:
  - technologie: wymagania funkcjonalne i niefunkcjonalne z progami, założenia, wybór technologii z jedną alternatywą, mapa wymaganie → sprawdzenie;
  - projekt: architektura dziś: warstwy i sprzęt, przepływ zmiany, sieć i dostęp, dane i kopie, sekrety, podział dom / chmura;
  - implementacja: układ repozytorium, budowa krok po kroku, kroki ręczne z powodem, fragmenty kodu, ewolucja w pięciu okresach;
  - weryfikacja: inwentarz prywatności, dostępność z metryk, dwie awarie z historii, trwałość danych (inwentarz kopii według 3-2-1, próbne odtworzenie z kopii), dryf;
  - koszty: model kosztu, energia, usługi zewnętrzne, koszyk subskrypcji, kryterium kosztu;
  - podsumowanie: ocena celów, ograniczenia, dalsze prace.

**Rozkład na zdania:**
1. Technologie: wymagania i wybór narzędzi.
2. Projekt: architektura w stanie dzisiejszym.
3. Implementacja: budowa, kroki ręczne, ewolucja.
4. Weryfikacja i koszty razem: co mierzysz (prywatność, dostępność, awarie, trwałość, dryf) i koszt wobec subskrypcji.
5. Podsumowanie: ocena celów i ograniczenia.

**Nie pisz:** nazw plików; tytułów rozdziałów, dopóki nie ustalisz spisu treści (opis musi się z nim zgadzać); treści ani wyników rozdziałów, tylko ich rolę.

**Cytuj:** nic.

**Dowody:** [main.tex](../main.tex), [README.md](README.md)

### Akapit 4: użycie GSI (4 zdania, ~70 słów)

**Po co:** wymóg formalny SGGW. GSI to generatywna sztuczna inteligencja. Pismo okólne nr 9 Rektora SGGW z 7.12.2024 ([PO9]) §5: jeśli GSI pomagało w planie pracy, wnioskowaniu albo analizie, sposób użycia opisuje się we wstępie; §6: osobny wykaz narzędzi na końcu pracy. Zarządzenie nr 93 Rektora SGGW z 2024 r. ([Z93]) §4 ust. 3: zasady korzystania z GSI ustala promotor razem z tobą.

**Treść do przekazania:**
- Narzędzie: Claude Code (Anthropic), agenci Claude.
- Do czego służyło: baza wiedzy o projekcie (`docs/thesis/knowledge-base/`) powstała z pomocą agentów Claude; plan pracy i przewodniki po rozdziałach (`docs/thesis/plan/`); wyszukanie i wstępna lektura źródeł (w `literatura.md` status mówi, ile przeczytał research, a nie ty).
- Czego nie robiło: plan nie zawiera tekstu pracy, gotowych zdań ani tytułów rozdziałów; tekst piszesz sam. [autor uzupełnia: potwierdź, że tak było przez cały czas pisania].
- Weryfikacja: wyniki GSI trzeba „gruntownie” weryfikować ([Z93] §3 ust. 1); źródła wskazane przez GSI sprawdzasz sam ([PO9] §4); każdy fakt w przewodnikach ma dowód w repo (plik, commit) albo oznaczenie [wniosek] lub [autor].
- Do publicznych narzędzi GSI nie wolno przekazywać danych osobowych, tajemnic ani cudzych utworów ([Z93] §3 ust. 2).
- Dane do wykazu, nie do tego akapitu: producent, narzędzie, wersja ([PO9] §6). Transkrypcje Claude Code zapisują modele `claude-opus-5-5`, `claude-fable-5-2`, `claude-sonnet-5-5` i znacznik czasu każdej wiadomości [wniosek: odczyt plików 2026-12-11]; znikają po 30 dniach [wniosek], więc zapisz je teraz.
- Agenci AI w kodzie projektu, do dopisania po decyzji promotora (`implementacja.md`, pytanie 3). Trailer = dopisek na końcu opisu commita, np. `Co-Authored-By:`.
  - Historia `main` (2580 commitów, stan `03ae9d40`, 2026-12-20): 27 commitów z `Co-Authored-By: Claude` (2026-08-13 → 2026-10-27), 67 z `Claude-Session` (2026-08-21 → 2026-09-24), 3 z `Co-authored-by: Copilot`; brak trailera nie dowodzi braku udziału [wniosek].
  - Provider Jellyfina (osobne repo): 50 commitów Copilota wobec 246 twoich.
  - Bramka Longhorna (listing 2 w `implementacja.md`): plik modułu bez trailerów, ale wcześniejsza wersja w `talos.tf` ma commit `8f6c950` (2026-10-27) z `Co-Authored-By: Claude`.
  - [autor uzupełnia: jaki był udział agentów AI w kodzie i diagnozach, np. Claude, Copilot, OpenCode].
- [autor uzupełnia: co promotor dopuścił i jaką formę oznaczeń wybrał].

**Rozkład na zdania:**
1. Że GSI użyto i do czego: plan pracy, baza wiedzy o repozytorium, wyszukiwanie literatury (nazwa narzędzia bez wersji).
2. Granica: tekst pracy pisany samodzielnie.
3. Jak sprawdzałeś wyniki: fakty w repozytorium, źródła przeczytane przed cytowaniem.
4. Odesłanie do wykazu narzędzi na końcu pracy i do zasad uzgodnionych z promotorem.

**Nie pisz:**
- modeli i wersji: idą do wykazu ([PO9] §6), a w tekście pracy nie ma wersji narzędzi (decyzja 8);
- niczego o wykrywaniu tekstu z AI (JSA), bo nie należy do opisu użycia.

**Cytuj:** nic; wykaz GSI to osobna bibliografia (`\citegsi`).

**Decyzja przed pisaniem:** zasady i forma oznaczeń z promotorem ([Z93] §4 ust. 3, [PO9] §7; pytanie 4). Bez nich zdanie 4 nie ma treści.

**Dowody:** [ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), [struktura-pracy.md](../knowledge-base/struktura-pracy.md), [streszczenie.md](streszczenie.md), [README.md](README.md), [literatura.md](literatura.md)

## Część 2: cel, sprawdzenie, granice (~350 słów)

Wyznacza, co mierzysz w `weryfikacja.md` i `koszty.md` i co oceniasz w `podsumowanie.md`.

### Akapit 1: problem (2 zdania, ~40 słów)

**Po co:** czytelnik dowiaduje się, na jakie pytanie odpowiada cała praca. W pracy inżynierskiej problem badawczy to pytanie, nie hipoteza (Z100 §1 ust. 2 pkt 2; hipoteza obowiązkowa tylko w magisterskiej, §1 ust. 3 pkt 2).

**Treść do przekazania:**
- Człon 2 tytułu, „częściowa repatriacja” = z chmury do domu przenosisz tylko część usług: zdjęcia (Immich zamiast Google Photos), pliki (copyparty zamiast Google Drive), DNS z blokowaniem reklam (AdGuard Home zamiast NextDNS), serwer gry (Pelican zamiast G-Portal). W chmurze zostają: kopie zapasowe (Hetzner Storage Box), DNS domeny (Cloudflare), logowanie kontem Google, sieć administracyjna (Tailscale).
- Człon 1 tytułu, „Infrastructure as Code” = całą konfigurację opisuje kod w repozytorium: Terraform tworzy maszyny i zasoby w chmurze, Argo CD wdraża aplikacje z gita.
- Odpowiedź da 5 miar, w kolejności cech z twojego szkicu (decyzja 11): prywatność (kto widzi dane jawnie), dostępność, trwałość danych (kopie według 3-2-1 i próbne odtworzenie), koszt wobec subskrypcji, dryf (czy stan zgadza się z kodem).

**Rozkład na zdania:**
1. Pytanie („Czy…” albo „W jakim stopniu…”) łączące oba człony: przeniesienie części usług + utrzymanie ich kodem.
2. Po czym poznasz odpowiedź: 5 miar, same nazwy.

**Nie pisz:** progów (99%, 2×, 2374 zł), bo są w technologie.md; celu, bo to akapit 2; pełnej listy usług, wystarczy „zdjęcia, pliki, DNS, gra”.

**Cytuj:** nic.

**Dowody:** [main.tex](../main.tex) (\title), [Kubernetes/apps](../../../Kubernetes/apps/kustomization.yaml), [hetzner.tf](../../../Terraform/hetzner.tf), [authentik.tf](../../../Terraform/apps/authentik.tf)

### Akapit 2: cel główny i szczegółowe (8 zdań, ~120 słów; cel 1 zdanie wyróżnione, 5 punktów)

**Po co:** czytelnik wie, co praca ma osiągnąć i po czym pozna sukces. Cel to zadanie inżynierskie wynikające z potrzeby, wyróżnione w tekście, na kilka wierszy ([U1] Chrząszcz, PW; [U15] wytyczne PP); cel szczegółowy wchodzi tylko wtedy, gdy ma wynik w `weryfikacja.md` albo `koszty.md`. Problem (akapit 1) to pytanie, cel to zadanie; nie łącz ich w jednym zdaniu.

**Treść do przekazania:**
- Twoja notatka robocza z 2026-12-08, nie tekst pracy: „zrobić na własnych zasobach odtworzenie jakości i zaufania chmury kosztem utrzymania (czyli prąd, czas, remote storage na backupy) jak najbliższy odpowiednikom”.
- Twój szkic w `chapters/wstep.md`: „odzyskanie kontroli nad danymi”, w czasie przeszłym („było”).
- Cechy w twojej kolejności z 2026-12-08: prywatność → dostępność i trwałość danych → bezpieczeństwo dostępu; do tego kryterium kosztu. Odtwarzalność od zera (wtedy na drugim miejscu) wypadła z celu decyzją 3 z 2026-12-11.
- Kolejność jak w twoim szkicu w `chapters/wstep.md` (2026-12-12): prywatność → dostępność → trwałość danych → bezpieczeństwo dostępu → koszt → IaC.
- Cele szczegółowe (cecha → wymaganie → gdzie wynik):
  - prywatność → N1 → `weryfikacja.md`, część 2: inwentarz przepływu danych (kto poza domem widzi treść jawnie, kto szyfrogram, kto tylko metadane);
  - dostępność → N4 → `weryfikacja.md`, część 3: metryki z Mimira;
  - trwałość danych → F5 → `weryfikacja.md`, część 5: inwentarz kopii według 3-2-1 i próbne odtworzenie próbki z Borga (decyzja 10, 2026-12-12);
  - bezpieczeństwo dostępu → bez wyniku w minimum: według ciebie „daje już podejście” (architektura, test poza minimum); opisuje je `projekt.md` jako cechę projektu, nie jako zmierzoną;
  - koszt → N5 → `koszty.md`: koszt utrzymania wobec koszyka subskrypcji o podobnym efekcie;
  - opis infrastruktury kodem (IaC z tytułu) → F4, N3 → `weryfikacja.md`, część 6: dryf w dwóch przebiegach.
- Progi, dla ciebie, nie do tego akapitu: N1: żadne treści (pliki, zdjęcia, bazy) jawnie u podmiotów zewnętrznych; metadane (logowanie kontem Google, DNS w Cloudflare) dozwolone, ale spisane; N4: SLO 99%; F5: dane osobiste spełniają 3-2-1 albo luka jest nazwana, a próbka odtworzona z kopii zgadza się z oryginałem bajt w bajt; N5: koszt ≤ 2 × koszyk A, czyli 2 × 1187,12 = 2374,24 zł/rok.

**Rozkład na zdania:**
1. Potrzeba, z której wynika cel: dane u dostawców i konfiguracja poza kodem (nawiązanie do części 1).
2. Cel główny, jedno zdanie wyróżnione: jakie środowisko, opisane czym, ma dać jakie cechy chmury i przy jakim koszcie; forma zadania, nie opisu zrobionej pracy.
3. Cel szczegółowy (punkt listy): prywatność.
4. Cel szczegółowy: dostępność.
5. Cel szczegółowy: trwałość danych (kopie i ich odtworzenie).
6. Bezpieczeństwo dostępu: cecha projektu bez osobnego pomiaru w tej pracy.
7. Cel szczegółowy: koszt w granicy dwukrotności subskrypcji.
8. Cel szczegółowy: zgodność stanu z kodem (IaC).

**Nie pisz:**
- celu przepisanego z notatki roboczej ani w czasie przeszłym jak w szkicu, bo cel to zadanie z potrzeby, nie opis zrobionej pracy ([U1]);
- bezpieczeństwa dostępu jako spełnionego, bo nie ma pomiaru w minimum; trwałości jako spełnionej, bo wynik przyjdzie dopiero z weryfikacji;
- odtwarzalności, RTO ani testu odbudowy: poza celem (decyzja 3);
- progów (99%, 3-2-1, 2374,24 zł) i składu koszyka: progi są w `technologie.md`, część 1, akapit 3, koszyk w `koszty.md`, część 4.

**Cytuj:** nic.

**Dowody:** [02-cel-i-zakres.md](zrodla/02-cel-i-zakres.md), [README.md](README.md), [technologie.md](technologie.md), [weryfikacja.md](weryfikacja.md), [koszty.md](koszty.md), [chapters/wstep.md](../chapters/wstep.md), [struktura-pracy.md](../knowledge-base/struktura-pracy.md)

### Akapit 3: jak sprawdzisz (4 zdania, ~70 słów)

**Po co:** czytelnik widzi metodę przed wynikami: którymi sprawdzeniami odpowiesz na pytanie z akapitu 1, za jaki okres i wobec czego. Procedury są w `weryfikacja.md` i `koszty.md`, tu tylko ich nazwy.

**Treść do przekazania** (kolejność jak w twoim szkicu, decyzja 11: prywatność → dostępność → trwałość → koszt → IaC; bezpieczeństwo dostępu nie ma tu sprawdzenia, mówi o tym akapit 2):
- Prywatność, czyli inwentarz przepływu danych:
  - spisujesz rodzaje danych: zdjęcia, pliki, bazy, logowania, zapytania DNS, maile, powiadomienia, kopie zapasowe;
  - przy każdym: która firma spoza domu go dostaje i w jakiej postaci: jawnie (może przeczytać treść), szyfrogram (ma dane, ale ich nie odczyta, np. Hetzner z archiwami Borga) albo tylko metadane (wie, że coś się dzieje, np. Google widzi logowanie, Cloudflare widzi odpytywane domeny);
  - lista powstaje z konfiguracji w repo; kompletność sprawdzasz zapisem 24 h połączeń wychodzących z podów w Hubble (podgląd ruchu w Cilium): każdy adres spoza listy to znalezisko;
  - wynik: tabela kategoria → firma → postać; kryterium N1 (próg w `technologie.md`).
- Dostępność, z metryk w Mimirze (baza metryk w klastrze):
  - SLI (miara) 1: udział odpowiedzi Traefika bez błędu 5xx, osobno dla każdej usługi;
  - SLI 2: gotowość podów aplikacji i węzłów (stan Ready);
  - okres: od pierwszej próbki 2026-11-17 [pomiar, 2026-12-11] do eksportu w tygodniu 5 (05–11.01); Mimir trzyma 90 dni, więc eksport przed 2027-02-15 [wniosek];
  - wynik: procent dostępności na usługę wobec SLO (cel liczbowy; próg w `technologie.md`).
- Pojęcia SLI i SLO (SRE Book, rozdz. 4): SLI = „a carefully defined quantitative measure of some aspect of the level of service that is provided”; SLO = „a target value or range of values for a service level that is measured by an SLI”.
- Awarie z historii, dwie, opisane z commitów (nie pomiar przestoju): kubelet na wszystkich węzłach 2026-08-19 (zmiana konfiguracji położyła wszystkie trzy węzły naraz); konflikt adresu IP z DHCP routera 2026-09-21/22 (dekoder TV dostał adres talos-3). Pokazują, jak system wraca po awarii i co było naprawione kodem, a co ręcznie.
- Trwałość danych, czyli kopie (decyzja 10):
  - inwentarz kopii według 3-2-1: dla każdej kategorii danych liczba kopii, liczba różnych nośników i czy któraś leży poza domem; RAIDZ1 i repliki Longhorna to nadmiarowość, nie kopie, a migawki Storage Boxa są u tego samego dostawcy co repozytorium Borga;
  - próbne odtworzenie: `borg check` repozytorium, odtworzenie próbki (katalog zdjęć i ostatni zrzut bazy Immicha) do katalogu tymczasowego, nigdy do żywego systemu, porównanie skrótów SHA-256 z oryginałami;
  - wynik: liczby z inwentarza i zgodność próbki; próg F5 w `technologie.md`.
- Koszt: koszt utrzymania (prąd, magazyn kopii, czas) podzielony przez roczny koszt koszyka subskrypcji o podobnym efekcie; wynik to jedna liczba r.
- IaC, czyli dryf (czy prawdziwa infrastruktura zgadza się z kodem):
  - dwa przebiegi: tydzień 1 (11–14.12) i tydzień 5 (05–11.01), żeby pokazać, że zgodność trwa, a nie jest jednorazowa;
  - `terraform plan -detailed-exitcode` w obu katalogach Terraformu (`Terraform/` i `Terraform/apps/`): kod wyjścia 0 = brak zmian, 2 = różnica, 1 = błąd;
  - w Argo CD aplikacja `app-of-apps` ma stan Synced (klaster = git) i Healthy (wszystko działa);
  - żadnego `apply` w trakcie: to pomiar, nie naprawa.
- Mapa wymaganie → sprawdzenie: tabela w `technologie.md`, część 4.
- Tło dla ciebie: Mimir działa w tym samym klastrze, więc gdy leży klaster, leży też pomiar; metryki Traefika nie widzą łącza, routera ani DNS (awaria przed Traefikiem nie trafia do liczb).

**Rozkład na zdania:**
1. Prywatność: inwentarz przepływu danych sprawdzony zapisem ruchu (nazwa metody, bez poleceń).
2. Dostępność: z metryk w klastrze, za okres z datą początku i końca, jako SLI wobec SLO; do tego dwie awarie z historii.
3. Trwałość: inwentarz kopii według 3-2-1 i próbne odtworzenie próbki z kopii.
4. Koszt wobec koszyka subskrypcji i IaC jako dryf w dwóch przebiegach; odesłanie do tabeli wymaganie → sprawdzenie w rozdziale o technologiach.

**Nie pisz:** wyników; progów (99%, 3-2-1, 2×), bo to `technologie.md`, część 1; poleceń i nazw katalogów, bo to `weryfikacja.md`; ograniczeń pomiaru dostępności, bo to `weryfikacja.md`, część 3, akapit 4; testu odbudowy (decyzja 3); próbnego odtworzenia jako odbudowy, bo to tylko próbka danych.

**Cytuj:** `sre-book` (rozdz. 4: SLI i SLO jako pojęcia; przeczytane rozdz. 3–4).

**Dowody:** [weryfikacja.md](weryfikacja.md), [mimir.yaml](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), [terraform.yaml](../../../.github/workflows/terraform.yaml), [app-of-apps.yaml](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [struktura-pracy.md](../knowledge-base/struktura-pracy.md), [README.md](README.md), [ed3641f](https://github.com/ThePhaseless/Interstellar/commit/ed3641f), [9903e08](https://github.com/ThePhaseless/Interstellar/commit/9903e08), [literatura.md](literatura.md)

### Akapit 4: zakres i wyłączenia (7 zdań, ~120 słów)

**Po co:** czytelnik wie, czego dotyczy opis i czego praca świadomie nie obejmuje. Wytyczne ([U1], [U2]) każą podać w zakresie granice zadania i listę tego, czego praca nie obejmuje, z powodem.

**Treść do przekazania:**
- Stan opisu: jeden commit `main`, ten, na którym robisz pierwszy przebieg dryfu w tygodniu 1: `191ce85f` z 2026-12-12 (przebieg 1: 2026-12-12, 00:44–00:47 CET).
- Zakres: jeden host z Proxmoxem, trzy maszyny wirtualne z Talosem (klaster Kubernetes), aplikacje na klastrze.
- Dom / chmura: w domu dane i aplikacje (zdjęcia, pliki, DNS, serwery gier, media); w chmurze to, co musi przeżyć awarię domu albo potrzebuje adresu i reputacji, których łącze domowe nie ma: kopie (Hetzner Storage Box), stan Terraformu i poczta wychodząca (Oracle Cloud), sekrety (Bitwarden), repo i CI (GitHub), DNS domeny (Cloudflare), logowanie (Google), sieć administracyjna (Tailscale) [wniosek bazy wiedzy].
- Wyłączenia z powodem:
  - odtwarzanie od zera (test odbudowy): poza celem, twoja decyzja z 2026-12-11; wraca jako ograniczenie w `podsumowanie.md`;
  - wysoka dostępność sprzętowa: jeden host fizyczny; trzy węzły, etcd i repliki Longhorna leżą na jednym lustrze NVMe `rpool` (a3383c1); repliki chronią przed utratą maszyny wirtualnej, nie hosta [wniosek];
  - router i łącze: konsumencki router; przekierowania portów na Traefika (`192.168.1.11`), pula DHCP `192.168.1.180-253` i restart w poniedziałki o 03:00 są ustawione tylko w routerze, poza repo;
  - katastrofa całego domu: przetrwają repo, Bitwarden, stan w Oracle Cloud i kopie u Hetznera; przepadną dane bez kopii poza domem [wniosek];
  - dane bez kopii poza domem: biblioteka mediów (Storage Box ma 1 TB, pula HDD ok. 10,77 TiB; odtworzenie to ponowne pobranie), maszyna wirtualna Home Assistanta (poza Terraformem, bez kopii w repo), `/etc/pve` (mapowania PCI i USB, definicja VM Home Assistanta; odtwarzane ręcznie).
- Stos mediów (Jellyfin, Seerr, Sonarr, Radarr, Prowlarr, qBittorrent i reszta): w zakresie, tylko technicznie albo poza zakresem, według decyzji promotora (pytanie 5).
- Twoją decyzją jest tylko pierwsze wyłączenie; resztę baza wiedzy wyprowadza z architektury [wniosek], a potwierdzasz ty.

**Rozkład na zdania:**
1. Stan opisu: commit `main` z hashem i datą.
2. Zakres: od hosta po aplikacje, z podziałem dom / chmura w kilku słowach.
3. Wyłączenie: odtwarzanie od zera, z powodem i odesłaniem do ograniczeń.
4. Wyłączenie: wysoka dostępność sprzętowa (jeden host).
5. Wyłączenie: router i łącze poza kodem.
6. Wyłączenie: katastrofa domu i dane bez kopii poza domem (wyliczenie trzech).
7. Stos mediów według decyzji promotora.

**Nie pisz:** listy komponentów (to `projekt.md`); adresów IP, modelu routera i godzin restartu, bo to szczegół dla `projekt.md` i `weryfikacja.md`; wyłączenia z [wniosek] jako twojej decyzji, dopóki go nie potwierdzisz; wersji narzędzi.

**Cytuj:** nic.

**Decyzja przed pisaniem:** stos mediów i usługi poboczne (Pelican, Home Assistant) w zakresie czy poza nim (pytanie 5). Ta odpowiedź ustala też wymaganie F1 w `technologie.md`; bez niej czekają zdania 2 i 7.

**Dowody:** [README.md](README.md), [a3383c1](https://github.com/ThePhaseless/Interstellar/commit/a3383c1), [CLAUDE.md](../../../CLAUDE.md), [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), [05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), [hetzner.tf](../../../Terraform/hetzner.tf), [02-cel-i-zakres.md](zrodla/02-cel-i-zakres.md)

## Część 3: przegląd pojęć i podobnych rozwiązań (~510 słów)

Każde pojęcie: definicja ze źródła, jedno zdanie o tym, gdzie wraca w pracy. Bez opisu własnego systemu. Bibliografia całej pracy: 14 używanych pozycji z tabeli „Minimum” w `literatura.md` plus jeden klucz dokumentacji na akapit technologii (luka 9), razem około 22–24 wpisów.

### Akapit 1: repatriacja, pełna i częściowa (5 zdań, ~90 słów)

**Po co:** definiujesz drugi człon tytułu. Przegląd literatury jest wymogiem: praca inżynierska „wykorzystuje aktualną literaturę naukową krajową i/lub zagraniczną” ([Z100] §1 ust. 2 pkt 2), a [Z100] §7 pozwala zmieścić przegląd we wstępie.

**Treść do przekazania:**
- Definicja, Roslan i in. 2026 (przegląd systematyczny, s. 410): „Cloud repatriation is the migration of workloads from public cloud to private, on-premises, and hybrid clouds.” = przeniesienie obciążeń z chmury publicznej do chmury prywatnej, własnej infrastruktury albo chmury hybrydowej.
- Częściowa: formalnej typologii brak, są przykłady. s. 410, GEICO: „adopted a partial workload repatriation to gain economies of scale and have more control over important applications.”; s. 418: „organizations are progressively embracing the idea of selective repatriation, which moves only the latency-sensitive workloads on-premises”.
- Pełna = powrót wszystkich obciążeń; częściowa = powrót części obciążeń, reszta w chmurze [wniosek z przykładów].
- Motywy w firmach (Roslan, streszczenie): „cost and economic factors, data security and sovereignty, vendor lock-in and portability, performance and latency needs, and governance and exit strategies” = koszt, bezpieczeństwo i suwerenność danych, uzależnienie od dostawcy, wydajność, ład korporacyjny i strategia wyjścia.
- Zastrzeżenie: przegląd o firmach i sektorze publicznym, nie o gospodarstwach domowych.
- Recenzowana definicja repatriacji częściowej: brak (luka 3). Kandydat: Grabski, Schmidt 2025 (HICSS), „retained cloud environments”; przeczytane tylko streszczenie.
- Gdzie wraca: zakres (część 2, akapit 4: co w domu, co w chmurze), koszyk w `koszty.md`, ocena w `podsumowanie.md`.

**Rozkład na zdania:**
1. Definicja repatriacji z przeglądu Roslana.
2. Częściowa a pełna: czym się różnią, na jednym przykładzie z Roslana.
3. Motywy w firmach: wyliczenie.
4. Zastrzeżenie: dane o firmach i brak recenzowanej definicji częściowej.
5. Gdzie pojęcie wraca w pracy.

**Nie pisz:** liczb z raportów (IDC 8–9%, Flexera, a16z), bo nie ma ich w liście minimum; że dom to mała firma; przepisów Data Act (prawo UE nazywa to „zmianą dostawcy”), bo są poza listą minimum.

**Cytuj:** `roslan-2026` (s. 410: definicja i GEICO; s. 418: „selective repatriation”; streszczenie: motywy; przeczytane w pełni); `grabski-schmidt-2025` tylko po lekturze (luka 3).

**Decyzja przed pisaniem:** pobierasz i czytasz Grabskiego i Schmidta 2025 czy piszesz o repatriacji częściowej tylko na przykładach Roslana (luka 3). Dla całej części 3: czy krótki przegląd we wstępie wystarczy, rozstrzyga promotor (pytanie 5).

**Dowody:** [literatura.md](literatura.md), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md)

### Akapit 2: Infrastructure as Code (5 zdań, ~95 słów)

**Po co:** definiujesz pierwszy człon tytułu i pojęcie dryfu, którym w `weryfikacja.md` sprawdzasz IaC. Akapit jest odpowiedzią literatury na ręczny serwer z części 1.

**Treść do przekazania:**
- Morris, wyd. 3, rozdz. 1, s. 2: „A literal definition of Infrastructure as Code is the practice of provisioning and managing infrastructure using code rather than command-line tools or ClickOps GUIs.” = infrastruktura tworzona i zmieniana kodem, nie ręcznie w konsoli ani klikaniem w panelu.
- s. 3: „It is about applying the principles, practices, and tools of software engineering to infrastructure.” = praktyki inżynierii oprogramowania (wersjonowanie, przegląd zmian, testy) zastosowane do infrastruktury; s. 16: „Define everything as code.”
- Rahman i in. 2019, streszczenie: „Infrastructure as code (IaC) is the practice to automatically configure system dependencies and to provision local and remote instances.” = druga, recenzowana definicja: automatyczna konfiguracja i tworzenie maszyn.
- Deklaratywność = opisujesz stan docelowy, a narzędzie samo ustala kroki; idempotencja = ten sam wynik przy wielokrotnym uruchomieniu. Oba brzmienia są u Kumary i in. 2021 (§5.2.1, §5.2.2), poza listą minimum.
- Dryf, Zajączkowska 2025, s. 37: „configuration drift, which occurs when the actual infrastructure deviates from the IaC configuration due to manual changes or external updates, such as security patches.” = odejście rzeczywistej infrastruktury od kodu przez ręczne zmiany albo aktualizacje.
- Gdzie wraca: dryf w `weryfikacja.md`, część 6 (dwa przebiegi); ręczny serwer z części 1, akapit 2.

**Rozkład na zdania:**
1. IaC: definicja z książki Morrisa.
2. Druga definicja (Rahman) i czym różni się akcent (kod zamiast ręcznych narzędzi a automatyczna konfiguracja).
3. Deklaratywność, opcjonalnie z idempotencją: co znaczy.
4. Dryf: definicja z Zajączkowskiej.
5. Gdzie wraca: odpowiedź na ręczny serwer z części 1 i pomiar dryfu w weryfikacji.

**Nie pisz:** opisu Terraformu ani Argo CD, bo to `technologie.md`, część 3; stron Morrisa spoza rozdz. 1 (reszta książki nieprzeczytana); liczb z pracy Rahmana (32 publikacje), bo przeczytane tylko streszczenie; cytatu o deklaratywności i idempotencji bez źródła w bibliografii.

**Cytuj:** `morris-iac-3` (s. 2–3, s. 16; przeczytany tylko rozdz. 1, bezpłatny fragment); `rahman-2019` (streszczenie; przeczytane tylko streszczenie); `zajaczkowska-2025` (s. 37; wymaga twojej lektury); opcjonalnie `opengitops-v1` (słownik, hasło „Drift”; przeczytane w pełni).

**Decyzja przed pisaniem:** zdanie 3: dodajesz `kumara-2021` (wpis BibTeX w `zrodla/03-przeglad-literatury.md`, poza minimum) czy opuszczasz deklaratywność i idempotencję i dajesz w zdaniu 3 drugą część definicji Morrisa.

**Dowody:** [literatura.md](literatura.md), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), [weryfikacja.md](weryfikacja.md)

### Akapit 3: GitOps (5 zdań, ~95 słów)

**Po co:** pojęcie, którym nazywasz sposób, w jaki zmiany z gita trafiają do klastra; wraca przy dryfie (ciągłe uzgadnianie) w `weryfikacja.md`.

**Treść do przekazania:**
- OpenGitOps, „GitOps Principles v1.0.0” (2021), specyfikacja społeczności, nie norma: GitOps = zbiór zasad prowadzenia systemu, w którym stan pożądany spełnia cztery warunki.
- Zasada 1, Declarative: „A system managed by GitOps must have its desired state expressed declaratively.”
- Zasada 2, Versioned and Immutable: „Desired state is stored in a way that enforces immutability, versioning and retains a complete version history.”
- Zasada 3, Pulled Automatically: „Software agents automatically pull the desired state declarations from the source.” = model pull: pobieranie stanu przez agenta w systemie.
- Zasada 4, Continuously Reconciled: „Software agents continuously observe actual system state and attempt to apply the desired state.” = ciągłe uzgadnianie.
- Git w zasadach: niewymagany, tylko typowy przykład magazynu stanu (słownik, hasło „State Store”).
- Push z CI = wprowadzanie zmiany przez sam potok CI, z dostępem do systemu [wniosek]; OpenGitOps wymaga pull (zasada 3); recenzowane źródło o push i pull (Beetz, Harrer 2022) nie jest przeczytane (luka 5).
- Słownik, „Desired State”: „This configuration data generally does not include persistent application data, eg. database contents” = dane aplikacji poza stanem pożądanym → ich ochrona to kopie, nie git [wniosek]; most do akapitu 4.

**Rozkład na zdania:**
1. GitOps według OpenGitOps: zbiór zasad, specyfikacja społeczności.
2. Stan pożądany deklaratywny i wersjonowany (zasady 1–2), git jako typowy magazyn.
3. Model pull (zasada 3).
4. Ciągłe uzgadnianie (zasada 4) i różnica wobec wdrażania przez CI.
5. Gdzie wraca: dryf w weryfikacji; opcjonalnie dane aplikacji poza stanem pożądanym jako most do 3-2-1.

**Nie pisz:** opisu Argo CD, bo to `technologie.md`, część 3, akapit 6; gdzie projekt odstępuje od zasad (Cilium i Argo CD instalowane przez Terraform z CI w modelu push), bo to opis systemu w `projekt.md`; Beetza i Harrera bez lektury.

**Cytuj:** `opengitops-v1` (zasady 1–4 i słownik; przeczytane w pełni, tag v1.0.0).

**Dowody:** [literatura.md](literatura.md), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md)

### Akapit 4: reguła 3-2-1 (4–5 zdań, ~80 słów)

**Po co:** reguła, która nazywa brak z części 1 (brak kopii 3-2-1) i wobec której `weryfikacja.md` (część 5) ocenia kopie.

**Treść do przekazania:**
- Krogh, dpbestflow (kopia w Internet Archive z 20.11.2009): „We recommend keeping 3 copies of any important file (a primary and two backups)”; „We recommend having the files on 2 different media types (such as hard drive and optical media), to protect against different types of hazards.”; „1 copy should be stored offsite (or at least offline).”
- Ruggiero, Heckathorn 2012 (poradnik US-CERT, s. 1 i 5): „Keep 3 copies of any important file: 1 primary and 2 backups.”, „Keep the files on 2 different media types to protect against different types of hazards.”, „Store 1 copy offsite (e.g., outside your home or business facility).”; poradnik wprost obejmuje użytkowników domowych.
- = 3 kopie (oryginał i dwie zapasowe), 2 różne nośniki, 1 kopia poza miejscem.
- Brzmienia różnią się w punkcie „2”: dwa typy nośników (Krogh, US-CERT), dwa urządzenia (NCSC), „hard drive and the cloud” (CISA). Krogh dopuszcza kopię poza miejscem „albo przynajmniej offline”; NCSC 2019: reguła nie wymaga kopii offline.
- Źródło normowe: brak, NIST i ENISA nic nie dały (luka 1).
- Łącznik: przed repo kopii 3-2-1 nie było [autor, 2026-12-08]; w repo brak kopii od 2024-02-26 do 2026-02-24.

**Rozkład na zdania:**
1. Reguła: trzy liczby i co znaczą.
2. Skąd: Krogh i poradnik US-CERT, z dopiskiem, że to poradniki, nie norma.
3. Czyje brzmienie sprawdzasz i czym różnią się wersje punktu „2”.
4. Łącznik z brakiem kopii z części 1 i zapowiedź oceny w rozdziale o weryfikacji.
5. (opcjonalne) Kopia poza miejscem a kopia offline.

**Nie pisz:** oceny własnych kopii, bo to `weryfikacja.md`, część 5; reguły jako normy.

**Cytuj:** `krogh-dpbestflow` (przeczytane w pełni, kopia z 2009); `ruggiero-2012` (s. 1 i 5; przeczytane w pełni); opcjonalnie `ncsc-2019` (kopia offline; wpis w sekcji BibTeX literatura.md, dodajesz po decyzji z luki 1).

**Decyzja przed pisaniem:** które brzmienie punktu „2” sprawdzasz w weryfikacji (część 5, akapit 1) i czyje ono jest (luka 1). Od tego zależy wynik inwentarza: dysk w domu i dysk u Hetznera to jeden typ nośnika, ale dwa urządzenia [wniosek].

**Dowody:** [literatura.md](literatura.md), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), [06b7e79](https://github.com/ThePhaseless/Interstellar/commit/06b7e79), [16fdd8f](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f)

### Akapit 5: podobne rozwiązania (5 zdań, ~90 słów)

**Po co:** porównanie z istniejącymi rozwiązaniami zalecają [DOD] (dodatek A szablonu LaTeX SGGW, poradnik autora szablonu, nie akt uczelni: przegląd krytyczny, odniesiony do podobnych rozwiązań) i [U2] (Kraśniewski, „Jak pisać pracę dyplomową?”, PW 2020). Pokazujesz dwa otwarte repozytoria homelabów według tych samych kryteriów.

**Treść do przekazania:**
- Kryteria: IaC (narzędzie), GitOps (narzędzie), system węzłów, sekrety, kopia poza domem, dostęp z internetu.
- bhamm-lab (licencja BSD-3-Clause), najbliższy stos: Proxmox + Talos, OpenTofu + Ansible, Argo CD, sekrety w SOPS + Vault, kopia do Cloudflare R2, dostęp przez Authelię (OIDC, MFA) i WireGuard. README: „the primary goal is to guarantee that any component can be rebuilt from code.”; „Offsite replication to Cloudflare R2”; „Regular disaster recovery testing with test/prod cluster”.
- onedr0p/home-ops: Talos na sprzęcie (3 × NUC), Flux, External Secrets + 1Password, kopia do Cloudflare R2, dostęp przez Cloudflare Tunnel. README: „I try to follow Infrastructure as Code (IaC) and GitOps practices.”; „Most of my infrastructure and workloads are self-hosted, but I rely on the cloud for some key parts of my setup.” = też część usług w chmurze.
- Praca dyplomowa: Nazarewski 2018 (PW, praca inżynierska), klaster Kubernetes na maszynach bezdyskowych z Kubespray i Ansible; streszczenie: „Celem pracy jest implementacja klastra Kubernetes w sieci komputerowej bazującej na maszynach bezdyskowych.”
- Recenzowany artykuł o homelabie z IaC lub GitOps: brak w wynikach wyszukiwania z 2026-12-08.
- Stan: główne fakty z README sprawdzone 2026-12-11; sekrety, dostęp i sprzęt z tabeli z 2026-12-08.

**Rozkład na zdania:**
1. Po co porównanie i według jakich kryteriów (wyliczenie).
2. bhamm-lab według kryteriów.
3. onedr0p/home-ops według kryteriów, jako kontrast (Flux, tunel, część usług w chmurze).
4. Praca Nazarewskiego jako przykład z literatury dyplomowej albo brak recenzowanych prac o homelabie.
5. Ograniczenie porównania: tylko z README; prywatności i kosztu z README nie da się ocenić [wniosek].

**Nie pisz:** gwiazdek i dat ostatnich commitów; więcej, niż mówi README; innych repozytoriów z tabeli w `zrodla/03` (khuedoan/homelab i reszta), dopóki nie mają kluczy w bibliografii.

**Cytuj:** `bhamm-lab`, `onedr0p-home-ops` (README; przeczytane w pełni); opcjonalnie `pw-nazarewski-2018` (streszczenie; tylko streszczenie, praca starsza niż 5 lat).

**Dowody:** [literatura.md](literatura.md), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), [bhamm-lab](https://github.com/blake-hamm/bhamm-lab), [onedr0p/home-ops](https://github.com/onedr0p/home-ops)

### Akapit 6: co wyróżnia ten projekt (3–4 zdania, ~60 słów)

**Po co:** krytyczna część porównania: czym ten projekt różni się od dwóch repozytoriów i w czym jest słabszy. Bez tego akapit 5 jest tylko opisem cudzych repozytoriów.

**Treść do przekazania:**
- Wejście z internetu: usługi na domowym publicznym IP, porty 80/443 przekierowane na Traefika, każdy host za Authentikiem (forward-auth albo własne OIDC aplikacji), poza jawnymi wyjątkami: anonimowy odczyt `/public` w copyparty, porty serwerów gier omijają Traefika. onedr0p wystawia usługi przez Cloudflare Tunnel; bhamm-lab ma Authelię i WireGuard.
- Sekrety: Bitwarden Secrets Manager + External Secrets Operator; bhamm-lab: SOPS + Vault; onedr0p: External Secrets + 1Password (podobny mechanizm, inny magazyn).
- Repatriacja i koszt jako cel: w żadnym z dwóch README tego nie ma [wniosek; sprawdź oba README przed pisaniem].
- Co inni robią lepiej: bhamm-lab deklaruje regularne testy odtworzenia na klastrze testowym; tu testu odbudowy nie ma (decyzja 3), jest tylko jednorazowe odtworzenie próbki danych z kopii (decyzja 10), więc to twoja słabość wobec niego.

**Rozkład na zdania:**
1. Różnica: wejście na domowym IP przez Traefika i Authentika zamiast tunelu (wobec onedr0p).
2. Różnica: cel pracy (repatriacja i koszt), którego repozytoria nie stawiają [wniosek, po sprawdzeniu].
3. W czym bhamm-lab jest lepszy: regularne testy odtworzenia całego systemu, wobec jednej próbki danych tutaj.
4. (opcjonalne) Sekrety: Bitwarden z ESO wobec SOPS z Vaultem i 1Password.

**Nie pisz:** opisu architektury (to `projekt.md`); „lepsze” bez kryterium; „zamiast tunelu” wobec bhamm-lab, bo tam nie ma tunelu, tylko Authelia i WireGuard.

**Cytuj:** `bhamm-lab` (README: „Regular disaster recovery testing”); `onedr0p-home-ops` (README).

**Dowody:** [CLAUDE.md](../../../CLAUDE.md), [authentik.tf](../../../Terraform/apps/authentik.tf) (`skip_path_regex` dla `/public`), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), [literatura.md](literatura.md), [README.md](README.md)

## Pytania do autora

Stan 2026-12-11: żadne pytanie nie ma jeszcze odpowiedzi.

1. Rozstrzygnięte 2026-12-12: Google One, Netflix, Amazon Prime, serwer gry na Aternosie (darmowy). Otwarte tylko: kiedy z nich zrezygnowałeś, opcjonalnie.
2. Rozstrzygnięte 2026-12-12: motyw IaC to głównie zapominanie ręcznych zmian; problem we wstępie kończysz na dryfie.
3. Rozstrzygnięte 2026-12-12: w tym czasie nie było żadnej kopii, także poza repo.
4. Czy GSI pomagało w planie lub analizie i jakie zasady i oznaczenia ustaliłeś z promotorem? Otwarte; to samo w plan/README.md §1 pkt 4.
5. Do promotora: czy stos mediów (*arr, qBittorrent) i usługi poboczne (Pelican, Home Assistant) wchodzą w zakres i czy krótki przegląd literatury we wstępie wystarczy ([Z100] §7)? Otwarte; plan zakłada przegląd we wstępie (ustalenie planu z 2026-12-11), czeka na promotora.
6. Rozstrzygnięte 2026-12-12: około 3 razy, przepadała kolekcja i wszystkie konfiguracje.

## Rysunki i tabele

- Opcjonalnie tabela porównania do części 3, akapit 5. Kolumny: kryterium, ten projekt, bhamm-lab, onedr0p/home-ops. Wiersze z wartościami:
  - IaC: Terraform + Ansible (host) | OpenTofu + Ansible | szablony konfiguracji Talosa;
  - GitOps: Argo CD | Argo CD | Flux;
  - system węzłów: Talos w trzech VM na Proxmoxie | Proxmox + Talos | Talos na sprzęcie (3 × NUC);
  - sekrety: Bitwarden Secrets Manager + ESO | SOPS + Vault | External Secrets + 1Password;
  - kopia poza domem: Borg → Hetzner Storage Box | Cloudflare R2 | Cloudflare R2;
  - dostęp z internetu: domowe IP, Traefik + Authentik | Authelia, WireGuard | Cloudflare Tunnel.
- Pod tabelą: źródło (README obu repozytoriów) z datą dostępu; przed oddaniem sprawdź komórki jeszcze raz.
