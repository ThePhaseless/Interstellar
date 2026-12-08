# Ściąga: Cel i zakres pracy (element 9 w struktura-pracy.md §2)

- Rola tej części (hasła): problem badawczy; cel jako zadanie inżynierskie; granice pracy; punkt odniesienia dla wniosków (plan/09).
- Wymagania:
  - [Z100] §1 ust. 2 pkt 2: praca inżynierska „ma zdefiniowany problem badawczy oraz może zawierać hipotezę badawczą”; teza niewymagana, hipoteza obowiązkowa tylko w pracy magisterskiej ([Z100] §1 ust. 3 pkt 2)
  - [Z100] §7: cel i zakres to osobny element pracy
  - [U1], [U15]: cel to zadanie inżynierskie wynikające z potrzeby, wyróżnione w tekście, na kilka wierszy
  - [U1], [U2]: zakres to oczekiwane rezultaty, granice zadania i to, czego praca nie obejmuje
  - [DOD]: problem postawiony we wstępie, rozwiązany w pracy; wnioski odnoszą się wprost do celu
- Orientacyjna objętość: patrz plan/README.md §2

Ta ściąga celowo nie zawiera celu ani problemu. Są tu pytania, które trzeba rozstrzygnąć, zanim autor je sformułuje.

## Tematy, w kolejności

### Temat 1 — hasła: problem, pomiar, hipoteza
Pytania:
- Jaki stan sprzed projektu jest punktem odniesienia? (materiał: [KB historia/02 §5], [KB os-czasu.md §Okresy])
- Który kandydat z listy „Materiał” niżej jest problemem głównym, a które są poboczne? Na jakiej podstawie?
- Która właściwość systemu ma zostać sprawdzona pomiarem? (lista pomiarów: [KB struktura-pracy.md §6])
- Czy problem da się postawić jako pytanie z odpowiedzią mierzalną? Który pomiar z §6 by na nie odpowiadał?
- Czy praca ma hipotezę (opcjonalna)? Jeśli tak, który pomiar z §6 ją weryfikuje?
- Jak problem łączy oba człony tytułu: IaC i częściową repatriację?

Materiał:
- słabe punkty ery compose (ręczne kroki, dryf, brak IaC, brak kopii i monitoringu, jeden host), oznaczone [wniosek] [KB historia/02 §5 „Co skłoniło do E3”]
- motyw przejścia na IaC: brak w KB, [KB pytania-do-autora.md §Platforma: „Co w lipcu 2025 przesądziło…”]
- motywy repatriacji z literatury: koszt, kontrola, suwerenność danych, vendor lock-in [KB struktura-pracy.md §5, wiersz „Motywy repatriacji”]

### Temat 2 — hasła: cel, rezultat, kryterium
Pytania:
- Co ma być rezultatem: działający system? metoda odtworzenia? porównanie kosztów? Wszystkie trzy, czy jeden główny i dwa pomocnicze?
- Co jest zmierzalne w rezultacie i jaką wartość autor uzna za „cel osiągnięty” (próg RTO, RPO, liczba kroków ręcznych, wynik `terraform plan`, próg opłacalności)?
- Czy cel dotyczy stanu na dzień oddania (`main` z konkretnym commitem), czy całej ewolucji E1–E5?
- Czy cel brzmi jak zadanie inżynierskie z potrzeby ([U1]), a nie jak opis tego, co już zrobiono?

### Temat 3 — hasła: zakres, granice, wyłączenia
Zasada: każdy element w zakresie ma weryfikację z struktura-pracy.md §6 albo uzasadnienie, dlaczego jej nie ma. Kolumnę „w / poza” wypełnia autor.

