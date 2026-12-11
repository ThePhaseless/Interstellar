# Przewodnik: chapters/wstep.md

Rola: wejście do pracy: skąd temat i problem, cel i zakres, krótki przegląd pojęć i podobnych rozwiązań, opis użycia GSI. W minimum ten plik mieści też cel i zakres oraz przegląd literatury, bez nowych plików w `chapters/` ([minimum.md](minimum.md)).
Budżet: około 1450 słów (350 + 350 + 750), 80–90 zdań.
Zastępuje w wersji minimum: [01-wstep.md](01-wstep.md), [02-cel-i-zakres.md](02-cel-i-zakres.md), [03-przeglad-literatury.md](03-przeglad-literatury.md) (tylko lista pojęć i temat 11); reszta tych ściąg to dodatki.

Oznaczenia: [autor, 2026-12-08] to relacja autora zapisana w bazie wiedzy, bez dowodu w repo; [wniosek] to rozumowanie bazy wiedzy, nie fakt; [nieznane] znaczy, że ani repo, ani relacja tego nie podają. Wstęp piszesz na końcu, poza częścią 2, którą piszesz na początku jako wersję roboczą ([README.md](README.md), sekcja 0, tydzień 1).

## Część 1: wstęp właściwy, tło i problem, układ, GSI (~350 słów)

