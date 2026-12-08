# Ściąga: Założenia metodyczne (wymagania, założenia, technologie, metoda weryfikacji)

- Rola tej części (hasła): wymagania; założenia; wybory technologiczne z alternatywami; metoda sprawdzenia każdego wymagania.
- Wymagania:
  - [Z100] §7 ust. 1 pkt 1: założenia metodyczne jako osobny element pracy inżynierskiej [KB struktura-pracy §2, wiersz 11].
  - [DOD]: założenia przed rozwiązaniem „nie są częścią opcjonalną”; wszystkie wybory uzasadnione; elementów nie mieszać ani nie powtarzać; rozdział nie może mieć jednego podrozdziału, bez 4. poziomu nagłówków [KB struktura-pracy §2, §3].
  - [U1], [U2]: wymagania funkcjonalne i niefunkcjonalne, ograniczenia, wybór technologii z porównaniem, metoda weryfikacji; opis powszechnych narzędzi „jak w dokumentacji” to zbędna objętość [KB struktura-pracy §4].
  - [U1]: każdy test w weryfikacji powiązany z wymaganiem z tej części [KB struktura-pracy §4, wiersz „Weryfikacja”].
- Orientacyjna objętość: patrz plan/README.md §2
- Plik: dziś częściowo `chapters/technologie.md`; osobny plik zależy od układu ustalonego z promotorem [KB struktura-pracy §8 pkt 1, §9].

## Tematy, w kolejności

### Temat 1 — hasła: wymagania funkcjonalne, kandydaci, pomiary

Wyprowadzone z tego, co projekt robi. Wartość docelowa i zakres wpisuje autor.

| ID | Obszar i pytanie | Fakt w KB, który je uzasadnia | Pytanie do autora (wartość docelowa / zakres) | Pomiar §6 |
| --- | --- | --- | --- | --- |
| F1 | dostęp z internetu: czy każdy host wymaga uwierzytelnienia i z jakimi wyjątkami? | droga żądania: Traefik → CrowdSec → Authentik (forward-auth lub OIDC) [KB technologie/03 §12.1]; od 2026-08-21 brak ograniczeń po IP, tylko tożsamość [KB technologie/03 §12.2] | które hosty w zakresie? co z wyjątkami (`/public` copyparty, apeks, `auth.`, trasy pod-pod w Pelicanie) [KB technologie/03 §12.2]? | 7 |
| F2 | uprawnienia: czy dostęp ma zależeć od grup użytkowników? | grupy `admins`, `vips`, `watchers`, `writers`, `photos`, `gamers`; kafelki z powiązań polityk [KB technologie/03 §8.4] | ilu użytkowników? brak w KB → [pytania-do-autora, Aplikacje i repatriacja: „Ile osób poza Tobą…”] | 7 |
| F3 | administracja: którędy ma iść dostęp administracyjny (API K8s, Talos, Proxmox, SSH)? | Tailscale: API-proxy, porty 50000, 22/8006 [KB technologie/03 §12.3] | czy panele WWW (ArgoCD, Longhorn, Grafana) za Authentikiem to świadomy wyjątek od tej reguły [KB technologie/03 §12.3]? | 7 |
| F4 | zamienniki usług chmurowych: które usługi mają zostać zastąpione? | tabela 4.1 [KB technologie/05 §4.1] | które usługi są w zakresie pracy? co z *arr → [pytania-do-autora, Najpierw: „Jak przedstawić w pracy Sonarr…”] | 6 |
| F5 | odtwarzanie konfiguracji: która część platformy ma się odtwarzać z repozytorium? | tabela warstw odtwarzanych z gita [KB odtwarzanie-i-koszty B.2] | które warstwy muszą być automatyczne, a które mogą zostać ręczne (Proxmox, pule ZFS, router)? | 1, 4 |
| F6 | kopie danych: które dane mają mieć kopię poza domem? | Borg → Hetzner, 9 CronJobów [KB odtwarzanie-i-koszty B.5], [KB technologie/04 §6] | które dane celowo bez kopii? → [pytania-do-autora, Dane i kopie: „Które dane są celowo bez kopii…”] | 2, 3 |
| F7 | powiadomienia: o jakich awariach (kopie, dyski) system ma powiadamiać? | alert „Backup Not Succeeding” (>36 h), ZED/smartd → Discord [KB technologie/04 §6, mapa warstwy danych] | wymaganie czy tylko cecha? brak pomiaru w §6 → czy dopisać test alertu? | brak |

