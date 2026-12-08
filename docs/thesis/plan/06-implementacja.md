# Ściąga: Implementacja (część „omówienie wyników”: realizacja projektu)

- Rola tej części (hasła): kolejność budowy; kluczowe fragmenty konfiguracji i kodu; problemy i rozwiązania; podział: praca autora a gotowe narzędzia.
- Wymagania: [U1, U15]: tylko fragmenty kluczowe i własne rozwiązania, pełny kod w załączniku; [U13]: rysunki i listingi razem najwyżej 25% pracy; [U12, U13]: wyraźny podział praca autora / cudze narzędzia; [DOD]: na Informatyce oprogramowanie „powinno być głównym elementem pracy” (czy IaC to spełnia, ustala promotor [struktura-pracy.md §8 pkt 4]) [struktura-pracy.md §3, §4].
- Orientacyjna objętość: patrz plan/README.md §2
- Limit [U13]: rysunki i listingi razem najwyżej 25% całej pracy, wspólnie z projektem.

## Tematy, w kolejności

### Temat 1 — hasła: repozytorium, katalogi, narzędzia, lintery
- Pytania: jak repo dzieli odpowiedzialność między `Terraform/`, `Terraform/apps/`, `Ansible/`, `Kubernetes/bootstrap/`, `Kubernetes/apps/`? Jak zapewniono powtarzalne narzędzia (mise, uv) i kontrolę przed commitem (pre-commit, lintery)?
- Fakty: mapa narzędzie → warstwa [KB technologie/02 §1]; Kustomize z `helmCharts:` zamiast `helm install`, adres NFS przez `replacements` [KB technologie/02 §5], [plik `Kubernetes/kustomization.yaml`]; devcontainer → Nix flake → mise [KB technologie/02 §2, §10].
- Brak w KB: powód przejścia Nix → mise [pytania-do-autora.md „IaC i CI”].

### Temat 2 — hasła: bootstrap, kolejność, kroki ręczne
Uwaga: bootstrap od zera.
- Pytania: dlaczego kolejność jest wymuszona i co się stanie, gdy ją złamać? Które kroki są automatyczne, które ręczne? Gdzie bootstrap odstępuje od czystego GitOps i dlaczego?
- Fakty, kroki:
  1. Stacja robocza: `mise install`, `.env` z `BWS_ACCESS_TOKEN`, `source scripts/setup-env.sh` [KB odtwarzanie-i-koszty.md §B.4 krok 0].
  2. Ręcznie: Proxmox na ZFS, pule, mapowania PCI `gpu` i USB `Zigbee`, token API [KB odtwarzanie-i-koszty.md §B.4 kroki 2–3].
  3. Ansible `setup-proxmox.yaml` (NFS, mergerfs, tuning ZFS) [plik `Ansible/setup-proxmox.yaml`].
     Ręcznie, poza playbookiem: override systemd `nfs-server.service.d` z `Before=pve-guests.service`, bo NFS musi wstać przed VM [KB odtwarzanie-i-koszty.md §B.4 krok 5], [plik `CLAUDE.md`, gotcha „NFS server must start before VMs”]. Pytanie: dlaczego ten krok nie jest w playbooku?
  4. `terraform apply` (VM, obrazy Talos z Image Factory, konfiguracja maszyn, bootstrap etcd), przy odbudowie `-var talos_upgrade_gates=false` [KB odtwarzanie-i-koszty.md §B.4 krok 6].
  5. Faza 0: Cilium renderowany `kustomize build --enable-helm`, `yq` dopisuje adnotację `argocd.argoproj.io/tracking-id`, `kubectl apply --server-side`; do tego czasu węzły `NotReady` [plik `SETUP.md`, krok E], [KB technologie/02 §6].
  6. Fazy 1–4: `scripts/apply-kubernetes.sh` warstwami (`cilium-lb`, Reloader, Longhorn, ESO dwa razy, Traefik, CrowdSec, Tailscale…); 16 wywołań skryptu w krokach E–H [KB odtwarzanie-i-koszty.md §B.4 krok 8].
  7. Aplikacje, `Terraform/apps` przez `scripts/port-forward-apps.sh`, na końcu ArgoCD `app-of-apps` [KB odtwarzanie-i-koszty.md §B.4 krok 9], [plik `SETUP.md`, kroki F–H].