### Akapit 1: tło ogólne, chmura i abonamenty

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: usługi i dane gospodarstwa domowego w chmurze → abonamenty; zjawisko odwrotne w firmach: repatriacja, często częściowa; zastrzeżenie: dane rynkowe dotyczą firm, nie domów; most do przypadku autora
- Fakty: zamienniki domowe w repo, tylko jako hasła tła: VOD → Jellyfin od 2024-01-15 ([`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5)); zdjęcia w chmurze → Immich od 2026-02-01 ([`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719)); filtr DNS → AdGuard Home od 2024-01-15 ([`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5)) ([technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), §4.1); repo pokazuje, że zamiennik działa, nie że abonament był ani że z niego zrezygnowano (tamże, §4)
- Literatura: [do uzupełnienia] — repatriacja jako zjawisko w firmach (jedno źródło, z zastrzeżeniem, że to firmy)
- Nie pisz: liczb rynkowych jako argumentu za domem; „coraz więcej osób stawia homelab” (brak źródła); definicji, bo te są w części 3; listy usług z tabeli „dom / chmura” (to [`../chapters/projekt.md`](../chapters/projekt.md))
- Decyzja: czy wymieniasz konkretne abonamenty, które miałeś; bez odpowiedzi zostają hasła „usługi chmurowe tego typu” (pytanie 1 niżej)

### Akapit 2: skąd problem w twoim przypadku

- Długość: 6 zdań, ~110 słów
- Co powiedzieć (relacja, oznacz jako własne doświadczenie, nie dowód): pliki z każdego miejsca → rosnąca pojemność → media; serwer stawiany ręcznie, potem przez UI Portainera, niedeklaratywnie; błąd konfiguracji → utrata danych → stawianie od zera, wiele razy; brak kopii 3-2-1 [autor, 2026-12-08] ([historia/01](../knowledge-base/historia/01-start-docker-compose.md), „Relacja autora”); potem z repo: konfiguracja w gicie od 2024-01-01, ale długo bez kopii zapasowej
- Fakty:
  - pierwszy commit 2024-01-01 ([`386f12a`](https://github.com/ThePhaseless/Interstellar/commit/386f12a))
  - Portainer w repo od pierwszego commita (`host/run_portainer.sh`, [`386f12a`](https://github.com/ThePhaseless/Interstellar/commit/386f12a)), znika 2025-02-12 ([`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd)) ([01-wstep.md](01-wstep.md), temat 2 pkt 5)
  - brak kopii w repo 2024-02-26 → 2026-02-24: Duplicati i Immich usunięte ([`06b7e79`](https://github.com/ThePhaseless/Interstellar/commit/06b7e79)), pierwsza kopia Borg → Hetzner Storage Box ([`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f)) ([os-czasu.md](../knowledge-base/os-czasu.md), kamienie milowe 2024-02-26 i 2026-02-24)
  - dryf konfiguracji w erze compose: serwer sam commituje „Synced latest changes” od 2025-04-23 ([`a0ed77e`](https://github.com/ThePhaseless/Interstellar/commit/a0ed77e)) [wniosek z [historia/02](../knowledge-base/historia/02-rozwoj-compose.md), §5]
- Literatura: [do uzupełnienia] — ręcznie konfigurowany serwer, którego nie da się odtworzyć (pojęcie „snowflake server”), jako znany problem
- Nie pisz: historii E1–E5 ani technologii kolejnych okresów (to [`../chapters/implementacja.md`](../chapters/implementacja.md)); utraty danych po odtworzeniu app-of-apps w 2026, bo zdarzyła się już przy IaC (to [`../chapters/odtwarzanie.md`](../chapters/odtwarzanie.md)); listy słabych punktów z bazy wiedzy jako twojego motywu; „brak kopii” jako pewnika poza repo (czy była kopia poza repo: [nieznane], pytanie 3)
- Decyzja: które bolączki naprawdę odczuwałeś i co przesądziło o przejściu na IaC (pytanie 2); od tego zależy, czy akapit kończy się na utracie danych, czy też na dryfie

### Akapit 3: układ pracy

- Długość: 6 zdań, ~100 słów
- Co powiedzieć: jedna fraza na rozdział, w kolejności z `main.tex`: wymagania i wybór technologii → architektura → implementacja w repo → weryfikacja na danych istniejących → koszty (jeśli zostają) → wnioski; cel, zakres i przegląd pojęć w tym rozdziale
- Fakty: kolejność rozdziałów: `\include` wstep, technologie, projekt, implementacja, odtwarzanie, koszty, podsumowanie ([`../main.tex`](../main.tex), wiersze 77–83)
- Nie pisz: nazw plików (nie trafiają do PDF-a); treści rozdziałów, tylko ich rolę; układu dłuższego niż ten akapit
- Decyzja: czy `koszty.md` zostaje (zależy od kryterium kosztu w celu, część 2, akapit 2); jeśli wypada, wypada też z tego akapitu

### Akapit 4: użycie GSI

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: obowiązek: GSI pomagało w planie pracy lub analizie → opis we wstępie; co konkretnie: plan rozdziałów, baza wiedzy o repo, przewodniki (forma: pytania, struktura, fakty z odnośnikami); tekst pisany samodzielnie; fakty sprawdzone w repo i cytowane jako repo; pełny wykaz narzędzi na końcu pracy
- Fakty:
  - [PO9] §5: opis we wstępie, jeśli GSI pomagało w planie, wnioskowaniu albo analizie; [PO9] §6: osobny wykaz „Narzędzia generatywnej sztucznej inteligencji” ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), sekcja o [PO9])
  - baza wiedzy i plan powstały z pomocą agentów Claude ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §7, ostatni punkt)
  - macierz form pomocy i ich oznaczeń ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), sekcja 4: wiersze „Konspekt”, „Fakty z bazy wiedzy”, „Mentoring”)
  - nazwa narzędzia, model i daty do wykazu: z lokalnych transkrypcji Claude Code (tamże, akapit pod macierzą); wykaz to [10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 4
- Nie pisz: identyfikatorów modeli ani wersji w tym akapicie (idą do wykazu); agentów AI w samym projekcie (commity, `AGENTS.md`) — to [`../chapters/implementacja.md`](../chapters/implementacja.md)
- Decyzja: forma i zakres oznaczeń uzgodnione z promotorem ([Z93] §4 ust. 3, [PO9] §7); bez tego akapit zostaje szkicem (pytanie 4)

## Część 2: cel, sposób sprawdzenia, granice (~350 słów)

Piszesz pierwszą, w tygodniu 1 ([README.md](README.md), sekcja 0). Wyznacza, co mierzysz w [`../chapters/odtwarzanie.md`](../chapters/odtwarzanie.md) i co oceniasz w [`../chapters/podsumowanie.md`](../chapters/podsumowanie.md).

### Akapit 1: problem

- Długość: 2 zdania, ~40 słów
- Co powiedzieć: jedno pytanie, na które odpowiedzą pomiary; oba człony tytułu: IaC i częściowa repatriacja; wynika z akapitu 2 części 1
- Fakty: tytuł zatwierdzony, z obu członami ([`../main.tex`](../main.tex), wiersz 12, `\title`); praca inżynierska ma mieć zdefiniowany problem badawczy ([Z100] §1 ust. 2 pkt 2); hipoteza obowiązkowa tylko w pracy magisterskiej ([Z100] §1 ust. 3 pkt 2) ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Wymagania”)
- Nie pisz: problemu i celu tym samym zdaniem; argumentu z danych firmowych bez zastrzeżenia

### Akapit 2: cel główny i cele szczegółowe