### Temat 2 — hasła: wymagania niefunkcjonalne, kandydaci, wartości docelowe

| ID | Obszar i pytanie | Fakt w KB | Wartość docelowa | Pomiar §6 |
| --- | --- | --- | --- | --- |
| N1 | RTO: jaki czas odtworzenia uznajesz za akceptowalny? | brak zapisu testu z czasem [KB technologie/04 §7 „Test odtwarzania”]; scenariusze S1–S4 [KB odtwarzanie-i-koszty B.8] | docelowe RTO: ? brak w KB → [pytania-do-autora, Najpierw: wariant testu S1/S2/S3] | 1 |
| N2 | RPO: jaka utrata danych jest dopuszczalna dla każdej klasy danych? | kopia raz na dobę, RPO do ~24 h [wniosek, KB odtwarzanie-i-koszty B.5] | docelowe RPO dla zdjęć, baz, konfiguracji, mediów: ? brak w KB | 3, 2 |
| N3 | dryf: jaki stan zgodności z repo uznajesz za spełnienie? | auto-apply na `main`, dryf po ręcznych naprawach, CI bez ponowień [KB technologie/02 §3 „Ograniczenia”] | cel: `plan` bez zmian? ile aplikacji ArgoCD Synced/Healthy? | 4 |
| N4 | automatyzacja: ile kroków ręcznych przy odbudowie jest dopuszczalne? | podział automatycznie / półautomatycznie / ręcznie [KB odtwarzanie-i-koszty B.2] | dopuszczalna liczba kroków ręcznych przy odbudowie: ? | 1, 4 |
| N5 | koszt roczny a zastąpione abonamenty: jaki próg uznajesz za spełnienie? | metoda K_dom vs K_chmura [KB odtwarzanie-i-koszty C.4] | górna granica zł/mies.: ? abonamenty → [pytania-do-autora, Najpierw: „Które płatne usługi…”] | 5, 6 |
| N6 | pobór mocy: wymaganie z progiem czy tylko wynik? | 147,4 W → 130,2 W średnio; 110–115 W to plan, nie pomiar [KB odtwarzanie-i-koszty C.1] | cel w W: ? czy to wymaganie, czy wynik uboczny? | 5 |
| N7 | bezpieczeństwo: jaki dostęp anonimowy i jaka segmentacja w klastrze są dopuszczalne? | NetworkPolicy default-deny w 5 przestrzeniach, panele w innych bez polityk [KB technologie/03 §10, §12.1 krok 8] | które przestrzenie nazw muszą mieć segmentację? | 7 |
| N8 | prywatność, kontrola nad danymi: czy to wymaganie, a jeśli tak, jak je sprawdzić? | dane i aplikacje w domu, w chmurze to, co musi przeżyć awarię domu [wniosek, KB technologie/05 §4.2] | czy to wymaganie? które dane nie mogą trafić do chmury (kopie Borg u Hetznera są szyfrowane `repokey` [KB odtwarzanie-i-koszty B.3])? | brak (inwentarz z KB technologie/05 §4) |
| N9 | dostępność: czy przyjmujesz SLO, a jeśli tak, jakie? | brak sondy spoza klastra, monitoring pada razem z klastrem [KB struktura-pracy §6 pkt 8], [KB technologie/04 §9] | SLO: ? brak w KB → [pytania-do-autora, Dane i kopie: „Czy dopuszczasz, że przy awarii całego klastra alerty nie wyjdą…”] | 8 (opcjonalny) |
| N10 | licencje i opłaty: czy brak opłat licencyjnych lub licencja otwarta to kryterium? | BSL Terraform, AGPL Grafana, zamknięty serwer Tailscale [KB technologie/02 §3, technologie/04 §9, technologie/03 §7] | kryterium twarde czy miękkie? epizody OpenTofu sugerują, że nie przeważyło [wniosek, KB technologie/02 §3] | 6 |
| N11 | utrzymywalność (aktualizacje, przypięte wersje): wymaganie czy cecha? | Renovate, auto-merge; podbicie Talosa niezastosowane przez CI [KB technologie/02 §3, §8] | wymaganie czy cecha? | 4 (pośrednio) |

