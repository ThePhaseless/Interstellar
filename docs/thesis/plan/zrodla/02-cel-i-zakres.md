# Ściąga: Cel i zakres pracy (element 9 w [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2)

> Materiał źródłowy sprzed decyzji o minimum. Piszesz według przewodnika [wstep.md](../wstep.md). Objętości, harmonogram i układ części z tego pliku nie obowiązują; przy sprzeczności wiąże przewodnik i [README.md](../README.md), §0.

- Rola tej części (hasła): problem badawczy; cel i cele szczegółowe; cechy „jakości i zaufania chmury” z miarą, punktem odniesienia i progiem; kryterium kosztu; zakres i wyłączenia; zastrzeżenie o stosie mediów; punkt odniesienia dla wniosków ([plan/09](09-wnioski.md)).
- Granice z innymi częściami (tu tylko odesłanie, bez powtarzania):
  - skąd problem (historia sprzed repo, bolączki, okresy E1–E5): [plan/01](01-wstep.md) tematy 2–3;
  - definicje (repatriacja, IaC, GitOps, RTO/RPO, 3-2-1, zero trust, TCO, SLI/SLO) i omówienie źródeł prawnych: [plan/03](03-przeglad-literatury.md);
  - wymagania F1–F9 i N1–N10 z wartościami docelowymi, metoda weryfikacji: [plan/04](04-zalozenia-wymagania-technologie.md) tematy 1–3 i 9;
  - opis rozwiązania, podział dom / chmura: [plan/05](05-projekt.md);
  - opis techniczny stosu mediów (seedowanie, dostęp, import własnych płyt), jeśli zostanie w zakresie: [plan/06](06-implementacja.md);
  - procedury i wyniki testów: [plan/07](07-weryfikacja.md); rachunek kosztu, koszyk subskrypcji, wynik kryterium: [plan/08](08-koszty.md);
  - ocena spełnienia celu (tabela C1–C8): [plan/09](09-wnioski.md) temat 1.
- Wymagania:
  - [Z100] §1 ust. 2 pkt 2: praca inżynierska „ma zdefiniowany problem badawczy oraz może zawierać hipotezę badawczą”; teza niewymagana; hipoteza obowiązkowa tylko w pracy magisterskiej ([Z100] §1 ust. 3 pkt 2) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3];
  - [Z100] §7: cel i zakres to osobny element pracy [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §2];
  - [U1], [U15]: cel to zadanie inżynierskie wynikające z potrzeby, wyróżnione w tekście, na kilka wierszy; [U1], [U2]: zakres to oczekiwane rezultaty, granice zadania i to, czego praca nie obejmuje [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4];
  - [U1] (Chrząszcz): „Określając zakres pracy należy wskazać oczekiwane rezultaty teoretyczne i praktyczne oraz realistycznie ocenić możliwość ich osiągnięcia” [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §5];
  - [DOD]: problem postawiony we wstępie, rozwiązany w pracy; wnioski odnoszą się wprost do celu; elementów się nie powtarza [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §3].