| Kandydat | Gdzie w KB | Pomiar z §6 | Pytanie otwarte | W / poza |
| --- | --- | --- | --- | --- |
| Host Proxmox `carbon`: instalacja, pule ZFS | [KB odtwarzanie-i-koszty.md B.2, pierwszy wiersz] (ręcznie, poza repo) | 1 (tylko S3), 5 | Czy ręczna warstwa hosta jest w zakresie, czy to założenie wstępne? | |
| Konfiguracja hosta Ansiblem (NFS, ZFS, prąd) | [KB odtwarzanie-i-koszty.md B.2], [KB technologie/04 §1] | 5 (pośrednio); §6 pkt 4 obejmuje tylko `terraform plan` i ArgoCD | Brak pomiaru dryfu hosta: czy dodać `ansible-playbook --check` do pomiaru 4? | |
| Klaster Talos z Terraformu (3 VM, moduł `talos-node`) | [KB historia/05 §9.2] | 1, 4 | Wariant testu S1/S2/S3 [KB pytania-do-autora.md §Najpierw: „Który wariant testu…”] | |
| GitOps: ArgoCD app-of-apps, bootstrap z fazą 0 Ciliuma | [KB odtwarzanie-i-koszty.md B.2], [KB historia/05 §9.8] | 1, 4 | | |
| `Terraform/apps` (konfiguracja aplikacji przez API) | [KB technologie/02 §3] | 4 | Kolejność `pg_restore` Authentika a `terraform apply` [KB pytania-do-autora.md §Dane i kopie] | |
| Sieć i wystawienie: Traefik, Cilium, router | [KB historia/05 §9.3], [KB technologie/03 §12] | 7 | | |
| Model dostępu: Authentik, CrowdSec, NetworkPolicy | [KB historia/05 §9.4], [KB technologie/03 §12] | 7 | | |
| Sekrety: Bitwarden SM + ESO, korzenie zaufania | [KB odtwarzanie-i-koszty.md B.3] | 1 | Kopia offline poza Bitwardenem [KB pytania-do-autora.md §Najpierw: „Na wypadek utraty domu…”] | |
| Kopie: Borg → Hetzner | [KB technologie/04 §6, §7] | 2, 3 | Dane celowo bez kopii [KB pytania-do-autora.md §Dane i kopie] | |
| Monitoring: Grafana, Loki, Mimir | [KB technologie/04 §9] | 8 (opcjonalny) | Zewnętrzna sonda [KB pytania-do-autora.md §Dane i kopie: „Czy dopuszczasz, że przy awarii całego klastra alerty nie wyjdą…”] | |
| Media: Jellyfin + *arr | [KB technologie/05 §2.1] | 6 (koszt VOD) | Jak przedstawić *arr [KB pytania-do-autora.md §Najpierw: „Jak przedstawić w pracy Sonarr…”] | |
| Zdjęcia: Immich | [KB technologie/05 §2.2] | 2 (kandydat do odtworzenia), 6 | Czy telefony robią kopię także do Google/iCloud [KB pytania-do-autora.md §Aplikacje i repatriacja] | |
| Pliki: copyparty, clips-sftp | [KB technologie/05 §2.3] | 6 | clips-sftp bez kopii [KB technologie/04 §7 „Czego nie ma w kopii”] | |
| DNS: AdGuard Home | [KB technologie/05 §2.4] | 6 (NextDNS) | | |
| VM Home Assistant | [KB technologie/05 §2.5] | 5 (czujnik mocy z HA) | Poza Terraformem i bez kopii w repo [KB odtwarzanie-i-koszty.md B.2]; jak robiona jest kopia [KB pytania-do-autora.md §Dane i kopie] | |
| Serwery gier Pelican | [KB technologie/05 §2.9] | 6 (hosting gier) | Bez kopii Borg; przepadają w S2 [KB odtwarzanie-i-koszty.md B.8]; czy zastąpiły płatny hosting [KB pytania-do-autora.md §Aplikacje i repatriacja] | |
| Pagewire (druk i skan) | [KB technologie/05 §2.6] | brak | Nie dotyczy chmury [KB technologie/05 §4.1] | |
| c-oop | [KB technologie/05 §2.8] | brak | Czy opisywać [KB pytania-do-autora.md §Aplikacje i repatriacja] | |
| Usługi w chmurze (OCI, Hetzner, Cloudflare, Tailscale, GitHub, Google) | [KB technologie/05 §4.2] | 6 | Oracle Free Tier czy płatne [KB pytania-do-autora.md §Najpierw] | |
| Koszty: energia, sprzęt, abonamenty | [KB odtwarzanie-i-koszty.md C.4] | 5, 6 | Ceny sprzętu, faktura za prąd [KB pytania-do-autora.md §Najpierw, §Sprzęt i koszty] | |
| Historia E1–E3 (compose, k3s w LXC) | [KB os-czasu.md §Okresy] | brak | Tło we wstępie czy materiał porównawczy „przed / po”? | |

