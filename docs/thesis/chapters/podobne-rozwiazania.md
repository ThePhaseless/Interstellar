# Podobne rozwiązania {#sec:podobne}

Znaleziono dwa projekty najbliższe opisywanemu^[Aktualne na dzień 2026-12-12].

## Projekt `bhamm-lab`

`bhamm-lab` [@bhamm-lab] użytkownika `blake-hamm` to projekt, którego zadaniem jest gwarancja odbudowy każdego komponentu z kodu. Używa podobnego stosu technologicznego (rysunek \ref{fig:bhamm-lab}).

![Budowa projektu bhamm-lab na podstawie jego dokumentacji \protect\citegsi{claude-code}](figures/bhamm-lab.tex){#fig:bhamm-lab}

## Projekt `home-ops`

`home-ops` [@onedr0p-home-ops] użytkownika `onedr0p` to 3 minikomputery, na których jest zainstalowany bezpośrednio system Talos Linux, z narzędziami Flux zamiast Argo CD oraz 1Password do haseł zamiast Bitwarden Secrets Manager (BWS) (rysunek \ref{fig:home-ops}). Autor sam deklaruje, że większość infrastruktury jest zarządzana samodzielnie, choć częściowo polega na usługach chmurowych.

![Budowa projektu home-ops na podstawie jego dokumentacji \protect\citegsi{claude-code}](figures/home-ops.tex){#fig:home-ops}

## Porównanie rozwiązań

Aby odpowiednio porównać ten projekt z innymi, zostały wprowadzone następujące kryteria oraz zostało sprawdzone, jak projekty je realizują (tabela \ref{tbl:porownanie}):

| Kryterium | Ten projekt | `bhamm-lab` | `home-ops` |
| --- | --- | --- | --- |
| Utrzymuje zasadę Infrastructure as Code | Terraform, Ansible | OpenTofu, Ansible | Talos, Flux |
| Używa narzędzi GitOps | Argo CD | Argo CD | Flux |
| Kod zawiera logikę nadmiarowości węzłów | 3 maszyny wirtualne na 1 hoście | 5 serwerów, Ceph | 3 komputery, Rook |
| Deklaratywnie zarządza sekretami | BWS, External Secrets Operator (ESO) | SOPS, Vault, ESO | 1Password, ESO |
| Utrzymuje kopię zapasową poza domem | Hetzner Storage Box | Backblaze B2 | Cloudflare R2 |
| Umożliwia dostęp z internetu | publiczne IP | Cloudflare Tunnel | Cloudflare Tunnel |

: Porównanie z podobnymi projektami {#tbl:porownanie}

Ten projekt ma jednak cechy, których żaden z porównanych projektów nie posiada:

- dostęp bezpośredni z internetu za pomocą publicznego domowego IP, gdzie dostęp do usług jest zarządzany przez system logowania Authentik. Pozostałe repozytoria używają Cloudflare Tunnel do wystawiania usług, a `bhamm-lab` systemu Authelia do logowania
- repatriacja i koszt jako część celów projektu

Jedną z cech natomiast, którą można uznać za brakującą w tym projekcie, są regularne testy odtwarzania, deklarowane w projekcie `bhamm-lab`.