- Objętość: patrz [plan/README.md](../README.md) §2. Plik: w [`chapters/`](../../chapters) nie ma miejsca na tę część [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §9].
- Stan repo, na którym sprawdzono fakty: `main` na [`cf37e429`](https://github.com/ThePhaseless/Interstellar/commit/cf37e429) (2026-12-08).
- Oznaczenia: [autor, 2026-12-08] to relacja autora zapisana w KB; [plik], [commit] sprawdzone w repo; [wniosek] to rozumowanie, nie motyw autora; [nieznane] znaczy, że ani repo, ani relacja tego nie podają.

Ta ściąga celowo nie zawiera problemu, celu, tytułów rozdziałów ani tekstu zastrzeżenia. Są tu fakty i pytania, które trzeba rozstrzygnąć, zanim autor je sformułuje.

## Ustalenia autora (2026-12-08)

- Temat jest zatwierdzony i się nie zmieni (tytuł w `main.tex`, wiersz `\title`). Problem i cel muszą obejmować oba człony tytułu: IaC i częściową repatriację.
- Cel w słowach autora (notatka robocza, nie tekst pracy): „zrobić na własnych zasobach odtworzenie jakości i zaufania chmury kosztem utrzymania (czyli prąd, czas, remote storage na backupy) jak najbliższy odpowiednikom”.
- Cechy „jakości i zaufania chmury” według autora (2026-12-08), w kolejności ważności: prywatność przede wszystkim, potem odtwarzalność; dostępność i trwałość danych autor uznaje za ważne do opanowania; bezpieczeństwo dostępu według autora „daje już podejście” (architektura). Do rozstrzygnięcia: czym zmierzyć każdą cechę i z czym porównać ją w chmurze; czy bezpieczeństwo dostępu dostaje mimo to weryfikację (pomiar 7 w [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6]).
- Kryterium kosztu według autora (2026-12-08): koszt utrzymania nie większy niż dwukrotność sumy subskrypcji dających podobny efekt. Do rozstrzygnięcia: co wchodzi do kosztu (prąd, czas, zdalny magazyn kopii, czy także amortyzacja sprzętu); jak wycenić czas autora (stawka i jej źródło) albo czy liczyć go osobno; uzasadnienie mnożnika 2; lista subskrypcji „o podobnym efekcie” dla każdej usługi (materiał: [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4]).
- Otwarte po tej notatce:
  - „jakość i zaufanie chmury”: które cechy (np. dostępność, trwałość i odtwarzalność danych, bezpieczeństwo dostępu, prywatność) i czym każdą zmierzyć (pomiary w [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6]);
  - punkt odniesienia po stronie chmury dla każdej cechy (SLA, deklarowana trwałość, RPO usługi) i źródło;
  - „jak najbliższy odpowiednikom”: kryterium liczbowe zamiast stopnia (koszt nie wyższy niż? różnica do ilu?);
  - „czas” jako koszt: brak pomiaru czasu pracy autora (zob. [plan/08](08-koszty.md) temat 5 „czas autora”);
  - rola IaC w celu (środek, który daje odtwarzalność?) i związek z historią utraty danych [KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Relacja autora”];
  - problem badawczy: pytanie, na które odpowiadają pomiary; cel go nie zastępuje.

## Tematy, w kolejności pisania

Kolejność w części: problem, cel, zakres, zastrzeżenie o mediach. Część piszesz w wersji roboczej na początku ([plan/README.md](../README.md) §3, krok 3), bo wyznacza, co mierzysz.

### Temat 1 — hasła: problem badawczy, mierzalność, hipoteza

Punkty do napisania:

1. Wymóg: problem badawczy stawia się w tej części [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §4, wiersz „Cel i zakres”]; brzmienie problemu i jego odpowiedź we wnioskach mają być te same ([plan/09](09-wnioski.md) temat 1, punkt 9).
2. Materiał, skąd problem (tylko hasła; opis w [plan/01](01-wstep.md) temat 3):
   - serwer wielokrotnie stawiany od zera, bo błędy konfiguracji kończyły się utratą danych, a kopii zgodnej z 3-2-1 nie było [autor, 2026-12-08] [KB [historia/01](../../knowledge-base/historia/01-start-docker-compose.md) §1 „Relacja autora”];
   - konfiguracja ręczna, potem przez UI Portainera, niedeklaratywna [autor, 2026-12-08] [tamże];
   - w repo brak jakiejkolwiek kopii od 2024-02-26 [commit [`06b7e79`](https://github.com/ThePhaseless/Interstellar/commit/06b7e79)] do 2026-02-24 [commit [`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f)] [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Kamienie milowe];
   - słabe punkty ery compose: ręczne kroki, dryf (serwer sam commituje „Synced latest changes” od 2025-04-23 [commit [`a0ed77e`](https://github.com/ThePhaseless/Interstellar/commit/a0ed77e)]), host bez IaC, brak kopii i monitoringu, jeden host [wniosek] [KB [historia/02](../../knowledge-base/historia/02-rozwoj-compose.md) §5];
   - które z tych bolączek autor naprawdę odczuwał: [nieznane] ([plan/01](01-wstep.md) „Od ciebie”, pytanie 6).
3. Materiał, co ma zostać odtworzone: cechy i kryterium kosztu z „Ustaleń autora” wyżej. Motywy repatriacji z literatury (koszt, kontrola, prywatność i suwerenność danych, uzależnienie od dostawcy) dotyczą firm, nie gospodarstw domowych [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5, wiersz „Motywy repatriacji”].
4. Kiedy problem da się rozstrzygnąć pomiarem (hasła do sprawdzenia własnego brzmienia):
   - obiekt: system w stanie z konkretnego commita `main`, z datą;
   - właściwość: jedna z cech z „Ustaleń autora” albo koszt;
   - miara z jednostką i metodą: pomiar z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6];
   - punkt odniesienia po stronie chmury (SLA, deklarowana trwałość, cena) ze źródłem;
   - próg ustalony przed pomiarem; źródła definicji: NIST SP 800-34 Rev. 1 §3.2.1 (RTO, RPO), Google SRE Book rozdz. 4 (SLI, SLO) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §5];
   - odpowiedź (tak, nie, w jakim stopniu) wynika z tabeli wyników, nie z opisu architektury.
5. Mapa: kandydat na element problemu → pomiar → gdzie procedura i wynik. ID wymagań z [plan/04](04-zalozenia-wymagania-technologie.md), ID C z [plan/09](09-wnioski.md) temat 1.

   | C | Kandydat | Pomiar §6 | Procedura i wynik | Stan 2026-12-08 | Wymaganie |
   | --- | --- | --- | --- | --- | --- |
   | C1 | prywatność | brak w §6 (nowy) | [plan/07](07-weryfikacja.md) temat 1 (inwentarz przepływu danych, ruch wychodzący z podów) | inwentarz z repo gotowy, pomiar ruchu nie wykonany; kryterium nieustalone | N1 (też N2, F1) |
   | C2 | odtwarzalność | 1, 4 | [plan/07](07-weryfikacja.md) tematy 2, 3 | nie zmierzono | F5, F6, N3, N4, N10 |
   | C3 | dostępność | 8 (Grafana/Mimir, wybór autora z 2026-12-08, bez sondy spoza klastra) | [plan/07](07-weryfikacja.md) temat 6 | nie zmierzono; Mimir trzyma 90 dni | N7, F9 |
   | C4 | trwałość danych | 2, 3 | [plan/07](07-weryfikacja.md) tematy 4, 5 | nie zmierzono | F7, F8, N5, N6 |
   | C5 | bezpieczeństwo dostępu | 7 | [plan/07](07-weryfikacja.md) temat 7 | nie zmierzono | F2–F4, N8 (też N2) |
   | C6 | koszt ≤ 2 × subskrypcje | 5, 6 | [plan/08](08-koszty.md) tematy 2, 6, 7 | 5 zmierzony (31 dni, 84,85 kWh, 113,9 W) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1]; 6 bez faktur i bez koszyka | N9 (też F1) |
   | C7 | człon tytułu: IaC | 1, 4 | [plan/07](07-weryfikacja.md) tematy 2, 3 | nie zmierzono | F5, F6 |
   | C8 | człon tytułu: częściowa repatriacja | 6 i tabele [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.1–4.2] | [plan/08](08-koszty.md) temat 6 | zamienniki potwierdzone w repo; abonamenty [nieznane] | F1 |

6. Wykonalność przed terminem [wniosek z §6 i plan/07]: pomiar 5 już jest; 4 i 7 to godziny pracy; 1–3 wymagają testu S1 albo S2 z przestojem; 8 wymaga eksportu z Mimira przed upływem 90 dni i wyłączenia okien testów. Element problemu bez kryterium (dziś C1: procedura w [plan/07](07-weryfikacja.md) temat 1, kryterium nieustalone) zostaje bez odpowiedzi.
7. Oba człony tytułu: IaC sprawdzają pomiary 1 i 4 (odbudowa z gita, dryf); częściową repatriację pomiar 6 i podział „co w domu, co w chmurze” [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2]. Rola IaC (środek do odtwarzalności czy cel sam w sobie) jest otwarta w „Ustaleniach autora”.
8. Hipoteza: dobrowolna. Jeśli będzie, musi wskazać pomiar z mapy i próg ustalony przed pomiarem.

Pułapki:
- problem i cel tym samym zdaniem;
- element problemu bez pomiaru albo z pomiarem, którego nie da się zrobić przed terminem;
- [wniosek] z KB podany jako motyw autora;
- argument z danych firmowych przeniesiony na dom bez zastrzeżenia.

Checklista:
- [ ] Problem zapisany i wyróżniony; każdy jego element ma wiersz w mapie z punktu 5.
- [ ] Problem zgodny z tym, co wstęp mówi o źródle problemu ([plan/01](01-wstep.md) temat 3).

### Temat 2 — hasła: cel, cele szczegółowe, cecha → miara → próg → test

Punkty do napisania:

1. Forma: cel jako zadanie inżynierskie z potrzeby, wyróżniony, kilka wierszy [U1], [U15]; nie opis tego, co już zrobiono [U1]. Cel w słowach autora i kolejność cech są w „Ustaleniach autora”; to notatka robocza, nie tekst pracy.
2. Struktura do wypełnienia (kolejność wierszy jak u autora; kolumny „punkt odniesienia” i „próg” wypełniasz ty):

   | C | Cecha | Co autor powiedział 2026-12-08 | Kandydaci na miarę | Punkt odniesienia w chmurze | Próg | Test |
   | --- | --- | --- | --- | --- | --- | --- |
   | C1 | prywatność | „przede wszystkim” | brak w §6; inwentarz przepływu danych: [plan/07](07-weryfikacja.md) temat 1 pkt 1 | [nieznane] | | [plan/07](07-weryfikacja.md) temat 1 |
   | C2 | odtwarzalność | na drugim miejscu | RTO, czas faz, kroki ręczne, interwencje, kod wyjścia `terraform plan`, liczba aplikacji Synced/Healthy [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8] | [nieznane] | | [plan/07](07-weryfikacja.md) tematy 2, 3 |
   | C3 | dostępność | „ważne do opanowania” | % dostępności, najdłuższa przerwa, z Grafany/Mimira [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8] | SLA usług-odpowiedników: brak w KB | | [plan/07](07-weryfikacja.md) temat 6 |
   | C4 | trwałość danych | „ważne do opanowania” | RPO per rodzina archiwów, odtworzenie z wartościami kontrolnymi, ocena 3-2-1 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 2–3] | deklarowana trwałość usług: brak w KB | | [plan/07](07-weryfikacja.md) tematy 4, 5 |
   | C5 | bezpieczeństwo dostępu | „daje już podejście” | skan portów, żądania bez sesji, macierz NetworkPolicy, zestawienie z NIST SP 800-207 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 7] | nie dotyczy albo [nieznane] | | [plan/07](07-weryfikacja.md) temat 7 |
   | C6 | koszt | ≤ 2 × suma subskrypcji o podobnym efekcie | `r = K_utrz / K_sub` [plan/08](08-koszty.md) temat 1 | koszyk subskrypcji [plan/08](08-koszty.md) temat 6 | 2 | [plan/08](08-koszty.md) temat 7 |

   Wiersze C7 (IaC) i C8 (częściowa repatriacja) sprawdzają te same testy co C2 i C6 (temat 1, punkt 5).
3. Co autor musi rozstrzygnąć w tej strukturze:
   - czy C3 i C4 („ważne do opanowania”) to cele szczegółowe, czy warunki brzegowe;
   - czy C5 („daje już podejście”) dostaje mimo to weryfikację (pomiar 7);
   - czym zmierzyć C1; bez tego cecha numer 1 nie ma wyniku ([plan/09](09-wnioski.md) temat 1, punkt 1).
4. Fakty, które dziś ograniczają osiągalność (do uwzględnienia przy progach, opis w częściach 05, 07, 08):
   - odtwarzalność: ręcznie odtwarza się instalacja Proxmoxa, pule ZFS, mapowania PCI i USB, VM Home Assistanta i router; fundament klastra półautomatycznie [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2];
   - trwałość danych: biblioteka mediów, PVC serwerów gier, VM HA, `/etc/pve` i router nie mają kopii poza domem [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5]; RPO „do ~24 h” to [wniosek] z harmonogramu [tamże];
   - dostępność: monitoring działa w klastrze, który mierzy; metryki Traefika nie widzą awarii przed Traefikiem (łącze, router, DNS) [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8];
   - koszt: według [plan/08](08-koszty.md) tematy 5 i 7 wynik kryterium zależy głównie od wyceny czasu, mniej od energii [wniosek]; skład kosztu i mnożnik 2 są otwarte w „Ustaleniach autora”.
5. Rezultaty (pytanie z [U1]): działający system, procedura odtworzenia, porównanie kosztów; który z nich jest główny, a które pomocnicze? Dla każdego realistyczna ocena, czy da się go osiągnąć przed terminem (temat 1, punkt 6).
6. Stan, którego dotyczy cel: `main` na konkretnym commicie z datą oddania czy cała ewolucja E1–E5? Historia należy do [plan/01](01-wstep.md) i [plan/06](06-implementacja.md) temat 4.

Pułapki:
- cel jako opis zrobionej pracy [U1];
- cel bez kryteriów liczbowych ustalonych przed pomiarem;
- cecha w celu, która nie ma testu (C1), opisana później jak spełniona;
- cel sformułowany inaczej niż zapowiedź we wstępie ([plan/01](01-wstep.md) temat 4).

Checklista:
- [ ] Każda cecha ma miarę, punkt odniesienia, próg i test albo jawne „nie mierzę, bo…”.
- [ ] Wiersze zgodne z tabelą C1–C8 w [plan/09](09-wnioski.md).

### Temat 3 — hasła: zakres, komponenty, wyłączenia

Zasada: każdy element w zakresie ma pomiar z [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6] albo uzasadnienie, dlaczego go nie ma. Kolumnę „W / poza” wypełnia autor. Komponenty pogrupowane; szczegóły w [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md)] (sekcje 2.x) i [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md)] (sekcje 2.x).