- Do pokazania: liczba kroków ręcznych (wejście do weryfikacji) [struktura-pracy.md §6 pkt 1].
- Sprzeczność w źródłach: ostrzeżenie `SETUP.md` (ArgoCD usunie Cilium przy złej rewizji) a `Prune=false,Delete=false` na obiektach Cilium [KB odtwarzanie-i-koszty.md §B.4 krok 8].

### Temat 3 — hasła: ewolucja, okresy E1–E5, uzasadnienia
Uwaga: krótko, nie kronika.
- Pytania: które słabości poprzedniego etapu usunął następny? Co z tego da się udowodnić commitem, a co jest tylko wnioskiem?
- Fakty:
  - E1–E2: docker-compose, push-to-deploy przez Tailscale SSH [KB technologie/02 §11 „Porównanie…”].
  - E3: Terraform + Ansible, k3s w uprzywilejowanym LXC `nickel` (izolacja prawie wyłączona), manifesty z kompose, `kubectl apply` z CI bez prune i bez wykrywania dryfu [KB historia/03 §2.5, §3.1, §6].
  - E4: Talos w VM, ArgoCD app-of-apps, Longhorn, Bitwarden + ESO; budowa na osobnej gałęzi, scalenie 2026-02-26 [KB historia/04 „Streszczenie”].
  - E5: wystawienie bez VPS, NetworkPolicies, Cilium 2026-12-01 w trzech krokach (datapath, faza A obok MetalLB, faza B) [KB historia/05 §3.1, §4.5].
- Plan a realizacja (iSCSI, VLAN, ApplicationSets niezrealizowane) [KB historia/04 §10].
- Brak w KB: motywy przejść compose → k3s i k3s → Talos [pytania-do-autora.md „Platforma”].

### Temat 4 — hasła: listingi, pliki, kod własny
Uwaga: wybrać 4–6, każdy do ~20 linii, reszta w załączniku.

| Plik | Co pokazuje | Dlaczego nieoczywiste | Autor |
| --- | --- | --- | --- |
| `Terraform/modules/talos-node/main.tf` (51 l.) + łańcuch `depends_on` w `Terraform/talos.tf` | aktualizacja węzłów po jednym, bramka `restful_operation` na zdrowie Longhorna co 10 s | `for_each` nie łańcuchuje instancji; odpowiedź na incydent 2026-10-02 [KB historia/05 §5.9] | własne |
| polecenie fazy 0 w `SETUP.md` (`yq … tracking-id`) + `Prune=false,Delete=false` w `Kubernetes/bootstrap/cilium/kustomization.yaml` | bootstrap CNI poza ArgoCD, ale tak, by ArgoCD go przejął | problem „kury i jajka” GitOps [KB technologie/02 §6] | własne (na narzędziach ArgoCD/yq) |
| `Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go` (107 l., z testem `main_test.go`) | zamiana przekierowania Authentika na `401` dla klientów spoza przeglądarki | wtyczka, która się nie załaduje, wyłącza wszystkie wtyczki Traefika; stąd test w CI `scripts/test-traefik-plugin.sh` [KB historia/05 §9.4] | własne |
| `Kubernetes/bootstrap/argocd/patches/argocd-cm.yaml` (reguła zdrowia w Lua) | `app-of-apps` Degraded, gdy któryś zasób nie jest Synced | jedna `Application` na całe repo ukrywa stan zasobów [KB technologie/02 §6] | własne |
| `Kubernetes/apps/media-backup/scripts/media-backup-orchestrator.sh` (190 l.) | kopia PVC RWO przez Job przypięty do węzła poda, wybór po etykiecie | CronJob nie zamontuje RWO z kilku węzłów [KB historia/04 §9G] | własne |
| `scripts/netpol-matrix.sh` (272 l.) | macierz wolno/nie wolno przed i po zmianie datapathu, porównanie `diff` | test regresji polityk sieciowych przy zmianie CNI [KB historia/05 §4.5] | własne |
| `Kubernetes/bootstrap/cilium-lb/pools.yaml` + `l2-announcement-policy.yaml` | dwie pule, osobny VIP gier, wyłączenie ogłaszania etykietą | DSR i prawdziwe IP dla UDP [KB historia/05 §4.5] | konfiguracja cudzego narzędzia |
| `Terraform/secrets.tf` / `Terraform/hetzner.tf` | `random_password` → Bitwarden z `ignore_changes`, `prevent_destroy` | sekrety generowane bez trafiania do repo [KB odtwarzanie-i-koszty.md §B.2] | konfiguracja |
| `scripts/tailscale-release-hostname.sh` (84 l.) | zwolnienie nazwy przed ponowną rejestracją | kolejność ma znaczenie, bo Tailscale używa ponownie ID węzła [CLAUDE.md, gotcha Tailscale]; ograniczenie: nie kasuje najnowszego rekordu, więc tuż po zniszczeniu VM sam nazwy nie zwolni [plik skryptu], [plan/07 krok 5a] | własne |

