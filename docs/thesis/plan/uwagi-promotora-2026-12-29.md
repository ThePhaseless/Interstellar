# Uwagi promotora z 2026-12-29: co zostało autorowi

Układ, kod, rysunki, sierotki, terminy i nazwy własne są już poprawione w `chapters/`. Poniżej jest to, co wymaga pisania. Punkty podają treść, a nie zdania.

## 1. Wprowadzenia do rozdziałów (po 2–3 zdania pod tytułem)

- [pojecia.md](../chapters/pojecia.md), rozdział 2:
  - po co rozdział: słownictwo dla celu, wymagań i weryfikacji;
  - jakie grupy pojęć: repatriacja, IaC i GitOps, SLI i SLO, zasada 3-2-1;
  - gdzie wracają: SLO w N4, dryf w F4, 3-2-1 w F5.
- [podobne-rozwiazania.md](../chapters/podobne-rozwiazania.md), rozdział 3 (jest jedno zdanie, za krótkie):
  - gdzie szukano: publiczne repozytoria GitHub;
  - czym kierował się wybór: Kubernetes w domu, konfiguracja w kodzie, GitOps;
  - co dalej: dwa opisy, potem porównanie.
- [projekt.md](../chapters/projekt.md), rozdział 5:
  - co opisuje: stan systemu na 2026-12-20, bez kolejności budowania (ta jest w rozdziale 6);
  - jak powstał podział: od sprzętu do aplikacji, a potem przekroje: zmiany, sieć, dostęp, dane, kopie, sekrety;
  - metodyka: wymagania z rozdziału 4, wdrożenie przez repozytorium, sprawdzenie w rozdziale 7; oznaczenia F i N w tytułach wskazują wymaganie.
- [weryfikacja.md](../chapters/weryfikacja.md), rozdział 7: treść jest w [weryfikacja.md](weryfikacja.md), część 1.

## 2. Podobne rozwiązania: rozbudowa 3.1 i 3.2

Promotor chce dla każdego: omówienie, budowę, cechy, obraz i popularność. Dane z README, dokumentacji i API GitHuba, odczyt 2026-12-29.

| | `bhamm-lab` | `home-ops` |
| --- | --- | --- |
| Istnieje od | 2024-09-08 | 2019-12-31 |
| Gwiazdki / forki | 46 / 1 | 2951 / 221 |
| Commity | 919 | 32 769 |
| Sprzęt | 5 serwerów (2 × SuperMicro, X10SDV, 2 × Framework) | 3 × ASUS NUC 14 Pro (96 GB RAM), osobny serwer plików z TrueNAS |
| System | Proxmox i Talos, do tego Debian i NixOS | Talos bezpośrednio na sprzęcie |
| Dane | Ceph; kopia w Backblaze B2 | Rook (Ceph) na NVMe, NFS z TrueNAS; kopia w Cloudflare R2 |
| Sieć i wejście | Traefik, Cloudflare Tunnel, OPNsense, VLAN-y | Cilium, Envoy Gateway, Cloudflare Tunnel, UniFi |
| Logowanie i sekrety | Authelia; SOPS i Vault | 1Password Connect i External Secrets |
| Wdrażanie | Argo CD, OpenTofu, Ansible, Argo Workflows; środowiska test i prod | Flux, Renovate, GitHub Actions |
| Cecha wyróżniająca | modele AI na własnych kartach graficznych; regularne testy odtwarzania na klastrze test/prod | szablon `cluster-template` (2855 gwiazdek) dla innych; spis zależności od chmury z cenami, ok. 10 USD miesięcznie |
| Licencja | BSD-3-Clause | WTFPL |

- README i dokumentacja `bhamm-lab` podają różne miejsca kopii (R2 i B2); kod w `tofu/backblaze/` ma B2, więc tabela 3.1 w pracy jest poprawna.
- Obrazy, które można wstawić z podaniem źródła i licencji:
  - schemat `bhamm-lab`: <https://github.com/blake-hamm/bhamm-lab/blob/main/docker/docs-site/docs/assets/diagram.png> (ciemne tło i drobny tekst, w druku słabo czytelny; pokazuje jeszcze kopię w R2)
  - schemat sieci `home-ops`: README, sekcja „Networking”: <https://github.com/onedr0p/home-ops>

## 3. Grafiki

Wstawione 2026-12-29: pętla GitOps (2.3), zasada 3-2-1 i 2-2-1 (2.5), budowa `bhamm-lab` i `home-ops` (3.1, 3.2), mapa technologii (4.3), pull request Renovate (5.5), strona logowania (5.6), historia z liczbą commitów (6.9). Schematy zrobione z Claude mają w podpisie numer z wykazu GSI ([PO9] §2–3).

Zostały zrzuty, które wymagają zalogowania; robisz je sam, bez adresów e-mail i nazw kont innych osób:

- Argo CD: widok `app-of-apps` jako Synced i Healthy, przy 4.3.6 albo 5.3;
- Grafana: panel dostępności usług, przy 4.3.9 (ten sam przyda się w rozdziale 7).

## 4. Twierdzenia bez dowodu

- [technologie.md](../chapters/technologie.md), 4.3.5 Terraform: „brak innej opcji ze wszystkimi wymaganymi funkcjami” wymaga wskazania, których funkcji brakuje; źródła są już przy alternatywach pod akapitem.
- [technologie.md](../chapters/technologie.md), 4.3.6 Argo CD: „jednym z najpopularniejszych” wymaga źródła o popularności albo usunięcia.
- [implementacja.md](../chapters/implementacja.md), 6.3: „Po wielu próbach wybrano” wymaga powodu (jeden plik wersji dla wszystkich narzędzi, działa na każdym z trzech systemów).
- [wstep.md](../chapters/wstep.md), akapit o self-hostingu: promotor zaproponował „wielokrotnie [REF]”. Jest jedno źródło, więc słowo pominięto; wróci, jeśli dojdzie druga i trzecia definicja.

## 5. Wykaz użycia GSI

Promotor wolałby nie pisać o planowaniu pracy. Pismo okólne SGGW nr 9 §5 każe opisać we wstępie użycie GSI przy planie pracy, a zarządzenie nr 93 §5 traktuje przemilczenie jako przewinienie dyscyplinarne ([ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md), sekcja 2.1). Punkt zostaje w pracy, a na początku listy stoi analiza kodu i repozytorium.