| Kandydat | Fakt | Gdzie w KB | Pomiar §6 | Pytanie otwarte | W / poza |
| --- | --- | --- | --- | --- | --- |
| Host Proxmox `carbon`: instalacja, pule ZFS (`rpool`, `Storage`, `SSDStage`), mapowania PCI i USB | ręcznie, poza repo | [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2, wiersz 1]; [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.1–2.2] | 1 (tylko S3), 5 | ręczna warstwa w zakresie czy założenie wstępne? | |
| Konfiguracja hosta Ansiblem: NFS, mergerfs, datasety, tuning ZFS, oszczędzanie energii (hd-idle, TLP, powertop), smartd/ZED | [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml), CI przy pushu na `main` | [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2]; [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.3–2.5, §2.34] | 5 (pośrednio); pomiar 4 obejmuje tylko `terraform plan` i ArgoCD | dodać `ansible-playbook --check` do pomiaru 4? override `Before=pve-guests.service` jest poza playbookiem [B.2] | |
| Klaster Talos z Terraformu (3 VM, moduł `talos-node`) | Talos bez CNI i kube-proxy; Cilium wgrywa ten sam `terraform apply` | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.6–2.7, §2.31]; [KB [historia/05](../../knowledge-base/historia/05-publiczne-wystawienie-i-stan-obecny.md) §9.2] | 1, 4 | wariant testu S1/S2/S3 [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Najpierw] | |
| Sieć klastra: Cilium (CNI, LB-IPAM, L2, NetworkPolicy, Hubble), CoreDNS | Cilium instaluje i aktualizuje Terraform (`kbst/kustomization`, [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)); pule `cilium-lb` przez Argo CD | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.8–2.11] | 1, 7 | | |
| GitOps: ArgoCD app-of-apps, instalowany przez Terraform | `prune`, `selfHeal` na `main`, ponawianie bez limitu | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.12]; [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2] | 1, 4 | | |
| [`Terraform/apps`](../../../../Terraform/apps): konfiguracja aplikacji przez API | stan w OCI | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.33]; [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.12] | 4 | kolejność `pg_restore` Authentika a `terraform apply` [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Dane i kopie] | |
| Dostarczanie zmian: GitHub Actions, Renovate, pre-commit, mise, uv | apply z CI na `main`; CI może paść na blokadzie stanu i nic go nie ponawia | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.35–2.40]; [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.6] | 4 (pośrednio) | element zakresu czy narzędzie pracy? | |
| Wystawienie i dostęp: Traefik, Authentik, CrowdSec, Let's Encrypt, Cloudflare DNS, cloudflare-ddns | od 2026-08-21 tylko tożsamość, bez list IP | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.15–2.17, §2.43, §2.47]; [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.17]; [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §12] | 7 | | |
| Sieć administracyjna: Tailscale (ACL i klucze z Terraformu, operator, exit node na `carbon`) | serwer koordynacji to SaaS | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.18, §2.44]; [KB [technologie/03](../../knowledge-base/technologie/03-siec-i-bezpieczenstwo.md) §7] | 7 (pośrednio) | | |
| Router Mercusys `192.168.1.1` | przekierowania portów, pula DHCP, restart w poniedziałki o 03:00; konfiguracja poza repo | [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.3, B.2, wiersz „Router”] | brak | wyłączenie (punkt 1 niżej) | |
| Sekrety: Bitwarden SM + ESO, korzenie zaufania | `BWS_ACCESS_TOKEN`, stan w OCI, passphrase Borg | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.13, §2.41]; [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.3] | 1 | kopia offline poza Bitwardenem [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Najpierw] | |
| Dane: Longhorn (PVC aplikacji), NFS i statyczne PV (media, pobrane, `personal`) | repliki Longhorna na jednym `rpool` | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.3, §2.14]; [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.1] | 2 | | |
| Kopie: Borg → Hetzner BX11, 4 CronJoby (03:00–04:45) | biblioteka mediów i PVC serwerów gier bez kopii | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.22]; [KB [technologie/04](../../knowledge-base/technologie/04-dane-kopie-sekrety-monitoring.md) §6–7] | 2, 3 | dane celowo bez kopii [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Dane i kopie] | |
| Monitoring: Grafana, Loki, Mimir, Alloy, Promtail, kube-state-metrics, node-exporter, talos-kmsg-shipper | działa w klastrze, który monitoruje | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.23–2.30] | 8 (metoda wybrana przez autora, już nie opcjonalny) | alerty przy awarii całego klastra [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Dane i kopie] | |
| Pozostałe komponenty klastra: Reloader, metrics-server, descheduler, wtyczka GPU Intela z NFD, generic-device-plugin | | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.19–2.22]; [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.23] | brak | tylko w implementacji? | |
| Usługi w chmurze: OCI (stan Terraformu, VPS `compute`), Hetzner, Cloudflare, Tailscale, GitHub, Bitwarden, Google (logowanie), Discord (webhooki) | to, co ma przeżyć awarię domu albo wymaga reputacji i adresu [wniosek] | [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.41–2.48]; [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2] | 6 | Oracle Free Tier czy płatne [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Najpierw] | |
| Poczta wychodząca: Postfix → OCI Email Delivery | skrzynek u siebie nie ma („No self-hosting”) | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.18]; [KB [komponenty-platforma.md](../../knowledge-base/komponenty-platforma.md) §2.48] | brak | | |
| Media: Jellyfin, Seerr, Sonarr, Radarr, Prowlarr, Byparr, qBittorrent, Bazarr, Recyclarr, Decluttarr, arr-coverage-search | zastępuje VOD; od 2024-01-15 [commit [`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5)] | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.1, §2.1–2.11]; [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md)] | 6 (koszt VOD) | temat 4 | |
| Zdjęcia: Immich | zastępuje Zdjęcia Google / Google One, iCloud+ | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.13] | 2, 6 | czy telefony robią kopię także do Google albo iCloud [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Aplikacje i repatriacja] | |
| Pliki: copyparty, clips-sftp | zastępuje Google Drive, Dropbox, OneDrive; brak klienta synchronizacji [wniosek] | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.14–2.15] | 6 | `clips-sftp-state` bez kopii [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5] | |
| DNS: AdGuard Home | zastępuje NextDNS | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.16] | 6 | | |
| VM Home Assistant | zastępuje chmury Tuya i Aqara, Nabu Casa; źródło pomiaru mocy | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.26] | 5 | poza Terraformem i bez kopii w repo; jak robiona jest kopia [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Dane i kopie] | |
| Serwery gier: Pelican z pelican-k8s | zastępuje hosting gier; od 2026-12-01 [commit [`4c6442c`](https://github.com/ThePhaseless/Interstellar/commit/4c6442c)] | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.20] | 6, 7 (porty `25565-25600` omijają Traefika) | PVC serwerów bez kopii, przepadają w S2 [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8]; czy zastąpiły płatny hosting | |
| Pagewire (druk i skan) | nie dotyczy chmury | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.19] | brak | | |
| c-oop | publiczny bez logowania z założenia | [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §2.21] | 7 (wyjątek) | czy opisywać [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Aplikacje i repatriacja] | |
| Koszty: energia, sprzęt, abonamenty | moc zmierzona, reszta bez faktur | [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1, C.4]; [plan/08](08-koszty.md) | 5, 6 | ceny sprzętu, faktura za prąd [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Najpierw] | |
| Historia E1–E3 (compose, k3s w LXC) | | [KB [os-czasu.md](../../knowledge-base/os-czasu.md) §Okresy] | brak | tło we wstępie czy materiał „przed / po”? | |

Punkty do napisania (wyłączenia wynikające z architektury; autor potwierdza):

1. Router:
   - konsumencki Mercusys; przekierowania portów na Traefika (`192.168.1.11`), pula DHCP `192.168.1.180-253` i restart w każdy poniedziałek o 03:00 są ustawione tylko w routerze [plik [`CLAUDE.md`](../../../../CLAUDE.md), Key Gotchas], [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) A.3];
   - w tabeli odtwarzania: brak w repo, ręcznie, bez kopii [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2, B.5];
   - skutek dla pomiarów: awarie łącza i routera są niewidoczne dla metryk Traefika [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6 pkt 8]; restart tygodniowy to przerwa planowa w pomiarze dostępności ([plan/07](07-weryfikacja.md) temat 6).
2. Katastrofa całego domu (S4):
   - według KB „tylko na papierze: lista kroków + czas pobrania danych z Hetznera”; rekomendacja KB: S1 i S2 naprawdę, S3 opisowo albo na zapasowych dyskach, S4 analitycznie [wniosek] [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8];
   - poza domem przetrwają repo, Bitwarden, stan w OCI i kopie u Hetznera [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.3], [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §4.2]; nie przetrwają biblioteka mediów, PVC bez kopii, VM HA, `/etc/pve` i router [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.5].
3. Wysoka dostępność sprzętowa:
   - jeden host fizyczny; trzy węzły Talosa, etcd i repliki Longhorna leżą na tym samym lustrze NVMe `rpool` [commit [`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)];
   - repliki chronią przed utratą jednej VM, przed utratą hosta tylko git i kopie Borg [wniosek] [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.1].