- Przed wyborem: sprawdzić stan pliku na commicie, który praca opisuje; liczby linii z `wc -l` na `20e95910`.

### Temat 5 — hasła: problemy, przyczyny, poprawki, lekcje
Uwaga: wybór 7, każdy: objaw, przyczyna, poprawka, lekcja.
1. Cilium bez przerwy w sieci: faza 0, stempel ArgoCD, kontroler ArgoCD na 0 replikach, `Prune=false`, zakleszczenie operatora przy wszystkich węzłach w cordon [KB historia/05 §4.5], [CLAUDE.md, gotchas Cilium], [KB odtwarzanie-i-koszty.md §B.4 ryzyka].
2. Rolling upgrade Talosa i moduł `talos-node` (2026-10-02: dwa wolumeny w fault) [KB historia/05 §5.9].
3. Pasma priorytetów kubeleta kładą wszystkie węzły naraz (2026-08-19); AdGuard pada z klastrem, Terraform nie rozwiązuje backendu [KB historia/05 §5.7], [CLAUDE.md, gotcha `shutdownGracePeriodByPodPriority`].
4. Globalne parametry ZFS pod uśpienie HDD spowalniają etcd na NVMe (256 MiB → sync 0,4 s) [KB historia/05 §5.3], [CLAUDE.md, gotcha ZFS write-throttle].
5. NetworkPolicy bez egzekwującego CNI nic nie robi; port poda, nie Service; koszt logów kube-network-policies ~98% ingestu Lokiego [KB historia/05 §4.3].
6. CrowdSec „na ślepo” pół roku (`DISABLE_AGENT=true`), potem chart losujący sekret LAPI i brak zbieżności ArgoCD [KB historia/04 §9C, §11], [CLAUDE.md, gotchas CrowdSec].
7. Pula pobierania mergerfs NVMe + HDD: łańcuch 11 kroków (rename a uchwyty NFS, pliki rzadkie i `compression=zle`, `minfreespace`) [KB historia/05 §5.2], [plik `docs/ssd-download-pool.md`].
- Odłożone do części o odtwarzaniu: kolizja IP talos-3 przez DHCP [KB historia/05 §5.4], utrata danych przez odtworzenie app-of-apps [KB historia/04 §9B], pętla restartów węzła GPU [KB historia/04 §9D].
- Pytanie przekrojowe: czy coś łączy te przypadki, a jeśli tak, co? Jaką lekcję autor z nich wyciąga? Materiał (wnioski autora KB, oznaczone [wniosek], nie autora projektu): [KB historia/05 §8], [KB historia/04 §9C].

### Temat 6 — hasła: wkład własny, cudze narzędzia, autorstwo
- Pytania: co autor napisał od zera, co tylko skonfigurował, a co przejął bez zmian? Jak to oznaczyć w tekście i w załączniku?
- Własne (dowód w repo): moduł `talos-node`, wtyczka `authentik-challenge`, reguła Lua ArgoCD, skrypty w `scripts/` i `Kubernetes/apps/*/scripts/`, polecenie fazy 0, struktura repo i całość konfiguracji, `Key Gotchas` jako dziennik diagnoz [pliki j.w.].
- Najpewniej własne, poza repo (KB: [wniosek] z przestrzeni nazw): provider Terraform `ThePhaseless/jellyfin`, preset `ThePhaseless/renovate-config`, obrazy Pagewire, c-oop, Byparr [KB technologie/02 §3, §8], [KB technologie/05].
- Cudze: Talos, Kubernetes, Cilium, ArgoCD, Longhorn, Traefik, Authentik, CrowdSec, ESO, Borg, charty Helm, providery `devopsarr/*`, `gmichels/adguard`, `goauthentik/authentik` [KB technologie/02 §3].
- Brak w KB (pytania): autorstwo providera Jellyfin [pytania-do-autora.md „IaC i CI”]; związek z pelican-k8s [pytania-do-autora.md „Aplikacje i repatriacja”]; do czego c-oop [KB historia/05, pyt. 8]; udział agentów AI w diagnozach i commitach (trailer `Claude-Session`) [pytania-do-autora.md „Narzędzia”]; czy kod IaC spełnia wymóg [DOD] [struktura-pracy.md §8 pkt 4].
- GSI: jeśli agent AI współtworzył kod lub diagnozy, oznaczenie według [Z93] §4 ust. 4 i [PO9] [struktura-pracy.md §7].