Pytania przekrojowe do wymagań:
- Czy wymagania istniały przed budową, czy są rekonstrukcją ex post? Jak to uczciwie zaznaczyć?
- Które z F/N są celem pracy, a które tylko cechą systemu? (granica z częścią „Cel i zakres”)
- Czy każde wymaganie bez pomiaru (F7, N8) zostaje, czy wypada?

### Temat 3 — hasła: założenia, ograniczenia, granice

| Założenie | Fakt | Pytanie |
| --- | --- | --- |
| jeden host fizyczny | 3 węzły Talos, etcd i repliki Longhorna na jednym `rpool` [KB odtwarzanie-i-koszty B.1] | świadomy kompromis kosztowy czy etap? dlaczego 3 control plane'y → [pytania-do-autora, Platforma: „Dlaczego trzy węzły control-plane…”] |
| ochrona przed utratą hosta tylko przez git + Borg | [KB odtwarzanie-i-koszty B.1] | czy to granica zakresu (S3/S4 tylko analitycznie) [KB odtwarzanie-i-koszty B.8]? |
| łącze domowe z publicznym, dynamicznym IP | wystawienie bez VPS od 2026-08-21, `cloudflare-ddns` [KB technologie/03 §4.3, §5.1] | co z CGNAT w 2024? → [pytania-do-autora, Sieć i dostęp: „Czy łącze domowe… CGNAT”] |
| router konsumencki poza IaC | konfiguracja tylko w opisie [KB technologie/03 §12.1 krok 2], [KB odtwarzanie-i-koszty B.2] | → [pytania-do-autora, Sieć i dostęp: „konfiguracja routera Mercusys… zapisana”] |
| korzenie zaufania w chmurze | Bitwarden, stan w OCI, hasło Borg [KB odtwarzanie-i-koszty B.3] | kopia offline? → [pytania-do-autora, Najpierw: „Na wypadek utraty domu…”] |
| co świadomie zostaje w chmurze | tabela 4.2 [KB technologie/05 §4.2] | motyw logowania tylko przez Google: brak w KB |
| biblioteka mediów bez kopii | 1 TB BX11 vs ok. 10,77 TiB puli [KB odtwarzanie-i-koszty B.5] | → [pytania-do-autora, Dane i kopie: „Które dane są celowo bez kopii…”] |
| darmowe plany dostawców | OCI Always Free 2 OCPU/12 GB od 2026-06-15 [KB technologie/01 §7] | → [pytania-do-autora, Najpierw: „Czy konto Oracle Cloud jest w trybie Free Tier…”] |

Co cytować: NIST SP 800-34 Rev. 1 §3.2.1 (definicje RTO/RPO, do N1/N2); Ruggiero, Heckathorn 2012 (3-2-1, do F6) [KB struktura-pracy §5].

### Temat 4 — hasła: technologie, warstwy, alternatywy, kryteria

Kryteria do wyboru przez autora (z kolumn tabel alternatyw w KB): licencja i jej zmiany, koszt, wymagania zasobowe wobec jednego hosta, stan utrzymania, sterowanie z Terraformu/gita, działanie przy awarii domu, ryzyko dostawcy. Które z nich autor faktycznie stosował: brak w KB.