4. Kandydaci na wyłączenia, o których decydujesz ty:
   - S3 (utrata dysków systemowych hosta): test czy tylko opis [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.8];
   - biblioteka mediów bez kopii poza domem: BX11 ma 1 TB, pula ok. 10,77 TiB; odtworzenie to ponowne pobranie przez *arr [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2, B.5];
   - VM HA poza IaC; aplikacje bez związku z chmurą (Pagewire).
5. Pytania do zakresu jako całości:
   - czy odtworzenie kończy się na klastrze przy zdrowym hoście (S2), czy obejmuje host (S3)?
   - czy repatriacja jest w zakresie jako pomiar (koszt przed / po), czy tylko jako opis podziału dom / chmura?
   - czy aplikacje to obciążenie platformy (bez szczegółów), czy osobne elementy repatriacji?

Pułapki:
- element w zakresie bez pomiaru i bez uzasadnienia [U12];
- zakres szerszy niż to, co da się zmierzyć przed terminem (temat 1, punkt 6);
- wyłączenie podane bez powodu albo z powodem z [wniosek] jako decyzją autora.

Checklista:
- [ ] Kolumna „W / poza” wypełniona dla każdego wiersza.
- [ ] Lista „czego praca nie obejmuje” z powodami.

### Temat 4 — hasła: stos mediów, stan prawny, fakty z repo, zastrzeżenie o zakresie