- Długość: 7 zdań, ~120 słów (cel główny 1 zdanie, wyróżniony; 3–5 punktów listy)
- Co powiedzieć: cel jako zadanie z potrzeby, nie opis zrobionej pracy; materiał: twój cel w notatce roboczej i kolejność cech w [02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora (2026-12-08)”: prywatność → odtwarzalność → dostępność i trwałość danych → bezpieczeństwo dostępu z architektury; kryterium kosztu ≤ 2 × subskrypcje; cele szczegółowe = tylko to, co dostanie wynik w `odtwarzanie.md` (stan zgodny z gitem, dostępność, ewentualnie moc i koszt)
- Fakty: każda cecha z celu wraca we wnioskach ([minimum.md](minimum.md), `podsumowanie.md` pkt 1)
- Nie pisz: celu przepisanego z notatki roboczej (to słowa robocze, nie tekst); celu w innym brzmieniu niż zapowiedź w części 1; cechy bez pomiaru opisanej później jak spełniona
- Decyzja:
  - odtwarzalność „od zera” w celu → test odbudowy staje się obowiązkowy, a minimum go nie ma; minimum mierzy tylko na danych istniejących: dryf, dostępność z Mimira, awarie z historii ([README.md](README.md), sekcja 0); wybór: test odbudowy albo cel bez obietnicy odbudowy od zera (np. stan opisany w gicie i zgodny z nim) — pytanie 5
  - prywatność to twoja cecha nr 1, a minimum nie ma dla niej pomiaru; wybór: motyw w części 1 i element architektury bez wyniku, albo cel szczegółowy z miarą spoza minimum — pytanie 6
  - kryterium kosztu w celu → `koszty.md` obowiązkowy, a koszyk subskrypcji [nieznane]; bez kryterium `koszty.md` może wypaść — pytanie 7

### Akapit 3: jak sprawdzisz osiągnięcie celu

- Długość: 4 zdania, ~70 słów
- Co powiedzieć: tylko miary, które zmierzysz: dryf (plan Terraformu bez zmian, Argo CD zsynchronizowane), dostępność z metryk w Mimirze za okres z datami, awarie z historii jako dowód wykrycia i naprawy, ewentualnie średni pobór mocy; próg ustalony przed pomiarem; szczegóły metody i tabela wymaganie → weryfikacja w [`../chapters/technologie.md`](../chapters/technologie.md)
- Fakty:
  - Mimir trzyma metryki 90 dni (`compactor_blocks_retention_period: 90d`, [`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), wiersz 46) → eksport przed upływem 90 dni
  - pomiar mocy już jest: 2026-11-07 → 2026-12-08, 84,85 kWh, 113,9 W ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.1)
  - ograniczenie dostępności z Mimira: działa w mierzonym klastrze; metryki Traefika nie widzą awarii łącza, routera ani DNS ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8)
- Literatura: [do uzupełnienia] — pojęcie wskaźnika i celu poziomu usługi (SLI/SLO), jeśli podajesz próg dostępności
- Nie pisz: wyników (to `odtwarzanie.md`); progów bez uzasadnienia; RTO jako miary, jeśli nie ma testu odbudowy

### Akapit 4: zakres i wyłączenia, w tym stos mediów

- Długość: 7 zdań, ~120 słów
- Co powiedzieć: w zakresie: stan obecny repo na `main` z konkretnym commitem i datą; platforma od hosta po aplikacje; podział dom / chmura jako hasło (szczegóły w `projekt.md`); poza zakresem z powodem: wysoka dostępność sprzętowa (jeden host), router (konfiguracja poza repo), katastrofa całego domu, biblioteka mediów bez kopii poza domem, VM Home Assistanta poza IaC; jedno zdanie o stosie mediów
- Fakty:
  - jeden host fizyczny; węzły Talosa, etcd i repliki Longhorna na tym samym lustrze NVMe `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1); [odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.1)
  - router: konsumencki Mercusys, przekierowania portów, pula DHCP i cotygodniowy restart ustawione tylko w routerze ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas o routerze i puli DHCP)
  - bez kopii poza domem: biblioteka mediów (odtworzenie = ponowne pobranie; Storage Box 1 TB, pula ok. 10,77 TiB), VM Home Assistanta, `/etc/pve` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5)
- Nie pisz: listy komponentów (to `projekt.md`); wyłączenia z powodem z [wniosek] jako twojej decyzji; stanowiska prawnego o mediach
- Decyzja: jak przedstawić Sonarr, Radarr, Prowlarr i qBittorrent: opis techniczny, automatyzacja legalnych źródeł czy pominięcie ([pytania-do-autora.md](../knowledge-base/pytania-do-autora.md), sekcja „Najpierw”); zapytaj promotora przy wysłaniu celu (pytanie 8)

## Część 3: krótki przegląd pojęć i podobnych rozwiązań (~750 słów)