| Warstwa | Wybrane | Alternatywy w KB | Kryteria widoczne w KB | Motyw autora |
| --- | --- | --- | --- | --- |
| wirtualizacja | Proxmox VE | XCP-ng, ESXi, Hyper-V, bare metal [KB technologie/01 §3] | licencja (AGPL vs subskrypcje Broadcom), KVM+LXC, ZFS | brak w KB → [Platforma: „Kiedy… i dlaczego serwer przeszedł… na Proxmox VE”] |
| OS węzłów | Talos Linux | k3s, kubeadm, Flatcar, RKE2, MicroK8s [KB technologie/01 §4] | niezmienność, API zamiast SSH, wymagania RAM | zapisany: „immutable, API-driven” zamiast „manual configuration” [KB technologie/01 §4, commit `bc91666`]; porównanie → [Platforma: „Dlaczego Talos, a nie…”] |
| orkiestracja | Kubernetes | Docker Compose, Swarm, Nomad [KB technologie/01 §5] | jeden host vs klaster, licencja BSL Nomada, ekosystem | brak w KB → [Platforma: „Co w lipcu 2025 przesądziło…”] |
| IaC provisioning | Terraform (2 rooty, stan w OCI) | OpenTofu, Pulumi, Crossplane [KB technologie/02 §3] | backend stanu `oci`, licencja BUSL vs MPL, provider dla każdej usługi | [wniosek] backend `oci` przeważył nad licencją [KB technologie/02 §3]; potwierdzenie → [IaC i CI: „Dlaczego 2026-02-01 przeszedłeś na OpenTofu…”] |
| konfiguracja hosta | Ansible | Salt, Chef, Puppet/OpenVox, cloud-init, konfiguracja maszyn Talos [KB technologie/02 §4] | bezagentowość, jeden host, licencje binariów | brak w KB (pytania nie ma w pytania-do-autora → dopisać?) |
| manifesty | Kustomize + Helm | sam Helm, Jsonnet/Tanka [KB technologie/02 §5] | wbudowanie w kubectl, gotowe charty | brak w KB, brak pytania |
| GitOps / CD | Argo CD (jedna aplikacja app-of-apps) | Flux CD, push z CI [KB technologie/02 §6] | GUI z SSO, wykrywanie dryfu, poświadczenia poza CI | plan migracji wymienia ArgoCD jako cel, bez porównania [KB technologie/02 §6] → [IaC i CI: „Dlaczego Argo CD, a nie Flux CD?”] |
| CI | GitHub Actions | GitLab CI, Forgejo Actions, Woodpecker [KB technologie/02 §7] | koszt 0 dla repo publicznego, działanie przy awarii domu [wniosek] | brak w KB |
| CNI / LB | Cilium (+ LB-IPAM, L2) | Flannel + kube-network-policies, Calico, MetalLB, kube-vip [KB technologie/03 §6, §10.3] | egzekwowanie NetworkPolicy, DSR z IP klienta po UDP, koszt logów | [wniosek] serwery gier (DSR) [KB technologie/03 §10]; → [Sieć i dostęp: „Dlaczego w 2026-12 przeszedłeś na Cilium…”] |
| ingress | Traefik (IngressRoute) | ingress-nginx (wycofany), Caddy, HAProxy, Gateway API [KB technologie/03 §2] | stan utrzymania, wykrywanie kontenerów w compose, przenośność CRD | brak w KB → [Sieć i dostęp: „Dlaczego pierwotnie wybrałeś Traefika…”] |
| uwierzytelnianie | Authentik | Authelia (używana), oauth2-proxy (19 dni), Keycloak, Zitadel, Pocket ID [KB technologie/03 §8] | forward-auth + OIDC w jednym, grupy, provider Terraform | brak w KB → [Uwierzytelnianie: „Dlaczego 2025-02-12…” i „…oauth2-proxy… zastąpiłeś go Authentikiem”] |
| ochrona przed atakami | CrowdSec + AppSec | rate limit Traefika (usunięty tego samego dnia) [KB technologie/03 §2, §9] | IP klienta, kolekcje | zapisany dla wtyczki bouncera: stary bouncer „unmaintained”, ~200 MB mniej [KB technologie/03 §9] |
| sekrety | Bitwarden SM + ESO | SOPS, Sealed Secrets, Vault, OpenBao, 1Password [KB technologie/04 §8] | brak blobów w publicznym repo, brak serwera do utrzymania, przeżycie awarii klastra [wniosek] | brak w KB → [Dane i kopie: „Dlaczego Bitwarden Secrets Manager…”]; tło: dwa wycieki sekretów do gita [KB technologie/04 §8] |
| storage hosta | ZFS + NFS v4.2 (+ mergerfs) | btrfs, mdadm+ext4, Unraid, SnapRAID [KB technologie/04 §1, §3] | sumy kontrolne, RAIDZ, usypianie HDD | brak w KB → [Dane i kopie: „Dlaczego w 2024-03 zastąpiłeś mdadm…”] |
| storage w klastrze | Longhorn | Rook-Ceph, OpenEBS, local-path, democratic-csi [KB technologie/04 §4] | przeżycie przeniesienia poda; repliki na jednym hoście nie chronią przed awarią hosta [wniosek] | brak w KB → [Dane i kopie: „Dlaczego Longhorn, a nie Rook-Ceph…”] |
| kopie | BorgBackup → Hetzner Storage Box BX11 | restic, Kopia, Velero, Duplicati; cele B2, S3, Glacier [KB technologie/04 §6] | deduplikacja, cena celu za TB, natywny Borg przez SSH | zapisany: deduplikacja i kompresja vs backup Longhorna [KB technologie/04 §6, commit `59a11a8`]; reszta → [Dane i kopie: „Dlaczego Borg z Hetzner Storage Box…”] |
| monitoring | Grafana, Loki, Mimir, Alloy (+ Promtail po EOL) | Prometheus, VictoriaMetrics, Netdata, Uptime Kuma [KB technologie/04 §9] | licencja AGPL vs Apache, jeden dostawca, monitoring spoza klastra | brak w KB → [Dane i kopie: „Dlaczego Mimir i Alloy…”] |
| dostęp administracyjny | Tailscale | WireGuard (używany w E1), Headscale, NetBird, ZeroTier, Cloudflare Tunnel [KB technologie/03 §7] | ACL jako kod, API-proxy do K8s, limity planu Personal | brak w KB → [Sieć i dostęp: „Dlaczego zrezygnowałeś z własnego tunelu WireGuard…”] |

