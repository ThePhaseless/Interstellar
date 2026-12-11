# Przewodnik: chapters/wstep.md

Rola: wejście do pracy: skąd temat i problem, cel i zakres, krótki przegląd pojęć i podobnych rozwiązań, opis użycia GSI. W minimum ten plik mieści też cel i zakres oraz przegląd literatury, bez nowych plików w `chapters/` ([minimum.md](minimum.md)).
Budżet: około 1450 słów (350 + 350 + 750), 80–90 zdań.
Zastępuje w wersji minimum: [01-wstep.md](01-wstep.md), [02-cel-i-zakres.md](02-cel-i-zakres.md), [03-przeglad-literatury.md](03-przeglad-literatury.md) (tylko lista pojęć i temat 11); reszta tych ściąg to dodatki.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [autor, 2026-12-08] relacja autora bez dowodu w repo; [wniosek] rozumowanie bazy wiedzy; [nieznane] ani repo, ani relacja tego nie podają. Część 2 piszesz pierwszą jako wersję roboczą, resztę na końcu ([README.md](README.md), sekcja 0).

## Część 1: tło, problem, układ, GSI (~350 słów)

### Akapit 1: tło, chmura i abonamenty (4 zdania, ~70 słów)
- Powiedz: usługi domowe w chmurze → abonamenty; w firmach repatriacja, często częściowa; dane rynkowe dotyczą firm; most do twojego przypadku.
- Fakty (tylko hasła): VOD → Jellyfin i filtr DNS → AdGuard Home od 2024-01-15 ([`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5)); zdjęcia → Immich od 2026-02-01 ([`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719)); repo nie dowodzi rezygnacji z abonamentu.
- Literatura: `roslan-2026` (s. 410) — repatriacja w firmach (jedno źródło, z zastrzeżeniem).
- Nie pisz: liczb rynkowych jako argumentu za domem; „coraz więcej osób stawia homelab”.
- Decyzja: konkretne abonamenty czy ogólne hasła (pytanie 1).

### Akapit 2: skąd problem u ciebie (6 zdań, ~110 słów)
- Powiedz: pliki z każdego miejsca → media; serwer ręcznie, potem Portainer; błąd konfiguracji → utrata danych → od zera, wiele razy; brak 3-2-1 [autor, 2026-12-08]; potem konfiguracja w gicie, długo bez kopii.
- Fakty: pierwszy commit 2024-01-01 z Portainerem ([`386f12a`](https://github.com/ThePhaseless/Interstellar/commit/386f12a)), Portainer znika 2025-02-12 ([`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd)); brak kopii w repo 2024-02-26 → 2026-02-24 ([`06b7e79`](https://github.com/ThePhaseless/Interstellar/commit/06b7e79), [`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f)); serwer sam commituje „Synced latest changes” od 2025-04-23 ([`a0ed77e`](https://github.com/ThePhaseless/Interstellar/commit/a0ed77e)), dryf [wniosek].
- Literatura: [do uzupełnienia] — „snowflake server” jako znany problem (luka, patrz [literatura.md](literatura.md)).
- Nie pisz: historii kolejnych etapów (to `implementacja.md`); „brak kopii” jako pewnika poza repo ([nieznane], pytanie 3).
- Decyzja: czy akapit kończy się na utracie danych, czy też na dryfie (pytanie 2).

### Akapit 3: układ pracy (6 zdań, ~100 słów)
- Powiedz: jedna fraza na rozdział, w kolejności `\include` z [`../main.tex`](../main.tex): wstęp, technologie, projekt, implementacja, odtwarzanie, koszty, podsumowanie.
- Ustalone: `koszty.md` zostaje (pytanie 7).
- Nie pisz: nazw plików; treści rozdziałów, tylko ich rolę.

### Akapit 4: użycie GSI (4 zdania, ~70 słów)
- Powiedz: GSI pomagało w planie i analizie (plan, baza wiedzy, przewodniki); tekst własny; fakty sprawdzone w repo; pełny wykaz na końcu.
- Fakty: [PO9] §5 opis we wstępie, §6 osobny wykaz ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md)); nazwa, model i daty do wykazu z transkrypcji Claude Code ([10-streszczenie-i-elementy-formalne.md](10-streszczenie-i-elementy-formalne.md), temat 4).
- Nie pisz: modeli ani wersji (idą do wykazu); agentów AI w samym projekcie (to `implementacja.md`).
- Decyzja: oznaczenia uzgodnione z promotorem ([Z93] §4 ust. 3, [PO9] §7) (pytanie 4).

## Część 2: cel, sprawdzenie, granice (~350 słów)

Piszesz pierwszą. Wyznacza, co mierzysz w `odtwarzanie.md` i oceniasz w `podsumowanie.md`.

