# Komponenty warstwy aplikacji: rola, współpraca, alternatywy

Materiał pomocniczy, nie tekst pracy. Opisuje każdą aplikację z [`Kubernetes/apps/`](../../../Kubernetes/apps/), VM Home Assistanta i konfigurację aplikacji z [`Terraform/apps/`](../../../Terraform/apps/). Dla każdej podaje, co robi, z czym rozmawia, jaką usługę chmurową zastępuje, jakie są alternatywy self-hosted i czy repo zapisuje, dlaczego ich nie wybrano. Platforma (Kubernetes, Talos, Longhorn, Traefik, Authentik jako usługa, Cilium, Terraform jako narzędzie) jest w innych plikach bazy. Tutaj pojawia się tylko jako zależność.

Stan repo: gałąź `main`, commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42) z 2026-12-08. Konwencje oznaczeń są te same co w [README.md](README.md): fakt z repo ma odnośnik do pliku, commitu lub PR-a, fakt ze strony ma URL i datę dostępu, rozumowanie jest oznaczone **[wniosek]**, a brak danych **[nieznane]**. Źródła internetowe dodane w tym pliku mają datę dostępu 2026-12-08. Źródła przejęte z innych plików bazy mają tam swoje daty. Sekcje 1.1, 2.1-2.4, 2.12, 2.16, 2.25 i pytanie 11 w części 4 opisują dodatkowo stan po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)); pliki, które ten PR usunął, są podlinkowane w wersji z [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42).

Zasada liczenia: 29 katalogów w [`Kubernetes/apps/`](../../../Kubernetes/apps/), VM Home Assistanta i 5 plików `.tf` z [`Terraform/apps/`](../../../Terraform/apps/) (`jellyfin.tf`, `servarr.tf`, `adguard.tf`, `authentik.tf`, `crowdsec.tf`). Katalogi, które razem tworzą jedną usługę, mają wspólną sekcję: Pagewire (`pagewire`, `pagewire-device`), Pelican (`pelican-panel`, `pelican-k8s`) i kopie zapasowe (`borgbackup`, `media-backup`, `home-backup`, `pelican-backup`). Wszystkie katalogi są wymienione z nazwy w nagłówkach sekcji 2.

Nazw indeksów (stron, z których Prowlarr pobiera wyniki) ten plik celowo nie podaje, tak jak [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1.

## 1. Jak aplikacje współpracują

### 1.1. Media: od prośby do odtwarzania

1. Użytkownik z grupy `watchers`, `vips` lub `admins` zgłasza film lub serial w Seerr (`add.nerine.dev`) za forward-auth Authentika **[plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf), `seerr_access`]**, **[plik [`Kubernetes/apps/seerr/ingress.yaml`](../../../Kubernetes/apps/seerr/ingress.yaml)]**.
2. Seerr przekazuje prośbę do Sonarra (seriale) lub Radarra (filmy). NetworkPolicy wpuszcza Seerr do obu **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml), `allow-arr-consumers`]**. Samo połączenie Seerr z Sonarrem i Radarrem ustawia się w interfejsie Seerr i siedzi na jego PVC, a nie w gicie **[wniosek: brak tej konfiguracji w Terraformie i manifestach]**. Do 2026-12-11 w repo leżał skrypt [`configure-seerr.sh`](https://github.com/ThePhaseless/Interstellar/blob/cf37e42/Kubernetes/apps/common/scripts/configure-seerr.sh), którego nic nie montowało ani nie uruchamiało (ConfigMap `arr-scripts` zawierała tylko `extract-api-key.sh`) **[commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `Kubernetes/apps/common/kustomization.yaml`]**. PR porządków z 2026-12-11 usunął skrypt i ConfigMap **[plik [`Kubernetes/apps/common/kustomization.yaml`](../../../Kubernetes/apps/common/kustomization.yaml)]**.
3. Sonarr i Radarr szukają wydań przez Prowlarr. Prowlarr synchronizuje do nich swoje indeksy (`sync_level = "fullSync"`, kategorie 5000/8000 dla seriali i 2000/8000 dla filmów) **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**. Indeksy za wyzwaniem Cloudflare przechodzą przez Byparr, podpięty w Prowlarrze jako proxy typu FlareSolverr **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf), `prowlarr_indexer_proxy_flaresolverr.byparr`]**.
4. Wybrane wydanie trafia do qBittorrenta jako klienta pobierania, w kategorii danej aplikacji **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf), `sonarr_download_client`, `radarr_download_client`]**. qBittorrent zapisuje do `/downloads`, czyli `downloads-pool-pvc` → NFS `/srv/downloads` (unia mergerfs) **[plik [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)]**, **[plik [`Kubernetes/apps/qbittorrent/scripts/config-init.sh`](../../../Kubernetes/apps/qbittorrent/scripts/config-init.sh)]**.
5. Po pobraniu Sonarr lub Radarr importuje plik do biblioteki `/media` (`media-pvc` → NFS `/Storage/Media`), z ustawionym `copy_using_hardlinks`/`hardlinks_copy = true` **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**, **[plik [`Kubernetes/apps/sonarr/deployment.yaml`](../../../Kubernetes/apps/sonarr/deployment.yaml)]**. Ukończone i nieudane pobrania klient usuwa sam (`remove_completed_downloads`, `remove_failed_downloads`).
6. Sonarr i Radarr powiadamiają Jellyfina przez integrację „Emby” (`update_library = true`), więc Jellyfin odświeża bibliotekę po imporcie, ulepszeniu, zmianie nazwy i usunięciu pliku **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf), `sonarr_notification_emby`, `radarr_notification_emby`]**. Klucz API do tego Terraform zakłada osobno (`jellyfin_api_key.servarr`) **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)]**. Od 2026-12-11 to jedyny klucz API Jellyfina w konfiguracji: sam provider loguje się jako `admin` hasłem, a sekret `jellyfin-api-key`, którego Terraform nie tworzył, tylko czytał z Bitwardena, zniknął **[plik [`Terraform/apps/providers.tf`](../../../Terraform/apps/providers.tf)]**.
7. Jellyfin (`watch.nerine.dev`) odtwarza bibliotekę, transkodując na Intel Arc (`gpu.intel.com/xe`) **[plik [`Kubernetes/apps/jellyfin/deployment.yaml`](../../../Kubernetes/apps/jellyfin/deployment.yaml)]**. Wtyczka Jellyfin Enhanced odpytuje API Seerr **[commit [`1613369`](https://github.com/ThePhaseless/Interstellar/commit/1613369), 2026-08-24]**.
8. Obok głównej ścieżki działają:
   - Bazarr: pobiera napisy do pozycji z Sonarra i Radarra (NetworkPolicy wpuszcza go do obu, a `media` montuje z zapisem) **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)]**, **[plik [`Kubernetes/apps/bazarr/deployment.yaml`](../../../Kubernetes/apps/bazarr/deployment.yaml)]**;
   - Recyclarr: codziennie o 04:00 synchronizuje profile jakości i formaty własne do Sonarra i Radarra **[plik [`Kubernetes/apps/recyclarr/cronjob.yaml`](../../../Kubernetes/apps/recyclarr/cronjob.yaml)]**;
   - Decluttarr: co 10 minut przegląda kolejki Sonarra, Radarra i qBittorrenta i usuwa zawieszone pobrania **[plik [`Kubernetes/apps/decluttarr/config.yaml`](../../../Kubernetes/apps/decluttarr/config.yaml)]**;
   - arr-coverage-search: uruchamiany ręcznie job, który szuka po jednej pozycji i czeka, dopóki Prowlarr zgłasza indeks w backoffie **[plik [`Kubernetes/apps/arr-coverage-search/cronjob.yaml`](../../../Kubernetes/apps/arr-coverage-search/cronjob.yaml)]**.
9. Zdarzenia (import, dodanie, usunięcie, problemy ze zdrowiem) Sonarr, Radarr i Prowlarr wysyłają webhookiem na Discorda **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**.

```mermaid
flowchart LR
    U([Użytkownik]) -->|Traefik + Authentik| SE[Seerr]
    U -->|Traefik, OIDC w Jellyfinie| JF[Jellyfin]
    SE -->|API, konfiguracja w UI Seerr| SO[Sonarr]
    SE -->|API| RA[Radarr]
    PR[Prowlarr] -->|fullSync indeksów| SO
    PR -->|fullSync indeksów| RA
    SO -->|wyszukiwanie| PR
    RA -->|wyszukiwanie| PR
    PR -->|proxy FlareSolverr| BY[Byparr]
    SO -->|klient pobierania| QB[qBittorrent]
    RA -->|klient pobierania| QB
    QB -->|zapis| DL[(downloads-pool-pvc<br/>NFS /srv/downloads)]
    SO -->|import| ME[(media-pvc<br/>NFS /Storage/Media)]
    RA -->|import| ME
    SO -->|odśwież bibliotekę| JF
    RA -->|odśwież bibliotekę| JF
    JF -->|Jellyfin Enhanced| SE
    SE -->|biblioteka, logowanie przez Quick Connect| JF
    JF -->|odczyt| ME
    BA[Bazarr] -->|API| SO
    BA -->|API| RA
    BA -->|napisy| ME
    RC[Recyclarr] -->|profile jakości| SO
    RC --> RA
    DC[Decluttarr] --> SO
    DC --> RA
    DC --> QB
    CS[arr-coverage-search] --> PR
    CS --> SO
    CS --> RA
```

Krawędzie diagramu pochodzą z [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml) (kto może do kogo się połączyć) i z [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf) (co jest skonfigurowane). Polityka dopuszcza jeszcze ruch Sonarr/Radarr → Byparr, którego Terraform nie konfiguruje **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml), `allow-byparr-from-indexers`]**.

### 1.2. Pozostałe ścieżki

| Ścieżka | Przebieg | Dowód |
| --- | --- | --- |
| Zdjęcia | telefon → `photos.nerine.dev` (Traefik, OIDC Authentika w Immichu) → `immich-server` → NFS `/Storage/Photos`; ML na Arc w `immich-ml`; baza Postgres na Longhornie; e-maile przez Postfix | [`Kubernetes/apps/immich/`](../../../Kubernetes/apps/immich/), [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml) |
| Pliki | przeglądarka lub klient WebDAV → `files.nerine.dev` (forward-auth) → copyparty → `personal-pvc` (NFS `/SSDStorage`), `/media` i `/downloads` dla `admins`; SFTP przez Tailscale SSH → clips-sftp → `personal-pvc/public/clips` | [`Kubernetes/apps/copyparty/copyparty.conf`](../../../Kubernetes/apps/copyparty/copyparty.conf), [`Kubernetes/apps/clips-sftp/deployment.yaml`](../../../Kubernetes/apps/clips-sftp/deployment.yaml) |
| DNS | klienci LAN → `192.168.1.12:53` (Cilium LB-IPAM), klienci tailnetu → Service Tailscale `adguard` → AdGuard → DoH 1.1.1.1/1.0.0.1 | [`Kubernetes/apps/adguard/service.yaml`](../../../Kubernetes/apps/adguard/service.yaml), [`Kubernetes/apps/adguard/service-tailscale.yaml`](../../../Kubernetes/apps/adguard/service-tailscale.yaml), [`Terraform/apps/adguard.tf`](../../../Terraform/apps/adguard.tf) |
| Publiczny DNS | cloudflare-ddns → API Cloudflare → rekordy A `nerine.dev`, `*.nerine.dev` | [`Kubernetes/apps/cloudflare-ddns/deployment.yaml`](../../../Kubernetes/apps/cloudflare-ddns/deployment.yaml) |
| Kopie | CronJoby borg (03:00 `borgbackup`, 04:00 `media-backup`, 04:30 `home-backup`, 04:45 `pelican-backup`) → SSH → Hetzner Storage Box | [`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml), [`Kubernetes/apps/media-backup/cronjob.yaml`](../../../Kubernetes/apps/media-backup/cronjob.yaml), [`Kubernetes/apps/home-backup/cronjob.yaml`](../../../Kubernetes/apps/home-backup/cronjob.yaml), [`Kubernetes/apps/pelican-backup/cronjob.yaml`](../../../Kubernetes/apps/pelican-backup/cronjob.yaml) |
| Serwery gier | `games.nerine.dev` (forward-auth + OIDC) → panel Pelican → bramka pelican-k8s → operator tworzy pody gier w `pelican-servers`; gracze łączą się na `192.168.1.13` | [`Kubernetes/apps/pelican-panel/`](../../../Kubernetes/apps/pelican-panel/), [`Kubernetes/apps/pelican-k8s/`](../../../Kubernetes/apps/pelican-k8s/) |
| Druk i skan | `print.nerine.dev` (forward-auth) → panel Pagewire → agent `pagewire-device` na talos-2 → USB → Samsung SCX-4300; skany na NFS `/Storage/Media/Scans` | [`Kubernetes/apps/pagewire/`](../../../Kubernetes/apps/pagewire/), [`Kubernetes/apps/pagewire-device/daemonset.yaml`](../../../Kubernetes/apps/pagewire-device/daemonset.yaml), [`Kubernetes/apps/pagewire/pvc.yaml`](../../../Kubernetes/apps/pagewire/pvc.yaml) |
| Poczta | Immich, Authentik, Grafana → `postfix.utilities:587` → OCI Email Delivery | [`Kubernetes/apps/networkpolicies/utilities.yaml`](../../../Kubernetes/apps/networkpolicies/utilities.yaml), [`Kubernetes/apps/immich/deployment.yaml`](../../../Kubernetes/apps/immich/deployment.yaml), [`Kubernetes/bootstrap/authentik/kustomization.yaml`](../../../Kubernetes/bootstrap/authentik/kustomization.yaml), [`Kubernetes/bootstrap/observability/grafana.yaml`](../../../Kubernetes/bootstrap/observability/grafana.yaml), [`Terraform/email.tf`](../../../Terraform/email.tf) |
| Edytor C++ | przeglądarka → `c-oop.nerine.dev` (bez logowania, limit na adres) → c-oop (pliki statyczne i relay sygnalizacji w pamięci) | [`Kubernetes/apps/c-oop/`](../../../Kubernetes/apps/c-oop/) |

### 1.3. Zależności od platformy

Tryby dostępu: **FA** to forward-auth Authentika na Traefiku (middleware `authentik`), **OIDC** to logowanie aplikacji bezpośrednio przez Authentika, **brak** to trasa publiczna bez logowania. Grupy pochodzą z wiązań polityk w [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf).

| Aplikacja | Namespace | Dostęp | Grupy | Dane | GPU |
| --- | --- | --- | --- | --- | --- |
| Jellyfin | `media` | OIDC (wtyczka JellyfinSecurity) + hasło awaryjne; trasa `streaming-chain` bez FA | `watchers`, `vips`, `admins` | Longhorn `jellyfin-config` 20Gi, NFS `media-pvc` | tak |
| Seerr | `media` | FA (osobny provider `seerr-proxy`) | `watchers`, `vips`, `admins` | Longhorn `seerr-config` | nie |
| Sonarr, Radarr, Prowlarr, Bazarr, qBittorrent | `media` | FA (`private-proxy`) | `vips`, `admins` | Longhorn `*-config`; NFS `media-pvc` i/lub `downloads-pool-pvc` | nie |
| Byparr, Recyclarr, Decluttarr, arr-coverage-search | `media` | brak trasy | nie dotyczy | brak lub tmpfs | nie |
| Immich | `utilities` | OIDC, hasło wyłączone | `photos`, `admins` | NFS `immich-upload`, Longhorn Postgres 3Gi, lokalny cache ML 12Gi | tak (ML) |
| copyparty | `utilities` | FA, tożsamość z nagłówków `X-authentik-*` | każde konto (`any_user`) | NFS `personal-pvc`, `media-pvc`, `downloads-pool-pvc` | nie |
| clips-sftp | `utilities` | Tailscale SSH | `autogroup:owner` jako użytkownik `clips` **[plik [`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)]** | NFS `personal-pvc`, Longhorn `clips-sftp-state` | nie |
| AdGuard Home | `home` | FA na panelu; DNS bez logowania | `vips`, `admins` | Longhorn `adguard-data` 5Gi | nie |
| cloudflare-ddns, Postfix | `utilities` | brak trasy | nie dotyczy | brak | nie |
| c-oop | `utilities` | brak (publiczny) | nie dotyczy | brak | nie |
| Pagewire | `printing` | FA | `vips`, `admins` | Longhorn `pagewire-data` 2Gi, NFS `pagewire-scans` | nie; USB na talos-2 |
| Pelican | `pelican`, `pelican-servers` | FA + OIDC | `gamers`, `vips`, `admins` | Longhorn `pelican-data` 1Gi, PVC gier na Longhornie | nie |

