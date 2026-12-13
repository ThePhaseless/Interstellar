# Ruch wychodzący z podów przez 24 h (Hubble)

Pomiar 2026-12-12 20:18 – 2026-12-13 20:18 CET, wszystkie trzy agenty Cilium: `hubble observe --to-identity world --not --from-pod media/qbittorrent -f -o json`, zapis: czas, przestrzeń nazw, pod, adres docelowy, port docelowy. 301 589 przepływów, 1 397 adresów docelowych. Właściciel adresu: rekord PTR (`dig -x`) i numer AS (Team Cymru, zapytania DNS) dla 266 adresów usługowych; adresy klientów i węzłów Tailscale (port 41641) nie były wysyłane do żadnej usługi.

## Granice pomiaru

- qBittorrent wyłączony z pomiaru (ruch P2P, tysiące adresów).
- Zapis nie ma flagi „odpowiedź”, więc ruch do wysokich portów z Traefika, z ruchu bez poda (DSR) i z serwera gry potraktowano jako odpowiedzi na połączenia przychodzące (klienci WWW, gracze, skanery sieci, np. Rapid7), nie jako ruch inicjowany z domu [wniosek].
- Przerwa 19 s 2026-12-13 06:17:55–06:18:14 na jednym węźle (zerwane połączenie `kubectl exec`).
- Hubble widzi pody, nie host `carbon`, usługi systemowe Talosa ani zapytania DNS węzłów; bez polityk L7 (`l7Proxy: false`) są adresy IP, nie nazwy domen.
- Zadania rzadsze niż raz na dobę (np. tygodniowe) mogły się nie trafić.

## Wynik: kto dostaje połączenia z domu (porty usługowe)

| Pod | Cel (właściciel adresu) | Co to jest | Rodzaj danych |
| --- | --- | --- | --- |
| `external-secrets/bitwarden-sdk-server` | Fastly (Bitwarden) | pobieranie sekretów, 71 761 połączeń/dobę | szyfrogram (szyfrowanie po stronie klienta) |
| `tailscale/operator`, `ts-adguard-tailscale` | Tailscale: serwery DERP (NetActuate, Linode, Hetzner), `lb.fra.tailscale.com` (AWS) | koordynacja i przekaźniki tailnetu | metadane; ruch szyfrowany WireGuardem |
| `home/adguard` | Cloudflare `one.one.one.one` | DoH: zapytania DNS domowników | metadane (nazwy domen) |
| `home/adguard` | GitHub (Fastly) | listy filtrów | brak danych użytkownika |
| `authentik/authentik-server` | `secure.gravatar.com` (Automattic) | awatary z Gravatara pobiera **serwer**, nie przeglądarka | skrót adresu e-mail (metadane) |
| `authentik/authentik-worker` | `version.goauthentik.io` (Cloudflare), Google | sprawdzanie wersji; logowanie Google | metadane |
| `observability/loki`, `mimir`, `alloy` | `stats.grafana.org` (Google Cloud) | anonimowe statystyki użycia (telemetria) | metadane o instalacji |
| `observability/grafana` | `grafana.com` (Google Cloud) | sprawdzanie aktualizacji i wtyczek | metadane |
| `longhorn-system/longhorn-manager` | `longhorn-upgrade-responder.rancher.io` (AWS) | sprawdzanie wersji (upgrade checker) | metadane o instalacji |
| `crowdsec/crowdsec-lapi` | AWS eu-west-1 (CrowdSec CAPI) | wymiana list blokad i sygnałów o atakach | adresy atakujących (metadane) |
| `utilities/cloudflare-ddns` | Cloudflare API | aktualizacja rekordów A | publiczny adres IP domu |
| `utilities/postfix` | Oracle `147.154.153.19:25` (OCI Email Delivery) | wysyłka poczty | **treść maili** (już w inwentarzu) |
| `utilities/borgbackup` i 17 zadań `*-backup` | `fsn1-bx1048.your-storagebox.de:23` (Hetzner); Fastly 443 | kopie Borg po SSH; pobranie pakietów Alpine przy starcie | szyfrogram |
| `argocd/argocd-repo-server`, `pelican/pelican`, `media/recyclarr` | GitHub, CloudFront, Cloudflare | repozytoria i charty | publiczny kod |
| `pelican-servers/gs-…` (Valheim) | Microsoft `150.171.109.53:443`; porty 27015+ | PlayFab (crossplay) i serwery Steam [wniosek z portów i właściciela] | metadane serwera gry |
| `utilities/immich` | Cloudflare `188.114.96.11` | usługa Immicha (wersja albo kafelki mapy) [nieustalone] | metadane |
| `media/*` (byparr, prowlarr, bazarr, seerr, sonarr, radarr, jellyfin) | indeksery, serwisy napisów, TMDB (CloudFront), mirror Jellyfina; w tym trzy adresy w Rosji (UNITEDNET) z byparr | metadane mediów i wyszukiwania | zakres mediów zależy od decyzji promotora (F1) |

## Wnioski [wniosek]

- Żaden pod nie wysyła plików, zdjęć ani baz danych w postaci jawnej do podmiotu zewnętrznego. Kopie idą do Hetznera jako szyfrogram, sekrety z Bitwardena też.
- Treść opuszcza dom tylko tam, gdzie inwentarz już to przewidział: poczta przez OCI Email Delivery i (poza tym pomiarem, z repo) powiadomienia do Discorda.
- Poza inwentarzem: telemetria i sprawdzanie wersji (Grafana, Loki, Mimir, Alloy, Longhorn, Authentik), CrowdSec CAPI, PlayFab i Steam serwera gry, serwer Authentika pobierający Gravatara (inwentarz zakładał przeglądarkę).
- Wobec progu N1 („zero treści jawnie u podmiotów zewnętrznych, metadane spisane”): treści nie wychodzą poza pocztę i powiadomienia; czy te dwa liczyć jako „treść”, rozstrzyga definicja N1 w pracy.
