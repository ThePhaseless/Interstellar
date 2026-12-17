# Przewodnik: chapters/technologie.md

Rola: ten rozdział to „założenia metodyczne”, obowiązkowy element pracy inżynierskiej SGGW: zamienia cechy celu i kryterium kosztu na 10 wymagań (F1–F5, N1–N5), podaje granice projektu i uzasadnia 8 wyborów technologii, każdy z główną alternatywą (inne do wyboru w punkcie „Inne alternatywy”). Kończy się mapą „wymaganie → pomiar”, z której korzystają weryfikacja i koszty; jak system zbudowano, mówią projekt i implementacja, a plik `chapters/technologie.md` jest dziś pusty.
Budżet: około 1900 słów (podniesiony 2026-12-15: recenzja dodała sekcje o Traefiku, Longhornie i monitoringu oraz listy wymagań; budżety akapitów bez zmian), plus tabela.
Kiedy: tydzień 2, 15–21.12 (razem z inwentarzem prywatności i cenami subskrypcji). Najpierw, w tygodniu 1 (11–14.12): wersja robocza celu i zakresu we wstępie (część 2), bo wymagania wychodzą z cech celu, i pierwszy przebieg dryfu. Przed częścią 1 odpowiedz na pytanie 1 (a przed akapitem 2 na pytania 6 i 7), przed częścią 3 na pytanie 3, przed częścią 4 na pytanie 4.

## Część 1: wymagania (~250 słów)

### Akapit 1: skąd wymagania (2 zdania, ~35 słów)

**Po co:** czytelnik widzi, że wymagania nie są wymyślone, tylko wynikają z celu pracy. Wytyczne SGGW (zarządzenie rektora [Z100], §7 ust. 1 pkt 1) wymagają w pracy inżynierskiej „założeń metodycznych”, a poradnik [DOD] mówi, że założenia „nie są częścią opcjonalną”; wymagania są ich pierwszą częścią.

**Treść do przekazania:**
- Cechy celu (decyzja 3 z 2026-12-11; kolejność ważności z relacji autora z 2026-12-08, po wypadnięciu odtwarzalności): prywatność (najważniejsza) → dostępność i trwałość danych → bezpieczeństwo dostępu.
- Kryterium kosztu: koszt utrzymania ≤ 2 × suma subskrypcji o podobnym efekcie.
- Odtwarzalność od zera: poza celem (decyzja 2026-12-11), więc bez wymagania.
- Dokument wymagań w repo: brak.
- Jedyny cel spisany przed budową: plan migracji z 2025-12-17, „K3s running on Proxmox LXC containers” i „Manual configuration and deployments” → „TalosOS on Proxmox VMs (immutable, API-driven Kubernetes OS)” i „GitOps with ArgoCD for application deployment”.
- Wymagania F i N: spisane po budowie, ze stanu systemu [wniosek].

**Rozkład na zdania:**
1. Skąd się biorą wymagania: z cech celu (trzy nazwy) i z kryterium kosztu, bez definicji.
2. Kiedy je spisano: po budowie, a jedyny wcześniejszy zapis to plan migracji z grudnia 2025 (zależnie od decyzji niżej).

**Nie pisz:** definicji cech ani treści celu, bo są we wstępie (część 2); odtwarzalności jako cechy, bo wypadła z celu.

**Cytuj:** nic.

**Decyzja przed pisaniem:** rozstrzygnięte 2026-12-12: opcja A, piszesz wprost, że wymagania spisano po budowie systemu (recenzent i tak zobaczy to po datach commitów).