Materiał do noty o celu badawczym albo ograniczeniu zakresu. KB ocenia czynności, nie autora, i nie mówi, co pobrano [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §2, §3]. Pełne omówienie źródeł prawnych, jeśli trafi do pracy: [plan/03](03-przeglad-literatury.md).

Punkty do napisania:

1. Czego dotyczy: Jellyfin, Seerr, Sonarr, Radarr, Prowlarr, Byparr, qBittorrent, Bazarr, Recyclarr, Decluttarr [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §1.1]. Jedyny klient pobierania w repo to qBittorrent z protokołem `torrent`; klienta Usenetu nie ma [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §4.1].
2. Zgodne z prawem według źródeł [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §1.2, §1.6, §2]:
   - użytek osobisty z utworu już rozpowszechnionego, w kręgu osób w związku osobistym (art. 23 ust. 1–2 ustawy o prawie autorskim, Dz.U. 2025 poz. 24); programów komputerowych nie obejmuje (art. 77 ust. 1);
   - kopia własnej płyty bez zabezpieczeń, oglądana przez domowników [wniosek];
   - pobieranie treści udostępnionych legalnie (dystrybucje Linuksa, CC, domena publiczna) [wniosek];
   - same aplikacje: otwarte, ogólnego przeznaczenia (GPL-3.0, GPL-2.0, MIT); art. 118¹ dotyczy urządzeń do obchodzenia zabezpieczeń, a te aplikacje ich nie obchodzą [wniosek].