Źródła tabeli: pliki `ingress.yaml`, `deployment.yaml` i `pvc.yaml` w katalogach aplikacji w [`Kubernetes/apps/`](../../../Kubernetes/apps/), [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml), [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf) (`private_service_access`, `seerr_access`, `jellyfin_access`, `immich_access`, `copyparty_access`, `pagewire_access`, `pelican_access`). Sam Authentik, Traefik, Longhorn, NFS i GPU opisują [technologie/03](technologie/03-siec-i-bezpieczenstwo.md), [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) i [technologie/01](technologie/01-platforma-i-orkiestracja.md).

## 2. Aplikacje

Każda sekcja ma te same pola. „Co zastępuje w chmurze” to punkt odniesienia z cenników, a nie dowód, że autor miał abonament (zob. [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §4). W polu „Dlaczego nie” najpierw jest powód zapisany w repo, jeśli istnieje. Bez niego jest ogólny kompromis oznaczony **[wniosek]**.

### 2.1. Jellyfin (`jellyfin`)

- **Rola dziś.** Serwer multimediów pod `watch.nerine.dev`, obraz `jellyfin/jellyfin:12.4`, transkodowanie na Intel Arc (`gpu.intel.com/xe: 1`, selektor węzła z NFD) **[plik [`Kubernetes/apps/jellyfin/deployment.yaml`](../../../Kubernetes/apps/jellyfin/deployment.yaml)]**. Biblioteki `Movies` (`/media/Movies`), `TV Shows` (`/media/TVShows`) i `Collections` zakłada Terraform **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)]**.
- **Współpraca.** Czyta `media-pvc` (NFS `/Storage/Media`). Sonarr i Radarr odświeżają mu bibliotekę przez API (sekcja 1.1, krok 6). Wtyczka Jellyfin Enhanced odpytuje Seerr **[commit [`1613369`](https://github.com/ThePhaseless/Interstellar/commit/1613369), 2026-08-24]**. Użytkownicy zakładani z Authentika nie mają hasła w Jellyfinie, więc do Seerr logują się kontem Jellyfina przez Quick Connect **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf), `jellyfin_system_configuration`]**. Logowanie idzie przez OIDC Authentika we wtyczce JellyfinSecurity, z grupami `watchers`, `vips`, `admins`. Hasło lokalnego admina zostaje jako droga awaryjna **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf), `jellyfin_security_plugin_configuration`]**. Od 2026-12-11 tym samym hasłem (`jellyfin-admin-password`) loguje się provider Terraform, więc konto `admin` nie może mieć drugiego składnika logowania **[plik [`Terraform/apps/providers.tf`](../../../Terraform/apps/providers.tf)]**, **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf), komentarz]**. `auth.nerine.dev` wskazuje w podzie na Traefika `192.168.1.11` przez `hostAliases` **[plik [`Kubernetes/apps/jellyfin/deployment.yaml`](../../../Kubernetes/apps/jellyfin/deployment.yaml)]**.
- **Co zastępuje w chmurze.** Serwisy VOD i płatne serwery multimediów (Plex Pass, Emby Premiere). Ocena źródeł treści jest w [media-prawo-i-etyka.md](media-prawo-i-etyka.md). Ceny: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §3 (np. Netflix 37/55/75 zł mies. wg artykułu, Plex Pass 6,99 USD mies. wg artykułu, Emby Premiere 4,99 USD mies. ze strony producenta).
- **Alternatywy self-hosted.** Plex Media Server (własnościowy), Emby (własnościowy, Premiere płatne). Tabela z licencjami i wydaniami: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1.
- **Dlaczego nie.** Repo nie zapisuje powodu. Jellyfin jest od pierwszego stosu compose **[commit [`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5), 2024-01-15]**. **[wniosek]** Plex wymaga od 2025 opłaty za zdalne oglądanie (Plex Pass lub Remote Watch Pass, według artykułu, nie strony Plex), a Emby ma transkodowanie sprzętowe w płatnym Premiere **[źródło: https://emby.media/premiere.html, dostęp 2026-11-27, za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1]**. W tym homelabie używane są obie: oglądają znajomi spoza domu (`watchers`), a Jellyfin transkoduje na Arc.
- **Ograniczenia napotkane.**
  - Wtyczki ładują się tylko przy starcie, więc zmiana wersji JellyfinSecurity restartuje serwer. Build Intro Skippera dla Jellyfina 12 kończy proces przy restarcie wewnętrznym, stąd `timeout = 300` **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf), `jellyfin_restart`]**.
  - `/health` zwraca 200, gdy wtyczka psuje statyczne zasoby, więc sondy pytają `index.html` **[plik [`Kubernetes/apps/jellyfin/deployment.yaml`](../../../Kubernetes/apps/jellyfin/deployment.yaml)]**.
  - Okładki, NFO i trickplay zapisane obok mediów wybudzały pulę HDD przy przeglądaniu. Od 2026-10-12 Jellyfin zapisuje je w `/config` na Longhornie (`save_local_metadata = false`) **[commit [`59314da`](https://github.com/ThePhaseless/Interstellar/commit/59314da), 2026-10-12]**, **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)]**. Komentarz w deploymencie i wpis w [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md) z 2026-11-27 nadal mówią, że Jellyfin zapisuje okładki i NFO do folderów mediów, i z tego powodu uruchamiają go z `umask 002` **[commit [`3692ecb`](https://github.com/ThePhaseless/Interstellar/commit/3692ecb), 2026-11-27]**. Repo jest tu niespójne. Czy Jellyfin zapisuje dziś coś jeszcze do `/media` (np. napisy), nie sprawdzono **[nieznane]**.
  - Scenariusz CrowdSec `http-dos-random-uri` banował zwykłych widzów, a domownicy w LAN są od 2026-12-02 widziani jako klienci zdalni: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1 (GPU, logowanie, ograniczenia), [technologie/01](technologie/01-platforma-i-orkiestracja.md) §8 (GPU), [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §9 (CrowdSec).

### 2.2. Seerr (`seerr`)

- **Rola dziś.** Zbieranie próśb o filmy i seriale pod `add.nerine.dev`, obraz `ghcr.io/seerr-team/seerr:v3.5.2` **[plik [`Kubernetes/apps/seerr/deployment.yaml`](../../../Kubernetes/apps/seerr/deployment.yaml)]**. Ma własny provider forward-auth `seerr-proxy`, żeby `watchers` widzieli Seerr, ale nie resztę stosu *arr **[plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf), komentarz przy `authentik_provider_proxy.seerr`]**.
- **Współpraca.** Wysyła prośby do Sonarra i Radarra, czyta bibliotekę Jellyfina, a Jellyfin odpytuje jego API **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)]**. Połączenia ustawia się w interfejsie Seerr, nie w gicie **[wniosek]**.
- **Co zastępuje w chmurze.** Brak bezpośredniego odpowiednika. W serwisie VOD użytkownik wybiera z gotowego katalogu, a tu prosi o dodanie pozycji **[wniosek]**.
- **Alternatywy self-hosted.**
  - Ombi: GPL-2.0, v4.53.10 z 2026-05-30, „Want a Movie or TV Show on Plex/Emby/Jellyfin? Use Ombi!” **[źródło: https://github.com/Ombi-app/Ombi, dostęp 2026-12-08]**.
  - Overseerr: MIT, v1.35.0 z 2026-02-15, repo zarchiwizowane, README: „being superseded by Seerr” **[źródło: https://github.com/sct/overseerr, dostęp 2026-12-08]**.
  - Jellyseerr: poprzednik w tym repo. `fallenbagel/jellyseerr` przekierowuje dziś na `seerr-team/seerr` **[źródło: https://github.com/seerr-team/seerr, dostęp 2026-12-08]**.
- **Dlaczego nie.** Przejście Jellyseerr → Seerr nastąpiło 9 dni po ogłoszeniu połączenia projektów (data ogłoszenia za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1) **[commit [`b9f0bfe`](https://github.com/ThePhaseless/Interstellar/commit/b9f0bfe), 2026-02-19]**, **[commit [`6911d9a`](https://github.com/ThePhaseless/Interstellar/commit/6911d9a), 2026-02-26]**. Commit nie podaje powodu. **[wniosek]** Seerr jest kontynuacją Jellyseerra, a Overseerr zarchiwizowano, więc z tej rodziny został tylko Seerr. O Ombi repo nic nie mówi.
- **Ograniczenia napotkane.** Jellyfin nie mógł wołać API Seerr, dopóki NetworkPolicy tego nie dopuściła **[commit [`1613369`](https://github.com/ThePhaseless/Interstellar/commit/1613369), 2026-08-24]**. Nieużywany skrypt `configure-seerr.sh` usunięto 2026-12-11 (sekcja 1.1). Seerr trzyma własne kopie kluczy API Sonarra i Radarra, więc po ich rotacji trzeba je zmienić w jego interfejsie **[plik [`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md), „Arr API keys”]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §1.2 i §2.1.

### 2.3. Sonarr (`sonarr`)

- **Rola dziś.** Biblioteka seriali: śledzi seriale, szuka odcinków, importuje je do `/media/TVShows`. Obraz `linuxserver/sonarr:4.0.20`, `sonarr.nerine.dev` za forward-auth dla `vips` i `admins` **[plik [`Kubernetes/apps/sonarr/deployment.yaml`](../../../Kubernetes/apps/sonarr/deployment.yaml)]**, **[plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf), `private_service_apps`]**. W podzie są jeszcze: init container ustawiający `AuthenticationMethod=External` i `AllowedHosts` oraz `exportarr` z metrykami Prometheusa. Klucz API Sonarr dostaje od 2026-12-11 ze zmiennej `SONARR__AUTH__APIKEY`, czytanej z Secretu `arr-api-keys` **[plik [`Kubernetes/apps/sonarr/deployment.yaml`](../../../Kubernetes/apps/sonarr/deployment.yaml)]**. Do PR porządków z 2026-12-11 był tam też sidecar `api-extractor`, który wpisywał klucz z `config.xml` do tego Secretu **[commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), [`extract-api-key.sh`](https://github.com/ThePhaseless/Interstellar/blob/cf37e42/Kubernetes/apps/common/scripts/extract-api-key.sh)]**.
- **Współpraca.** Prowlarr (indeksy), qBittorrent (pobieranie, kategoria z `var.sonarr_tv_category`), Jellyfin (odświeżanie), Discord (zdarzenia). Wołają go Seerr, Bazarr, Decluttarr, Recyclarr, Prowlarr i arr-coverage-search **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**, **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)]**.
- **Co zastępuje w chmurze.** Sam nic. Razem z Jellyfinem i qBittorrentem tworzy zamiennik katalogu seriali z serwisów VOD **[wniosek]**. Ceny: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §3.
- **Alternatywy self-hosted.**
  - Medusa: GPL-3.0, v1.0.27 z 2026-10-18, „Automatic Video Library Manager for TV Shows” **[źródło: https://github.com/pymedusa/Medusa, dostęp 2026-12-08]**.
  - SickChill: GPL-3.0, wydanie 2026.11.23, wsparcie tylko na Discordzie, zgłoszenia na GitHubie wycofane **[źródło: https://github.com/SickChill/sickchill, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje powodu, Sonarr jest od [`ba47ea5`](https://github.com/ThePhaseless/Interstellar/commit/ba47ea5) (2024-01-15). **[wniosek]** Prowlarr, Recyclarr, Decluttarr, Bazarr, Seerr i provider Terraform `devopsarr/sonarr` są pisane pod API Sonarra **[plik [`Terraform/apps/versions.tf`](../../../Terraform/apps/versions.tf)]**, więc zamiana Sonarra pociągnęłaby wymianę reszty łańcucha.
- **Ograniczenia napotkane.**
  - Format własny `Season Pack` ma wynik 2000, a WEB-DL i WEBRip dzielą grupę jakości. To obejście zachowania Sonarra v4, który zostawiał dziury w sezonach **[plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]**, **[plik [`Kubernetes/apps/recyclarr/configs/sonarr.yaml`](../../../Kubernetes/apps/recyclarr/configs/sonarr.yaml)]**.
  - Limit pamięci 2Gi, bo duże wyszukiwania przekraczały 1Gi, a OOM w kontenerze s6 zabija cały kontener i raportuje `Completed` **[plik [`Kubernetes/apps/sonarr/deployment.yaml`](../../../Kubernetes/apps/sonarr/deployment.yaml)]**, **[plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]**.
  - „Mark as failed” przy seedowanym torrencie zostawia sieroty `.nfs*` **[plik [`CLAUDE.md`](../../../CLAUDE.md)]**.
  - Klucze API, stan do 2026-12-11: notatka w `Terraform/secrets.tf` i `Kubernetes/AGENTS.md` mówiła, że `api-extractor` aktualizuje sekret w Bitwardenie. Skrypt łatał tylko Secret Kubernetesa `arr-api-keys`, a w manifestach nie było `PushSecret` **[commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), [`extract-api-key.sh`](https://github.com/ThePhaseless/Interstellar/blob/cf37e42/Kubernetes/apps/common/scripts/extract-api-key.sh)]**. Nic w repo nie zmieniało w Bitwardenie wartości startowej `placeholder-will-be-set-by-app` (`ignore_changes = [value]`), a ESO przy każdym odświeżeniu nadpisywało Secret wartością z Bitwardena (manifest nie ustawiał `refreshInterval`, więc obowiązywał domyślny okres ESO), więc łata sidecara nie była trwała **[commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), `Terraform/secrets.tf`, `Kubernetes/apps/common/externalsecrets.yaml`]**, **[wniosek]**. Jak prawdziwe klucze trafiły wtedy do Bitwardena, repo nie pokazuje **[nieznane]**.
  - Klucze API, stan po PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)): generuje je Terraform. `random_bytes` (16 bajtów, `.hex` to 32 małe znaki szesnastkowe, sprawdzane przez `postcondition` w [`Terraform/apps/bitwarden.tf`](../../../Terraform/apps/bitwarden.tf)) → Bitwarden `interstellar-generated` → ExternalSecret `arr-api-keys` → zmienne `SONARR__AUTH__APIKEY`, `RADARR__AUTH__APIKEY`, `PROWLARR__AUTH__APIKEY`, które mają pierwszeństwo przed `config.xml` **[plik [`Terraform/secrets.tf`](../../../Terraform/secrets.tf)]**, **[plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]**. Sidecar, RBAC `arr-configurator`, ConfigMap `arr-scripts` i skrypty zniknęły. Terraform jest właścicielem wartości (bez `ignore_changes`). Rotacja: `terraform apply -replace=random_bytes.<app>_api_key`, wymuszona synchronizacja ExternalSecret, Reloader restartuje aplikację, potem `apply` w `Terraform/apps`; Bazarr i Seerr trzymają własne kopie i zmienia się je w UI **[plik [`Terraform/AGENTS.md`](../../../Terraform/AGENTS.md)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1, [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.3 (NetworkPolicies i `External` auth).

### 2.4. Radarr (`radarr`)

- **Rola dziś.** Odpowiednik Sonarra dla filmów, import do `/media/Movies`. Obraz `linuxserver/radarr:7.0.3`, ten sam układ poda (init, `exportarr`, klucz API ze zmiennej `RADARR__AUTH__APIKEY`; do 2026-12-11 także sidecar `api-extractor`) **[plik [`Kubernetes/apps/radarr/deployment.yaml`](../../../Kubernetes/apps/radarr/deployment.yaml)]**. Wersję główną v7 wprowadził Renovate **[[PR #780](https://github.com/ThePhaseless/Interstellar/pull/780)]**.
- **Współpraca.** Jak Sonarr (sekcja 2.3). `download_propers_and_repacks = "doNotPrefer"` oddaje ocenę wydań PROPER/REPACK formatom własnym z Recyclarra **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf), `radarr_media_management`]**.
- **Co zastępuje w chmurze.** Jak Sonarr, dla filmów **[wniosek]**.
- **Alternatywy self-hosted.**
  - CouchPotato: GPL-3.0, ostatnie wydanie build/3.0.1 z 2015-08-31, repo zarchiwizowane **[źródło: https://github.com/CouchPotato/CouchPotatoServer, dostęp 2026-12-08]**.
  - Watcher3: Apache-2.0, bez wydań, ostatni push 2020-02-13 **[źródło: https://github.com/nosmokingbandit/Watcher3, dostęp 2026-12-08]**.
- **Dlaczego nie.** Powodu repo nie zapisuje. **[wniosek]** Obie alternatywy nie są rozwijane od lat, więc żadna nie jest utrzymywanym zamiennikiem Radarra.
- **Ograniczenia napotkane.**
  - Masowe wyszukiwanie działa równolegle i po cichu pomija indeksy w backoffie, stąd arr-coverage-search (sekcja 2.11) **[commit [`f07d1ad`](https://github.com/ThePhaseless/Interstellar/commit/f07d1ad), 2026-08-27]**.
  - 2026-11-23 folder wgrany przez copyparty jako root zatrzymał masowe usuwanie i na dysku zostały pliki 16 filmów **[commit [`3692ecb`](https://github.com/ThePhaseless/Interstellar/commit/3692ecb), 2026-11-27]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1 i §2.3.

### 2.5. Prowlarr (`prowlarr`)

- **Rola dziś.** Menedżer indeksów, obraz `linuxserver/prowlarr:3.1.0` (v3 od [PR #781](https://github.com/ThePhaseless/Interstellar/pull/781)) **[plik [`Kubernetes/apps/prowlarr/deployment.yaml`](../../../Kubernetes/apps/prowlarr/deployment.yaml)]**. Synchronizuje indeksy do Sonarra i Radarra (`fullSync`) i ustawia im odrzucanie zablokowanych hashy torrentów **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**.
- **Współpraca.** Sonarr, Radarr, arr-coverage-search (wyszukiwanie i stan indeksów), Byparr (wyzwania Cloudflare), Discord (zdrowie).
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy self-hosted.**
  - Jackett: GPL-2.0, v0.25.112 z 2026-12-08, „works as a proxy server that translates queries from applications”, tylko trackery torrent **[źródło: https://github.com/Jackett/Jackett, dostęp 2026-12-08]**.
  - NZBHydra2: GPL-3.0, v9.4.0 z 2026-11-30, metawyszukiwarka nastawiona na Usenet **[źródło: https://github.com/theotherp/nzbhydra2, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje powodu. **[wniosek]** Prowlarr sam wpisuje indeksy do Sonarra i Radarra (`prowlarr_application`, `fullSync`), więc indeksy konfiguruje się w jednym miejscu. Czy Jackett tego nie umie, w jego dokumentacji nie sprawdzono **[nie potwierdzono]**.
- **Ograniczenia napotkane.**
  - Provider `devopsarr/prowlarr` nie ma atrybutu `syncRejectBlocklistedTorrentHashesWhileGrabbing`, a każda aktualizacja aplikacji go resetuje, więc ustawia go `terraform_data` z `curl` do API **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**.
  - Własne proxy przed Byparrem (`byparr-proxy`) usunięto, bo wbudowane definicje Prowlarra przez Byparr dawały te same lub lepsze wyniki **[commit [`c854fe2`](https://github.com/ThePhaseless/Interstellar/commit/c854fe2), 2026-11-05]**. Prowlarr trzyma rozwiązane `cf_clearance` 30 dni, więc przeglądarka Byparra startuje rzadko **[plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §1.2, [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §7.

### 2.6. Byparr (`byparr`)

- **Rola dziś.** Rozwiązuje wyzwania antybotowe dla Prowlarra, zgodnie z API FlareSolverr. Obraz `ghcr.io/thephaseless/byparr:3.1.1`, czyli projekt z przestrzeni nazw właściciela repo **[wniosek]**. Na każde rozwiązanie uruchamia Firefoksa, który zapisuje ok. 77 MB danych tymczasowych, dlatego `/tmp` i `/dev/shm` są w RAM **[plik [`Kubernetes/apps/byparr/deployment.yaml`](../../../Kubernetes/apps/byparr/deployment.yaml)]**.
- **Współpraca.** Woła go Prowlarr (proxy z tagiem 1). Polityka dopuszcza też Sonarra i Radarra **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)]**. Nie ma trasy z zewnątrz.
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy self-hosted.** FlareSolverr: MIT, v3.5.2 z 2026-09-12, „With each request a new browser is launched”, ostatni push 2026-10-24 **[źródło: https://github.com/FlareSolverr/FlareSolverr, dostęp 2026-12-08]**. Innych solverów zgodnych z FlareSolverr nie szukano **[nie potwierdzono]**.
- **Dlaczego nie.** Częściowo zapisane. 2024-07-22 FlareSolverr dostał obraz z gałęzi PR jako „temp fix”, a 2024-07-25 Byparr go zastąpił („fix new prowlarr”) **[commit [`30f7a17`](https://github.com/ThePhaseless/Interstellar/commit/30f7a17), 2024-07-22]**, **[commit [`6c0c661`](https://github.com/ThePhaseless/Interstellar/commit/6c0c661), 2024-07-25]**. Że FlareSolverr przestał wtedy przechodzić wyzwania, to tylko **[wniosek]** z [historia/02](historia/02-rozwoj-compose.md).
- **Ograniczenia napotkane.** README Byparra zastrzega, że nie gwarantuje obejścia wyzwania, tylko „greatly increases the chance” **[źródło: https://github.com/ThePhaseless/Byparr, dostęp 2026-12-08]**. Port otwiera się dopiero po pobraniu bazy GeoIP i adresu wyjściowego **[plik [`Kubernetes/apps/byparr/deployment.yaml`](../../../Kubernetes/apps/byparr/deployment.yaml)]**.
- **Szczegóły w KB.** [historia/02](historia/02-rozwoj-compose.md), [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §1.1-1.2.

### 2.7. qBittorrent (`qbittorrent`)

- **Rola dziś.** Klient BitTorrent, obraz `linuxserver/qbittorrent:5.3.0` z interfejsem VueTorrent (mod `DOCKER_MODS`), `qbittorrent.nerine.dev` za forward-auth **[plik [`Kubernetes/apps/qbittorrent/deployment.yaml`](../../../Kubernetes/apps/qbittorrent/deployment.yaml)]**. Skrypt startowy wymusza ustawienia: własne logowanie wyłączone przez `AuthSubnetWhitelist=0.0.0.0/0` (chroni Traefik i NetworkPolicy), `CSRFProtection` włączone, kolejka z limitem 50 aktywnych pobrań, seedowanie do współczynnika 2 albo 7 dni, bez rozszerzenia `.!qB`, dane wznowienia w SQLite **[plik [`Kubernetes/apps/qbittorrent/scripts/config-init.sh`](../../../Kubernetes/apps/qbittorrent/scripts/config-init.sh)]**.
- **Współpraca.** Wołają go Sonarr, Radarr i Decluttarr (port 8080) **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)]**. Pisze do `downloads-pool-pvc` (unia mergerfs, NVMe jako pierwsza warstwa).
- **Co zastępuje w chmurze.** Nie dotyczy. Najbliższy odpowiednik to płatny seedbox; cen nie zbierano **[wniosek]**.
- **Alternatywy self-hosted.**
  - Transmission: GPLv2 lub GPLv3, 4.1.5 z 2026-12-08 **[źródło: https://github.com/transmission/transmission, dostęp 2026-12-08]**.
  - Deluge: GPL-3.0 z wyjątkiem OpenSSL, tag 2.2.0 z 2025-04-28, model demon/klient na libtorrent **[źródło: https://github.com/deluge-torrent/deluge, dostęp 2026-12-08]**.
  - rTorrent z ruTorrent: GPL-2.0 / GPL-3.0+, v0.16.29 z 2026-11-26 i v5.3.28 z 2026-12-03 **[źródło: https://github.com/rakshasa/rtorrent, https://github.com/Novik/ruTorrent, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje powodu wyboru. Zmiana obrazu z `hotio` na `linuxserver` też jest bez opisu („switch to linuxserver qbittorrent”) **[commit [`180a6a3`](https://github.com/ThePhaseless/Interstellar/commit/180a6a3), 2025-02-22]**. **[wniosek]** Konfiguracja w repo opiera się na kluczach `qBittorrent.conf` i API WebUI, więc zmiana klienta oznacza przepisanie skryptu startowego i ustawień w `servarr.tf`.
- **Ograniczenia napotkane.** Zmiana nazwy `X.mkv.!qB` → `X.mkv` i folder `.unwanted` zrywały otwarte pliki przez mergerfs i NFS. `compression=off` na ZFS rozdmuchał rzadki plik z 0,9 do 79 GiB. Zawężenie `AuthSubnetWhitelist` do CIDR podów zepsuło integrację z *arr (401) **[plik [`CLAUDE.md`](../../../CLAUDE.md)]**, **[plik [`Kubernetes/apps/qbittorrent/scripts/config-init.sh`](../../../Kubernetes/apps/qbittorrent/scripts/config-init.sh)]**, **[commit [`32951f5`](https://github.com/ThePhaseless/Interstellar/commit/32951f5), 2026-08-20]**.
- **Szczegóły w KB.** [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.3 i §5.2, [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §3.

### 2.8. Bazarr (`bazarr`)

- **Rola dziś.** Napisy do seriali i filmów, obraz `linuxserver/bazarr:1.6.2`, `bazarr.nerine.dev` za forward-auth, montuje `media-pvc` z zapisem **[plik [`Kubernetes/apps/bazarr/deployment.yaml`](../../../Kubernetes/apps/bazarr/deployment.yaml)]**.
- **Współpraca.** Czyta listę pozycji z Sonarra i Radarra **[plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)]**. „Bazarr does not scan your disk to detect series and movies. It only manages the series and movies that are indexed in Sonarr and Radarr” **[źródło: https://github.com/morpheus65535/bazarr, dostęp 2026-12-08]**. Konfiguracja (dostawcy napisów, języki) nie jest w gicie, tylko na PVC **[wniosek: brak Terraformu i ConfigMap]**.
- **Co zastępuje w chmurze.** Napisy, które serwis VOD dostarcza w pakiecie **[wniosek]**.
- **Alternatywy self-hosted.**
  - Wtyczka Open Subtitles dla Jellyfina: GPL-3.0, v25 z 2026-09-08, jeden dostawca **[źródło: https://github.com/jellyfin/jellyfin-plugin-opensubtitles, dostęp 2026-12-08]**.
  - subliminal: MIT, 2.8.0 z 2026-10-13, biblioteka i CLI w Pythonie bez interfejsu WWW **[źródło: https://github.com/Diaoul/subliminal, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje powodu. **[wniosek]** Wtyczka Jellyfina korzysta z jednego dostawcy, a subliminal nie ma interfejsu ani integracji z Sonarrem i Radarrem.
- **Ograniczenia napotkane.** Przy OOM kontener s6-overlay raportuje `Completed`/`0` zamiast `OOMKilled` **[plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1.

### 2.9. Recyclarr (`recyclarr`)

- **Rola dziś.** CronJob o 04:00, obraz `ghcr.io/recyclarr/recyclarr:9.0.0`. Synchronizuje profile jakości i formaty własne z przewodników TRaSH do Sonarra i Radarra; konfiguracja w [`configs/sonarr.yaml`](../../../Kubernetes/apps/recyclarr/configs/sonarr.yaml) i [`configs/radarr.yaml`](../../../Kubernetes/apps/recyclarr/configs/radarr.yaml) **[plik [`Kubernetes/apps/recyclarr/cronjob.yaml`](../../../Kubernetes/apps/recyclarr/cronjob.yaml)]**. Opis projektu: „Automatically sync TRaSH Guides to your Sonarr and Radarr instances” **[źródło: https://github.com/recyclarr/recyclarr, dostęp 2026-12-08]**.
- **Współpraca.** Tylko API Sonarra i Radarra.
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy self-hosted.**
  - Configarr: AGPL-3.0, v1.41.1 z 2026-11-29, „Sync TRaSH Guides + custom configs with Sonarr/Radarr”, pomyślany jako zadanie cykliczne **[źródło: https://github.com/raydak-labs/configarr, dostęp 2026-12-08]**.
  - Profilarr: AGPL-3.0, v2.3.1 z 2026-10-21, platforma z własną bazą profili (Dictionarry) zamiast samego TRaSH **[źródło: https://github.com/Dictionarry-Hub/profilarr, dostęp 2026-12-08]**.
  - Notifiarr: klient MIT, synchronizacja TRaSH to płatna funkcja „one-time Patron”; ceny nie znaleziono **[źródło: https://trash-guides.info/Guide-Sync/, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje powodu, Recyclarr jest od 2024-01-15 (z przerwą w lipcu 2024) **[commit [`f17d368`](https://github.com/ThePhaseless/Interstellar/commit/f17d368), 2024-07-17]**. **[wniosek]** Configarr działa w tym samym modelu, Notifiarr wymaga opłaty, a Profilarr korzysta z innej bazy profili niż TRaSH, na którym opierają się konfiguracje w repo.
- **Ograniczenia napotkane.** Profil anime z płaską listą jakości stawiał HDTV-1080p nad WEBDL-1080p. `delete_old_custom_formats` nic nie usuwał, bo stan Recyclarra znika z podem. Od v9 każde uruchomienie startuje własny serwer **[commit [`9495011`](https://github.com/ThePhaseless/Interstellar/commit/9495011), 2026-12-07]**, **[commit [`b79c796`](https://github.com/ThePhaseless/Interstellar/commit/b79c796), 2026-12-07]**. Kolejność `qualities:` to kolejność preferencji, niewidoczna w API **[plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1.

### 2.10. Decluttarr (`decluttarr`)

- **Rola dziś.** Co 10 minut przegląda kolejki Sonarra, Radarra i qBittorrenta i usuwa pobrania nieudane, zawieszone, wolne, osierocone lub niemonitorowane. Obraz `ghcr.io/manimatter/decluttarr:v2.2.0`. Torrenty z tagiem `dont_delete` są chronione **[plik [`Kubernetes/apps/decluttarr/config.yaml`](../../../Kubernetes/apps/decluttarr/config.yaml)]**, **[plik [`Kubernetes/apps/decluttarr/deployment.yaml`](../../../Kubernetes/apps/decluttarr/deployment.yaml)]**.
- **Współpraca.** API Sonarra, Radarra i qBittorrenta.
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy self-hosted.**
  - Cleanuparr: GPL-3.0, v2.11.3 z 2026-11-29, system „strike” i blokowanie złośliwych plików **[źródło: https://github.com/Cleanuparr/Cleanuparr, dostęp 2026-12-08]**.
  - qbit_manage: MIT, v5.0.0 z 2026-11-29, tylko qBittorrent (tagi, osierocone pliki) **[źródło: https://github.com/StuffAnThings/qbit_manage, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje powodu, Decluttarr jest od [`0d3bbfd`](https://github.com/ThePhaseless/Interstellar/commit/0d3bbfd) (2024-07-18). **[wniosek]** qbit_manage nie widzi kolejek Sonarra i Radarra, więc nie zastępuje tej funkcji.
- **Ograniczenia napotkane.** Błędy pamięci masowej (ENOSPC, ESTALE) trzymają torrent w błędzie ponad dwie godziny, a bez `max_strikes` Decluttarr usuwał go od razu. Stąd progi 3-18 prób **[plik [`Kubernetes/apps/decluttarr/config.yaml`](../../../Kubernetes/apps/decluttarr/config.yaml)]**. Lista `tracker.deleted` czyści się tylko przy całkiem pustej kolejce, więc jedno zawieszone pobranie „zatruwa” ją na stałe **[plik [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1.

### 2.11. arr-coverage-search (`arr-coverage-search`)

- **Rola dziś.** Własny skrypt w Pythonie ([`coverage_search.py`](../../../Kubernetes/apps/arr-coverage-search/scripts/coverage_search.py)) w dwóch CronJobach, dla Radarra i dla Sonarra. Szuka po jednej pozycji i nie idzie dalej, dopóki Prowlarr zgłasza któryś z używanych indeksów w backoffie. Harmonogram `0 5 31 2 *` (31 lutego) nigdy się nie wykona, więc job uruchamia się ręcznie (`kubectl create job --from=cronjob/...`) **[plik [`Kubernetes/apps/arr-coverage-search/cronjob.yaml`](../../../Kubernetes/apps/arr-coverage-search/cronjob.yaml)]**. Domyślnie działa na sucho, a tryb na sucho jest tylko dla Radarra **[plik [`Kubernetes/apps/arr-coverage-search/scripts/coverage_search.py`](../../../Kubernetes/apps/arr-coverage-search/scripts/coverage_search.py)]**.
- **Współpraca.** API Prowlarra (stan indeksów) oraz Radarra lub Sonarra (polecenia wyszukiwania).
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy self-hosted.** Wbudowane wyszukiwanie wszystkich brakujących pozycji w Radarrze i Sonarrze. Gotowych narzędzi o tej samej funkcji nie szukano **[nie potwierdzono]**.
- **Dlaczego nie.** Zapisane: masowe wyszukiwanie Radarra jest równoległe i „best-effort”, indeks, który padnie w trakcie, wchodzi w rosnący backoff, a kolejne pozycje są szukane na mniejszym zbiorze indeksów i nic tego nie zgłasza **[commit [`f07d1ad`](https://github.com/ThePhaseless/Interstellar/commit/f07d1ad), 2026-08-27]**.
- **Ograniczenia napotkane.** Sonarr nie ma odpowiednika `isAvailable` z Radarra, a jego `episodeCount` wynosi 0 dla seriali z niemonitorowanymi sezonami, więc filtr niewydanych pozycji jest osobny dla każdej aplikacji **[commit [`13a0d2f`](https://github.com/ThePhaseless/Interstellar/commit/13a0d2f), 2026-08-31]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §1.2 i §2.1.

### 2.12. Konfiguracja aplikacji z Terraformu (`Terraform/apps/*.tf`)

- **Rola dziś.** Osobny root Terraform ustawia aplikacje przez ich API, a nie przez pliki w podach. Providery: `devopsarr/sonarr`, `devopsarr/radarr`, `devopsarr/prowlarr`, `gmichels/adguard`, `goauthentik/authentik`, `ThePhaseless/jellyfin` (0.9.0), `bitwarden/bitwarden-secrets`, `hashicorp/random` (hasło panelu CrowdSec w [`crowdsec.tf`](../../../Terraform/apps/crowdsec.tf)) **[plik [`Terraform/apps/versions.tf`](../../../Terraform/apps/versions.tf)]**. Zawartość plików:

| Plik | Co ustawia | Od |
| --- | --- | --- |
| [`servarr.tf`](../../../Terraform/apps/servarr.tf) | qBittorrent jako klient Sonarra i Radarra, Byparr jako proxy Prowlarra, połączenie Prowlarr → Sonarr/Radarr, webhooki Discorda, zarządzanie mediami (PROPER/REPACK, hardlinki, `extra_file_extensions = "srt"`), powiadomienia do Jellyfina, obejście `terraform_data` dla blokady hashy | [`7a30c5b`](https://github.com/ThePhaseless/Interstellar/commit/7a30c5b), 2026-02-16 |
| [`jellyfin.tf`](../../../Terraform/apps/jellyfin.tf) | biblioteki, wtyczka JellyfinSecurity z OIDC (od 2026-12-11 klient OIDC wprost z `authentik_provider_oauth2.jellyfin`, wcześniej z kopii w Bitwardenie `authentik-jellyfin-client-id`/`-secret`), zaufane proxy, limit bitrate dla klientów zdalnych (150 Mb/s), Quick Connect, osobny klucz API dla *arr | [`43f6a34`](https://github.com/ThePhaseless/Interstellar/commit/43f6a34), 2026-05-14 |
| [`adguard.tf`](../../../Terraform/apps/adguard.tf) | upstream DoH (1.1.1.1, 1.0.0.1), 7 list blokujących (m.in. lista CERT Polska i polskie filtry dla Pi-hole), jedna reguła wyjątku | [`fc84c3d`](https://github.com/ThePhaseless/Interstellar/commit/fc84c3d), 2026-02-20; statyczny plik konfiguracji usunięty w [`81c3675`](https://github.com/ThePhaseless/Interstellar/commit/81c3675), 2026-02-25; blok `dhcp` (wyłączony DHCP z zakresem adresów) usunięty 2026-12-11 w PR porządków (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) |
| [`authentik.tf`](../../../Terraform/apps/authentik.tf) | logowanie tylko kontem Google, grupy (`admins`, `vips`, `gamers`, `watchers`, `writers`, `photos`), providery forward-auth i OIDC, aplikacje (kafelki biblioteki) i wiązania polityk | [`bee6057`](https://github.com/ThePhaseless/Interstellar/commit/bee6057), 2026-02-20 |
| [`crowdsec.tf`](../../../Terraform/apps/crowdsec.tf) | tylko losowe hasło maszyny LAPI dla `crowdsec-web-ui`, zapisane w Bitwardenie | [`efac355`](https://github.com/ThePhaseless/Interstellar/commit/efac355), 2026-10-05 |

- **Współpraca.** Terraform łączy się z API aplikacji przez `./scripts/port-forward-apps.sh` **[plik [`CLAUDE.md`](../../../CLAUDE.md), Workflow]**. Klucze API Sonarra, Radarra i Prowlarra czyta z Bitwardena **[plik [`Terraform/apps/bitwarden.tf`](../../../Terraform/apps/bitwarden.tf)]**; od 2026-12-11 generuje je root główny (sekcja 2.3). Do Jellyfina loguje się jako `admin` hasłem `jellyfin-admin-password`, a na świeżym serwerze provider sam przechodzi kreator startowy i zakłada to konto **[plik [`Terraform/apps/providers.tf`](../../../Terraform/apps/providers.tf)]**, **[plik [`SETUP.md`](../../../SETUP.md), krok G]**. Stan leży w OCI **[plik [`Terraform/apps/backend.tf`](../../../Terraform/apps/backend.tf)]**.
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy.**
  - Ustawienia klikane w interfejsach aplikacji, trzymane tylko na PVC. Tak jest dziś z Seerr i Bazarrem (sekcje 2.2 i 2.8).
  - Pliki konfiguracyjne montowane z ConfigMap. Tak są ustawione Decluttarr, Recyclarr i copyparty, a do 2026-02-25 także AdGuard **[commit [`81c3675`](https://github.com/ThePhaseless/Interstellar/commit/81c3675), 2026-02-25]**.
  - Narzędzia synchronizujące konfigurację *arr z plików, np. Configarr (sekcja 2.9), obejmują tylko profile jakości **[wniosek]**.
- **Dlaczego nie.** Repo nie zapisuje motywu przejścia na Terraform, tylko mechanizm („remove static config in favor of Terraform management”) **[commit [`81c3675`](https://github.com/ThePhaseless/Interstellar/commit/81c3675), 2026-02-25]**. **[wniosek]** Ustawienia w UI nie odtworzą się z gita po utracie PVC, a pliki z ConfigMap nie nadają się dla aplikacji, które same zapisują konfigurację (AdGuard nadpisywał swój plik zmianami z UI, por. pytanie o commity „Synced latest changes” w [pytania-do-autora.md](pytania-do-autora.md)).
- **Ograniczenia napotkane.**
  - Provider wysyła przy każdej zmianie wszystkie atrybuty, więc nieustawione pola wracają do wartości ze stanu albo domyślnych. Stąd zestaw ustawień „lustrzanych” w `radarr_media_management` i jawne `enable_legacy_authorization = false` w Jellyfinie **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**, **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)]**.
  - Atrybutu brakującego w providerze nie da się ustawić inaczej niż wywołaniem API z `local-exec` (sekcja 2.5).
  - Sekret OIDC Jellyfina jest atrybutem tylko do zapisu: nie trafia do stanu, a jego zmianę wymusza podbicie wersji **[commit [`09017c8`](https://github.com/ThePhaseless/Interstellar/commit/09017c8), 2026-11-05]**.
  - Bez działającego port-forwardu i klastra `terraform plan` w tym roocie nie ruszy **[plik [`CLAUDE.md`](../../../CLAUDE.md)]**.
- **Szczegóły w KB.** [technologie/02](technologie/02-iac-gitops-ci.md) §3 i §11.C, [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §8.4 (Authentik) i §9 (CrowdSec).

### 2.13. Immich (`immich`)

- **Rola dziś.** Biblioteka zdjęć pod `photos.nerine.dev`: `immich-server:v3.4.2`, `immich-machine-learning:v3.4.1-openvino` na Arc, Postgres z VectorChord i Redis **[plik [`Kubernetes/apps/immich/deployment.yaml`](../../../Kubernetes/apps/immich/deployment.yaml)]**, **[plik [`Kubernetes/apps/immich/ml-deployment.yaml`](../../../Kubernetes/apps/immich/ml-deployment.yaml)]**. Init container generuje konfigurację: OIDC Authentika z `autoLaunch`, logowanie hasłem wyłączone, SMTP przez Postfix, model CLIP `ViT-SO400M-16-SigLIP2-384__webli` do wyszukiwania **[plik [`Kubernetes/apps/immich/deployment.yaml`](../../../Kubernetes/apps/immich/deployment.yaml)]**. Zmienna `MACHINE_LEARNING_MAX_BATCH_SIZE__FACIAL_RECOGNITION` wskazuje, że działa też rozpoznawanie twarzy **[wniosek z [`ml-deployment.yaml`](../../../Kubernetes/apps/immich/ml-deployment.yaml)]**.
- **Współpraca.** Authentik (OIDC, grupy `photos` i `admins`), Postfix (powiadomienia), NFS `/Storage/Photos`, borgbackup (zrzut bazy i zdjęcia co noc o 03:00) **[plik [`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../Kubernetes/apps/borgbackup/cronjob.yaml)]**.
- **Co zastępuje w chmurze.** Zdjęcia Google (Google One: 1,99 EUR mies. za 100 GB, 9,99 EUR za 2 TB) i zdjęcia w iCloud+ (4,99-299,99 zł mies.) **[wniosek; ceny: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §3]**. Tożsamość zostaje w chmurze, bo Authentik loguje kontem Google **[commit [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec), 2026-02-24]**.
- **Alternatywy self-hosted.** PhotoPrism, Nextcloud Memories, Ente (serwer własny). Tabela: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.2.
- **Dlaczego nie.** Repo nie zapisuje powodu wyboru ani powodu wyłączenia Immicha w 2024 („dont use Immich”) **[commit [`334c89d`](https://github.com/ThePhaseless/Interstellar/commit/334c89d), 2024-02-11]**. **[wniosek]** PhotoPrism nie ma natywnej aplikacji do kopii z telefonu (PWA + PhotoSync), Memories wymaga całego Nextclouda, a Ente szyfruje end-to-end, co wyklucza ML po stronie serwera [nie potwierdzono]; za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.2.
- **Ograniczenia napotkane.** NetworkPolicy wskazywała port Service (3001) zamiast portu poda (2283) i `photos.nerine.dev` zwracało 504 **[commit [`3b84dab`](https://github.com/ThePhaseless/Interstellar/commit/3b84dab), 2026-08-20]**. Cache modeli ML jest lokalny na węźle z GPU **[plik [`Kubernetes/apps/immich/pvc.yaml`](../../../Kubernetes/apps/immich/pvc.yaml)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.2, [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6-7.

### 2.14. copyparty (`copyparty`)

- **Rola dziś.** Serwer plików pod `files.nerine.dev`, obraz `ghcr.io/9001/copyparty-ac:1.20.29` **[plik [`Kubernetes/apps/copyparty/deployment.yaml`](../../../Kubernetes/apps/copyparty/deployment.yaml)]**. Woluminy: `/private` (`admins`), `/members`, `/public` (odczyt dla wszystkich, zapis dla `writers`), `/media` i `/downloads` (oba pełne prawa tylko dla `admins`) **[plik [`Kubernetes/apps/copyparty/copyparty.conf`](../../../Kubernetes/apps/copyparty/copyparty.conf)]**. `/downloads` doszedł 2026-11-27 **[commit [`e7ae5da`](https://github.com/ThePhaseless/Interstellar/commit/e7ae5da), 2026-11-27]**.
- **Współpraca.** Tożsamość i grupy z nagłówków `X-authentik-username` / `X-authentik-groups` od forward-auth (`auth-ord: idp`). Od 2026-12-06 klient WebDAV bez przeglądarki dostaje `401 Basic` i loguje się hasłem aplikacji Authentika **[commit [`e4415f7`](https://github.com/ThePhaseless/Interstellar/commit/e4415f7), 2026-12-06]**. Ten sam `personal-pvc` udostępnia clips-sftp, a `/media` to biblioteka Jellyfina.
- **Co zastępuje w chmurze.** Udostępnianie plików z Google Drive, Dropboxa lub OneDrive; Dropbox Plus 2 TB 9,99 EUR mies. **[wniosek; cena: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §3]**. Klienta synchronizacji folderów nie zastępuje.
- **Alternatywy self-hosted.** Nextcloud, Seafile, Syncthing, FileBrowser (zarchiwizowany). Tabela: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.3.
- **Dlaczego nie.** Repo nie zapisuje powodu. **[wniosek]** copyparty to jeden proces bez bazy danych, który czyta tożsamość z nagłówków Authentika; Nextcloud potrzebuje PHP, bazy i więcej RAM, Syncthing nie udostępnia linkiem. Za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.3.
- **Ograniczenia napotkane.** Zaufanie do nagłówków IdP wymaga, by każda droga szła przez Traefika **[commit [`3cdfd9b`](https://github.com/ThePhaseless/Interstellar/commit/3cdfd9b), 2026-08-20]**. copyparty działa jako root, więc nowe pliki dostają właściciela 1000:1000 i prawa 664/775, inaczej Radarr nie mógł ich usuwać **[commit [`3692ecb`](https://github.com/ThePhaseless/Interstellar/commit/3692ecb), 2026-11-27]**. Flaga `xvol` blokuje wyjście dowiązaniem symbolicznym poza `/public` **[commit [`cf24c25`](https://github.com/ThePhaseless/Interstellar/commit/cf24c25), 2026-11-17]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.3.

### 2.15. clips-sftp (`clips-sftp`)

- **Rola dziś.** Pod z `tailscaled` (`ghcr.io/tailscale/tailscale:v1.106.4`) zarejestrowany w tailnecie jako `files`. Przez Tailscale SSH podaje SFTP jako nieuprzywilejowany użytkownik `clips` z powłoką `nologin`, bez przekierowań portów i PTY, z zamontowanym tylko `personal-pvc` → `public/clips` **[plik [`Kubernetes/apps/clips-sftp/deployment.yaml`](../../../Kubernetes/apps/clips-sftp/deployment.yaml)]**. Dostęp ma `autogroup:owner` jako `clips` **[plik [`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)]**.
- **Współpraca.** Tailscale (uwierzytelnianie), copyparty (te same pliki w `/public`).
- **Co zastępuje w chmurze.** Wysyłanie nagrań przez Google Drive lub Dropbox **[wniosek]**.
- **Alternatywy self-hosted.**
  - SFTP wbudowany w copyparty: SFTP wolniejszy niż WebDAV i FTP według dokumentacji copyparty, za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.3.
  - SFTPGo: AGPL-3.0, v2.7.6 z 2026-09-19, serwer SFTP, HTTP/S, FTP/S i WebDAV **[źródło: https://github.com/drakkan/sftpgo, dostęp 2026-12-08]**.
  - atmoz/sftp: MIT, OpenSSH w kontenerze **[źródło: https://github.com/atmoz/sftp, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje powodu. **[wniosek]** Tailscale SSH sam uwierzytelnia i autoryzuje połączenia w tailnecie i obsługuje SFTP **[źródło: https://tailscale.com/kb/1193/tailscale-ssh, dostęp 2026-12-08]**, więc nie trzeba wystawiać portu 22 ani zarządzać kluczami. SFTPGo i atmoz/sftp potrzebowałyby własnych kont i portu.
- **Ograniczenia napotkane.** Proces SFTP dziedziczy środowisko `tailscaled`, więc klucz autoryzacyjny jest podany plikiem, a nie zmienną. Pod ma osobny katalog, bo kustomization copyparty dokleja etykietę `app: copyparty` do selektorów **[plik [`Kubernetes/apps/clips-sftp/deployment.yaml`](../../../Kubernetes/apps/clips-sftp/deployment.yaml)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.3, [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §7.

### 2.16. AdGuard Home (`adguard`)

- **Rola dziś.** Resolwer DNS z blokowaniem reklam dla LAN (`192.168.1.12`, Cilium LB-IPAM, `externalTrafficPolicy: Local`) i tailnetu (Service `loadBalancerClass: tailscale`, nazwa `adguard`), obraz `adguard/adguardhome:v1.0.1` **[plik [`Kubernetes/apps/adguard/service.yaml`](../../../Kubernetes/apps/adguard/service.yaml)]**, **[plik [`Kubernetes/apps/adguard/service-tailscale.yaml`](../../../Kubernetes/apps/adguard/service-tailscale.yaml)]**. Panel `dns.nerine.dev` nie ma własnego logowania: skrypt usuwa użytkowników z konfiguracji, a chroni go forward-auth i NetworkPolicy **[plik [`Kubernetes/apps/adguard/scripts/disable-admin-auth.sh`](../../../Kubernetes/apps/adguard/scripts/disable-admin-auth.sh)]**. Od 2026-12-11 ten sam skrypt na pustym wolumenie zapisuje minimalny `AdGuardHome.yaml` (HTTP `0.0.0.0:3000`, DNS `0.0.0.0:53`, `filters: []`), więc AdGuard pomija kreator instalacji i od razu przyjmuje konfigurację z Terraformu. Listy filtrów są puste, bo dodaje je `adguard_list_filter`, a AdGuard odrzuca zduplikowany URL **[plik [`Kubernetes/apps/adguard/scripts/disable-admin-auth.sh`](../../../Kubernetes/apps/adguard/scripts/disable-admin-auth.sh)]**, **[plik [`SETUP.md`](../../../SETUP.md), krok F]**.
- **Współpraca.** Konfiguracja z [`adguard.tf`](../../../Terraform/apps/adguard.tf) (sekcja 2.12). `home-backup` co noc o 04:30 zatrzymuje AdGuarda, bo jego PVC jest RWO, i kopiuje dane bez logu zapytań **[plik [`Kubernetes/apps/home-backup/scripts/home-backup.sh`](../../../Kubernetes/apps/home-backup/scripts/home-backup.sh)]**.
- **Co zastępuje w chmurze.** NextDNS: darmowy do 300 000 zapytań mies., Pro 1,99 EUR mies. **[źródło: https://nextdns.io/pricing, dostęp 2026-11-27, za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.4]**.
- **Alternatywy self-hosted.** Pi-hole, Technitium DNS Server. Tabela: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.4.
- **Dlaczego nie.** Repo nie zapisuje powodu, AdGuard jest od 2024-01-15. **[wniosek]** AdGuard ma wbudowany DoH/DoT i provider Terraform (`gmichels/adguard`); Pi-hole wymaga do DoH osobnego oprogramowania (wg README AdGuard Home, źródło konkurencyjne), za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.4.
- **Ograniczenia napotkane.** Gdy leży klaster, leży DNS domowników. Przepisanie `*.nerine.dev` na adres w LAN usunięto 2026-12-02, bo `games.nerine.dev` wskazuje dwa adresy **[commit [`5765f4f`](https://github.com/ThePhaseless/Interstellar/commit/5765f4f), 2026-12-02]**. Nocne zatrzymanie na kopię: czy klienci mają zapasowy resolwer, to pytanie w [pytania-do-autora.md](pytania-do-autora.md).
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §5.2, [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.4.

### 2.17. cloudflare-ddns (`cloudflare-ddns`)

- **Rola dziś.** Utrzymuje rekordy A `nerine.dev` i `*.nerine.dev` na bieżącym, dynamicznym adresie domu. Obraz `favonia/cloudflare-ddns:1.18.0`, tylko IPv4, TTL 60 **[plik [`Kubernetes/apps/cloudflare-ddns/deployment.yaml`](../../../Kubernetes/apps/cloudflare-ddns/deployment.yaml)]**. Rekordy zakłada Terraform z `ignore_changes = [content]`, a komentarz rekordu musi się zgadzać z tym w Terraformie **[commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), 2026-08-21]**, **[commit [`a7d3770`](https://github.com/ThePhaseless/Interstellar/commit/a7d3770), 2026-08-21]**.
- **Współpraca.** API Cloudflare (token z Bitwardena przez ExternalSecret) **[plik [`Kubernetes/apps/cloudflare-ddns/externalsecret.yaml`](../../../Kubernetes/apps/cloudflare-ddns/externalsecret.yaml)]**.
- **Co zastępuje w chmurze.** Płatny DDNS. No-IP: darmowy plan z jedną nazwą i potwierdzaniem co 30 dni, Enhanced 2,50 USD mies. przy płatności rocznej **[źródło: https://www.noip.com/remote-access, dostęp 2026-12-08]**. Tutaj DDNS działa na własnej domenie w darmowym DNS Cloudflare **[wniosek]**.
- **Alternatywy self-hosted.**
  - ddclient: GPL-2.0, v4.0.0 z 2025-01-19, obsługuje wielu dostawców DDNS **[źródło: https://github.com/ddclient/ddclient, dostęp 2026-12-08]**.
  - inadyn: GPL-2.0, zarchiwizowany w październiku 2025 **[źródło: https://github.com/troglobit/inadyn, dostęp 2026-12-08]**.
  - external-dns: Apache-2.0, v0.24.0 z 2026-10-23, rekordy z zasobów Kubernetesa **[źródło: https://github.com/kubernetes-sigs/external-dns, dostęp 2026-12-08]**.
- **Dlaczego nie.** Zapisany jest powód, dla którego potrzebny jest DDNS i rekordy bez proxy Cloudflare (proxy podmieniłoby adres klienta, na którym opiera się CrowdSec) **[commit [`5d7f26e`](https://github.com/ThePhaseless/Interstellar/commit/5d7f26e), 2026-08-21]**. Wyboru obrazu repo nie uzasadnia. **[wniosek]** external-dns tworzy rekordy z adresów Service lub Ingress, a tu adres to publiczne IP routera, którego klaster nie zna; inadyn nie jest już utrzymywany.
- **Ograniczenia napotkane.** Rozbieżny komentarz rekordu dawał ostrzeżenie przy każdym przebiegu **[commit [`a7d3770`](https://github.com/ThePhaseless/Interstellar/commit/a7d3770), 2026-08-21]**.
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §5.1, [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §3.3.

### 2.18. Postfix (`postfix`)

- **Rola dziś.** Przekaźnik SMTP dla powiadomień, obraz `boky/postfix:5.2.1` („Simple postfix relay host ("postfix null client")”) **[źródło: https://github.com/bokysan/docker-postfix, dostęp 2026-12-08]**. Nadawca tylko z `nerine.dev`, relay do OCI Email Delivery z poświadczeniami z Bitwardena **[plik [`Kubernetes/apps/postfix/deployment.yaml`](../../../Kubernetes/apps/postfix/deployment.yaml)]**, **[plik [`Terraform/email.tf`](../../../Terraform/email.tf)]**.
- **Współpraca.** Port 587 przyjmuje z przestrzeni `utilities` (Immich), `authentik` i `observability` (Grafana) **[plik [`Kubernetes/apps/networkpolicies/utilities.yaml`](../../../Kubernetes/apps/networkpolicies/utilities.yaml)]**. Sonarr, Radarr i Prowlarr nie wysyłają e-maili: powiadomienia e-mail dodane 2026-02-24 usunięto dwa dni później i zostały tylko webhooki Discorda **[commit [`de7b99c`](https://github.com/ThePhaseless/Interstellar/commit/de7b99c), 2026-02-26]**, **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**.
- **Co zastępuje w chmurze.** Bezpośrednią wysyłkę z każdej aplikacji do zewnętrznego dostawcy **[wniosek]**. Ceny dostawców transakcyjnych: SendGrid Essentials od 19,95 USD mies. **[źródło: https://www.twilio.com/en-us/products/email-api/pricing.md, dostęp 2026-12-08]**, Mailgun Basic 15 USD mies. za 10 000 e-maili **[źródło: https://www.mailgun.com/pricing/, dostęp 2026-12-08]**, Amazon SES 0,10 USD za 1000 e-maili **[źródło: https://aws.amazon.com/ses/pricing/, dostęp 2026-12-08]**. OCI daje 3000 e-maili mies. bez opłat (za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.7).
- **Alternatywy self-hosted.**
  - msmtp: GPL-3.0+, klient SMTP bez demona **[źródło: https://marlam.de/msmtp/, dostęp 2026-12-08]**.
  - Maddy: GPL-3.0, v0.9.8 z 2026-11-19, „Composable all-in-one mail server” **[źródło: https://github.com/foxcpp/maddy, dostęp 2026-12-08]**.
  - Exim: GPL, MTA; daty wydania na stronie brak **[źródło: https://www.exim.org/, dostęp 2026-12-08]**.
  - Własny serwer odbiorczy: odrzucony w [`docs/email-provider-research.md`](../../email-provider-research.md) („No self-hosting”).
- **Dlaczego nie.** Zapisane jest tylko „No self-hosting” dla skrzynek **[plik [`docs/email-provider-research.md`](../../email-provider-research.md)]**. **[wniosek]** Jeden relay w klastrze trzyma poświadczenia OCI w jednym miejscu zamiast w każdej aplikacji. msmtp nie przyjmuje poczty od innych podów, a Maddy i Exim to pełne serwery pocztowe, których tu nie potrzeba. Własna wysyłka z domowego IP odpada przez listy typu Spamhaus PBL (za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.7).
- **Ograniczenia napotkane.** Repo nie opisuje problemów samego Postfixa w klastrze **[nieznane]**.
- **Szczegóły w KB.** [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §11, [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.7 i §4.2.

### 2.19. Pagewire (`pagewire`, `pagewire-device`)

- **Rola dziś.** Druk i skan na Samsungu SCX-4300 (USB `04e8:342e`, podłączony do talos-2). Panel `ghcr.io/thephaseless/pagewire` pod `print.nerine.dev`, `scan.nerine.dev` przekierowuje na niego **[plik [`Kubernetes/apps/pagewire/ingress.yaml`](../../../Kubernetes/apps/pagewire/ingress.yaml)]**. Kontener urządzenia `pagewire-device` działa jako DaemonSet przypięty do talos-2 z `hostNetwork`, bo ogłasza drukarkę przez mDNS i porty IPP oraz eSCL na adresie węzła w LAN **[plik [`Kubernetes/apps/pagewire-device/daemonset.yaml`](../../../Kubernetes/apps/pagewire-device/daemonset.yaml)]**, **[plik [`Kubernetes/apps/namespaces.yaml`](../../../Kubernetes/apps/namespaces.yaml), komentarz przy `printing`]**. Skany trafiają na NFS `/Storage/Media/Scans`, widoczne w copyparty jako `/media/Scans` **[plik [`Kubernetes/apps/pagewire/pvc.yaml`](../../../Kubernetes/apps/pagewire/pvc.yaml)]**. Przestrzeń nazw na podstawie obrazów to projekt autora **[wniosek]**.
- **Współpraca.** Agent łączy się z panelem na porcie 8081 wspólnym tokenem z Bitwardena **[plik [`Kubernetes/apps/networkpolicies/printing.yaml`](../../../Kubernetes/apps/networkpolicies/printing.yaml)]**, **[commit [`7567e40`](https://github.com/ThePhaseless/Interstellar/commit/7567e40), 2026-12-06]**. Urządzenie USB wystawia `generic-device-plugin` jako `devic.es/usb`, passthrough do VM robi Ansible **[plik [`CLAUDE.md`](../../../CLAUDE.md)]**. Dostęp: `vips` i `admins` **[plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf), `pagewire_access`]**. Polityka dopuszczania pozwala na `hostNetwork` tylko podom `pagewire-device` **[plik [`Kubernetes/apps/pagewire/admission-policy.yaml`](../../../Kubernetes/apps/pagewire/admission-policy.yaml)]**.
- **Co zastępuje w chmurze.** Nie dotyczy chmury. Zastępuje oprogramowanie producenta i drukarkę podpiętą do jednego komputera **[wniosek]**.
- **Alternatywy self-hosted.**
  - CUPS (OpenPrinting): Apache-2.0, v2.4.21 z 2026-12-08 **[źródło: https://openprinting.github.io/cups/, dostęp 2026-12-08]**. Sterownik SpliX wymienia SCX-4300, ale jego rozwój zakończono („Development is discontinued”) **[źródło: https://github.com/OpenPrinting/splix, dostęp 2026-12-08]**.
  - scanservjs: GPL-2.0, v3.3.0 z 2026-08-19, interfejs WWW do SANE; poprzednik w tym repo **[źródło: https://github.com/sbs20/scanservjs, dostęp 2026-12-08]**.
  - AirSane: GPL-3.0, v0.4.16 z 2026-11-02, serwer skanera z protokołem AirScan **[źródło: https://github.com/SimulPiscator/AirSane, dostęp 2026-12-08]**.
- **Dlaczego nie.** Repo nie zapisuje, dlaczego scanservjs zniknął przy przebudowie z 2026-02-01 ani dlaczego powstał własny projekt zamiast CUPS + scanservjs **[nieznane]**. **[wniosek]** Pagewire łączy druk i skan w jednym panelu za Authentikiem; CUPS i scanservjs to dwa osobne interfejsy.
- **Ograniczenia napotkane.** Surowy passthrough USB wymaga konta root@pam, więc robi go Ansible, nie Terraform. Pod w Pending oznacza niezgodną nazwę zasobu `devic.es/usb`, a `usb-access/<urządzenie>` na stronie Status brak `device_ownership_from_security_context` w containerd **[plik [`CLAUDE.md`](../../../CLAUDE.md)]**. Pierwsza wersja tworzyła pody urządzenia przez API Kubernetesa i nie odróżniała braku drukarki od podu w Pending; od 2026-12-06 jest statyczny DaemonSet **[commit [`7567e40`](https://github.com/ThePhaseless/Interstellar/commit/7567e40), 2026-12-06]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.6, [technologie/01](technologie/01-platforma-i-orkiestracja.md) §8 (USB w podach).

### 2.20. Pelican (`pelican-panel`, `pelican-k8s`)

- **Rola dziś.** Panel serwerów gier `ghcr.io/pelican/panel:v1.0.0-rc.4` z bazą SQLite pod `games.nerine.dev` **[plik [`Kubernetes/apps/pelican-panel/deployment.yaml`](../../../Kubernetes/apps/pelican-panel/deployment.yaml)]**. Zamiast demona Wings działa chart `pelican-k8s` 2.5.0: bramka, operator i zasób `GameServer`, z którego powstają pody gier w `pelican-servers` **[plik [`Kubernetes/apps/pelican-k8s/kustomization.yaml`](../../../Kubernetes/apps/pelican-k8s/kustomization.yaml)]**. Gry dostają adres `192.168.1.13`, SFTP nie jest wystawiony, pody gier nie łączą się z innymi podami **[plik [`Kubernetes/apps/pelican-k8s/values.yaml`](../../../Kubernetes/apps/pelican-k8s/values.yaml)]**. Katalog `charts/pelican-k8s-2.4.2` to lokalny cache Helma, ignorowany przez git (wzorzec `charts/` w [`.gitignore`](../../../.gitignore)).
- **Współpraca.** Authentik: forward-auth dla `gamers`, `vips`, `admins` plus OIDC w panelu; przycisk logowania nosi nazwę „Google” **[plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf), `pelican_gate_access`, `pelican_access`]**, **[plik [`Kubernetes/apps/pelican-panel/deployment.yaml`](../../../Kubernetes/apps/pelican-panel/deployment.yaml)]**. Sidecar `pelican-sync` rejestruje węzeł i nadaje role **[plik [`Kubernetes/apps/pelican-panel/scripts/pelican-sync.php`](../../../Kubernetes/apps/pelican-panel/scripts/pelican-sync.php)]**. Bramka woła panel przez `hostAliases` na Traefika **[plik [`Kubernetes/apps/pelican-k8s/kustomization.yaml`](../../../Kubernetes/apps/pelican-k8s/kustomization.yaml)]**. Cilium LB-IPAM i DSR niosą ruch graczy. Kopię panelu robi `pelican-backup` (sekcja 2.22). Descheduler pomija `pelican-servers` (sekcja 2.23).
- **Co zastępuje w chmurze.** Płatny hosting serwerów gier albo Minecraft Realms **[wniosek]**. Cen nie zebrano w bazie **[nieznane]**.
- **Alternatywy self-hosted.**
  - Pterodactyl, PufferPanel, Crafty Controller: tabela w [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.9.
  - Pterodactyl Wings: MIT, v1.13.6 z 2026-12-01, wymaga systemu z Dockerem, nie Kubernetesa **[źródło: https://github.com/pterodactyl/wings, dostęp 2026-12-08]**.
  - Agones: Apache-2.0, v1.62.0 z 2026-11-04, „Dedicated Game Server Hosting and Scaling for Multiplayer Games on Kubernetes”, projekt CNCF sandbox **[źródło: https://github.com/agones-dev/agones, dostęp 2026-12-08]**. Nie ma panelu dla graczy **[wniosek]**.
- **Dlaczego nie.** Repo nie zapisuje powodu wyboru Pelicana ani pelican-k8s **[nieznane]**, [PR #794](https://github.com/ThePhaseless/Interstellar/pull/794). Zapisane są decyzje wewnątrz: brak limitów zasobów, bo „jeden węzeł i zaufani użytkownicy” **[commit [`cb3c984`](https://github.com/ThePhaseless/Interstellar/commit/cb3c984), 2026-12-01]**. **[wniosek]** Wings potrzebuje hosta z Dockerem, a pelican-k8s pozwala uruchamiać gry jako zwykłe pody w istniejącym klastrze.
- **Ograniczenia napotkane.** Valheim (8 GB) czekał w Pending na pamięć, wolumen nie mieścił się w limicie Longhorna, UDP gier działa tylko w trybie DSR, a przepisanie DNS w AdGuardzie trzeba było usunąć: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.9. Usunięcie CRD skasowałoby wszystkie `GameServer` i ich wolumeny, stąd `Prune=false` **[plik [`Kubernetes/apps/pelican-k8s/kustomization.yaml`](../../../Kubernetes/apps/pelican-k8s/kustomization.yaml)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.9, [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §5.10, [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §10.1.

### 2.21. c-oop (`c-oop`)

- **Rola dziś.** Współdzielony edytor C++ pod `c-oop.nerine.dev`, obraz `ghcr.io/thephaseless/c-oop:1.1.0` (projekt autora **[wniosek]**). Publiczny bez logowania, bezstanowy: pliki statyczne i relay sygnalizacji w pamięci procesu, więc jedna replika. Pokój to sekret we fragmencie linku, który nie dociera do serwera **[plik [`Kubernetes/apps/c-oop/deployment.yaml`](../../../Kubernetes/apps/c-oop/deployment.yaml)]**, **[plik [`Kubernetes/apps/c-oop/ingress.yaml`](../../../Kubernetes/apps/c-oop/ingress.yaml)]**, **[commit [`d9446b8`](https://github.com/ThePhaseless/Interstellar/commit/d9446b8), 2026-11-22]**.
- **Współpraca.** Tylko Traefik (`public-chain` i własny limit `c-oop-per-ip`) **[plik [`Kubernetes/apps/c-oop/ingress.yaml`](../../../Kubernetes/apps/c-oop/ingress.yaml)]**.
- **Co zastępuje w chmurze.** Edytory online z kompilatorem. Replit Core 18 USD mies. przy płatności rocznej **[źródło: https://replit.com/pricing, dostęp 2026-12-08]**. OnlineGDB jest darmowy i daje linki do udostępniania **[źródło: https://www.onlinegdb.com/, dostęp 2026-12-08]**.
- **Alternatywy self-hosted.** Compiler Explorer: BSD-2-Clause, kompilatory w przeglądarce z podglądem asemblera **[źródło: https://github.com/compiler-explorer/compiler-explorer, dostęp 2026-12-08]**. Wspólnej edycji na żywo w jego opisie nie ma **[wniosek]**.
- **Dlaczego nie.** Repo nie zapisuje powodu **[nieznane]**. Komentarz przy limicie mówi o „klasie za jednym adresem”, co sugeruje użycie na zajęciach **[wniosek z [`Kubernetes/apps/c-oop/ingress.yaml`](../../../Kubernetes/apps/c-oop/ingress.yaml)]**.
- **Ograniczenia napotkane.** Otwarte gniazdo sygnalizacji zajmuje slot z globalnej puli 500 żądań `public-chain`, więc limit na adres wynosi 150 **[plik [`Kubernetes/apps/c-oop/ingress.yaml`](../../../Kubernetes/apps/c-oop/ingress.yaml)]**.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.8.

### 2.22. Kopie zapasowe (`borgbackup`, `media-backup`, `home-backup`, `pelican-backup`)

- **Rola dziś.** Cztery CronJoby piszą do jednego repozytorium Borg na Hetzner Storage Box:

| Katalog | Godzina | Co kopiuje | Jak |
| --- | --- | --- | --- |
| [`borgbackup`](../../../Kubernetes/apps/borgbackup/cronjob.yaml) | 03:00 | zdjęcia Immicha (bez miniatur i transkodów), `personal-pvc` z regułami wzorców, zrzuty Postgresa Immicha i Authentika | init containery `pg_dump`, potem borg |
| [`media-backup`](../../../Kubernetes/apps/media-backup/cronjob.yaml) | 04:00 | PVC konfiguracji z etykietą `backup.interstellar/enabled=true`: Jellyfin, Seerr, Sonarr, Radarr, Prowlarr, Bazarr, qBittorrent | orkiestrator tworzy osobny Job na każdy PVC, obok poda aplikacji |
| [`home-backup`](../../../Kubernetes/apps/home-backup/cronjob.yaml) | 04:30 | dane AdGuarda bez logu zapytań | zatrzymuje AdGuarda (PVC RWO), kopiuje, uruchamia ponownie |
| [`pelican-backup`](../../../Kubernetes/apps/pelican-backup/cronjob.yaml) | 04:45 | PVC panelu `pelican-data` | borg na woluminie panelu |

  Źródła: pliki z tabeli, [`media-backup-orchestrator.sh`](../../../Kubernetes/apps/media-backup/scripts/media-backup-orchestrator.sh), [`home-backup.sh`](../../../Kubernetes/apps/home-backup/scripts/home-backup.sh), etykiety w `pvc.yaml` aplikacji media, [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md) (podział pokrycia kopii na trzy mechanizmy).
- **Współpraca.** Hetzner Storage Box przez SSH (port 23), klucz i hasło repozytorium z Bitwardena **[plik [`Terraform/hetzner.tf`](../../../Terraform/hetzner.tf)]**. Alert Grafany, gdy kopia nie udała się przez 36 h (za [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6).
- **Co zastępuje w chmurze.** Usługi kopii w chmurze. Sam cel kopii jest w chmurze (Storage Box BX11 3,20 EUR mies. netto za 1 TB), więc kopie zostają w chmurze **[wniosek; cena: [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6]**.
- **Alternatywy self-hosted.** restic, Kopia, Velero; cele B2 i S3: [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6.
- **Dlaczego nie.** Zapisane wobec kopii Longhorna: Borg zostaje dla deduplikacji na poziomie bloków i kompresji zstd **[commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), 2026-06-03]**. Wobec restic i Kopii powodu brak (pytanie w [pytania-do-autora.md](pytania-do-autora.md)).
- **Ograniczenia napotkane.** Blokada jednego repozytorium przy nachodzących jobach, zabity pod zostawiający blokadę, wzorce `fm:` bez ponownego dołączania, `apk add` przy każdym uruchomieniu: [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6. Dane serwerów gier i biblioteka mediów nie mają kopii poza domem **[wniosek: żaden job ich nie montuje]**.
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §6-7, [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md) B.5.

### 2.23. descheduler (`descheduler`)

- **Rola dziś.** CronJob w `kube-system` co 4 godziny, `registry.k8s.io/descheduler/descheduler:v0.37.0`, profil `LowNodeUtilization` na rzeczywistym zużyciu (progi 50% / 80%), bez przestrzeni `pelican-servers`, bo wyrzucenie poda gry rozłącza graczy **[plik [`Kubernetes/apps/descheduler/policy-configmap.yaml`](../../../Kubernetes/apps/descheduler/policy-configmap.yaml)]**, **[plik [`Kubernetes/apps/descheduler/cronjob.yaml`](../../../Kubernetes/apps/descheduler/cronjob.yaml)]**. Aplikacja platformowa, ale jej manifest leży w `apps/`.
- **Współpraca.** metrics-server (dane o zużyciu), domyślny scheduler (nowe miejsce dla wyrzuconych podów): „descheduler does not schedule replacement of evicted pods but relies on the default scheduler for that” **[źródło: https://github.com/kubernetes-sigs/descheduler, dostęp 2026-12-08]**.
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy.** Ręczne `kubectl rollout restart` albo reguły rozkładu podów przy planowaniu (np. `topologySpreadConstraints`), które nie przenoszą już działających podów **[wniosek]**. README descheduler'a uzasadnia projekt tym, że „The original scheduling decision does not hold true any more”, gdy węzły są niedociążone lub przeciążone **[źródło: https://github.com/kubernetes-sigs/descheduler, dostęp 2026-12-08]**.
- **Dlaczego nie.** Commit wprowadzający podaje tylko, co dodano (z progami „upstream default”), bez motywu **[commit [`1fffc31`](https://github.com/ThePhaseless/Interstellar/commit/1fffc31), 2026-06-27]**. Wyłączenie `pelican-servers` ma zapisany powód **[plik [`Kubernetes/apps/descheduler/policy-configmap.yaml`](../../../Kubernetes/apps/descheduler/policy-configmap.yaml)]**.
- **Ograniczenia napotkane.** Repo nie opisuje problemów **[nieznane]**.
- **Szczegóły w KB.** [technologie/01](technologie/01-platforma-i-orkiestracja.md) §8.

### 2.24. NetworkPolicies (`networkpolicies`)

- **Rola dziś.** Domyślne odrzucanie ruchu przychodzącego w `media`, `utilities`, `home`, `printing` i `pelican`, a potem jawne zezwolenia: Traefik do interfejsów WWW, połączenia między aplikacjami *arr, DNS do AdGuarda, nadawcy do Postfixa, agent do Pagewire **[pliki [`Kubernetes/apps/networkpolicies/`](../../../Kubernetes/apps/networkpolicies/)]**. W `pelican` są też pierwsze w repo reguły ruchu wychodzącego (panel tylko do DNS, Traefika, internetu i API serwera) **[plik [`Kubernetes/apps/networkpolicies/pelican.yaml`](../../../Kubernetes/apps/networkpolicies/pelican.yaml)]**.
- **Współpraca.** Egzekwuje je Cilium (od 2026-12-01; wcześniej kube-network-policies przy Flannelu). Te same reguły są źródłem krawędzi diagramu w sekcji 1.1.
- **Co zastępuje w chmurze.** Nie dotyczy.
- **Alternatywy.** `CiliumNetworkPolicy` (używana tylko dla dostępu panelu Pelican do API serwera) albo brak segmentacji **[plik [`Kubernetes/apps/networkpolicies/pelican.yaml`](../../../Kubernetes/apps/networkpolicies/pelican.yaml)]**. Porównanie CNI: [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §10.3.
- **Dlaczego nie.** Zapisane: płaska sieć podów pozwalała z dowolnego poda ustawić w qBittorrencie program uruchamiany po pobraniu i podszyć się pod grupę `admins` w copyparty **[commit [`a7d5281`](https://github.com/ThePhaseless/Interstellar/commit/a7d5281), 2026-08-19]**, **[commit [`d390292`](https://github.com/ThePhaseless/Interstellar/commit/d390292), 2026-08-20]**. Ruch wychodzący celowo pominięto poza `pelican`, bo zepsułby DNS, indeksy i pobieranie obrazów (za [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.3).
- **Ograniczenia napotkane.** Reguły dopasowują porty kontenera, nie Service; polityka bez egzekwującego CNI nic nie robi; kube-network-policies logowało każdy pakiet: [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.3.
- **Szczegóły w KB.** [historia/05](historia/05-publiczne-wystawienie-i-stan-obecny.md) §4.3, [technologie/03](technologie/03-siec-i-bezpieczenstwo.md) §10 i §12.

### 2.25. Zasoby wspólne (`common`)

- **Rola dziś.** Nie jest aplikacją. Zawiera:
  - statyczne PV i PVC na NFS z hosta: `media-pvc` (`/Storage/Media`, 8Ti), `downloads-pool-pvc` (`/srv/downloads`, 4Ti), `personal-pvc` (`/SSDStorage`, 256Gi), `immich-upload` (`/Storage/Photos`, 500Gi) **[plik [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)]**; adres serwera NFS wstawia Kustomize z ConfigMapy **[plik [`Kubernetes/apps/common/nfs-storage-config.yaml`](../../../Kubernetes/apps/common/nfs-storage-config.yaml)]**, **[plik [`Kubernetes/kustomization.yaml`](../../../Kubernetes/kustomization.yaml)]**;
  - `media-runtime-config`: `PUID`/`PGID` 1000, `UMASK` 002, strefa `Europe/Warsaw` dla obrazów linuxserver **[plik [`Kubernetes/apps/common/media-runtime-config.yaml`](../../../Kubernetes/apps/common/media-runtime-config.yaml)]**;
  - konta usług `default` bez montowania tokenu; obciążenia, które potrzebują tokenu, mają własne konta (komentarz w pliku wymienia `media-backup` i `home-backup`) **[plik [`Kubernetes/apps/common/default-serviceaccounts.yaml`](../../../Kubernetes/apps/common/default-serviceaccounts.yaml)]**. Do 2026-12-11 był tu też RBAC `arr-configurator` dla sidecara `api-extractor`, który pozwalał tylko na `get`/`patch` Secretu `arr-api-keys` **[commit [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42), [`rbac.yaml`](https://github.com/ThePhaseless/Interstellar/blob/cf37e42/Kubernetes/apps/common/rbac.yaml)]**;
  - ExternalSecrets `arr-api-keys` (media) i `cloudflare-api-token` (traefik) **[plik [`Kubernetes/apps/common/externalsecrets.yaml`](../../../Kubernetes/apps/common/externalsecrets.yaml)]**.
- **Współpraca.** Używają go wszystkie aplikacje media, Immich, copyparty, clips-sftp i Pagewire.
- **Co zastępuje w chmurze / alternatywy / dlaczego nie.** Nie dotyczy. Wybór statycznych PV zamiast `nfs-csi` to pytanie w [pytania-do-autora.md](pytania-do-autora.md) i temat [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §2.
- **Ograniczenia napotkane.** Wspólne `uid`/`gid` 1000 i `umask 002` są warunkiem, żeby Sonarr i Radarr mogły usuwać pliki zapisane przez inne aplikacje (sekcje 2.4 i 2.14). Niepodpięty skrypt `configure-seerr.sh` usunięto 2026-12-11 (sekcja 1.1).
- **Szczegóły w KB.** [technologie/04](technologie/04-dane-kopie-sekrety-monitoring.md) §2-3 i §8.

### 2.26. Home Assistant (VM poza Kubernetesem)

- **Rola dziś.** Automatyka domowa w VM na Proxmoxie pod `192.168.1.186:8123`, Zigbee przez ZHA z koordynatorem CH340 przekazanym mapowaniem USB `Zigbee`; urządzenia Tuya (żarówka, trzy gniazdka) i przełącznik Aqara E1 **[plik [`CLAUDE.md`](../../../CLAUDE.md)]**, **[plik [`Ansible/setup-proxmox.yaml`](../../../Ansible/setup-proxmox.yaml)]**. VM nie jest opisana w Terraformie **[wniosek: brak w [`Terraform/`](../../../Terraform/)]**. Z Home Assistanta pochodzą pomiary mocy serwera z gniazdka z pomiarem; która encja i które gniazdko mierzą serwer dzisiaj, jest niepewne i czeka na potwierdzenie autora **[za [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md) C.1]**.
- **Współpraca.** Tailscale (tag `tag:homeassistant`, dostęp z tego taga do urządzeń członków tailnetu) **[plik [`Tailscale/policy.hujson`](../../../Tailscale/policy.hujson)]**. Z klastrem repo nie pokazuje połączeń **[nieznane]**.
- **Co zastępuje w chmurze.** Aplikacje i chmury producentów (Tuya, Aqara) oraz Home Assistant Cloud (7,50 EUR mies. bez VAT) **[wniosek; cena: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.5]**.
- **Alternatywy self-hosted.** openHAB, Domoticz, Zigbee2MQTT zamiast ZHA: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.5.
- **Dlaczego nie.** Repo nie zapisuje powodu wyboru ani przejścia z kontenera na VM **[commit [`929e6b4`](https://github.com/ThePhaseless/Interstellar/commit/929e6b4), 2025-08-15]**. **[wniosek]** Add-ony ma tylko instalacja HA OS, a nie Container (za [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.5).
- **Ograniczenia napotkane.** Brak aktualizacji OTA dla Tuya, podwójne naciśnięcia Aqara E1 wymagają ręcznego zapisu atrybutu, bany IP za nieudane logowania, VM nie wstanie bez koordynatora: [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.5.
- **Szczegóły w KB.** [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.5, [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md).

## 3. Tabela zbiorcza

Kolumna „Dowód” mówi, skąd jest powód w kolumnie „Dlaczego nie”: **zapisany** (commit, PR lub komentarz w repo podaje motyw), **częściowo** (zapisana jest część decyzji, reszta to wniosek), **[wniosek]** (repo nie podaje motywu, jest tylko kompromis z dokumentacji), **[nieznane]** (brak nawet wniosku).

| Aplikacja | Rola | Zastępowana usługa chmurowa | Główna alternatywa self-hosted | Dlaczego nie ona | Dowód |
| --- | --- | --- | --- | --- | --- |
| Jellyfin | serwer multimediów, transkodowanie na GPU | VOD, Plex Pass | Plex, Emby | płatny zdalny dostęp (Plex) i płatne transkodowanie GPU (Emby) | [wniosek] |
| Seerr | prośby o filmy i seriale | brak odpowiednika | Ombi | Seerr kontynuuje Jellyseerr; o Ombi repo milczy | [wniosek] |
| Sonarr | biblioteka seriali | katalog seriali VOD | Medusa | reszta łańcucha pisana pod API Sonarra | [wniosek] |
| Radarr | biblioteka filmów | katalog filmów VOD | CouchPotato, Watcher3 | alternatywy nierozwijane | [wniosek] |
| Prowlarr | menedżer indeksów | nie dotyczy | Jackett | Prowlarr sam synchronizuje indeksy do aplikacji | [wniosek] |
| Byparr | wyzwania antybotowe dla Prowlarra | nie dotyczy | FlareSolverr | FlareSolverr wymagał „temp fix” w 07.2024 | częściowo |
| qBittorrent | klient pobierania | seedbox | Transmission, Deluge | konfiguracja oparta na kluczach i API qBittorrenta | [wniosek] |
| Bazarr | napisy | napisy w VOD | wtyczka Open Subtitles | jeden dostawca, brak integracji z *arr | [wniosek] |
| Recyclarr | profile jakości z TRaSH | nie dotyczy | Configarr | ten sam model; Notifiarr płatny | [wniosek] |
| Decluttarr | sprzątanie kolejek | nie dotyczy | Cleanuparr | qbit_manage nie widzi kolejek *arr; Cleanuparr nieporównany | [wniosek] |
| arr-coverage-search | wyszukiwanie po jednej pozycji z kontrolą backoffu | nie dotyczy | wyszukiwanie masowe w Radarrze | równoległe, po cichu pomija indeksy w backoffie | zapisany |
| Terraform `apps/*.tf` | konfiguracja aplikacji przez API | nie dotyczy | ustawienia w UI, pliki z ConfigMap | UI nie odtworzy się z gita; AdGuard nadpisywał plik | [wniosek] |
| Immich | zdjęcia z ML | Zdjęcia Google / Google One, iCloud+ | PhotoPrism | brak natywnej aplikacji do kopii z telefonu | [wniosek] |
| copyparty | serwer plików | Google Drive, Dropbox, OneDrive (udostępnianie) | Nextcloud | jeden proces bez bazy, tożsamość z nagłówków | [wniosek] |
| clips-sftp | SFTP do jednego katalogu | Drive/Dropbox do wysyłki nagrań | SFTPGo | Tailscale SSH bez otwartego portu i własnych kont | [wniosek] |
| AdGuard Home | DNS z blokowaniem | NextDNS | Pi-hole | wbudowany DoH, provider Terraform | [wniosek] |
| cloudflare-ddns | DDNS dla domeny | No-IP i podobne | ddclient, external-dns | external-dns nie zna IP routera; inadyn zarchiwizowany | częściowo |
| Postfix | relay powiadomień | SendGrid, Mailgun, SES | msmtp | „No self-hosting” dla skrzynek; relay trzyma poświadczenia w jednym miejscu | częściowo |
| Pagewire | druk i skan przez WWW | nie dotyczy chmury | CUPS + scanservjs | jeden panel za Authentikiem | [wniosek] |
| Pelican + pelican-k8s | serwery gier jako pody | hosting gier, Realms | Pterodactyl, Agones | Wings wymaga Dockera; motyw nieznany | [nieznane] |
| c-oop | wspólny edytor C++ | Replit, OnlineGDB | Compiler Explorer | brak zapisu | [nieznane] |
| Kopie (4 joby borg) | kopia poza domem | usługi kopii w chmurze | restic, Kopia | deduplikacja i zstd wobec kopii Longhorna | częściowo |
| descheduler | wyrównywanie obciążenia węzłów | nie dotyczy | ręczne restarty, reguły rozkładu | brak motywu, zapisane tylko wyłączenie Pelicana | częściowo |
| NetworkPolicies | segmentacja ruchu | nie dotyczy | brak segmentacji | płaska sieć dawała RCE przez qBittorrent i podszycie w copyparty | zapisany |
| `common` | wspólne PV, konfiguracja, RBAC | nie dotyczy | nie dotyczy | nie dotyczy | nie dotyczy |
| Home Assistant (VM) | automatyka domowa, Zigbee | chmury Tuya/Aqara, Nabu Casa | openHAB | add-ony tylko w HA OS | [wniosek] |

## 4. Narzędzia automatyzacji mediów jako narzędzia ogólnego przeznaczenia

Ocena prawna i etyczna tej części stosu jest w osobnym pliku bazy, [media-prawo-i-etyka.md](media-prawo-i-etyka.md) (powstaje równolegle). Tutaj są tylko fakty: jak narzędzia opisują się same i co jest potrzebne, żeby obsługiwały pliki zdobyte legalnie, np. zgrane z własnych płyt.

### 4.1. Jak narzędzia opisują się same

| Narzędzie | Opis projektu (cytat) | Źródło (dostęp 2026-12-08) |
| --- | --- | --- |
| Sonarr | „Smart PVR for newsgroup and bittorrent users.” | https://github.com/Sonarr/Sonarr |
| Radarr | „Movie organizer/manager for usenet and torrent users.” | https://github.com/Radarr/Radarr |
| Prowlarr | „Prowlarr is an indexer manager/proxy built on the popular *arr .net/reactjs base stack” | https://github.com/Prowlarr/Prowlarr |
| Bazarr | „Bazarr is a companion application to Sonarr and Radarr. It manages and downloads subtitles based on your requirements.” | https://github.com/morpheus65535/bazarr |
| qBittorrent | „The qBittorrent project aims to provide an open-source software alternative to µTorrent.” | https://www.qbittorrent.org/ |
| Recyclarr | „Automatically sync TRaSH Guides to your Sonarr and Radarr instances” | https://github.com/recyclarr/recyclarr |
| Decluttarr | „Watches radarr, sonarr, lidarr, readarr, whisparr and sportarr download queues and removes downloads if they become stalled or no longer needed.” | https://github.com/ManiMatter/decluttarr |
| Byparr | „Get your valid antibot cookies yourself!” | https://github.com/ThePhaseless/Byparr |
| FlareSolverr | „FlareSolverr is a proxy server to bypass Cloudflare and DDoS-GUARD protection.” | https://github.com/FlareSolverr/FlareSolverr |
| Seerr | „Open-source media request and discovery manager for Jellyfin, Plex, and Emby.” | https://github.com/seerr-team/seerr |
| Jellyfin | „Jellyfin is the volunteer-built media solution that puts you in control of your media.” | https://jellyfin.org/ |

Fakty z repo do tej sekcji: jedynym klientem pobierania, jaki repo konfiguruje dla Sonarra i Radarra, jest qBittorrent z protokołem `torrent` **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**. Klient Usenetu w repo nie występuje **[wniosek: brak w [`Kubernetes/apps/`](../../../Kubernetes/apps/)]**.

### 4.2. Biblioteka z plików zdobytych legalnie (np. z własnych płyt)

Co jest w repo:
- Jellyfin czyta biblioteki z `/media/Movies` i `/media/TVShows`, czyli z NFS `/Storage/Media` **[plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)]**, **[plik [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)]**.
- Ten sam katalog jest w copyparty jako `/media`, z pełnymi prawami dla `@admins`, więc plik można tam wgrać przez przeglądarkę lub WebDAV **[plik [`Kubernetes/apps/copyparty/copyparty.conf`](../../../Kubernetes/apps/copyparty/copyparty.conf)]**.
- Pliki wgrane przez copyparty dostają `uid`/`gid` 1000 i prawa 664/775, bo inaczej Radarr i Sonarr (uid 1000) nie mogą ich usuwać **[commit [`3692ecb`](https://github.com/ThePhaseless/Interstellar/commit/3692ecb), 2026-11-27]**, **[plik [`Kubernetes/apps/common/media-runtime-config.yaml`](../../../Kubernetes/apps/common/media-runtime-config.yaml)]**.
- Profil jakości filmów zawiera jakości `Remux-2160p`, `Bluray-2160p`, `Remux-1080p`, `Bluray-1080p` i niższe **[plik [`Kubernetes/apps/recyclarr/configs/radarr.yaml`](../../../Kubernetes/apps/recyclarr/configs/radarr.yaml)]**.
- Sonarr i Radarr skanują dysk przy każdym odświeżeniu metadanych (`rescan_after_refresh = "always"`) **[plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]**.

Co mówi dokumentacja narzędzi:
- **Jellyfin, nazwy.** Folder filmu: `Movie Name (year) [metadata provider id]`, plik o tej samej nazwie **[źródło: https://jellyfin.org/docs/general/server/media/movies, dostęp 2026-12-08]**. Seriale: folder serialu, w nim foldery sezonów `Season *` (pełne słowo „Season” i numer), odcinki z oznaczeniem `S01E01` **[źródło: https://jellyfin.org/docs/general/server/media/shows, dostęp 2026-12-08]**.
- **Jellyfin, struktury płyt.** „`VIDEO_TS` or `BDMV` folders do not support multiple versions, multiple parts or external subtitle/audio tracks.” „`.iso` files and other disc image formats should work, but are not supported.” **[źródło: https://jellyfin.org/docs/general/server/media/movies, dostęp 2026-12-08]**. Strona o serialach zaleca przepakowanie obrazów płyt do `mkv` i MKVToolNix do dzielenia plików z wieloma odcinkami **[źródło: https://jellyfin.org/docs/general/server/media/shows, dostęp 2026-12-08]**.
- **Jellyfin, biblioteka.** Bibliotekę dodaje się w Dashboard → Libraries, a jedna biblioteka może mieć wiele ścieżek **[źródło: https://jellyfin.org/docs/general/server/libraries, dostęp 2026-12-08]**. Tu biblioteki zakłada Terraform (sekcja 2.12).
- **Narzędzie do zgrywania (przykład).** MakeMKV opisuje się jako „format converter, otherwise called "transcoder"” **[źródło: https://www.makemkv.com/, dostęp 2026-12-08]**. Dokumentacja Jellyfina o filmach, serialach i bibliotekach go nie wymienia.
- **Radarr, Library Import.** „Library Import allows you to import existing organized movies and each movie's file via existing files in the path directory.” Nie służy do importu z folderu pobrań, a foldery i pliki muszą mieć w nazwie rok **[źródło: https://github.com/Servarr/Wiki/blob/master/radarr/library.md, dostęp 2026-12-08]**.
- **Radarr, Manual Import.** Ręczny import pliku dla filmu dodanego do Radarra „from any folder that Radarr can access”. „Refresh & Scan” odświeża metadane i skanuje folder filmu **[źródło: https://github.com/Servarr/Wiki/blob/master/radarr/library.md, dostęp 2026-12-08]**.
- **Radarr bez wyszukiwania.** Monitorowanie `None` wyłącza obserwację RSS, a „Search on Add” trzeba włączyć, żeby Radarr szukał przy dodaniu **[źródło: https://github.com/Servarr/Wiki/blob/master/radarr/quick-start-guide.md, dostęp 2026-12-08]**. Czy Radarr i Sonarr działają w ogóle bez indeksu i klienta pobierania, wiki wprost nie mówi **[nie potwierdzono]**.
- **Radarr i Sonarr, nazwy.** Settings → Media Management: „Standard Movie Format”, „Movie Folder Format”, „Rename Movies” (Radarr) oraz „Standard Episode Format”, „Rename Episodes” (Sonarr) **[źródło: https://github.com/Servarr/Wiki/blob/master/radarr/settings.md, https://github.com/Servarr/Wiki/blob/master/sonarr/settings.md, dostęp 2026-12-08]**.
- **Sonarr, import.** Library Import dla istniejących, uporządkowanych seriali; nie dla folderu pobrań. Manual Import (strona Wanted) importuje pliki z dowolnego dostępnego miejsca dla seriali już dodanych. Wyszukiwanie brakujących odcinków przy dodaniu to opcja („Start search for missing episodes”) **[źródło: https://github.com/Servarr/Wiki/blob/master/sonarr/library.md, https://github.com/Servarr/Wiki/blob/master/sonarr/wanted.md, dostęp 2026-12-08]**.
- **Bazarr.** Obsługuje tylko pozycje znane Sonarrowi i Radarrowi i potrafi przeskanować istniejącą bibliotekę pod kątem napisów wewnętrznych i zewnętrznych **[źródło: https://github.com/morpheus65535/bazarr, dostęp 2026-12-08]**.

Ścieżka złożona z powyższych faktów **[wniosek]**: plik zgrany z płyty, przepakowany do `mkv` i nazwany według konwencji, trafia przez copyparty do `/media/Movies/<Tytuł (rok)>/`. Radarr przejmuje go przez Library Import lub Manual Import (film dodany bez wyszukiwania), Jellyfin pokazuje go po odświeżeniu biblioteki (powiadomienie z Radarra albo skan), a Bazarr dobiera napisy, bo film jest już w Radarrze. Repo nie pokazuje, czy autor tak robi (pytanie w sekcji 5).

## 5. Od autora

Pytania, które już są w [pytania-do-autora.md](pytania-do-autora.md) (nie powtarzam ich): dlaczego Jellyfin, a nie Plex lub Emby; dlaczego wyłączono Immicha w 2024; czy Byparr powstał, bo FlareSolverr przestał działać; dlaczego Pelican z pelican-k8s; do czego służy c-oop; jak przedstawić Sonarra, Radarra, Prowlarra i qBittorrenta; dlaczego Borg, a nie restic lub Kopia; czy nocne zatrzymanie AdGuarda przerywa DNS; czy provider `ThePhaseless/jellyfin` jest Twój; skąd commity „Synced latest changes” (AdGuard); dlaczego VM Home Assistanta i czy urządzenia Tuya/Aqara są nadal w chmurze producentów; dlaczego statyczne PV zamiast `nfs-csi`; które dane są celowo bez kopii.

Nowe pytania z tego pliku:

1. Dlaczego Seerr ma osobny provider forward-auth i czy porównywałeś Seerr (wcześniej Jellyseerr) z Ombi?
2. Dlaczego qBittorrent, a nie Transmission lub Deluge, i dlaczego 2025-02-22 zmieniłeś obraz z `hotio` na `linuxserver` ([`180a6a3`](https://github.com/ThePhaseless/Interstellar/commit/180a6a3))?
3. Czy rozważałeś Configarr lub Profilarr zamiast Recyclarra i Cleanuparr zamiast Decluttarra?
4. Dlaczego 2026-02-26 ([`de7b99c`](https://github.com/ThePhaseless/Interstellar/commit/de7b99c)) usunąłeś powiadomienia e-mail z Sonarra, Radarra i Prowlarra dwa dni po ich dodaniu i zostawiłeś tylko Discorda?
5. Dlaczego Postfix jako wspólny relay, a nie wysyłka z każdej aplikacji wprost do OCI Email Delivery?
6. Dlaczego napisałeś Pagewire zamiast CUPS + scanservjs (lub AirSane) i dlaczego scanservjs zniknął przy przebudowie z 2026-02-01? Czy urządzenia w LAN drukują i skanują przez IPP/eSCL z `pagewire-device`?
7. Do czego służy clips-sftp (jakie nagrania, z jakich urządzeń) i dlaczego Tailscale SSH, a nie SFTP wbudowany w copyparty?
8. Dlaczego `favonia/cloudflare-ddns`, a nie ddclient lub external-dns?
9. Jaki problem z rozkładem podów skłonił do dodania descheduler'a 2026-06-27 ([`1fffc31`](https://github.com/ThePhaseless/Interstellar/commit/1fffc31))?
10. Jakich dostawców napisów i języków używa Bazarr? Czy jego konfiguracja i połączenia Seerr z Sonarrem i Radarrem mają trafić do Terraformu, tak jak reszta stosu?
11. Jak przed 2026-12-11 klucze API Sonarra, Radarra i Prowlarra trafiały do Bitwardena, skoro `api-extractor` łatał tylko Secret Kubernetesa ([`extract-api-key.sh`](https://github.com/ThePhaseless/Interstellar/blob/cf37e42/Kubernetes/apps/common/scripts/extract-api-key.sh))? Od PR porządków z 2026-12-11 generuje je Terraform (sekcja 2.3), więc pytanie dotyczy już tylko historii.
12. Czy po zmianie z 2026-10-12 ([`59314da`](https://github.com/ThePhaseless/Interstellar/commit/59314da)) Jellyfin zapisuje jeszcze cokolwiek do `/media`, czyli czy `umask 002` i komentarz w deploymencie są nadal potrzebne?
13. Czy w bibliotece są pliki zgrane z własnych płyt i jak je dodajesz (copyparty `/media`, Library Import w Radarrze, inaczej)?
14. Jak często uruchamiasz ręcznie arr-coverage-search?