Pytania do tekstu tej sekcji:
- Które kryteria są wspólne dla wszystkich warstw, a które lokalne? Czy da się je wyprowadzić z wymagań F/N (np. F5 → sterowanie z Terraformu)?
- Które wybory były świadome, a które odziedziczone (Traefik od 2024, Flannel jako domyślny w Talosie [KB technologie/03 §10])?
- Który wybór autor dziś oceniłby inaczej i na jakiej podstawie? Fakty do rozważenia: repliki Longhorna na jednym `rpool` [KB odtwarzanie-i-koszty B.1], Promtail po końcu wsparcia [KB technologie/04 §9], oauth2-proxy przez 19 dni [KB technologie/03 §8]; materiał: „Kiedy lepiej wybrać coś innego” w każdej sekcji KB technologie/01–04.
- Ryzyko dostawcy jako kryterium: Broadcom/VMware, HashiCorp → IBM, cięcie Always Free, przejęcie Sidero Labs [KB technologie/01 §4, §9 pkt 5].

Co cytować: Morris, *Infrastructure as Code* (taksonomia deklaratywne/imperatywne, do Terraform/Ansible/Kustomize); OpenGitOps Principles v1.0.0 i Beetz, Harrer 2022 (do Argo CD); NIST SP 800-207 §2.1 (do Authentik + NetworkPolicy); Opara-Martins i in. 2016 (vendor lock-in, do ryzyka dostawcy) [KB struktura-pracy §5].

### Temat 5 — hasła: weryfikacja, pomiary, metoda
Uwaga: hasła z struktura-pracy.md §6.

1. Odbudowa klastra z gita (S1 lub S2): czasy faz, liczba kroków ręcznych, zapis sesji → F5, N1, N4.
2. Odtworzenie danych z Borga (Immich lub Authentik, `pg_restore`): czas, przepustowość, wartości kontrolne → F6, N2.
3. RPO każdej rodziny archiwów (`borg list --last 1`) + lista danych bez kopii → N2, F6.
4. Dryf: `terraform plan -detailed-exitcode` dla obu rootów, stan aplikacji ArgoCD, udział warstw z B.2 → N3, N4, F5.
5. Pobór mocy z HA ≥ 30 dni + kontrola watomierzem 24 h → N6, N5.
6. Tabele kosztów i wrażliwość według C.4 → N5, N10, F4.
7. Bezpieczeństwo: skan portów z `compute`, żądania bez logowania, próba obejścia NetworkPolicy, tabela vs NIST SP 800-207 → F1, F2, F3, N7.
8. Dostępność (opcjonalnie): sonda spoza klastra → N9.