## Rysunki i tabele do przygotowania

1. Rys. kolejności bootstrapu: kroki 0–11 z zaznaczeniem ręczne / półautomatyczne / automatyczne i zależności (Cilium przed ArgoCD, aplikacje przed `Terraform/apps`). Dane: `SETUP.md`, [KB odtwarzanie-i-koszty.md §B.4].
2. Rys. osi ewolucji E1–E5 (model wdrożeń, orkiestrator, wejście z internetu), jeden pasek, bez dat dziennych. Dane: [KB os-czasu.md], [KB technologie/02 §11 „Porównanie…”].
3. Rys. sekwencji aktualizacji węzła z bramką Longhorna (cordon → drain → upgrade → bramka → następny węzeł). Dane: `Terraform/modules/talos-node/main.tf`, `Terraform/talos.tf`.
4. Opcjonalnie rys. migracji na Cilium w trzech krokach (datapath, faza A, faza B). Dane: [KB historia/05 §4.5], PR #791, #796, #797.
5. Tab. problemów i rozwiązań (7 wierszy: objaw, przyczyna, poprawka, commit).
6. Tab. wkładu: element, własne / konfiguracja / cudze, plik.
7. Listingi: 4–6 z tematu 4; każdy z podpisem „plik, commit, linie”.

## Czego brakuje (pomiary, odpowiedzi autora)

- Czas i liczba kroków ręcznych pełnego bootstrapu (pomiar z testu odbudowy) [struktura-pracy.md §6 pkt 1].
- Motywy przejść między etapami i wyboru narzędzi [pytania-do-autora.md „Platforma”, „IaC i CI”].
- Autorstwo providera Jellyfin, pelican-k8s, Pagewire, c-oop [pytania-do-autora.md „IaC i CI”, „Aplikacje i repatriacja”].
- Udział GSI w kodzie i diagnozach [pytania-do-autora.md „Narzędzia”].
- Przyczyna restartów węzła GPU (dwie wersje w źródłach) [pytania-do-autora.md „Incydenty”].

## Pułapki

- Zrzut kodu zamiast wybranych fragmentów; przekroczenie 25% na rysunki i listingi [U13].
- Listing konfiguracji, który wygląda jak przykład z dokumentacji narzędzia: brak wartości dodanej [U1, U2].
- Brak granicy między kodem autora a chartami i providerami [U12, U13].
- Historia commit po commicie zamiast wyboru zdarzeń, które uzasadniają projekt.
- Opis incydentu bez lekcji albo z przyczyną, którą repo później sprostowało (Orange 80/443, OOM Flannela) [KB historia/05 §8], [KB historia/04 §11].
- Powtórzenie opisu architektury z części o projekcie [DOD].
- Wpisanie [wniosek] z KB jako faktu.

## Checklista przed oddaniem tej części

- [ ] Każdy listing ma plik, commit i zakres linii, i jest krótszy niż ok. 20 linii.
- [ ] Udział rysunków i listingów w całej pracy policzony (≤ 25%).
- [ ] Tabela wkładu oddziela kod własny od konfiguracji i od cudzych narzędzi.
- [ ] Kolejność bootstrapu zgadza się z `SETUP.md` na opisywanym commicie.
- [ ] Każdy problem ma objaw, przyczynę, poprawkę i dowód (commit lub PR).
- [ ] Pytania o autorstwo i GSI mają odpowiedzi autora.
- [ ] Pełny kod opisany w załączniku (gdzie leży, jaki commit).