### Akapit 1: problem (2 zdania, ~40 słów)
- Powiedz: jedno pytanie, na które odpowiedzą pomiary; oba człony tytułu: IaC i częściowa repatriacja.
- Fakty: tytuł w `\title` w [`../main.tex`](../main.tex); praca inżynierska wymaga problemu badawczego ([Z100] §1 ust. 2 pkt 2), hipoteza tylko w magisterskiej ([Z100] §1 ust. 3 pkt 2).
- Nie pisz: problemu i celu jednym zdaniem.

### Akapit 2: cel główny i szczegółowe (7 zdań, ~120 słów; cel 1 zdanie wyróżnione, 3–5 punktów)
- Powiedz: cel jako zadanie z potrzeby; kolejność cech: prywatność → odtwarzalność → dostępność i trwałość danych → bezpieczeństwo dostępu; koszt ≤ 2 × subskrypcje ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora (2026-12-08)”); cel szczegółowy tylko z wynikiem w `odtwarzanie.md`.
- Ustalone: odtwarzalność od zera z testem odbudowy (pytanie 5); prywatność jako motyw i cel z miarą, kryterium do ustalenia (pytanie 6); kryterium kosztu zostaje (pytanie 7).
- Nie pisz: celu przepisanego z notatki roboczej; cechy bez pomiaru jako spełnionej.

### Akapit 3: jak sprawdzisz (4 zdania, ~70 słów)
- Powiedz: dryf (plan Terraformu bez zmian, Argo CD zsynchronizowane), dostępność z Mimira za okres z datami, test odbudowy (RTO), awarie z historii, ewentualnie moc; próg przed pomiarem; metoda w `technologie.md`.
- Fakty: Mimir trzyma 90 dni ([`mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml)), eksport wcześniej; moc 2026-11-07 → 2026-12-08: 84,85 kWh, 113,9 W ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.1); metryki Traefika nie widzą awarii łącza, routera ani DNS ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §6 pkt 8).
- Literatura: `sre-book` (rozdz. 4: SLI, SLO; rozdz. 3: próg 99,99%) — SLI/SLO, jeśli podajesz próg dostępności.
- Nie pisz: wyników; progów bez uzasadnienia.

### Akapit 4: zakres i wyłączenia (7 zdań, ~120 słów)
- Powiedz: stan `main` z commitem i datą; od hosta po aplikacje; dom / chmura jako hasło; poza zakresem z powodem: HA sprzętowa, router, katastrofa domu, media bez kopii poza domem, VM Home Assistanta; jedno zdanie o stosie mediów.
- Fakty: jeden host, Talos, etcd i Longhorn na jednym lustrze NVMe `rpool` ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)); router konfigurowany poza repo ([`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas); bez kopii poza domem: media (Storage Box 1 TB, pula ok. 10,77 TiB), VM HA, `/etc/pve` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5).
- Nie pisz: listy komponentów (to `projekt.md`); wyłączenia z [wniosek] jako twojej decyzji.
- Decyzja: jak przedstawić *arr i qBittorrent; zapytaj promotora (pytanie 8).

## Część 3: przegląd pojęć i podobnych rozwiązań (~750 słów)

Każde pojęcie: definicja ze źródła, jedno zdanie, gdzie wraca. Bez opisu własnego systemu. Ok. 10–15 źródeł na całą pracę ([minimum.md](minimum.md)).

### Akapit 1: repatriacja, pełna i częściowa (6 zdań, ~105 słów)
- Powiedz: definicja; częściowa a pełna; motywy firm: koszt, kontrola, prywatność, uzależnienie od dostawcy; zastrzeżenie: firmy.
- Literatura: `roslan-2026` (s. 410: definicja i przykład częściowej; s. 418: „selective repatriation”) — definicja i repatriacja częściowa; recenzowanej definicji repatriacji częściowej brak, tylko przykłady: [do uzupełnienia] (luka, patrz [literatura.md](literatura.md)).
- Literatura: `roslan-2026` (s. 410) — motywy repatriacji.
- Nie pisz: liczb z raportów bez lektury; że dom to mała firma.
- Decyzja: motyw własny obok literatury (pytanie 2).

### Akapit 2: Infrastructure as Code (6 zdań, ~105 słów)
- Powiedz: infrastruktura kodem w repo; deklaratywność; idempotencja; dryf; odpowiedź na serwer ręczny; wraca w pomiarze dryfu.
- Literatura: `morris-iac-3` (s. 2–3), `rahman-2019` (streszczenie) (do lektury) — definicja IaC.
- Literatura: `zajaczkowska-2025` (s. 37) (do lektury) — dryf konfiguracji.
- Nie pisz: opisu Terraformu (to `technologie.md`).