**Dowody:** [plan migracji, commit bc91666](https://github.com/ThePhaseless/Interstellar/commit/bc91666), [cechy w słowach autora](zrodla/02-cel-i-zakres.md), [decyzje 2026-12-11](README.md), [wymóg Z100 i DOD](../knowledge-base/struktura-pracy.md)

### Akapit 2: wymagania funkcjonalne (1 + 5 zdań, ~105 słów)

**Po co:** wymaganie funkcjonalne = co system robi (funkcja dla użytkownika). Czytelnik dostaje pięć funkcji z identyfikatorami, do których wracają tabela w części 4 i weryfikacja.

**Treść do przekazania:**
- F1, zamienniki usług chmurowych w domu, pod jedną domeną `nerine.dev`: zdjęcia (zamiast Zdjęć Google), pliki (zamiast Google Drive), DNS z blokowaniem reklam (zamiast NextDNS), serwer gry (zamiast G-Portal). Te same cztery funkcje co w koszyku kosztu, ale trzy subskrypcje: zdjęcia i pliki pokrywa jedna (Google AI Plus 2 TB). Z cechy: prywatność; z kryterium kosztu.
- F2, z internetu tylko po zalogowaniu, wyjątki jawne. Wyjątki: strona logowania, domena główna (przekierowanie do listy aplikacji), anonimowy odczyt w usłudze plików (`/public`, `/personal/public` dla starych linków i zasoby statyczne `/.cpr/`), Immich i Jellyfin bez Authentika przed aplikacją, ale z jej własnym logowaniem (OIDC; decyzja autora 2026-12-12: to też „po zalogowaniu”), ruch samych serwerów gier (`192.168.1.13`, prosto do poda gry, bez Traefika i Authentika; porty przydziela panel, działający serwer Valheim używa 2456–2457 [pomiar 2026-12-12]). Od 2026-08-21: dostęp przez WWW zależy tylko od logowania, żadna trasa nie jest ograniczona po adresie IP. Z cechy: bezpieczeństwo dostępu.
- F3 (brzmienie zawężone, autor 2026-12-12), API i dostęp do maszyn (API Kubernetesa, API Talosa, panel Proxmoxa, SSH) tylko z sieci prywatnej; panele WWW, także administracyjne (Argo CD, Longhorn, Grafana, Traefik, AdGuard), są za logowaniem jak reszta usług, czyli podlegają F2. Sieć prywatna: tailnet, w domu także LAN; router przekazuje z internetu tylko 80/443 i porty gier. Reguły tailnetu: plik polityki w repo. Konto CI: Proxmox (SSH 22, panel 8006), API Kubernetesa 6443, API Talosa 50000, DNS. Wyjątek do wyjaśnienia: panele WWW (Argo CD, Longhorn, Grafana) drogą publiczną za logowaniem, nie przez tailnet (pytanie 6). Z cechy: bezpieczeństwo dostępu.
- F4, stan systemu opisany w repo, dryf wykrywany i cofany. Dryf: stan działający ≠ stan w kodzie. Argo CD: `prune` (usuwa z klastra to, czego nie ma w gicie), `selfHeal` (cofa ręczne zmiany). Źródło wymagania: człon „Infrastructure as Code” z tytułu, który sprawdza dryf (decyzja 3 z 2026-12-11).
- F5, codzienna kopia danych poza domem: kopie codziennie między 03:00 a 05:00 UTC do magazynu u zewnętrznego dostawcy (CronJoby bez `timeZone`; kontroler liczy je w UTC, `lastScheduleTime` 2026-12-11T03:00:00Z [pomiar 2026-12-12]); alert, gdy od ostatniej udanej kopii minęło ponad 36 h. Z cechy: trwałość danych. Próg (decyzja 10, 2026-12-12): dane osobiste spełniają 3-2-1 albo luka jest nazwana, a próbka odtworzona z kopii zgadza się z oryginałem bajt w bajt. Próg nie wchodzi do zdania 6, stoi w tabeli w części 4.

**Rozkład na zdania:**
1. Wprowadzenie: co to wymaganie funkcjonalne i że jest ich pięć, F1–F5.
2. F1: zamienniki w domu, wyliczenie czterech funkcji (zdjęcia, pliki, DNS, gra), bez nazw programów.
3. F2: dostęp z internetu tylko po zalogowaniu, wyjątki jawne.
4. F3: API klastra (Kubernetes, Talos), Proxmox i SSH tylko z sieci prywatnej (tailnet, LAN); panele WWW za logowaniem (F2).
5. F4: stan w repo, dryf wykrywany i cofany.
6. F5: codzienna kopia danych poza domem.

**Nie pisz:** nazw narzędzi w treści wymagania (Immich, Authentik, Tailscale, Borg), bo wymaganie mówi „co”, a narzędzie to część 3; jak to zrealizowano (droga żądania, lista CronJobów), bo to projekt; usług spoza zakresu (media, Home Assistant), dopóki promotor ich nie potwierdzi.

**Cytuj:** nic.

**Decyzja przed pisaniem:** zakres F1 (pytanie 7, do promotora). Opcja A: tylko cztery pary z koszyka (zdjęcia, pliki, DNS, gra). Opcja B: także media (Jellyfin i *arr), Home Assistant, Pagewire; wtedy F1 rośnie, a przy mediach potrzebne jest zastrzeżenie prawne we wstępie.

**Dowody:** [F1 i koszyk](koszty.md), [co przeniesiono do domu](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), [F2, commit cf4cbd6](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6), [F2, `skip_path_regex` copyparty](../../../Terraform/apps/authentik.tf), [F2, ruch gier bez Authentika](../knowledge-base/komponenty-platforma.md), [F2, ruch gier, `Cluster`](../../../Kubernetes/apps/pelican-k8s/values.yaml), [F3, ACL Tailscale](../../../Tailscale/policy.hujson), [F3, przekierowania routera](../knowledge-base/odtwarzanie-i-koszty.md), [F4, app-of-apps](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [F4, decyzja 3](README.md), [F5, pora kopii i brak `timeZone`](../knowledge-base/odtwarzanie-i-koszty.md), [F5, alert 36 h](../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml), [F5, próg z decyzji 10](README.md)

### Akapit 3: wymagania niefunkcjonalne (1 + 5 zdań, ~110 słów)

**Po co:** wymaganie niefunkcjonalne = jaki system ma być (jak dobrze, jak bezpiecznie, za ile), nie co robi. Tu każde dostaje próg ustalony przed pomiarem, żeby weryfikacja mogła odpowiedzieć „spełnione” albo „nie”.

**Treść do przekazania:**
- N1, prywatność. Próg (autor, 2026-12-11): zero treści (pliki, zdjęcia, bazy danych) jawnie u podmiotów zewnętrznych. Metadane dozwolone, ale spisane:
  - Google: logowanie (jedyna metoda logowania = konto Google);
  - Cloudflare, dwie role: zapytania DNS domowników (AdGuard Home przekazuje je do Cloudflare `1.1.1.1` po DoH), publiczne rekordy DNS domeny (bez proxy, więc ruch do usług nie przechodzi przez Cloudflare);
  - Hetzner: kopie jako szyfrogram (szyfrowanie po stronie domu).
  - Reszta podmiotów poza domem (baza wiedzy, lista „co zostało w chmurze”): poczta (skrzynki z domeną u hostowanego dostawcy [autor uzupełnia: u kogo, weryfikacja.md pytanie 7], wysyłka przez OCI Email Delivery), OCI (VPS, bucket ze stanem Terraformu), Tailscale, Bitwarden, GitHub, Discord (powiadomienia). Kto co widzi: wynik inwentarza, nie treść wymagania.
  - Miara: inwentarz przepływu danych.
- N2, sekrety poza repozytorium, jedno źródło (Bitwarden Secrets Manager). Powód wagi: repo publiczne. Próg (autor, 2026-12-13): repozytorium i jego historia bez **aktywnych** sekretów, sekrety klastra tylko z Bitwardena. Próg ustalony po pomiarze z 2026-12-12, więc w weryfikacji piszesz wprost, że w historii są stare, nieaktywne sekrety.
- N3, zmiany i naprawy tylko przez repo, kroki poza kodem spisane. Sprawdzenie: dryf i dwie awarie z historii, nie test odbudowy.
- N4, dostępność. Próg (autor, 2026-12-11): SLO 99%. SLO: docelowy % czasu albo żądań z działającą usługą; 99% w 30 dniach ≈ 7,2 h dopuszczalnej przerwy [wniosek, rachunek]. Dane: Grafana i Mimir, bez sondy spoza klastra (decyzja 2026-12-08).
- N5, koszt roczny ≤ 2 × koszyk subskrypcji = 2374,24 zł/rok; to próg zaliczenia, a dążenie z wstępu to koszt jak najbliżej koszyka (decyzja 5, doprecyzowana 2026-12-12). Tło, nie do tekstu (skład koszyka jest w koszty.md, część 4): koszyk A = Google AI Plus 2 TB 469,99 zł + NextDNS Pro 88,32 zł + G-Portal Valheim 628,81 zł = 1187,12 zł/rok.

**Rozkład na zdania:**
1. Wprowadzenie: co to wymaganie niefunkcjonalne i że jest ich pięć, N1–N5, każde z progiem albo bez.
2. N1: treści tylko w domu, metadane spisane; próg „zero treści jawnie u obcych”.
3. N2: sekrety poza repo, jedno źródło.
4. N3: zmiany i naprawy przez repo, kroki ręczne spisane.
5. N4: dostępność, próg SLO 99%.
6. N5: koszt, próg 2 × koszyk, kwota roczna.

**Nie pisz:** RTO, RPO ani liczby kroków ręcznych, bo odtwarzalność wypadła z celu (decyzja 2026-12-11); N3 jako obietnicy odbudowy od zera; składu koszyka z cenami, bo to rozdział o kosztach (część 4); uzasadnienia mnożnika 2; wyników (inwentarz, dostępność, kopie i odtworzenie, dryf), bo to weryfikacja; wycieków sekretów z historii repo, bo to wynik, a N2 nie ma pomiaru w minimum.

**Cytuj:** podział na wymagania funkcjonalne i niefunkcjonalne potrzebuje podręcznika inżynierii oprogramowania; żadnego nie sprawdzono (luka 6 w literatura.md). Do czasu lektury: nic.

**Dowody:** [decyzje 2026-12-11: N1, N4, N5, koszyk](README.md), [ceny koszyka](koszty.md), [N1, logowanie Google, commit 2b33dec](https://github.com/ThePhaseless/Interstellar/commit/2b33dec), [N1, DNS domowników do Cloudflare](../../../Terraform/apps/adguard.tf), [N1, rekordy bez proxy, commit 5d7f26e](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), [N1, co zostaje w chmurze, poczta](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md), [N1, pytanie o skrzynki](weryfikacja.md), [N1, szyfrowanie kopii](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh), [N4, retencja Mimira](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), [luka 6](literatura.md)

## Część 2: założenia i ograniczenia (~100 słów)

### Akapit 1: granice projektu (6 zdań, ~100 słów)

**Po co:** czytelnik wie, czego system z założenia nie chroni i czego nie da się od niego wymagać. Dzięki temu ocena we wnioskach nie wygląda na wymówkę: granice są podane z góry.

**Treść do przekazania:**
- Jeden host fizyczny: serwer `carbon` z Proxmoxem; trzy węzły Kubernetesa = trzy VM na nim; etcd i wszystkie repliki wolumenów Longhorna na jednym lustrze NVMe (`rpool`). Skutek: repliki chronią przed utratą jednej VM, nie hosta [wniosek].
- Jedno łącze domowe, publiczny i zmienny adres IP; rekordy DNS aktualizuje `cloudflare-ddns`. Skutek: awaria łącza = niedostępność, której metryki z klastra nie widzą.
- Router domowy poza kodem: przekierowania portów, pula DHCP, restart co poniedziałek o 03:00, wszystko tylko opisane w dokumentacji repo.
- Użytkownicy zaufani: serwery gier bez limitów zasobów, bo „one node and trusted users” (2026-12-01). Liczba [pomiar 2026-12-12, Authentik `ak shell`]: 14 aktywnych kont osób (bez kont serwisowych i `akadmin`); w ostatnich 30 dniach logowały się 3, w ostatnich 90 dniach 8, jedno konto nigdy. Immich: 1 użytkownik (ty). Panel Pelicana: 2 konta. Serwer Valheim [pomiar 2026-12-12, logi w Lokim, `Got character ZDOID from`]: 9 różnych postaci od 2026-12-02 (pierwszy wpis) do 2026-12-11, gracze byli na serwerze w 10 dniach na 10; postać to nie osoba, jedna osoba może mieć kilka.
- Korzenie zaufania u dostawców: token Bitwardena (`BWS_ACCESS_TOKEN`), konto Bitwarden, bucket ze stanem Terraformu w Oracle Cloud, hasło repozytorium Borga i klucz SSH do magazynu kopii, konto GitHub. Bez nich: ani konfiguracji, ani kopii.
- Budżet = próg N5, 2374,24 zł/rok.

**Rozkład na zdania:**
1. Jeden host fizyczny i co z tego wynika (repliki nie chronią przed jego utratą).
2. Jedno łącze z dynamicznym IP i skutek dla dostępności.
3. Router poza kodem.
4. Zaufani użytkownicy, z liczbą, jeśli ją podasz.
5. Korzenie zaufania u zewnętrznych dostawców, wyliczenie.
6. Budżet równy progowi N5.

**Nie pisz:** historii CGNAT i dawnego wejścia przez VPS, bo to implementacja (część 7); szczegółów sieci, adresów IP i modelu routera, bo to projekt; scenariuszy katastrofy domu jako testu, bo odbudowa wypadła z pracy.

**Cytuj:** nic.


**Dowody:** [jedno lustro NVMe, commit a3383c1](https://github.com/ThePhaseless/Interstellar/commit/a3383c1), [granica jednego hosta, korzenie zaufania](../knowledge-base/odtwarzanie-i-koszty.md), [łącze, router, DDNS (Key Gotchas)](../../../CLAUDE.md), [zaufani użytkownicy, commit cb3c984](https://github.com/ThePhaseless/Interstellar/commit/cb3c984)

## Część 3: wybór technologii (~800 słów)

Każdy akapit: warstwa → wybrane → główna alternatywa → powód; „Inne alternatywy” to zapas do wyboru, nie obowiązek. Oznaczenie [wniosek] to rozumowanie bazy wiedzy, nie twój motyw: w tekście podajesz je jako swój powód dopiero po potwierdzeniu (pytanie 3). Cytowanie: w każdym akapicie pierwszy klucz z „Cytuj”, reszta tylko pod konkretne zdanie (luka 9). Strony narzędzi research przeczytał tylko w podanej sekcji, więc przed cytowaniem przeczytaj je sam.

### Akapit 1: kryteria (3 zdania, ~50 słów)

**Po co:** zanim padną nazwy narzędzi, czytelnik zna miarę, którą je oceniasz. Każde kryterium wynika z wymagania, więc wybór da się sprawdzić.

**Treść do przekazania:**
- Kryteria i ich źródło: deklaratywność, czyli stan opisany w gicie i odtwarzany przez narzędzie (← F4, N3); koszt i licencja (← N5); nakład utrzymania przy jednej osobie; prywatność (← N1).
- Narzędzia odziedziczone, nie wybierane na nowo [wniosek]: Traefik od czasów docker-compose (2024), Cloudflare od pierwszego commita, Jellyfin, Sonarr i AdGuard Home od 2024-01-15.
- Licencja przegrała co najmniej raz: Terraform mimo dwóch prób OpenTofu (akapit 5).

**Rozkład na zdania:**
1. Wyliczenie czterech kryteriów.
2. Z którego wymagania wynika każde kryterium (ID w nawiasach).
3. Zastrzeżenie: część narzędzi odziedziczona, nie wybrana na nowo.

**Nie pisz:** macierzy komponent × kryterium ani tabeli licencji, bo to dodatek poza minimum; listy narzędzi odziedziczonych dłuższej niż dwa przykłady.

**Cytuj:** nic.

**Dowody:** [kryteria i narzędzia odziedziczone](zrodla/04-zalozenia-wymagania-technologie.md), [daty komponentów](../knowledge-base/komponenty-platforma.md)

### Akapit 2: hypervisor, Proxmox VE (5 zdań, ~95 słów)

**Po co:** hypervisor = program dzielący jeden fizyczny serwer na maszyny wirtualne (VM). Czytelnik dowiaduje się, dlaczego między sprzętem a Kubernetesem jest ta warstwa.

**Treść do przekazania:**
- Na hoście `carbon`: trzy VM z Talosem (węzły Kubernetesa, jedna z przekazaną kartą graficzną Intel Arc), VM Home Assistanta, pule ZFS, serwer NFS dla mediów i plików.
- Kto co tworzy: VM Talosa → Terraform; host (NFS, oszczędzanie energii, powiadomienia o dyskach) → Ansible; VM Home Assistanta i pule ZFS → ręcznie.
- Proxmox VE: dwie techniki wirtualizacji na jednym hoście, KVM (pełne VM) i LXC (kontenery systemowe); licencja AGPLv3, subskrypcja opcjonalna.
- Alternatywa: Talos wprost na sprzęcie, bez hypervisora. Skutek: trzy węzły = trzy fizyczne maszyny, a NFS, ZFS i Home Assistant i tak potrzebują osobnego hosta [wniosek].
- Twój motyw [autor, 2026-12-12]: tworzenie i usuwanie maszyn bez fizycznego dostępu do serwera. Kiedy: nie pamiętasz; pierwszy ślad w repo to README z 2025-03-13 (84ea802), które opisuje VM na Proxmox VE 8, więc najpóźniej marzec 2025 [wniosek].
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Ubuntu z Docker Compose, bez hypervisora: tak działał serwer od 2024-01; jeden system na sprzęcie nie daje kilku osobnych maszyn (trzy węzły, Home Assistant), czyli przeczy twojemu motywowi [w repo].
  - VMware ESXi: od wydania 9.0 producent nie daje darmowej wersji („the free version of ESX is not made available”), więc stały koszt licencji albo stara wersja; obciąża N5.
  - Unraid: płatny; najtańsza licencja obejmuje do 6 urządzeń pamięci, a `carbon` ma co najmniej 8 (5 HDD, 3 NVMe); zastąpiłby Proxmoxa w całości [ostatnie: wniosek].

**Rozkład na zdania:**
1. Co musi działać na jednym serwerze (wyliczenie: węzły klastra, Home Assistant, magazyn plików).
2. Wybór: Proxmox, z jedną cechą (KVM i LXC na jednym hoście, otwarta licencja).
3. Alternatywa: Talos bez hypervisora.
4. Powód odrzucenia alternatywy (twój motyw albo [wniosek] po potwierdzeniu).
5. Skutek dla kodu: VM z Terraformu, host z Ansible.

**Nie pisz:** ESXi bez cytatu z FAQ vSphere 9 (pobrane 2026-12-12, wpisu w bibliografii jeszcze nie ma); XCP-ng, bo go nie sprawdzono; „hypervisor typu 1” bez źródła (luka 6); sprzętu i rozmiarów VM, bo to projekt.

**Cytuj:** `proxmox-intro` (Introduction): KVM i LXC na jednym hoście. Hypervisor typu 1: brak źródła (luka 6).

**Dowody:** [VM Talosa](../../../Terraform/proxmox.tf), [konfiguracja hosta](../../../Ansible/setup-proxmox.yaml), [co jest ręczne](../knowledge-base/odtwarzanie-i-koszty.md), [karta Intel Arc na talos-1 (Key Gotchas)](../../../CLAUDE.md), [licencja Proxmoxa](../knowledge-base/technologie/01-platforma-i-orkiestracja.md), [proxmox-intro](literatura.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md)

### Akapit 3: orkiestracja i system węzłów, Kubernetes na Talosie (5 zdań, ~95 słów)

**Po co:** czytelnik dowiaduje się, dlaczego aplikacje działają w Kubernetesie (a nie w docker-compose) i dlaczego węzły to Talos (a nie zwykły Linux). Oba wybory służą deklaratywności: stan opisany w kodzie, system sam do niego dąży.

**Treść do przekazania:**
- Kubernetes: niezależne pętle sterowania, stan bieżący → stan pożądany (cytat z `kubernetes-overview`, tylko przez cytowanie).
- Punkt wyjścia: docker-compose na jednym hoście domowym (od 2024-01; koniec compose w domu 2025-09-01).
- Stan poprzedni: kontener LXC `nickel` na Proxmoxie od 2025-07-26 (uprzywilejowany), w nim k3s instalowany Ansible'em od 2025-08-02, manifesty z CI od 2025-09-12; na `main` do scalenia migracji 2026-02-26. Kiedy nowy klaster przejął ruch: [nieznane]. „Ręczna konfiguracja” to tylko słowa planu migracji, nie opis z repo.
- Plan migracji z 2025-12-17: „K3s running on Proxmox LXC containers”, „Manual configuration and deployments” → „TalosOS on Proxmox VMs (immutable, API-driven Kubernetes OS)”.
- Talos: system tylko pod Kubernetesa; bez powłoki i SSH; start z niezmiennego obrazu SquashFS; jedno deklaratywne API (gRPC); tu sterowany z Terraformu.
- Alternatywa: k3s w LXC. Powód z planu: ręczna konfiguracja → niezmienny system sterowany API. Słaba izolacja uprzywilejowanego LXC: [wniosek].
- Kubernetes zamiast compose [autor, 2026-12-12]: chęć rozwoju (nauka) i redundancja. Uwaga [wniosek]: redundancja jest tu na poziomie węzłów (3 VM, repliki Longhorna, etcd na 3 węzłach), nie sprzętu: wszystkie VM stoją na jednym hoście `carbon`, więc awaria hosta wyłącza całość (ograniczenie w podsumowaniu, część 2, akapit 1).
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Docker Compose na jednym hoście (to też punkt wyjścia ze zdania 1): wdrożenie przez `git pull && docker compose up` po SSH, a skrypt na serwerze commitował lokalne zmiany z powrotem do repo, więc stan serwera nadpisywał kod zamiast być cofany (przeczy F4) [w repo].
  - Nomad albo Docker Swarm: w repo brak śladu; nie dają nauki technologii z pracy zawodowej, czyli twojego motywu [wniosek].
  - Kubernetes (kubeadm) na Flatcarze: Flatcar to sam system, Kubernetesa dokłada się osobno, więc węzeł opisują dwie warstwy; plan migracji chciał „immutable, API-driven Kubernetes OS” [wniosek].

**Rozkład na zdania:**
1. Kubernetes jako warstwa deklaratywna (pętle sterowania), z punktem wyjścia: compose na jednym hoście.
2. Twój motyw przejścia z compose (albo jawne „motyw nie zapisany”).
3. Talos: czym jest (system tylko pod Kubernetesa, niezmienny, sterowany API).
4. Alternatywa: k3s w LXC, czyli stan sprzed migracji.
5. Powód: plan migracji (w jego słowach ręczna konfiguracja → niezmienny system sterowany API).

**Nie pisz:** rozszerzeń obrazów Talosa i adresu VIP dla API, bo to implementacja; okresów E1–E5 z datami, bo to implementacja (część 7), tu wystarczy „stan poprzedni”; definicji niezmiennej infrastruktury bez źródła (luka 6).

**Cytuj:** `kubernetes-overview` (§ „What Kubernetes is not”): pętle sterowania; `talos-what` (§ „API managed”): jedno deklaratywne API; `talos-philosophy` (§ „Immutable”, § „Minimal”): obraz SquashFS, brak SSH; `k3s-docs` tylko przy zdaniu o alternatywie.

**Dowody:** [plan migracji, commit bc91666](https://github.com/ThePhaseless/Interstellar/commit/bc91666), [węzły Talosa](../../../Terraform/talos.tf), [okresy i k3s w LXC](../knowledge-base/os-czasu.md), [daty LXC i k3s](../knowledge-base/technologie/01-platforma-i-orkiestracja.md), [cytaty](literatura.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md)

### Akapit 4: sieć klastra, Cilium (5 zdań, ~95 słów)

**Po co:** CNI = wtyczka dająca podom sieć; kube-proxy = kierowanie ruchu do usług; NetworkPolicy = reguły, kto z kim rozmawia. Czytelnik dowiaduje się, dlaczego jedno narzędzie robi dziś wszystkie trzy rzeczy.

**Treść do przekazania:**
- Cilium od 2026-12-01: sieć podów (routing natywny), zastępstwo kube-proxy (usługi), egzekwowanie NetworkPolicy według tożsamości poda zamiast adresu IP; do tego przydział i ogłaszanie adresów LoadBalancer w sieci domowej.
- Alternatywa = stan 2026-02-01 → 2026-12-01: Flannel (VXLAN) + kube-proxy (iptables) + kube-network-policies; adresy LoadBalancer dawał wtedy MetalLB, usunięty tego samego dnia co migracja (commit 6781fa7).
- Tabela „Before/After” z PR #791:
  - usługa LoadBalancer z `externalTrafficPolicy: Cluster`: SNAT i utrata adresu klienta → DSR, prawdziwy adres klienta dla TCP i UDP;
  - NetworkPolicy: kube-network-policies z zalewem logów → egzekwowanie według tożsamości;
  - widoczność ruchu: brak → Hubble.
- Kogo dotyczy DSR: usługa serwerów gier (Pelican) ma `externalTrafficPolicy: Cluster`; Traefik ma `Local`, więc adres klienta widział już wcześniej. Serwery gier weszły tego samego dnia; że prawdziwy adres gracza po UDP był powodem, to [wniosek].
- Koszt logów: kube-network-policies = dwie linie na pakiet, ok. 8,4 GiB dziennie, 97% danych w Loki (zapis z 2026-08-30). Od 2026-10-13 Promtail odrzucał te linie, więc w chwili migracji koszt był już opanowany [wniosek].
- Moment i motyw [autor, 2026-12-12]: główny powód to prawdziwe adresy klientów dla serwerów gier na UDP i dla CrowdSec (DSR zamiast SNAT); zmiana weszła 2026-12-01 (PR #791, #797), tego samego dnia co serwery gier Pelicana (PR #794). Hubble (wgląd w ruch) i jedno narzędzie zamiast Flannela, kube-proxy, MetalLB i `kube-network-policies` to korzyści przy okazji, nie powód.
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Flannel i kube-proxy z MetalLB, a usłudze gier `externalTrafficPolicy: Local`: MetalLB pozwala kilku usługom dzielić jeden adres tylko przy `Cluster`, a wszystkie serwery gier dzielą `192.168.1.13` i działają na dowolnym węźle; przy `Cluster` kube-proxy ukrywa adres klienta. To zdanie pokazuje, dlaczego `Local` nie wystarczał.
  - Wbudowana sieć k3s (Flannel, ServiceLB, kube-proxy): ServiceLB odpadł razem z k3s, a Flannel i kube-proxy zostały w Talosie do 2026-12-01, więc to w praktyce główna alternatywa wyżej.
  - Calico z eBPF: funkcjami spełniałby twój motyw (zastępuje kube-proxy, DSR, ogłaszanie adresów w LAN); powodu wyboru Ciliuma zamiast Calico nie ma [nieznane], więc bez twojego motywu nie do tekstu.

**Rozkład na zdania:**
1. Trzy role warstwy sieci w klastrze (sieć podów, usługi, polityki).
2. Wybór: Cilium robi wszystkie trzy, polityki według tożsamości.
3. Alternatywa: poprzedni zestaw trzech narzędzi.
4. Powód z porównania: prawdziwy adres klienta (DSR) i widoczność ruchu.
5. Twój motyw momentu zmiany albo jawne „motyw nie zapisany”.

**Nie pisz:** przebiegu migracji, bo to implementacja (część 7); wersji Ciliuma; kosztu logów jako głównego powodu, bo w chwili migracji był już obcięty; że CrowdSec potrzebował Ciliuma, bo Traefik miał adres klienta wcześniej; Calico jako drugiej alternatywy.

**Cytuj:** `cilium-kpr` (§ „Client Source IP Preservation”): zachowanie adresu klienta; `cilium-intro` (§ „Why Cilium & Hubble?”): tożsamość zamiast adresu IP; `cilium-l2` tylko, jeśli piszesz o adresach LoadBalancer.

**Dowody:** [PR #791, tabela Before/After](https://github.com/ThePhaseless/Interstellar/pull/791), [commit migracji 1b214f1](https://github.com/ThePhaseless/Interstellar/commit/1b214f1), [MetalLB usunięty, commit 6781fa7](https://github.com/ThePhaseless/Interstellar/commit/6781fa7), [8,4 GiB dziennie, commit 12996b0](https://github.com/ThePhaseless/Interstellar/commit/12996b0), [Promtail odrzuca logi, commit ee96fc0](https://github.com/ThePhaseless/Interstellar/commit/ee96fc0), [serwery gier, `Cluster`](../../../Kubernetes/apps/pelican-k8s/values.yaml), [Traefik, `Local`](../../../Kubernetes/bootstrap/traefik/kustomization.yaml), [Cilium dziś (Key Gotchas)](../../../CLAUDE.md), [wniosek o grach](../knowledge-base/komponenty-platforma.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md)

### Akapit 5: IaC, Terraform (5 zdań, ~95 słów)

**Po co:** IaC (Infrastructure as Code) = opis infrastruktury w plikach z kodem (definicja we wstępie). Czytelnik dowiaduje się, dlaczego całość opisuje jedno narzędzie i dlaczego nie jego otwarty odpowiednik.

**Treść do przekazania:**
- Zakres jednego narzędzia: VM na Proxmoxie, konfiguracja Talosa, zasoby w chmurach (Oracle Cloud, Cloudflare, Hetzner, Tailscale, GitHub), sekrety w Bitwardenie; w drugim katalogu `Terraform/apps` ustawienia aplikacji (Authentik, *arr, Jellyfin, AdGuard, CrowdSec).
- Cechy Terraformu: plik stanu (zapis tego, co już istnieje), plan przed każdą zmianą. Stan: bucket w Oracle Cloud, backend `oci`.
- Licencja: Terraform od 2023-08-10 na BUSL 1.1 (nieotwarta); OpenTofu = otwarty fork (MPL-2.0).
- Próba 1, 2025-07-26: pierwsze pliki Terraform z plikiem blokady wygenerowanym przez `tofu init` (15:27 UTC) → 13 minut później „migrate back to terraform”.
- Próba 2, 2026-02-01: „migrate to opentofu” o 17:40, katalog `OpenTofu/` z `backend "oci"` → „migrate to terraform” o 23:36.
- Lista wbudowanych backendów OpenTofu (stan 2026-12-11): bez `oci`. Brak `oci` jako powód drugiego powrotu: [wniosek]. Licencja nie przeważyła.
- Twój motyw [autor, 2026-12-12]: oba powroty z OpenTofu, bo nie ma wbudowanego backendu `oci`, a stan leży w buckecie Oracle Cloud.
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Ansible do wszystkiego: stawiał k3s w LXC i wypadł z tej roli przed Talosem (bez SSH); tryb sprawdzania Ansible to według dokumentacji symulacja, za słaba do wykrywania dryfu (F4) [w repo].
  - Crossplane: instaluje się do działającego klastra, a tu IaC musi ten klaster najpierw postawić (VM, Talos).
  - Pulumi: stan domyślnie w Pulumi Cloud, bez natywnego backendu dla Oracle Cloud (tylko przez API zgodne z S3, osobne klucze); do tego przepisanie całego HCL na język programowania.

**Rozkład na zdania:**
1. Co obejmuje jedno narzędzie (wyliczenie warstw, bez providerów).
2. Wybór: Terraform, z cechą (stan i plan przed zmianą).
3. Alternatywa: OpenTofu jako otwarty fork po zmianie licencji.
4. Dwie próby i dwa powroty (daty).
5. Powód powrotu: brak backendu `oci` w OpenTofu (jako [wniosek] albo twój motyw); licencja nie przeważyła.

**Nie pisz:** definicji IaC, bo jest we wstępie (część 3); dwóch rootów i kolejności `apply`, bo to implementacja; wersji Terraformu, od której jest backend `oci`; manifestu OpenTofu jako źródła, bo to strona stronnicza.

**Cytuj:** `terraform-intro` (§ „Track your infrastructure”): stan jako źródło prawdy; `terraform-license` (nagłówek pliku LICENSE): BUSL; `opentofu-backends` tylko przy zdaniu 5 (lista bez `oci`, luka 8). Komunikat HashiCorp o zmianie licencji: brak źródła (luka 6).

**Dowody:** [stan w OCI](../../../Terraform/backend.tf), [próba 1, commit 6930efc](https://github.com/ThePhaseless/Interstellar/commit/6930efc), [powrót 1, commit 75e604b](https://github.com/ThePhaseless/Interstellar/commit/75e604b), [próba 2, commit afad10b](https://github.com/ThePhaseless/Interstellar/commit/afad10b), [powrót 2, commit 06e540f](https://github.com/ThePhaseless/Interstellar/commit/06e540f), [licencje Terraform i OpenTofu](../knowledge-base/technologie/02-iac-gitops-ci.md), [luki 6 i 8](literatura.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md)

### Akapit 6: dostarczanie, Argo CD (5 zdań, ~90 słów)

**Po co:** czytelnik dowiaduje się, jak zmiana z gita trafia do klastra. Pull = program w klastrze sam pobiera stan z gita; push = zewnętrzny CI wypycha zmiany.

**Treść do przekazania:**
- Argo CD: kontroler w klastrze, stałe porównanie stanu bieżącego z gitem i uzgadnianie. Aplikacja nadrzędna `app-of-apps`: gałąź `main`, automatyczna synchronizacja, `prune`, `selfHeal`.
- Usuwanie i samonaprawa w Argo CD: domyślnie wyłączone → tu włączone świadomie.
- Alternatywa = stan poprzedni, push z CI: od 2025-09-12 workflow GitHub Actions `kubernetes.yaml` z `kubectl apply` na klastrze.
- Plan migracji z 2025-12-17: cel „GitOps with ArgoCD”, zapis „Will eventually be automated by ArgoCD on Git push”; w tym samym commicie usunięty workflow `kubernetes.yaml`.
- Powód: dryf wykrywany i cofany stale (F4); wg dokumentacji Argo CD potok CI nie potrzebuje dostępu do API serwera Argo CD. Dziś jedyne manifesty wgrywane z CI to Cilium i Argo CD, które `terraform.yaml` stosuje przez provider `kbst/kustomization`; reszta przychodzi z Argo CD. CI ma też dostęp do klastra przez inne drogi: `terraform-apps.yaml` robi kubeconfig przez `talosctl` i `kubectl port-forward`, a ACL daje `tag:ci` port 6443.
- Twój motyw wyboru Argo CD [autor, 2026-12-12]: panel WWW, w którym widać stan każdej aplikacji (alternatywa Flux takiego panelu w standardzie nie ma [wniosek]).
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Flux CD: bez własnego panelu WWW (strona Fluxa odsyła po interfejs do osobnych projektów), czyli przeczy twojemu motywowi.
  - Fleet (Rancher): panel tylko jako zakładka w Rancherze, więc trzeba by dołożyć cały Rancher [wniosek].
  - Helmfile: działa z komputera albo z CI, nie w klastrze; ręczną zmianę cofnie dopiero kolejne uruchomienie (F4), a CI potrzebowałby prawa zapisu do klastra, czyli powrót do push.

**Rozkład na zdania:**
1. Model pull: kontroler w klastrze porównuje stan z gitem.
2. Wybór: Argo CD z automatyczną synchronizacją, usuwaniem i samonaprawą.
3. Alternatywa: push z CI, stan sprzed migracji.
4. Powód zapisany w planie migracji.
5. Korzyść: dryf cofany stale, CI nie wgrywa manifestów; odesłanie do definicji GitOps we wstępie.

**Nie pisz:** że CI nie ma dostępu do klastra, bo `terraform-apps.yaml` go ma; Terraformu w CI jako modelu push, bo to projekt (część 2); definicji GitOps, bo jest we wstępie.

**Cytuj:** `argocd-docs` (§ „Architecture”): kontroler porównuje stan z gitem; `argocd-auto-sync` (§ „Automated Sync Policy”): CI bez potrzeby dostępu do API serwera Argo CD, usuwanie i samonaprawa domyślnie wyłączone; `opengitops-v1` (zasada 3) tylko jako odesłanie.

**Dowody:** [plan migracji, commit bc91666](https://github.com/ThePhaseless/Interstellar/commit/bc91666), [push z CI, commit 06ecf16](https://github.com/ThePhaseless/Interstellar/commit/06ecf16), [app-of-apps](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [kubeconfig w CI](../../../.github/workflows/terraform-apps.yaml), [cytaty](literatura.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md)

### Akapit 7: sekrety, Bitwarden SM + ESO (5 zdań, ~95 słów)

**Po co:** sekrety = hasła, tokeny, klucze. Czytelnik dowiaduje się, skąd biorą je Terraform, CI i klaster, skoro w publicznym repo ich nie ma (N2).

**Treść do przekazania:**
- Jedno źródło, trzech odbiorców: Terraform (provider Bitwardena), CI (akcja `bitwarden/sm-action` w workflow Terraform), klaster (External Secrets Operator, ESO = operator kopiujący sekrety do Kubernetesa).
- Dwa projekty w Bitwardenie: `interstellar` (sekrety wpisane ręcznie przed pierwszym `apply`, Terraform tylko czyta) i `interstellar-generated` (hasła i klucze losowane i zapisywane przez Terraform).
- W klastrze: dwa magazyny ESO, `bitwarden-store` i `bitwarden-store-generated`; ESO z osobnym kontem tylko do odczytu.
- Szyfrowanie i odszyfrowanie sekretów: po stronie klienta.
- Alternatywa: SOPS, czyli sekrety zaszyfrowane w plikach w repo. Przy publicznym repo: zaszyfrowane pliki widoczne dla wszystkich [wniosek].
- Twój motyw [autor, 2026-12-12]: Bitwardena i tak używasz jako menedżera haseł, więc sekrety są w jednym miejscu.
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Pliki `.env` i Secrety wpisywane ręcznie: stan sprzed Bitwardena; wypełnione `.env` raz trafiły do publicznego repo (N2), a ręcznych wartości nie odtworzy kod (N3) [w repo].
  - Sealed Secrets: odszyfruje je tylko kontroler w klastrze, więc Terraform i CI potrzebowałyby drugiego źródła (N2 wymaga jednego).
  - Vault albo OpenBao: serwer startuje zapieczętowany, a klucz do odpieczętowania i tak leży poza nim; dochodzi własny serwer do utrzymania, który w klastrze padałby razem z nim [ostatnie: wniosek].
  - 1Password: drugie konto obok Bitwardena, wbrew twojemu motywowi.

**Rozkład na zdania:**
1. Problem: trzech odbiorców sekretów, a repo publiczne.
2. Wybór: jedno źródło, Bitwarden, z ESO w klastrze.
3. Cecha: szyfrowanie po stronie klienta, podział na sekrety ręczne i generowane.
4. Alternatywa: SOPS.
5. Powód odrzucenia (twój motyw albo [wniosek] po potwierdzeniu).

**Nie pisz:** listy sekretów i nazw kont maszynowych, bo to implementacja; wycieków sekretów z historii repo, bo to wynik (weryfikacja).

**Cytuj:** `eso-bitwarden` (§ Prerequisites): oficjalny dostawca ESO; `bitwarden-sm`: szyfrowanie po stronie klienta; `sops-docs` tylko przy zdaniu o alternatywie.

**Dowody:** [CI z sm-action](../../../.github/workflows/terraform.yaml), [magazyn ESO](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml), [magazyn ESO, generowane](../../../Kubernetes/bootstrap/external-secrets/bitwarden-store-generated.yaml), [sekrety generowane](../../../Terraform/secrets.tf), [projekty i sekrety ręczne](../../../Terraform/bitwarden.tf), [konto ESO tylko do odczytu](../../../SETUP.md), [cytaty](literatura.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md)

### Akapit 8: kopie, Borg + Hetzner Storage Box (5 zdań, ~90 słów)

**Po co:** czytelnik dowiaduje się, czym realizujesz F5 (kopia poza domem) i dlaczego kopia jest plikowa, a nie z mechanizmu wolumenów klastra. Deduplikacja = powtarzające się fragmenty zapisane raz.

**Treść do przekazania:**
- Borg: kopia plikowa; deduplikacja fragmentów w całym repozytorium; kompresja; szyfrowanie po stronie klienta (tryb `repokey`: klucz w repozytorium, chroniony hasłem).
- Cel: Hetzner Storage Box BX11 (1 TB), od 2026-02-24. Hetzner widzi tylko szyfrogram (← N1).
- Alternatywa: natywne kopie Longhorna do magazynu S3. Próba z MinIO jako celem cofnięta 2026-06-03 („staying on borgbackup”).
- Powód z tego commita („Longhorn … store full volume data per backup”): sprzeczny z dokumentacją Longhorna (kopie przyrostowe), nie do użycia. Różnica potwierdzona w dokumentacji: Longhorn deduplikuje stałe bloki 2 MB w obrębie jednego wolumenu, Borg fragmenty w całym repozytorium.
- Twój motyw [autor, 2026-12-12]: zależało ci na deduplikacji Borga, a Borg nie pisze do S3; stąd Storage Box, do którego Borg łączy się przez SSH. Borg 1.x (wersja z `apk` w obrazie `alpine`) obsługuje tylko lokalny katalog i SSH [wniosek z dokumentacji Borga 1.x].
- Dlaczego Borg, a nie restic (powód wybrany 2026-12-13; autor nie pamięta pierwotnego, więc to właściwość rozwiązania, nie motyw): Storage Box uruchamia Borga po swojej stronie, więc porządkowanie repozytorium (kompaktowanie, sprawdzanie) robi serwer i dane nie idą przez łącze; restic łączy się ze Storage Boxem przez SFTP i przy usuwaniu starych kopii musi dane pobrać i wysłać z powrotem.
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - restic: powód w punkcie wyżej (zdanie 5).
  - Velero (kopia plikowa): zapisuje tylko do magazynu obiektowego, a cel to Storage Box po SSH; obiekty z repo i tak odtwarza Argo CD.
  - Duplicati: był w 2024, usunięty bez zapisanego powodu [nieznane]; nie do tekstu jako odrzucony.

**Rozkład na zdania:**
1. Wymaganie: kopia poza domem (F5) i dostawca bez wglądu w dane (N1).
2. Wybór: Borg z magazynem u Hetznera, z cechami (deduplikacja, szyfrowanie u klienta).
3. Alternatywa: kopie Longhorna, próba cofnięta.
4. Różnica w deduplikacji (całe repozytorium kontra jeden wolumen).
5. Dlaczego Borg, a nie restic: Borg działa po stronie serwera Storage Boxa, restic tylko przez SFTP (pobiera i wysyła dane przy usuwaniu kopii).

**Nie pisz:** że deduplikacja odróżnia Borga od restic i Kopii, bo obie też deduplikują; różnica, którą podajesz, to brak S3 w Borgu i SSH w Storage Boxie; powodu z commita 59a11a8 („full volume data”), bo przeczy dokumentacji (luka 7); listy archiwów, pór i retencji, bo to projekt (część 4); oceny 3-2-1 i wyniku odtworzenia, bo to weryfikacja (część 5); ceny magazynu, bo to koszty.

**Cytuj:** `borg-docs` (§ „What is BorgBackup?”): deduplikacja, szyfrowanie u klienta, niezaufany cel; `hetzner-storage-box` i `restic-docs` przy zdaniu 5; `longhorn-concepts` (§ 3.1) tylko przy zdaniu o alternatywie; `krogh-dpbestflow` tylko jako odesłanie do reguły 3-2-1 we wstępie.

**Dowody:** [szyfrowanie repokey](../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh), [Storage Box](../../../Terraform/hetzner.tf), [Storage Box od 2026-02-24, commit 2b33dec](https://github.com/ThePhaseless/Interstellar/commit/2b33dec), [MinIO cofnięte, commit 59a11a8](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), [luka 7](literatura.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md), [Borg kontra restic](../knowledge-base/dane/borg-uzasadnienie.md)

### Akapit 9: dostęp, Tailscale + Authentik (5 zdań, ~95 słów)

**Po co:** jedyne w pracy miejsce na definicję zero trust (dostęp według tożsamości, przy każdym żądaniu, nie według sieci źródłowej). Czytelnik widzi, jak dwa narzędzia realizują F2 i F3.

**Treść do przekazania:**
- Zero trust (NIST SP 800-207): decyzje o dostępie „per-request”, najmniejsze uprawnienia, sieć traktowana jak skompromitowana; komunikacja zabezpieczona niezależnie od położenia w sieci.
- Kanał administracyjny: tailnet Tailscale (sieć prywatna na WireGuardzie), reguły ACL w pliku w repo, domyślnie wszystko zabronione.
- Kanał usług: publicznie, na domowym IP; każda usługa WWW za Authentikiem (forward-auth przed aplikacją albo jej własne logowanie OIDC), z wyjątkami z F2 (m.in. ruch serwerów gier).
- Logowanie do Authentika: tylko konto Google (od 2026-02-24).
- Alternatywa = stan do 2026-08-21: część tras (qBittorrent, Argo CD, Longhorn, Grafana, panel Traefika) tylko z adresów LAN i Tailscale. Commit z 2026-08-21: „Access is enforced by Authentik alone”. Koszt: `argocd login` z wiersza poleceń tylko przez port-forward.
- Twój motyw [autor, 2026-12-12]: znajomi mają konta Google, więc nie zakładasz im haseł, i nie trzymasz u siebie haseł innych osób. Panele administracyjne (Argo CD, Longhorn, Grafana, Traefik, AdGuard) za Authentikiem zamiast tylko w tailnecie: świadoma decyzja.
- Inne alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Cloudflare Tunnel z Cloudflare Access: Cloudflare zamyka TLS u siebie, więc treści byłyby u niego jawne (łamie N1); z podobnego powodu rekordy DNS są bez proxy (proxy podmienia adres klienta, którego używa CrowdSec).
  - Headscale: własny serwer koordynacyjny do utrzymania, a Tailscale wybrałeś właśnie dlatego, że go nie wymaga [autor, 2026-12-08].
  - oauth2-proxy z logowaniem Google: od 2026-02-01 do 2026-02-20, zastąpiony Authentikiem bez zapisanego powodu; fakty z commitów: jedna lista e-maili dla wszystkich usług, Authentik od razu dał OIDC dla Grafany i Immicha. Jako twój motyw tylko po potwierdzeniu (pytanie otwarte).

**Rozkład na zdania:**
1. Definicja zero trust ze źródłem.
2. Wybór dla administracji: tailnet z ACL w kodzie.
3. Wybór dla usług: publicznie, każda usługa WWW za logowaniem przez Authentika (konto Google), wyjątki jak w F2.
4. Alternatywa: ograniczenie po adresie IP (LAN i tailnet), stan do sierpnia 2026.
5. Powód i koszt zmiany (twój motyw; `argocd login` przez port-forward).

**Nie pisz:** drogi żądania przez Traefika i CrowdSec, bo to projekt (część 3); ograniczenia NIST z s. 7 (usługi konsumenckie), bo to projekt (część 3 akapit 2); Authelii i własnego WireGuarda jako alternatyw.

**Cytuj:** `nist-sp800-207` (§2, s. 4; §2.1, s. 6): definicja zero trust; `tailscale-acl`: domyślna odmowa, polityka w pliku; `authentik-proxy`: forward-auth dla aplikacji bez OIDC.

**Dowody:** [koniec ograniczeń po IP, commit cf4cbd6](https://github.com/ThePhaseless/Interstellar/commit/cf4cbd6), [logowanie tylko Google, commit 2b33dec](https://github.com/ThePhaseless/Interstellar/commit/2b33dec), [ACL Tailscale](../../../Tailscale/policy.hujson), [cytaty](literatura.md), [inne alternatywy](../knowledge-base/alternatywy-technologii.md)

### Akapit 10: monitoring, Grafana + Mimir (5 zdań, ~95 słów)

**Po co:** czytelnik dowiaduje się, skąd system wie o swoich awariach i skąd pochodzą liczby do N4 (dostępność). Monitoring = zbieranie metryk (liczb w czasie, np. liczby żądań) i logów (zapisów zdarzeń) oraz alerty, gdy coś przekroczy próg. Magazyn metryk = baza, która trzyma te liczby przez określony czas.

**Treść do przekazania:**
- Grafana: otwarte oprogramowanie do zapytań, wykresów i alertów na metrykach i logach z różnych źródeł; sama niczego nie przechowuje, tylko pyta źródła danych.
- Źródła w projekcie: metryki z Mimira (podpięte jak Prometheus, zapytania w PromQL), logi z Lokiego.
- Skąd dane: Alloy na każdym węźle zbiera metryki i wysyła je do Mimira (`remote_write`, czyli wysyłka zamiast pobierania przez magazyn); logi podów trafiają do Lokiego.
- Mimir: magazyn metryk zgodny z Prometheusem; tu w trybie monolitycznym, czyli jako jeden proces z danymi na wolumenie Longhorna; trzyma metryki 90 dni.
- Co Grafana pokazuje: 9 paneli (przegląd klastra, Traefik, Longhorn, CrowdSec, incydenty bezpieczeństwa, mapa i analiza adresów IP, stos multimediów, przeglądarka logów).
- Alerty: 22 reguły w Grafanie, 19 na metrykach i 3 na logach; wszystkie na Discord, krytyczne dodatkowo e-mailem. Grafana sama rozsyła powiadomienia.
- Rola w pracy: z metryk liczona jest dostępność do N4 (odpowiedzi 5xx w Traefiku i gotowość podów).
- Dlaczego Grafana (alerty w jednym miejscu): reguła Grafany może pytać różne źródła danych; bez niej reguły metryk siedziałyby w Prometheusie, reguły logów w Lokim, a powiadomienia w osobnym Alertmanagerze, bo Prometheus sam powiadomień nie wysyła.
- Dlaczego Mimir: jeden stos jednego producenta. Grafana Labs wymienia Mimira (metryki) i Lokiego (logi) jako elementy tego samego stosu z Grafaną; w repo Loki i Mimir mają ten sam układ konfiguracji (dane na dysku, jedna replika). Do tego Mimir przyjmuje wysyłkę z Alloya jako zwykłą ścieżkę, a dokumentacja Prometheusa odradza jego odbiornik `remote_write` jako zastępstwo dla pobierania metryk („not suitable for replacing the ingestion via scraping”).
- Alternatywy (do wyboru; przy budżecie ~95 słów zmieści się najwyżej jedna obok głównej):
  - Prometheus z Alertmanagerem: alerty rozbite na trzy miejsca i odbiornik `remote_write` odradzany przez sam Prometheus.
  - Thanos: rozkłada Prometheusa na wiele maszyn i magazyn obiektowy; sam Thanos pisze, że pojedynczy Prometheus wystarcza, dopóki nie trzeba skalować („A single Prometheus instance is already efficient”).

**Rozkład na zdania:**
1. Czym jest Grafana i co robi w projekcie (zapytania, wykresy, alerty; dwa źródła: metryki i logi).
2. Skąd dane: Alloy na węzłach, wysyłka metryk do Mimira, logi do Lokiego; Mimir jako jeden proces.
3. Co z tego wynika dla pracy: alerty o awariach i liczby do N4.
4. Dlaczego Grafana: alerty z metryk i logów w jednym miejscu, z powiadomieniami, bez osobnego Alertmanagera.
5. Dlaczego Mimir: jeden stos z Grafaną i Lokim, przyjmuje wysyłkę z Alloya; jedna alternatywa z powodem.

**Nie pisz:** że Mimir jest wydajniejszy albo lepszy od Prometheusa, bo tu działa jako jeden proces i nie korzysta z cech, którymi się wyróżnia (skalowanie poziome, wielu najemców, magazyn obiektowy); skalowalności jako zalety z tego samego powodu; listy wszystkich 9 paneli i 22 reguł, bo wystarczą liczby; nazw metryk i zapytań SLI, bo to weryfikacja (część 3); nazwy zbieracza logów, bo zostanie zastąpiony Alloyem; wersji narzędzi.

**Cytuj:** `grafana-intro` przy zdaniu 1; `mimir-docs` i `mimir-deployment-modes` przy zdaniu 2; `grafana-alert-rules` i `prometheus-alerting` przy zdaniu 4; `grafana-stack` i `prometheus-api` przy zdaniu 5; `thanos-quick-tutorial` przy alternatywie.

**Dowody:** [panele](../../../Kubernetes/bootstrap/observability/dashboards), [reguły alertów i powiadomienia](../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml), [źródła danych Grafany](../../../Kubernetes/bootstrap/observability/config/grafana-datasources.yaml), [Alloy](../../../Kubernetes/bootstrap/observability/config/alloy.alloy), [konfiguracja Mimira](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), [argumenty ze źródłami](../knowledge-base/dane/mimir-uzasadnienie.md)

## Część 4: metoda weryfikacji (~150 słów + tabela)

### Akapit 1: zasada (7 zdań, ~105 słów)

**Po co:** czytelnik dostaje mapę: który pomiar sprawdza które wymaganie. Wytyczne wymagają, żeby każdy test w weryfikacji wracał do wymagania z tego rozdziału, a każde wymaganie miało test albo jawne „bez testu”.

**Treść do przekazania** (kolejność jak cechy celu, decyzja 11):
- N1 → inwentarz przepływu danych: dla każdej kategorii danych kto poza domem czyta jawnie, kto widzi szyfrogram, kto metadane; plus ruch wychodzący z podów przez 24 h (Hubble).
- N4 i F1 → dostępność z Grafany i Mimira wobec SLO 99%, okres od pierwszej próbki (2026-11-17) do eksportu w tygodniu 5. N3 → dwie awarie z historii: naprawa przez kod czy ręcznie.
- F5 → inwentarz kopii według 3-2-1 (liczba kopii, różne nośniki, kopia poza domem, dla każdej kategorii danych) i próbne odtworzenie próbki z Borga z porównaniem skrótów SHA-256 z oryginałami (decyzja 10, 2026-12-12).
- N5 → koszt roczny wobec 2374,24 zł, w rozdziale o kosztach.
- F2, F3, N2 → pojedyncze sprawdzenia z zewnątrz (pytanie 4, rozstrzygnięte 2026-12-12): F2 = zapytanie bez logowania z serwera poza domem do każdego publicznego hosta; F3 = próba połączenia z portami API i SSH z internetu i z tailnetu; N2 = skaner sekretów (gitleaks) po całej historii repo i liczba sekretów klastra pobieranych z Bitwardena.
- F4 i N3 → dryf w dwóch przebiegach (tydzień 1, tydzień 5): kod 0 z `terraform plan -detailed-exitcode` w obu katalogach Terraform, `app-of-apps` w Argo CD Synced i Healthy. To sprawdzenie członu IaC z tytułu.

**Rozkład na zdania:**
1. Zasada: każde wymaganie ma pomiar albo jawne „bez testu”, a mapa jest w tabeli.
2. N1: inwentarz przepływu danych.
3. N4 i F1: dostępność z metryk wobec SLO, do tego awarie z historii dla N3.
4. F5: inwentarz kopii i próbne odtworzenie próbki.
5. N5: koszt wobec progu, w osobnym rozdziale.
6. F4 i N3: dryf dwa razy.
7. F2, F3, N2: jednorazowe sprawdzenia z zewnątrz (zapytania bez logowania, próby połączeń, skaner historii repo).

**Nie pisz:** poleceń, dat przebiegów i kolejności testów w czasie, bo to weryfikacja (część 1); testu odbudowy, RTO i liczby kroków ręcznych, bo wypadły z pracy; wyników.

**Cytuj:** opcjonalnie `sre-workbook` (rozdz. 2, „What to Measure: Using SLIs”): dostępność jako stosunek dobrych żądań do wszystkich.

**Dowody:** [decyzje i harmonogram pomiarów](README.md), [inwentarz](zrodla/07-weryfikacja.md), [CI z `-detailed-exitcode`](../../../.github/workflows/terraform.yaml), [app-of-apps](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml), [retencja Mimira](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), [kopie Borg](../../../Kubernetes/apps/borgbackup/cronjob.yaml), [weryfikacja, przewodnik](weryfikacja.md)

### Akapit 2: czego metoda nie sprawdza (3 zdania, ~45 słów)

**Po co:** recenzent szuka luk w weryfikacji; lepiej, żeby znalazł je nazwane przez ciebie. Każda luka wraca potem jako ograniczenie we wnioskach.

**Treść do przekazania** (każdy punkt to rzecz niesprawdzona, która może osłabić wniosek; wszystkie wymagania mają jakiś pomiar, więc akapit mówi, czego te pomiary nie obejmują):
- Kopie (F5): nie odtwarzano całych danych do PVC i baz, nie uruchamiano usługi na odtworzonych danych, nie porównano zrzutu bazy z oryginałem (tylko odczyt `pg_restore --list`, bo oryginału do porównania nie ma). Procedurę przywracania do PVC i baz usunięto z `SETUP.md` 2026-12-11 jako niewykonalną.
- Dostępność (N4): metryki z klastra nie widzą łącza, routera ani DNS i nie mają próbek, gdy klaster leży.
- Okres: nic sprzed 2026-11-17 (pierwsza próbka); retencja Mimira 90 dni → eksport przed 2027-02-15.

**Rozkład na zdania:**
1. Kopie sprawdzone tylko na próbce: bez odtworzenia do PVC i baz i bez uruchomienia usługi na odtworzonych danych.
2. Czego nie widzą metryki: łącze, router, DNS, awaria całego klastra.
3. Okres bez danych: przed 2026-11-17.

**Nie pisz:** luk, które wynikają z kodu albo z innych pomiarów (ruch gier po UDP to jawny wyjątek F2; port 50001 z tailnetu wynika z ACL w repo; jednorazowość F2 i F3 pokrywa dryf sprawdzany dwa razy; ograniczenia reguł gitleaksa, bo werdykt N2 i tak brzmi „częściowo”); obietnicy testu, którego nie zrobisz; odtwarzalności od zera, bo wypadła z celu i jest ograniczeniem w podsumowaniu.

**Cytuj:** nic.

**Dowody:** [granice pomiaru F2, F3, N2](../knowledge-base/dane/wymagania-f2-f3-n2.md), [próbka F5 i jej granice](weryfikacja.md), [procedura przywracania usunięta](../knowledge-base/odtwarzanie-i-koszty.md), [pierwsza próbka i termin eksportu](README.md), [retencja Mimira](../../../Kubernetes/bootstrap/observability/config/mimir.yaml), [ślepe pole metryk](../knowledge-base/struktura-pracy.md)

## Pytania do autora

1. Rozstrzygnięte 2026-12-12: tak (opcja A), piszesz to wprost.
2. Odpowiedziane 2026-12-11: N1 = żadne treści jawnie u podmiotów zewnętrznych, metadane (logowanie Google, DNS w Cloudflare) dozwolone i spisane; N4 = SLO 99%.
3. Rozstrzygnięte 2026-12-12, motywy [autor, 2026-12-12] (autor wybrał spośród podsuniętych powodów; [repo] = widać też w commitach):
   - Kubernetes zamiast compose (akapit 3): jeden deklaratywny model dla wszystkiego (manifesty, GitOps) zamiast skryptów na hoście; nauka technologii używanej w pracy zawodowej.
   - Proxmox (akapit 2): jeden fizyczny serwer, a potrzeba kilku maszyn (trzy węzły klastra, Home Assistant).
   - Cilium w 2026-12 (akapit 4): zastąpienie kube-proxy i DSR, żeby CrowdSec widział prawdziwe adresy klientów z internetu [repo, `1b214f1c`].
   - OpenTofu i powrót do Terraformu (akapit 5): przejście w 2026-02 przez licencję BSL Terraformu (`afad10bf`), powrót przez brak potrzebnej funkcji albo providera [autor; którego, nie podano].
   - Bitwarden zamiast SOPS (akapit 7): Bitwarden był już używany do haseł, więc jedno miejsce na wszystkie sekrety.
   - Borg i Hetzner zamiast restic lub Kopii z S3 (akapit 8): deduplikacja i kompresja dają małe kopie wobec pełnych kopii wolumenów w Longhornie [repo, `59a11a8`]; szyfrowanie po stronie klienta, Hetzner widzi tylko szyfrogram.
   - Tożsamość zamiast adresu IP (akapit 9): dynamiczny adres domowy i telefony w różnych sieciach; jedno logowanie (SSO) do wszystkich aplikacji; podejście zero trust.
   - Logowanie tylko kontem Google (akapit 9): domownicy i znajomi mają już konto Google; brak własnych haseł do przechowywania i resetowania; 2FA i wykrywanie podejrzanych logowań po stronie Google.
4. Rozstrzygnięte 2026-12-12 [autor]: F2, F3 i N2 są mierzone (wyniki w tabeli niżej i w [wymagania-f2-f3-n2.md](../knowledge-base/dane/wymagania-f2-f3-n2.md)); wyniki idą do `weryfikacja.md`. F5 ma pomiar od 2026-12-12 (decyzja 10).
5. Rozstrzygnięte 2026-12-12 pomiarem: 14 aktywnych kont w Authentiku, 3 aktywne w 30 dni, 8 w 90 dni; Immich 1, Pelican 2; Valheim 9 postaci w 10 dni.
6. Rozstrzygnięte 2026-12-12: tak, świadomy wyjątek; panele WWW podlegają F2 (logowanie), F3 obejmuje tylko API i SSH. Brzmienie F3 zawężone (autor, 2026-12-12): API klastra, Proxmox i SSH.
7. Do promotora (to samo co pytanie 5 we wstępie): czy media (Jellyfin, *arr, qBittorrent), Home Assistant i Pagewire wchodzą do F1? Pytanie 5 we wstępie pyta też o Pelicana; F1 zakłada serwer gry w zakresie, bo koszyk (decyzja 9) ma G-Portal. (blokuje część 1 akapit 2)

## Rysunki i tabele

Jedna tabela w części 4: wymaganie → sprawdzenie. Kolumny: ID, wymaganie (hasło), próg, sprawdzenie, gdzie wynik. Wartości znane dziś:

| ID | Wymaganie (hasło) | Próg | Sprawdzenie | Gdzie wynik |
| --- | --- | --- | --- | --- |
| F1 | zamienniki usług chmurowych w domu | każda usługa z zakresu odpowiada | dostępność per usługa z Mimira; ręczne zapytanie z internetu do każdej z czterech, wynik 2026-12-13: wszystkie odpowiadają ([wymaganie-f1.md](../knowledge-base/dane/wymaganie-f1.md)) | weryfikacja, część 3 |
| F2 | z internetu tylko po zalogowaniu | każdy publiczny host bez logowania odsyła do logowania albo jest wyjątkiem z listy | zapytanie bez logowania z internetu do 21 hostów, wynik 2026-12-12: spełnione ([wymagania-f2-f3-n2.md](../knowledge-base/dane/wymagania-f2-f3-n2.md)) | weryfikacja |
| F3 | API klastra, Proxmox i SSH tylko z sieci prywatnej (tailnet, LAN); panele WWW pod F2 | porty 22, 6443, 50000, 50001, 8006 zamknięte z internetu, otwarte z tailnetu | próba połączenia z internetu i z tailnetu, wynik 2026-12-12: spełnione ([wymagania-f2-f3-n2.md](../knowledge-base/dane/wymagania-f2-f3-n2.md)) | weryfikacja |
| F4 | stan w repo, dryf cofany | kod 0 z `terraform plan -detailed-exitcode` w obu katalogach; `app-of-apps` Synced i Healthy | dryf, przebieg w tygodniu 1 i w tygodniu 5 | weryfikacja, część 6 |
| F5 | codzienna kopia poza domem | dane osobiste spełniają 3-2-1 albo luka nazwana; próbka odtworzona z kopii zgodna z oryginałem bajt w bajt (SHA-256) | inwentarz kopii według 3-2-1; próbne odtworzenie próbki z Borga (`borg check`, odtworzenie do katalogu tymczasowego, porównanie skrótów) | weryfikacja, część 5 |
| N1 | prywatność | zero treści jawnie u podmiotów zewnętrznych; metadane spisane | inwentarz przepływu danych, ruch wychodzący z 24 h | weryfikacja, część 2 |
| N2 | sekrety poza repo, jedno źródło | repo i historia bez aktywnych sekretów; sekrety klastra tylko z Bitwardena (próg z 2026-12-13, po pomiarze) | skaner gitleaks po całej historii i liczba ExternalSecret, wynik 2026-12-12: spełnione (drzewo czyste; w historii 7 starych sekretów, wszystkie nieaktywne) ([wymagania-f2-f3-n2.md](../knowledge-base/dane/wymagania-f2-f3-n2.md)) | weryfikacja |
| N3 | zmiany i naprawy przez repo | jak F4; naprawa awarii w kodzie | dryf; dwie awarie z historii | weryfikacja, części 4 i 6 |
| N4 | dostępność | SLO 99% | Grafana i Mimir, od 2026-11-17 do eksportu w tygodniu 5 | weryfikacja, część 3 |
| N5 | koszt | ≤ 2374,24 zł/rok (2 × 1187,12 zł) | koszt roczny wobec 2 × koszyk | koszty, część 5 |

Wiersz F1 zmienia się po pytaniu 7.