3. Nierozstrzygnięte [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §1.3, §1.5, §2]:
   - pobieranie z nielegalnego źródła: TSUE C-435/12 ACI Adam, pkt 41 (wyjątek nie obejmuje nielegalnych źródeł) a art. 23 bez wymogu legalności źródła; doktryna podzielona (Gołba, Rodak 2017: wykładnia restrykcyjna; Ślęzak 2022: obejmuje do czasu nowelizacji); polskiego orzeczenia nie znaleziono [nieznane];
   - obejście zabezpieczeń przy kopii prywatnej (rip płyty z AACS albo BD+): art. 79 ust. 6, art. 118¹; Kępiński, Kleban (za Konopczyńską 2013) przeciw Kawecki, Kozieł 2012; w ustawie brak przepisu wykonującego art. 6 ust. 4 dyrektywy 2001/29;
   - biblioteka dla znajomych z grupy `watchers` przez internet: „stosunek towarzyski” z art. 23 ust. 2 czy publiczne udostępnianie (art. 50 pkt 3; „publiczność” w C-610/15 Ziggo, pkt 27); źródła rozstrzygającego nie znaleziono [nieznane];
   - napisy z Bazarra: źródło nieznane [nieznane]; Byparr raczej nie obchodzi „technicznego zabezpieczenia” z ustawy [wniosek, nierozstrzygnięte].
4. Naruszenie bez zgody uprawnionych [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §1.4]:
   - seedowanie to publiczne udostępnienie, także gdy klient wysyła automatycznie (TSUE C-597/19 Mircom, sentencja pkt 1);
   - pobieranie przez BitTorrent zwykle oznacza jednoczesne wysyłanie (SO w Gliwicach, VI Ka 815/13); skazanie z art. 116 ust. 1 za udostępnianie przez p2p (SO Warszawa-Praga, VI Ka 1056/17);
   - ściganie na wniosek pokrzywdzonego (art. 122); odpowiedzialność cywilna (art. 79 ust. 1).