### Akapit 3: GitOps (6 zdań, ~105 słów)
- Powiedz: git jako źródło stanu pożądanego; model pull, ciągłe uzgadnianie; różnica wobec push z CI.
- Literatura: `opengitops-v1` (zasady 1, 3, 4) — zasady GitOps.
- Nie pisz: opisu Argo CD.

### Akapit 4: RTO i RPO (6 zdań, ~105 słów)
- Powiedz: RTO czas przywrócenia; RPO utrata danych w czasie; ciągłość działania; RPO z harmonogramu kopii, RTO z testu odbudowy (ustalone: RTO jest miarą, pytanie 5).
- Literatura: `nist-sp800-34` (§3.2.1, s. 17) — definicje RTO i RPO.
- Nie pisz: wartości dla własnego systemu (to `odtwarzanie.md`).

### Akapit 5: reguła 3-2-1 (6 zdań, ~105 słów)
- Powiedz: 3 kopie, 2 nośniki, 1 poza miejscem; łącznik z brakiem kopii w części 1.
- Literatura: `krogh-dpbestflow`, `ruggiero-2012` (s. 1 i 5) — reguła 3-2-1; brzmienia różnią się w punkcie „2”, patrz luka 1 w [literatura.md](literatura.md).
- Nie pisz: oceny własnych kopii.

### Akapit 6: podobne rozwiązania (7 zdań, ~125 słów)
- Powiedz: 2–3 repozytoria; kryteria: IaC, GitOps, system, sekrety, kopia poza domem, dostęp.
- Fakty (tylko z README, sprawdzone 2026-12-11): [khuedoan/homelab](https://github.com/khuedoan/homelab): OpenTofu, Argo CD, K3s, NixOS, OpenBao, Cloudflare Tunnel; [onedr0p/home-ops](https://github.com/onedr0p/home-ops): Talos, Flux, External Secrets + 1Password, kopia do Cloudflare R2; [blake-hamm/bhamm-lab](https://github.com/blake-hamm/bhamm-lab): Proxmox, Talos, OpenTofu, Argo CD, R2, 3-2-1, „Regular disaster recovery testing”.
- Literatura: `pw-nazarewski-2018` (streszczenie, s. 3 PDF) (do lektury) — opcjonalnie praca dyplomowa o klastrze z IaC ([03-przeglad-literatury.md](03-przeglad-literatury.md), temat 11).
- Nie pisz: gwiazdek; więcej, niż mówi README.
- Decyzja: które repozytoria; propozycja bhamm-lab + onedr0p.

### Akapit 7: co wyróżnia ten projekt (6 zdań, ~100 słów)
- Powiedz: wejście na domowym IP przez Traefik i Authentik zamiast tunelu; Talos na Proxmoxie; Bitwarden SM + ESO; Borg na Hetzner; repatriacja jako cel; ocena po danych; co inni robią lepiej (testy odtworzenia w bhamm-lab).
- Fakty: wejście 80/443 i stos ([`CLAUDE.md`](../../../CLAUDE.md)); Borg → Hetzner ([`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f)); „repatriacji i kosztu nie ma w żadnym repo” to [wniosek] ([03-przeglad-literatury.md](03-przeglad-literatury.md), temat 11), sprawdź w README.
- Nie pisz: opisu architektury; „lepsze” bez kryterium.

## Pytania do autora

1. Które płatne usługi chmurowe miałeś i kiedy z nich zrezygnowałeś? ([pytania-do-autora.md](../knowledge-base/pytania-do-autora.md))
2. Które bolączki odczuwałeś i co przesądziło o IaC?
3. Czy między 2024-02-26 a 2026-02 była kopia poza repo?
4. Czy GSI pomagało w planie lub analizie i jakie oznaczenia ustaliłeś z promotorem?
5. ~~Odtwarzalność od zera?~~ 2026-12-11: tak, test odbudowy w minimum ([07-weryfikacja.md](07-weryfikacja.md), temat 3).
6. ~~Prywatność?~~ 2026-12-11: motyw i cel z miarą (inwentarz przepływu danych, [07-weryfikacja.md](07-weryfikacja.md), temat 1); kryterium do ustalenia.
7. ~~Kryterium kosztu?~~ 2026-12-11: tak, `koszty.md` zostaje; potrzebny koszyk (pytanie 1).
8. Do promotora: stos mediów w zakresie; czy krótki przegląd literatury we wstępie wystarczy ([Z100] §7).

## Rysunki i tabele

- Opcjonalnie tabela 2–3 repozytoriów (część 3, akapit 6); inne rysunki to dodatki.