Każde pojęcie: definicja ze źródła, jedno zdanie, gdzie wraca w pracy. Bez opisu własnego systemu (to `projekt.md`) i bez „gdzie projekt spełnia zasadę X” (to `odtwarzanie.md`). Źródła dobierasz później; około 10–15 pozycji na całą pracę ([minimum.md](minimum.md)).

### Akapit 1: repatriacja z chmury, pełna i częściowa

- Długość: 6 zdań, ~105 słów
- Co powiedzieć: definicja: przeniesienie obciążeń z chmury publicznej do własnej lub hybrydowej; częściowa (selektywna) a pełna; motywy w firmach: koszt, kontrola, prywatność i suwerenność danych, uzależnienie od dostawcy; zastrzeżenie: badania dotyczą firm; łącznik z drugim członem tytułu
- Literatura: [do uzupełnienia] — definicja repatriacji i pojęcie repatriacji częściowej
- Literatura: [do uzupełnienia] — motywy repatriacji (co najmniej jedno źródło)
- Nie pisz: liczb z raportów rynkowych bez lektury; że dom to mała firma
- Decyzja: czy podajesz motyw własny obok motywów z literatury (zależy od pytania 2)

### Akapit 2: Infrastructure as Code

- Długość: 6 zdań, ~105 słów
- Co powiedzieć: infrastruktura opisana kodem w repozytorium; deklaratywność; idempotencja; dryf jako rozjazd stanu rzeczywistego i opisanego; odpowiedź na serwer konfigurowany ręcznie (łącznik z częścią 1, akapit 2); wraca w pomiarze dryfu
- Literatura: [do uzupełnienia] — definicja IaC
- Literatura: [do uzupełnienia] — pojęcie dryfu konfiguracji
- Nie pisz: opisu Terraformu ani innego narzędzia (to `technologie.md`)

### Akapit 3: GitOps

- Długość: 6 zdań, ~105 słów
- Co powiedzieć: repozytorium git jako źródło stanu pożądanego; stan deklaratywny, wersjonowany; agent w klastrze pobiera zmiany (model pull) i stale uzgadnia stan; różnica wobec wypychania zmian z CI; wraca w przepływie zmiany i w pomiarze dryfu
- Literatura: [do uzupełnienia] — definicja GitOps (zasady)
- Nie pisz: opisu Argo CD (to `technologie.md` i `projekt.md`)

### Akapit 4: RTO i RPO

- Długość: 6 zdań, ~105 słów
- Co powiedzieć: RTO = czas do przywrócenia usługi; RPO = dopuszczalna utrata danych mierzona czasem; obie miary z planowania ciągłości działania; RPO wynika z harmonogramu kopii; RTO wymaga testu odtworzenia
- Literatura: [do uzupełnienia] — definicje RTO i RPO
- Nie pisz: wartości dla własnego systemu (to `odtwarzanie.md`)
- Decyzja: jeśli w celu nie ma testu odbudowy (część 2, akapit 2), RTO zostaje tylko pojęciem, a we wnioskach trafia do ograniczeń; wtedy wystarczy krótsza wersja akapitu i słowa przechodzą do akapitu 6

### Akapit 5: reguła kopii 3-2-1

- Długość: 6 zdań, ~105 słów
- Co powiedzieć: trzy kopie, dwa różne nośniki, jedna poza miejscem; cel: przetrwanie awarii nośnika i miejsca; łącznik z brakiem kopii 3-2-1 w części 1; wraca w opisie kopii w `projekt.md`
- Literatura: [do uzupełnienia] — reguła 3-2-1
- Nie pisz: oceny własnych kopii względem reguły (to `projekt.md` albo `odtwarzanie.md`)

### Akapit 6: podobne rozwiązania, czym się różnią

