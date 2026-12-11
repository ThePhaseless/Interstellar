# Przewodnik: chapters/wstep.md

Rola: tło i problem, cel i zakres, krótki przegląd pojęć i podobnych rozwiązań, opis użycia GSI; w minimum ten plik mieści też cel i zakres oraz przegląd literatury ([README.md](README.md), §0). Materiał: [01-wstep.md](01-wstep.md), [02-cel-i-zakres.md](02-cel-i-zakres.md), [03-przeglad-literatury.md](03-przeglad-literatury.md) (tematy 2, 4–7, 11); reszta to dodatki.
Budżet: około 1300 słów (350 + 350 + 600), 70–75 zdań. Część 2 piszesz pierwszą jako wersję roboczą, resztę w tygodniu 6.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

## Część 1: tło, problem, układ, GSI (~350 słów)

### Akapit 1: tło, abonamenty, prywatność jako motyw (5 zdań, ~90 słów)
- Powiedz: usługi domowe w chmurze → abonamenty, dane u dostawcy; self-hosting: definicja; prywatność i autonomia jako motyw, ze sporem w literaturze; repatriacja w firmach, często częściowa; most do twojego przypadku.
- Fakty: VOD → Jellyfin i filtr DNS → AdGuard Home od 2024-01-15 ([`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5)); zdjęcia → Immich od 2026-02-01 ([`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719)); repo nie dowodzi rezygnacji z abonamentu.
- Literatura: `grober-2023` (s. 2492, §2; s. 2496, §5.1) — definicja self-hostingu, prywatność i autonomia; `grober-2024` (s. 6057, streszczenie) — self-hosterzy nie bardziej wrażliwi na prywatność (luka 4); `roslan-2026` (s. 410) — repatriacja w firmach.
- Nie pisz: liczb rynkowych jako argumentu za domem; prywatności jako motywu bez drugiej pracy Gröbera.
- Decyzja: konkretne abonamenty czy ogólne hasła (pytanie 1).

### Akapit 2: skąd problem u ciebie (6 zdań, ~110 słów)
- Powiedz: pliki i media z każdego miejsca; przed repo serwer stawiany ręcznie, potem Portainer; błąd konfiguracji → utrata danych → od zera, wiele razy; brak 3-2-1 [autor, 2026-12-08]; od 2024 konfiguracja w gicie, długo bez kopii i z dryfem.
- Fakty: etapy sprzed repo ([os-czasu.md](../knowledge-base/os-czasu.md), „Okresy”, wiersz „Przed repo”) [autor, 2026-12-08]; Portainer od pierwszego commita ([`386f12a`](https://github.com/ThePhaseless/Interstellar/commit/386f12a)) do 2025-02-12 ([`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd)); brak kopii w repo 2024-02-26 → 2026-02-24 ([`06b7e79`](https://github.com/ThePhaseless/Interstellar/commit/06b7e79), [`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f)); serwer sam commituje „Synced latest changes” od 2025-04-23 ([`a0ed77e`](https://github.com/ThePhaseless/Interstellar/commit/a0ed77e)), dryf [wniosek].
- Literatura: [do uzupełnienia] (luka 6: „snowflake server”, kandydat `fowler-snowflake` w [03-przeglad-literatury.md](03-przeglad-literatury.md)).
- Nie pisz: okresów E1–E5 i CGNAT (to [implementacja.md](implementacja.md), część 7); „brak kopii” jako pewnika poza repo (pytanie 3).
- Decyzja: koniec akapitu na utracie danych czy na dryfie (pytanie 2).

### Akapit 3: układ pracy (5 zdań, ~80 słów)
- Powiedz: jedna fraza na rozdział, w kolejności `\include` z [`../main.tex`](../main.tex): wstęp, technologie, projekt, implementacja, odtwarzanie, koszty, podsumowanie.
- Nie pisz: nazw plików; treści rozdziałów, tylko ich rolę.

### Akapit 4: użycie GSI (4 zdania, ~70 słów)
- Powiedz: GSI w planie i analizie (plan, baza wiedzy, przewodniki); tekst własny; fakty sprawdzone w repo; wykaz na końcu pracy.
- Fakty: [PO9] §5 opis we wstępie, §6 osobny wykaz ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md)); dane do wykazu: [streszczenie.md](streszczenie.md), część 5.
- Nie pisz: modeli i wersji (idą do wykazu); agentów AI w kodzie projektu (to [implementacja.md](implementacja.md), część 8).
- Decyzja: oznaczenia uzgodnione z promotorem ([Z93] §4 ust. 3, [PO9] §7) (pytanie 4).