[KB struktura-pracy §6], [KB odtwarzanie-i-koszty B.8, C.4]

Pytania: dlaczego te metody, a nie inne (np. test S3)? Z czym porównać wyniki [U2] (np. [khuedoan/homelab](https://github.com/khuedoan/homelab) [KB struktura-pracy §5])? Kto spoza projektu odtworzy pomiary [U12]?

## Rysunki i tabele do przygotowania

- Tabela wymagań F/N z wartością docelową i numerem pomiaru (szkielet wyżej, wartości od autora).
- Tabela założeń i ograniczeń (sekcja 3).
- Tabela wyboru technologii: warstwa, wybrane, 2–3 alternatywy, kryteria, motyw (sekcja 4, okrojona; licencje i ceny tylko tam, gdzie są kryterium).
- Opcjonalnie macierz kryteria × warstwy (które kryterium rozstrzygnęło).

## Czego brakuje (pomiary, odpowiedzi autora)

- Wartości docelowe dla N1, N2, N4, N5, N6, N9: brak w KB.
- Motywy wyborów: zapisane tylko dla Talosa, wtyczki bouncera CrowdSec i Borga (częściowo); dla Terraformu i Ciliuma tylko [wniosek]. Reszta: pytania z sekcji Platforma, IaC i CI, Sieć i dostęp, Uwierzytelnianie, Dane i kopie [pytania-do-autora].
- Brak pytań w pytania-do-autora o: Ansible vs Salt/Puppet, Kustomize vs Helm, GitHub Actions vs Forgejo/Woodpecker.
- Liczba użytkowników [pytania-do-autora, Aplikacje i repatriacja].
- Wszystkie pomiary 1–8: nie wykonane [KB struktura-pracy §6].

## Pułapki

- Opis narzędzi jak w dokumentacji: zbędny [U2], sztuczna objętość [U1]; tabele licencji i cen z KB tylko jako kryterium, nie jako opis [KB struktura-pracy §4].
- Motywy oznaczone w KB jako [wniosek] to rozumowanie autora bazy, nie autora projektu; nie przypisywać ich autorowi bez potwierdzenia [KB README, „Jak czytać oznaczenia”].
- Wymaganie bez pomiaru albo pomiar bez wymagania: typowy zarzut recenzentów [U12], [KB struktura-pracy §4].
- Powtarzanie treści z projektu (architektura, przepływ żądania) albo historii (E1–E5) [DOD]; tu tylko „dlaczego”, nie „jak”.
- Licencje, ceny i statusy projektów zmieniają się: sprawdzić ponownie przed oddaniem [KB README].
- Sprzęt i rozmiary węzłów: nie cytować `README.md` repo, jest nieaktualny [KB README, „Znane rozbieżności”].
- Dane rynkowe o repatriacji dotyczą firm, nie domów [KB struktura-pracy §5].

## Checklista przed oddaniem tej części

- [ ] Każde wymaganie ma wartość docelową albo jawne „bez wartości docelowej”, z uzasadnieniem.
- [ ] Każde wymaganie ma numer pomiaru z weryfikacji, a każdy pomiar wraca do wymagania.
- [ ] Założenia (jeden host, łącze, korzenie zaufania, co zostaje w chmurze) nazwane jako granice zakresu.
- [ ] Każda warstwa ma alternatywy, kryteria i motyw potwierdzony przez autora, nie [wniosek].
- [ ] Brak akapitów opisujących, czym jest narzędzie.
- [ ] Cytowania literatury przy IaC, GitOps, RTO/RPO, 3-2-1, zero trust.
- [ ] Licencje i ceny użyte w tekście sprawdzone ponownie, z datą dostępu.
- [ ] Co najmniej dwa podrozdziały, bez 4. poziomu nagłówków.