- Długość: 7 zdań, ~125 słów
- Co powiedzieć: 2–3 otwarte repozytoria homelabów z IaC i GitOps; kryteria porównania: narzędzie IaC, GitOps, system i wirtualizacja, sekrety, kopia poza domem, model dostępu; co zgodne, co inne
- Fakty (README sprawdzone przez `gh api` 2026-12-11; podawać tylko to, co README mówi):
  - [khuedoan/homelab](https://github.com/khuedoan/homelab), GPL-3.0: OpenTofu, Argo CD, K3s, NixOS, PXE, OpenBao, Kanidm (SSO), Tailscale albo WireGuard, Cloudflare Tunnel
  - [onedr0p/home-ops](https://github.com/onedr0p/home-ops), WTFPL: Talos, Flux, Cilium, External Secrets + 1Password, kopiur, Cloudflare R2 jako kopia poza domem, Cloudflare Tunnel
  - [blake-hamm/bhamm-lab](https://github.com/blake-hamm/bhamm-lab), BSD-3-Clause: Proxmox, Talos, OpenTofu, Ansible, Argo CD, kopie do Cloudflare R2, reguła 3-2-1, „Regular disaster recovery testing” (najbliższy stos)
- Literatura: [do uzupełnienia] — opcjonalnie jedna praca dyplomowa o własnym klastrze z IaC jako przykład w literaturze (kandydaci w [03-przeglad-literatury.md](03-przeglad-literatury.md), temat 11, pkt 3)
- Nie pisz: liczby gwiazdek (zmienia się); więcej, niż mówi README; tabeli z sześcioma repozytoriami (to dodatek)
- Decyzja: które 2–3 repozytoria; propozycja: bhamm-lab (najbliższy stos) + jedno z Flux (onedr0p) dla kontrastu GitOps

### Akapit 7: co wyróżnia ten projekt na tle podobnych

- Długość: 6 zdań, ~100 słów
- Co powiedzieć: różnice w hasłach: wejście z internetu na domowym IP przez Traefik i Authentik zamiast tunelu Cloudflare; Talos w VM na Proxmoxie; Bitwarden SM + ESO jako sekrety; kopie Borg na Hetzner; repatriacja częściowa jako cel, nie tylko hobby; ocena po danych (dryf, dostępność), nie tylko opis; co inni robią lepiej, np. regularne testy odtworzenia w bhamm-lab
- Fakty:
  - wejście: porty 80/443 na domowym IP, router przekierowuje na Traefika, dostęp przez Authentik ([`CLAUDE.md`](../../../CLAUDE.md), gotcha „Orange does not block inbound TCP 80/443”)
  - Talos, Argo CD, Bitwarden SM + ESO ([`CLAUDE.md`](../../../CLAUDE.md), tabela „Architecture”)
  - kopie Borg na Hetzner Storage Box ([`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f); [technologie/05](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), §4.2)
  - „cel repatriacji i pomiar kosztu nie występują w żadnym z repozytoriów” to [wniosek] z [03-przeglad-literatury.md](03-przeglad-literatury.md), temat 11 pkt 5; sprawdź na README wybranych repozytoriów, zanim napiszesz
- Nie pisz: opisu architektury (to `projekt.md`, tu tylko różnica w hasłach); oceny „lepsze” bez kryterium

## Pytania do autora

1. Które płatne usługi chmurowe miałeś, z których zrezygnowałeś i kiedy? Bez tego akapit 1 części 1 zostaje ogólny, a kryterium kosztu nie ma koszyka ([pytania-do-autora.md](../knowledge-base/pytania-do-autora.md), sekcja „Najpierw”).
2. Które bolączki naprawdę odczuwałeś i co przesądziło o przejściu na IaC? Ogólny motyw „własny serwer zamiast abonamentów” też jest otwarty ([01-wstep.md](01-wstep.md), „Od ciebie”, pytania 4 i 6).
3. Czy między 2024-02-26 a 2026-02 była jakakolwiek kopia poza repo? ([pytania-do-autora.md](../knowledge-base/pytania-do-autora.md), sekcja „Dane i kopie”)
4. Czy GSI pomagało ci w planie lub analizie (tak: baza wiedzy, plan, przewodniki) i jakie zasady oznaczania ustaliłeś z promotorem?
5. ~~Czy cel obiecuje odtwarzalność od zera?~~ Odpowiedź 2026-12-11: tak. Test odbudowy wchodzi do minimum ([07-weryfikacja.md](07-weryfikacja.md), temat 3); RTO jest miarą, nie tylko pojęciem.
6. ~~Prywatność: motyw czy cel szczegółowy z miarą?~~ Odpowiedź 2026-12-11: oba. Motyw w części 1 i cel szczegółowy z miarą: inwentarz przepływu danych ([07-weryfikacja.md](07-weryfikacja.md), temat 1); kryterium do ustalenia.
7. ~~Czy w celu zostaje kryterium kosztu?~~ Odpowiedź 2026-12-11: tak. `koszty.md` zostaje; potrzebny koszyk subskrypcji (pytanie 1).
8. Do promotora: jak przedstawić stos mediów (*arr i qBittorrent) w zakresie; czy przegląd literatury może zostać krótki we wstępie ([Z100] §7) zamiast osobnego rozdziału.

## Rysunki i tabele

- Opcjonalnie tabela porównania 2–3 repozytoriów (kryteria z części 3, akapit 6); wtedy akapit 6 skraca się do omówienia tabeli. Innych rysunków we wstępie w minimum nie ma; oś czasu to dodatek.