## Część 2: cel, sprawdzenie, granice (~350 słów)

Wyznacza, co mierzysz w `odtwarzanie.md` i `koszty.md` i co oceniasz w `podsumowanie.md`.

### Akapit 1: problem (2 zdania, ~40 słów)
- Powiedz: jedno pytanie, na które odpowiedzą pomiary; oba człony tytułu: IaC i częściowa repatriacja.
- Fakty: tytuł w `\title` w [`../main.tex`](../main.tex); praca inżynierska wymaga problemu badawczego ([Z100] §1 ust. 2 pkt 2), hipoteza tylko w magisterskiej ([Z100] §1 ust. 3 pkt 2).
- Nie pisz: problemu i celu jednym zdaniem.

### Akapit 2: cel główny i szczegółowe (7 zdań, ~120 słów; cel 1 zdanie wyróżnione, 3–5 punktów)
- Powiedz: cel jako zadanie z potrzeby; cechy w kolejności autora: prywatność → odtwarzalność od zera → dostępność i trwałość danych → bezpieczeństwo dostępu; koszt ≤ 2 × subskrypcje o podobnym efekcie; cel szczegółowy tylko z wynikiem w `odtwarzanie.md` albo `koszty.md`.
- Fakty: cechy i kryterium w słowach autora ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora (2026-12-08)”); test odbudowy, prywatność z miarą, kryterium kosztu: decyzje 2026-12-11 ([README.md](README.md), §0).
- Nie pisz: celu przepisanego z notatki roboczej; cechy bez pomiaru (trwałość, bezpieczeństwo dostępu) jako spełnionej.

### Akapit 3: jak sprawdzisz (4 zdania, ~70 słów)
- Powiedz: inwentarz przepływu danych, dryf, test odbudowy (RTO, kroki ręczne), dostępność z metryk za okres z datami, awarie z historii, koszt wobec koszyka; mapa wymaganie → test w `technologie.md`.
- Fakty: Mimir trzyma 90 dni ([`mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml)); metryki Traefika nie widzą łącza, routera ani DNS ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8).
- Literatura: `sre-book` (rozdz. 4) — SLI i SLO jako pojęcia (próg ustalasz w `technologie.md`).
- Nie pisz: wyników; progów (to [technologie.md](technologie.md), część 1, akapit 3).

### Akapit 4: zakres i wyłączenia (7 zdań, ~120 słów)
- Powiedz: stan `main` z commitem i datą (commit testu odbudowy, [README.md](README.md), §5); od hosta po aplikacje; dom / chmura jako hasło; poza zakresem z powodem: HA sprzętowa, router, katastrofa domu, media bez kopii poza domem, VM Home Assistanta; jedno zdanie o stosie mediów.
- Fakty: jeden host, etcd i Longhorn na jednym lustrze NVMe `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)); router poza repo ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas); bez kopii poza domem: media (Storage Box 1 TB wobec ok. 10,77 TiB), VM HA, `/etc/pve` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5).
- Nie pisz: listy komponentów (to [projekt.md](projekt.md)); wyłączenia z [wniosek] jako twojej decyzji.
- Decyzja: stos mediów i usługi w zakresie (pytanie 5); ta odpowiedź ustala też F1 w `technologie.md`.

## Część 3: przegląd pojęć i podobnych rozwiązań (~600 słów)

Każde pojęcie: definicja ze źródła, jedno zdanie, gdzie wraca w pracy. Bez opisu własnego systemu. Bibliografia całej pracy: 15 pozycji z tabeli „Minimum” plus jeden klucz dokumentacji na akapit technologii ([literatura.md](literatura.md), luka 9).

### Akapit 1: repatriacja, pełna i częściowa (5 zdań, ~90 słów)
- Powiedz: definicja; częściowa a pełna; motywy firm: koszt, kontrola, prywatność, uzależnienie od dostawcy; zastrzeżenie: dane dotyczą firm.
- Literatura: `roslan-2026` (s. 410: definicja, przykład częściowej, motywy; s. 418: „selective repatriation”); recenzowanej definicji częściowej brak: [do uzupełnienia] (luka 3).
- Nie pisz: liczb z raportów bez lektury; że dom to mała firma.