5. Fakty z repo (sprawdzone na `cf37e429`):
   - seedowanie włączone: `Session\GlobalMaxRatio = 2`, `Session\GlobalMaxSeedingMinutes = 10080` (7 dni), `Session\ShareLimitAction = Stop` [plik [`Kubernetes/apps/qbittorrent/scripts/config-init.sh`](../../../../Kubernetes/apps/qbittorrent/scripts/config-init.sh)]; obraz `linuxserver/qbittorrent:5.3.0` [plik [`Kubernetes/apps/qbittorrent/deployment.yaml`](../../../../Kubernetes/apps/qbittorrent/deployment.yaml)];
   - w qBittorrent 5.3.0 domyślny `ShareLimitsMode` to `MatchAny`, czyli torrent staje po pierwszej osiągniętej granicy; repo tego klucza nie ustawia [źródło: [sessionimpl.cpp, release-5.3.0](https://raw.githubusercontent.com/qbittorrent/qBittorrent/release-5.3.0/src/base/bittorrent/sessionimpl.cpp), konstruktor `m_shareLimitsMode`, dostęp 2026-12-08];
   - historia limitów, wszystko 2026-07-21: najpierw ratio 3, 60 minut, akcja `Remove` [commit [`ab5882d`](https://github.com/ThePhaseless/Interstellar/commit/ab5882d)], [commit [`5512bb7`](https://github.com/ThePhaseless/Interstellar/commit/5512bb7)]; potem ratio 2, tydzień, `Stop` [commit [`80d4997`](https://github.com/ThePhaseless/Interstellar/commit/80d4997)]; powód zmiany [nieznane];
   - Sonarr i Radarr usuwają ukończone pobrania z klienta (`remove_completed_downloads = true`) [plik [`Terraform/apps/servarr.tf`](../../../../Terraform/apps/servarr.tf)]; limity per torrent, kategoria i indeks są poza repo [nieznane];
   - VPN: w repo brak (Gluetun, OpenVPN); WireGuard w historii tylko jako tunel VPS → dom i `wg-easy` do zdalnego dostępu; przestrzeń `media` nie ma polityki ruchu wychodzącego, więc ruch idzie z domowego IP [wniosek] [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §3.2]; VPN poza repo, np. na routerze: [nieznane];
   - port 6881 tylko jako ClusterIP, NetworkPolicy wpuszcza do qBittorrenta wyłącznie port 8080; fragmenty i tak wychodzą połączeniami wychodzącymi [wniosek] [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §3.1];
   - indeksy: konfigurowane w UI, nie w Terraformie; ich nazwy stoją w publicznym repo (commity, `Kubernetes/AGENTS.md`) [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §3.3]; [KB [technologie/05](../../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) §2.1] i [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md)] celowo ich nie podają;
   - dostęp do biblioteki: Jellyfin publicznie pod `watch.nerine.dev`, łańcuch `streaming-chain`, bez forward-auth; logowanie OIDC z `allowed_groups = ["watchers", "vips", "admins"]` i `auto_create_users = true` [plik [`Terraform/apps/jellyfin.tf`](../../../../Terraform/apps/jellyfin.tf)];
   - konto w Authentiku może założyć każdy przez Google (`google_enrollment`), ale do Jellyfina wchodzą tylko członkowie tych grup; członkostwo ustawia się w UI, więc repo nie mówi, kto jest w grupach [plik [`Terraform/apps/authentik.tf`](../../../../Terraform/apps/authentik.tf)], [nieznane];
   - Seerr dla tych samych grup; Sonarr, Radarr, Prowlarr, Bazarr i qBittorrent za `private-proxy` z polityką `vips_or_admins`; zapis do `/media` przez copyparty tylko `@admins` [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §3.4].
6. Ścieżka własnych płyt [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §4], [KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §4.2]:
   - rip poza klastrem (MakeMKV, HandBrake); repo nie zawiera żadnego z tych narzędzi;
   - plik trafia do `/Storage/Media/Movies` albo `/TVShows` przez copyparty (tylko admini) albo bezpośrednio na NFS; biblioteki Jellyfina zakłada Terraform;
   - Radarr albo Sonarr przejmuje plik (Manual Import, Library Import), nazwy ustawia Recyclarr, Jellyfin odświeża bibliotekę po powiadomieniu (`update_library = true`); wyszukiwanie w indeksach nie jest wtedy potrzebne [wniosek];
   - czy Radarr i Sonarr działają w ogóle bez indeksu i klienta pobierania, wiki nie mówi [nie potwierdzono];
   - HandBrake nie obchodzi zabezpieczeń; MakeMKV czyta płyty z AACS i BD+, więc wchodzi w spór z punktu 3; płyty bez zabezpieczeń są poza sporem [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §4.1];
   - czy autor tak robi: [nieznane].
7. Powiązania z innymi częściami [wniosek]:
   - trwałość danych: biblioteka mediów nie ma kopii, a jej odtworzenie to ponowne pobranie przez *arr (RPO = cała biblioteka, RTO = czas pobierania) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) B.2, B.5]; wyłączenie stosu z zakresu wyłącza też tę ścieżkę odtworzenia;
   - koszt: to, czy VOD trafia do `K_sub`, zależy od tego, czy zamiennik liczy się tylko dla treści z legalnych źródeł (pytanie 6 do promotora niżej); wpływa na koszyk w [plan/08](08-koszty.md) tematy 6–7.
8. Jak inne teksty ujmują zastrzeżenia (wzorce, bez gotowych zdań) [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §5]:
   - neutralność wobec sporu i opis tego, co autorzy zrobili, a czego nie (Chothia i in. 2012, „Ethical Statement”);
   - oddzielenie narzędzia od sposobu użycia (README Fishbowl, EULA MakeMKV);
   - Jellyfin zakazuje rozmów o źródle treści; praca musi pokazać, skąd biorą się dane, więc ten wzorzec nie pasuje;
   - w wytycznych uczelni zastrzeżeniu najbliżej do „czego praca nie obejmuje” [U1], [U2]; [Z100] nie wymaga punktu o prawie ani etyce [wniosek];
   - pracy dyplomowej z takim zastrzeżeniem nie znaleziono [nieznane].
9. Do promotora [KB [media-prawo-i-etyka.md](../../knowledge-base/media-prawo-i-etyka.md) §6]:
   1. *arr i qBittorrent w zakresie, tylko technicznie czy wcale?
   2. czy praca podaje nazwy indeksów z publicznego repo, czy wskazuje repo tylko na konkretnym commicie albo bez historii?
   3. stanowisko w sporze o źródło i o zabezpieczenia czy tylko odnotowanie sporu ze źródłami?
   4. czy opisywać konfigurację seedowania i brak VPN?
   5. czy grupa `watchers` spoza domu mieści się w art. 23 ust. 2?
   6. czy repatriację VOD liczyć tylko dla legalnych źródeł, np. własnych płyt?
   7. czy wydział oczekuje osobnego punktu o aspektach prawnych i etycznych?

Pułapki:
- ocena czynności przeniesiona na autora; repo nie pokazuje, co pobrano;
- stanowisko w sporze zajęte przed decyzją promotora; jedna strona doktryny bez drugiej;
- zastrzeżenie sprzeczne z faktami z repo (seedowanie jest włączone, VPN w repo nie ma);
- nazwy indeksów w pracy bez decyzji z punktu 9.2.

Checklista:
- [ ] Decyzja promotora w pytaniach 9.1, 9.3 i 9.7 przed napisaniem noty.
- [ ] Każdy fakt w nocie ma źródło: przepis, wyrok, plik albo commit.

## Rysunki i tabele do przygotowania

- Tab. „cecha → miara → punkt odniesienia → próg → test” (temat 2), zgodna z tabelą C1–C8 w [plan/09](09-wnioski.md).
- Tab. „element zakresu → wymaganie → pomiar → kryterium” (temat 3, po decyzjach autora).
- Ewentualnie schemat granic: dom, chmura, poza zakresem.

## Czego brakuje (pomiary, odpowiedzi autora)

- Pomiary 1–4, 6–8 [KB [struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §6]; pomiar 5 jest (31 dni, 113,9 W) [KB [odtwarzanie-i-koszty.md](../../knowledge-base/odtwarzanie-i-koszty.md) C.1], [plan/08](08-koszty.md) temat 2.
- Miara i kryterium prywatności (procedura jest w [plan/07](07-weryfikacja.md) temat 1).
- Punkty odniesienia po stronie chmury (SLA, deklarowana trwałość) ze źródłem: brak w KB.
- Progi RTO, RPO, kroków ręcznych, SLO ([plan/04](04-zalozenia-wymagania-technologie.md) N3, N5, N4, N7).
- Skład kosztu, wycena czasu, mnożnik 2, wybór koszyka ([plan/08](08-koszty.md) tematy 1, 5, 6).
- Odpowiedzi o abonamentach, motywie IaC, wariancie testu i *arr [KB [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md) §Najpierw, §Platforma].

## Pułapki całej części

- Brak zdefiniowanego problemu badawczego, wymaganego przez [Z100] §1 ust. 2 pkt 2.
- Cel jako opis wykonanej pracy zamiast zadania z potrzeby [U1].
- Element zakresu bez weryfikacji; recenzenci zarzucają brak weryfikacji i wyniki bez interpretacji [U12].
- Zakres szerszy niż to, co da się zmierzyć przed terminem (dostępność: eksport z Mimira przed upływem 90 dni, §6 pkt 8).
- Powtórzenie wstępu w celu i zakresie [DOD].

## Checklista przed oddaniem tej części

- [ ] Problem badawczy zapisany i wyróżniony.
- [ ] Cel na kilka wierszy, wyróżniony w tekście [U1], [U15].
- [ ] Każdy element w zakresie ma pomiar z §6 albo jawne uzasadnienie jego braku.
- [ ] Lista „czego praca nie obejmuje” z powodami.
- [ ] Kryteria sukcesu ustalone przed pomiarami.
- [ ] Nota o stosie mediów uzgodniona z promotorem albo stos wyłączony z zakresu.
- [ ] Promotor potwierdził, że kod IaC spełnia wymóg [DOD] o oprogramowaniu jako głównym elemencie ([struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 4).
- [ ] Nowy plik `chapters/<nazwa>.md` i linia `\include` w `main.tex`, jeśli cel i zakres są osobnym rozdziałem ([struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §9).
- [ ] Wnioski ([plan/09](09-wnioski.md)) odnoszą się do każdego punktu celu.

## Od ciebie

Tylko decyzje i odpowiedzi, które znasz ty. Kursywą miejsce w [pytania-do-autora.md](../../knowledge-base/pytania-do-autora.md), jeśli pytanie tam jest.

1. Brzmienie problemu badawczego: który kandydat z mapy w temacie 1 jest główny, a które poboczne? Czy praca ma hipotezę? *Brak w pytania-do-autora.md.*
2. Czym zmierzysz prywatność (kryterium) i z czym porównasz ją w chmurze? Procedura testu jest w [plan/07](07-weryfikacja.md) temat 1. *Brak w pytania-do-autora.md; to samo w [plan/09](09-wnioski.md) „Od ciebie”.*
3. Punkt odniesienia i próg dla każdej cechy: docelowe RTO, RPO dla klas danych, dopuszczalna liczba kroków ręcznych, SLO dostępności. *Brak w pytania-do-autora.md; [plan/04](04-zalozenia-wymagania-technologie.md) N3, N5, N4, N7.*
4. Czy dostępność i trwałość danych to cele szczegółowe, czy warunki brzegowe? Czy bezpieczeństwo dostępu dostaje weryfikację mimo oceny „daje już podejście”? *Brak w pytania-do-autora.md.*
5. Koszt: czy amortyzacja wchodzi do kosztu, jak wyceniasz swój czas (stawka i źródło) albo czy liczysz go osobno w godzinach, skąd mnożnik 2, który koszyk subskrypcji (odpowiedniki czy faktycznie zastąpione)? *Brak w pytania-do-autora.md; [plan/08](08-koszty.md) „Od ciebie”.*
6. Które płatne usługi miałeś, ile kosztowały, z których zrezygnowałeś i kiedy? *Sekcja „Najpierw”.*
7. Rola IaC w celu: środek do odtwarzalności czy cel sam w sobie? Co w lipcu 2025 przesądziło o przejściu na IaC? *Sekcja „Platforma”.*
8. Główny rezultat (system, procedura odtworzenia, porównanie kosztów) i commit `main`, którego dotyczy cel. *Brak w pytania-do-autora.md.*
9. Kolumna „W / poza” w tabeli z tematu 3, w tym S2 czy S3, VM HA, Pelican, c-oop, Pagewire. *Sekcje „Najpierw” (wariant testu) i „Aplikacje i repatriacja”.*
10. Jak przedstawić Sonarra, Radarra, Prowlarra i qBittorrenta: automatyzacja legalnych źródeł, opis czysto techniczny czy pominięcie? *Sekcja „Najpierw”.*
11. Czy w bibliotece są pliki zgrane z własnych płyt i jak je dodajesz? Ile osób jest w grupie `watchers`? *Pierwsze: brak w pytania-do-autora.md ([KB [komponenty-aplikacje.md](../../knowledge-base/komponenty-aplikacje.md) §5, pytanie 13); drugie: sekcja „Aplikacje i repatriacja”.*
12. Czy telefony domowników robią kopię zdjęć także do Google albo iCloud? Wpływa na prywatność i na repatriację zdjęć. *Sekcja „Aplikacje i repatriacja”.*
13. Do promotora, nie do ciebie: pytania 1–7 z tematu 4 punkt 9 oraz to, czy kod IaC spełnia wymóg [DOD] „oprogramowanie głównym elementem pracy” [[struktura-pracy.md](../../knowledge-base/struktura-pracy.md) §8 pkt 4].