Pytania do zakresu jako całości:
- Czy zakres obejmuje odtworzenie całego hosta (S3), czy kończy się na klastrze przy zdrowym hoście (S2)? [KB odtwarzanie-i-koszty.md B.8]
- Czy repatriacja jest w zakresie jako pomiar (koszt przed / po), czy tylko jako opis podziału dom / chmura?
- Co świadomie poza pracą: router, katastrofa całego domu (S4 tylko na papierze), wysoka dostępność sprzętowa (jeden host) [KB odtwarzanie-i-koszty.md B.1]?
- Czy aplikacje użytkowe opisać jako obciążenie platformy (bez szczegółów), czy jako osobne elementy repatriacji?

### Temat 4 — hasła: rezultaty, kryteria, pomiary
Pytania:
- Który pomiar z §6 odpowiada któremu rezultatowi? (patrz tabela niżej)
- Które wymagania (funkcjonalne, niefunkcjonalne) z części „założenia metodyczne” weryfikuje każdy pomiar? Wymagań jeszcze nie ma; materiał rozproszony w [KB technologie/03 §12] i [KB odtwarzanie-i-koszty.md B.1]
- Czy kryterium jest liczbą ustaloną przed pomiarem (np. docelowe RTO / RPO, NIST SP 800-34 §3.2.1)?

## Rysunki i tabele do przygotowania
- tabela: element zakresu → wymaganie → pomiar z §6 → kryterium sukcesu (szkielet z tabeli wyżej, po decyzjach autora)
- ewentualnie schemat granic: dom / chmura / poza zakresem

## Czego brakuje (pomiary, odpowiedzi autora)
- wszystkie pomiary z struktura-pracy.md §6 (1–8): żaden nie istnieje [KB struktura-pracy.md §6]
- decyzja o wariancie testu odtworzenia [KB pytania-do-autora.md §Najpierw]
- decyzja o *arr, Pelicanie, HA, c-oop (tabela wyżej)
- odpowiedzi o abonamentach i motywie IaC [KB pytania-do-autora.md §Najpierw, §Platforma]

## Pułapki
- cel jako opis wykonanej pracy zamiast zadania z potrzeby [U1]
- brak zdefiniowanego problemu badawczego, wymaganego przez [Z100] §1 ust. 2 pkt 2
- element zakresu bez weryfikacji: recenzenci zarzucają brak weryfikacji i wyniki bez interpretacji [U12]
- zakres szerszy niż to, co da się zmierzyć przed terminem (sonda dostępności wymaga kilku tygodni, §6 pkt 8; pobór mocy co najmniej 30 dni, §6 pkt 5)
- powtórzenie wstępu w celu i zakresie [DOD]
- brak pliku na tę część: `chapters/` nie ma osobnego rozdziału na cel i zakres [KB struktura-pracy.md §9]

## Checklista przed oddaniem tej części
- [ ] problem badawczy zapisany i wyróżniony
- [ ] cel na kilka wierszy, wyróżniony w tekście [U1], [U15]
- [ ] każdy element w zakresie ma pomiar z §6 albo jawne uzasadnienie jego braku
- [ ] lista „czego praca nie obejmuje” z powodami
- [ ] kryteria sukcesu ustalone przed pomiarami
- [ ] promotor potwierdził, że kod IaC spełnia wymóg [DOD] o oprogramowaniu jako głównym elemencie (struktura-pracy.md §8 pkt 4)
- [ ] nowy plik `chapters/<nazwa>.md` i linia `\include` w `main.tex`, jeśli cel i zakres są osobnym rozdziałem (struktura-pracy.md §9)
- [ ] wnioski (plan/09) odnoszą się do każdego punktu celu