### Akapit 2: Infrastructure as Code (5 zdań, ~95 słów)
- Powiedz: infrastruktura kodem w repo; deklaratywność; idempotencja; dryf; odpowiedź na serwer stawiany ręcznie; wraca w pomiarze dryfu.
- Literatura: `morris-iac-3` (s. 2–3), `rahman-2019` (streszczenie) — definicja IaC; `zajaczkowska-2025` (s. 37) — dryf konfiguracji.
- Nie pisz: opisu Terraformu (to [technologie.md](technologie.md)).

### Akapit 3: GitOps (5 zdań, ~95 słów)
- Powiedz: git jako źródło stanu pożądanego; model pull, ciągłe uzgadnianie; różnica wobec push z CI.
- Literatura: `opengitops-v1` (zasady 1, 3, 4) — zasady GitOps.
- Nie pisz: opisu Argo CD.

### Akapit 4: RTO i RPO (5 zdań, ~90 słów)
- Powiedz: RTO jako czas przywrócenia, RPO jako utrata danych w czasie; ciągłość działania; RTO mierzysz testem odbudowy.
- Literatura: `nist-sp800-34` (§3.2.1, s. 17) — definicje RTO i RPO.
- Nie pisz: wartości dla własnego systemu; RPO jako miary (poza minimum, tylko para pojęć).

### Akapit 5: reguła 3-2-1 (4–5 zdań, ~80 słów)
- Powiedz: 3 kopie, 2 nośniki, 1 poza miejscem; czyje brzmienie sprawdzasz; łącznik z brakiem kopii z części 1.
- Literatura: `krogh-dpbestflow`, `ruggiero-2012` (s. 1 i 5) — reguła 3-2-1; brzmienia różnią się w punkcie „2” (luka 1).
- Nie pisz: oceny własnych kopii (to [projekt.md](projekt.md), część 4).

### Akapit 6: podobne rozwiązania (5 zdań, ~90 słów)
- Powiedz: 2 repozytoria; kryteria: IaC, GitOps, system węzłów, sekrety, kopia poza domem, dostęp z internetu.
- Fakty (tylko z README, sprawdzone 2026-12-11): bhamm-lab: Proxmox, Talos, OpenTofu, Argo CD, kopia do R2, „Regular disaster recovery testing”; onedr0p/home-ops: Talos, Flux, External Secrets + 1Password, kopia do R2, część usług w chmurze.
- Literatura: `bhamm-lab`, `onedr0p-home-ops` (README) — opis repozytoriów; opcjonalnie `pw-nazarewski-2018` (streszczenie) — praca dyplomowa o klastrze z IaC.
- Nie pisz: gwiazdek; więcej, niż mówi README.

### Akapit 7: co wyróżnia ten projekt (3–4 zdania, ~60 słów)
- Powiedz: wejście na domowym IP przez Traefika i Authentika zamiast tunelu; Bitwarden + ESO; repatriacja i koszt jako cel; co inni robią lepiej (regularne testy odtworzenia w bhamm-lab).
- Fakty: wejście 80/443 ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas); „repatriacji i kosztu nie ma w żadnym repo” to [wniosek] ([03-przeglad-literatury.md](03-przeglad-literatury.md), temat 11), sprawdź w README obu repozytoriów.
- Nie pisz: opisu architektury; „lepsze” bez kryterium.

## Pytania do autora

1. Które płatne usługi chmurowe miałeś i kiedy z nich zrezygnowałeś? ([pytania-do-autora.md](../knowledge-base/pytania-do-autora.md))
2. Które bolączki przesądziły o IaC i czy problem we wstępie kończysz na utracie danych, czy na dryfie?
3. Czy między 2024-02-26 a 2026-02-24 miałeś kopię danych poza repo?
4. Czy GSI pomagało w planie lub analizie i jakie oznaczenia ustaliłeś z promotorem?
5. Do promotora: czy stos mediów (*arr, qBittorrent) i usługi poboczne (Pelican, Home Assistant, c-oop) wchodzą w zakres, i czy krótki przegląd literatury we wstępie wystarczy ([Z100] §7)?

## Rysunki i tabele

- Opcjonalnie tabela dwóch repozytoriów według kryteriów z części 3, akapit 6.
