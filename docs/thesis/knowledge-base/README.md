# Baza wiedzy do pracy inżynierskiej

Materiał źródłowy do pracy „Projekt i implementacja zautomatyzowanego środowiska Homelab z wykorzystaniem Infrastructure as Code w procesie częściowej repatriacji usług chmurowych”. Opisuje, jak homelab wyglądał na początku, jak się zmieniał i dlaczego. Przy technologiach podaje alternatywy, ograniczenia i sytuacje, w których lepiej wybrać coś innego.

Zmiany z 2026-12-12 → 2026-12-29 są w [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md), sekcja 10; pozostałe pliki opisują stan z 2026-12-07 z dopiskami.

Stan na 2026-12-07: gałąź `main` w commicie [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c). Bazę napisano najpierw na [`9b1d576`](https://github.com/ThePhaseless/Interstellar/commit/9b1d576) z 2026-11-25 (część plików już na [`e7ae5da`](https://github.com/ThePhaseless/Interstellar/commit/e7ae5da) z 2026-11-27), a potem uzupełniono o 56 commitów z zakresu `e7ae5da..e51499c` [wniosek: `git log e7ae5da..e51499c`]. Repo zaczyna się 2024-01-01, ale serwer działał już wcześniej. To, co było przed pierwszym commitem, da się tylko wywnioskować, a resztę zebrano jako pytania do autora. Pliki [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md), [komponenty-platforma.md](komponenty-platforma.md) i [komponenty-aplikacje.md](komponenty-aplikacje.md) opisują dodatkowo stan po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)): sekrety ręczne tylko do odczytu, klucze API *arr z Terraformu, bramka Longhorna jako akcja `before_update`, nowy krok A bootstrapu, usunięte niedziałające polecenia odtwarzania. Stan sprzed PR zostaje tam opisany z datą.

## Pliki

| Plik | Zawartość | Rozdziały pracy |
| --- | --- | --- |
| [os-czasu.md](os-czasu.md) | Okresy E1-E5, kamienie milowe, technologie i sprzęt w czasie, aktywność w repo | 1, 3, 4 |
| [historia/01-start-docker-compose.md](historia/01-start-docker-compose.md) | E1, 2024-01 → 2024-07: stan sprzed repo, docker-compose, Traefik i Authelia, przeniesienie proxy z VPS do domu | 1, 3, 4 |
| [historia/02-rozwoj-compose.md](historia/02-rozwoj-compose.md) | E2, 2024-07 → 2025-07: push-to-deploy, Renovate, Authelia → Authentik, HAProxy na Oracle | 3, 4 |
| [historia/03-iac-i-pierwszy-kubernetes.md](historia/03-iac-i-pierwszy-kubernetes.md) | E3, 2025-07 → 2026-01: Terraform, Ansible, k3s w LXC, koniec compose | 3, 4 |
| [historia/04-przebudowa-gitops.md](historia/04-przebudowa-gitops.md) | E4, 2026-02 → 2026-07: Talos, ArgoCD, Longhorn, Bitwarden + ESO, incydenty | 3, 4, 5 |
| [historia/05-publiczne-wystawienie-i-stan-obecny.md](historia/05-publiczne-wystawienie-i-stan-obecny.md) | E5, 2026-08 → 2026-12-07: wystawienie bez VPS, NetworkPolicies, dyski i prąd, Cilium, serwery gier Pelican, opis stanu obecnego | 3, 4, 5, 6 |
| [technologie/01-platforma-i-orkiestracja.md](technologie/01-platforma-i-orkiestracja.md) | Proxmox, Talos, Kubernetes, compose, Oracle VPS, GPU | 2, 3 |
| [technologie/02-iac-gitops-ci.md](technologie/02-iac-gitops-ci.md) | Terraform/OpenTofu, Ansible, Kustomize/Helm, ArgoCD, GitHub Actions, Renovate, mise | 2, 3, 4 |
| [technologie/03-siec-i-bezpieczenstwo.md](technologie/03-siec-i-bezpieczenstwo.md) | Traefik, Authentik, Tailscale, Cloudflare, MetalLB → Cilium (CNI, LB-IPAM, Hubble), AdGuard, CrowdSec, model bezpieczeństwa | 2, 3, 4 |
| [technologie/04-dane-kopie-sekrety-monitoring.md](technologie/04-dane-kopie-sekrety-monitoring.md) | ZFS, NFS, mergerfs, Longhorn, Borg + Hetzner, Bitwarden SM + ESO, Grafana/Loki/Mimir, strategia kopii | 2, 3, 5 |
| [technologie/05-aplikacje-i-repatriacja.md](technologie/05-aplikacje-i-repatriacja.md) | Aplikacje, serwery gier (Pelican), usługi chmurowe, które zastępują, ceny abonamentów, tabela repatriacji | 1, 2, 6 |
| [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md) | Sprzęt, co da się odtworzyć z gita, scenariusze testu odtworzenia, pomiary mocy, cena prądu G11, koszty stałe | 5, 6 |
| [struktura-pracy.md](struktura-pracy.md) | Wymagania SGGW, kolejność elementów pracy, co zawiera każda część, literatura do tematu, pomiary do wykonania, sprawy do ustalenia z promotorem | wszystkie |
| [pytania-do-autora.md](pytania-do-autora.md) | Pytania, na które repo nie odpowiada, do uzupełnienia przez autora | wszystkie |

Numery rozdziałów: 1 wstęp, 2 technologie, 3 projekt, 4 implementacja, 5 weryfikacja, 6 analiza kosztów, 7 podsumowanie. Podsumowanie korzysta ze wszystkich plików. Te numery pochodzą ze starego szkieletu rozdziałów (także w `pytania-do-autora.md`). Plan w `../plan/README.md` dzieli pracę na 9 części i numeruje je inaczej.

## Jak czytać oznaczenia

- [commit `abc1234`, RRRR-MM-DD], [plik `ścieżka`], [PR #N]: fakt sprawdzony w repo. Wszystkie cytowane commity istnieją na `main`, a daty zgadzają się z `git log`.
- [źródło: URL, dostęp 2026-11-27]: fakt ze strony internetowej. Źródła dodane przy aktualizacji do [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c) mają datę dostępu 2026-12-07. Licencje, ceny i status projektów zmieniają się, więc przed oddaniem pracy trzeba je sprawdzić jeszcze raz. Oznaczenie „ART” przy cenie znaczy, że pochodzi z artykułu, a nie ze strony producenta.
- [wniosek]: rozumowanie autora pliku na podstawie dowodów. Motywu autora projektu nie należy z tego wyprowadzać.
- [nieznane]: repo tego nie mówi. Zwykle jest do tego pytanie w [pytania-do-autora.md](pytania-do-autora.md).

Motywy decyzji („dlaczego wybrałem X”) są podane tylko wtedy, gdy zapisano je w commicie, PR-ze albo dokumentacji. Pozostałe trzeba uzupełnić z odpowiedzi na pytania.

## Znane rozbieżności z dokumentacją repo

- `README.md` na `main` (także w [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c) i po PR porządków z 2026-12-11, który tych sekcji nie zmienił) podaje nieaktualny sprzęt (i5-12600K, 32 GB) i tabelę węzłów (3 × 8 vCPU / 16 GB; w Terraformie jest 4/6/6 vCPU i 16/16/16 GiB). Aktualne dane są w [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md), a rozmiary węzłów w [`Terraform/variables.tf`](../../../Terraform/variables.tf).
- Rozbieżność zamknięta 2026-12-11. Do PR porządków z 2026-12-11 [`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md) podawał backend `kubernetes` dla [`Terraform/apps`](../../../Terraform/apps), choć stan od 2026-06-23 leży w OCI [plik [`Terraform/apps/backend.tf`](../../../Terraform/apps/backend.tf)]. Po PR plik podaje backend `oci` z kluczem `interstellar/servarr.tfstate`, tak samo jak [`Terraform/apps/README.md`](../../../Terraform/apps/README.md).
- Do PR porządków z 2026-12-11 [`SETUP.md`](../../../SETUP.md) obiecywał, że Terraform założy wpisy sekretów ręcznych, a krok A (`terraform init -backend=false`, potem `apply`) nie działał. Opis i obecny stan są w [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md), B.4.
- Od 2026-12-01 tabela technologii i lista komponentów w `README.md` wymieniają Cilium zamiast Flannela i MetalLB [commit [`f697d78`](https://github.com/ThePhaseless/Interstellar/commit/f697d78), 2026-12-01], [commit [`76a37d5`](https://github.com/ThePhaseless/Interstellar/commit/76a37d5), 2026-12-01], ale sekcje sprzętu i węzłów zostały bez zmian, więc ten sam plik opisuje część klastra w stanie obecnym, a część w dawnym [plik [`README.md`](../../../README.md)].
- Część wpisów „Key Gotchas” obalono później. Lista jest w sekcji o obalonych twierdzeniach w [historia/04-przebudowa-gitops.md](historia/04-przebudowa-gitops.md).
