# Pomiar wymagań F2, F3 i N2

Pomiar 2026-12-12, 20:48–20:54 UTC, z VPS `compute` w Oracle Cloud (poza siecią domową) na publiczny adres domowy; DNS przez 1.1.1.1. Wymagania: [plan/technologie.md](../../plan/technologie.md). CrowdSec nie wydał żadnej decyzji ani alertu na adres VPS ani przed testem, ani po nim.

## F2: z internetu tylko po zalogowaniu

Jedno zapytanie GET bez logowania na każdy z 21 hostów z IngressRoute.

| Host | Odpowiedź | Klasa |
| --- | --- | --- |
| add, argocd, bans, bazarr, dns, files, games, grafana, longhorn, print, prowlarr, qbittorrent, radarr, sonarr, traefik (15) | 401 od Authentika (z `Accept: text/html` 302 do `auth.nerine.dev/application/o/authorize`) | chronione |
| scan | 301 na `print.nerine.dev` (401) | chronione |
| nerine.dev | 302 na `auth.nerine.dev` | wyjątek |
| auth | 302 na stronę logowania | wyjątek |
| c-oop | 200 | wyjątek |
| files `/public/` | 200 | wyjątek |
| photos (Immich) | 200; `/api/users/me` 401 | własne logowanie aplikacji (OIDC) |
| watch (Jellyfin) | 302 na `/web/`, 200; `/Users/Me` 401 | własne logowanie aplikacji (OIDC; logowanie hasłem włączone, `Terraform/apps/jellyfin.tf:67`) |

- copyparty wpuszcza bez logowania trzy ścieżki (`Terraform/apps/authentik.tf:270`, `skip_path_regex`): `/public`, `/personal/public` (stare linki) i `/.cpr/` (zasoby statyczne).
- Wynik [wniosek]: spełnione, jeśli własne logowanie Immicha i Jellyfina liczy się jako „po zalogowaniu”; inaczej częściowo.

## F3: API i SSH tylko z sieci prywatnej

| Port | Z internetu | Z tailnetu |
| --- | --- | --- |
| 22 SSH | timeout 5 s | carbon:22 połączenie |
| 6443 Kubernetes API | timeout 5 s | talos-1:6443 połączenie |
| 50000 Talos API | timeout 5 s | talos-1:50000 połączenie |
| 50001 Talos | timeout 5 s | nie sprawdzono |
| 8006 Proxmox | timeout 5 s | carbon:8006 połączenie |
| 443 (kontrola) | połączenie | — |

Wynik: spełnione.

## N2: sekrety poza repozytorium

gitleaks 8.30.1 (`--log-opts=--all --redact`), 2534 commity, 12 trafień:

| Commit | Ścieżka | Ocena |
| --- | --- | --- |
| `06b7e79e` (2024-02-26) | `DMZ/Docker/Compose/envs/.env.authelia` (3 klucze), `.env.ldap` (2), `.env.traefik` (`CF_DNS_API_TOKEN`) | 6 prawdziwych sekretów; pliki usunięte tego dnia w `d68685f4` |
| `1cb26942` (2025-08-02) | `Terraform/deployment.tf:72` (token k3s) | 1 prawdziwy sekret; plik usunięty w `bc916664` |
| `2d3737a1` | `Kubernetes/Apps/media/{radarr,sonarr}/secret.yaml` | 4 fałszywe (placeholder) |
| `b9c85d57` | `Kubernetes/infrastructure/traefik/secret.yaml` | 1 fałszywe (adres e-mail) |

- Żadna z 7 prawdziwych wartości nie występuje w obecnych sekretach klastra (porównanie skrótów); Authelia, LLDAP i k3s nie działają. Token Cloudflare z 2024 r. już nie istnieje: na koncie jest jeden token API, utworzony 2026-02-01 (Zone Read, DNS Write dla nerine.dev) [pomiar 2026-12-12, panel Cloudflare]; Global API Key nigdy nie trafił do repo (`git log --all -S CF_API_KEY` pusty).
- Stan dziś: 27 ExternalSecret (4 z `bitwarden-store`, 23 z `bitwarden-store-generated`), wszystkie zsynchronizowane; jedyny `kind: Secret` w repo (`Kubernetes/apps/pelican-k8s/node-token-secret.yaml`) jest bez danych; brak SOPS, SealedSecret, `stringData`, `secretGenerator`.
- Wynik wobec progu z 2026-12-13 (autor: bez **aktywnych** sekretów): spełnione. Obecne drzewo i klaster są czyste; publiczna historia repo zawiera 7 prawdziwych sekretów ze starych wdrożeń, wszystkie nieaktywne. Próg ustalono po pomiarze; wobec pierwotnego progu („0 prawdziwych sekretów w repo”) wynik byłby „częściowo”, i to trzeba powiedzieć w weryfikacji.

## Nieprzetestowane

- Ruch gier po UDP; jedyny działający serwer gry używa portów 2456–2457.
- Port 50001 przez tailnet.
