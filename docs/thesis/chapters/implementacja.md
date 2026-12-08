# Implementacja

Spowodowane problemem ciągłej odbudowy, projekt był z czasem tworzone i poprawiane zgodnie z konceptem Infrastructure as a Code (w skrócie IaC) - Dzięki czemu jesteśmy odtworzyć naszą infrastrukturę (włącznie z ew. częścią chmurową) w stosunkowo niewielkim czasie i definitywnie mniejszym nakładem wiedzy niż gdybyśmy mieli stawiać wszystko manualnie.

## Budowa od zera

Zanim jednak przejdziemy do bezpośredniego stawiania w.w. infrastruktury, musimy zrozumieć jak repozytorium działa, jak jest podzielone ze względu na aplikacje, zależności i kategorie ale również spełnić niektóre wymogi, które zostały nałożone przezemnie jako forma "Best Practices" oraz zapewnienie niezależnego bezpieczeństwa systemów.

### Układ projektu

Projekt podzielony został logicznie i funkcjonalnie na następujące katalogi:

#### Zmiany wdrażane bezpośrednio przez dewelopera albo GitHub Actions

- `Terraform/` - Główny folder trzymający pliki deklaracyjne infrastrucktury
    - `apps/` - Deklaracje stanu Aplikacji takich jak `Jellyfin`, `Sonarr` oraz `AdGuard Home`
    - `./` - Deklaracje stanu systemów oraz zasobów zarówno w chmurze: m.in. `oracle OCI`, `proxmox`, `tailscale` oraz `bitwarden-secrets`
- `Ansible/` - W momencie gdy czegoś nie dało się "zadeklarować" w terraformie a nie należy to do bezpośrednich serwisów których będziemy używać (np. zależności do uruchomienia serwisów), to powstawały tzw. _Playbooki Ansible_ - czyli zestaw instrukcji pozwalający dojść do oczekiwanego stanu maszyny poprzez sprawdzanie i zmianę ustawień w określonych warunkach.

#### Zmiany wdrażane przez system CI/CD AgroCD oraz Reloader

- `Kubernetes/` - Folder zawierający zasoby w postaci plików YAML bezpośrednio działające na klustrze oraz pliki konfiguracyjne serwisów gdy nie mają swojego providera `Terraform` (`Ansible` służy do przygotowania środowiska a nie konfigurowania go podczas samego użytkowania)
    - `boostrap/` - Usługi z których korzystają serwisy - nie są to rzeczy które są bezpośrednio używane przez użytkownika poza `Traefik`iem, `ArgoCD` oraz `Authentik`iem
    - `apps/` - Główny folder projektu definiujący serwisy działające na klustrze z którymi użytkownik bezpośrednio wchodzi w interakcje

#### Pozostałe

- `scripts/` - Folder zawierający skrypty pomocnicze do zarządzania projektem
- `.github/workflows/` - Folder zawierający automatyzacje (_workflowy_) Github Actions do wdrażania zmian na infrastrukturze bez potrzeby ręcznego pobierania sekretów na urządzenie trzecie.

#### Pliki ważne

Są to pliki leżące w głównym (zerowym/root) folderze lub `scripts/` które są unikatowe oraz służą jako źródło prawdy lub pomagają w utrzymaniu projektu podczas jego cyklu developmentu. Do najważniejszych należą:

- `.mise.toml` oraz `mise.lock` - deklaracja narzędzi używana przez narzędzie `mise` do deklarowania innych wymaganych narzędzi w tym projektcie
- `pyproject.toml` oraz `uv.lock` - definiują wymagania Pythonowe dla skryptów
- `.env` oraz `.env.example` - jedyny plik zawierajacy sekrety po pierwszym setupie - posiada w sobie tylko _Bitwarden Secret Manager_ token oraz ew. ścieżkę do pliku konfiguracyjnego `k8s`
- `scripts/setup-env.sh` - Głowny skrypt konfigurujący środowisko dewelopera do kontaktu przez narzędzia lokalne z clustrem (np. `k9s`) oraz Oracle Cloud Infrastructure (`oci-cli`)
- `.kube-lister.yaml` - Zestaw reguł dobrych praktyk społeczności którymi musi kierować się tworzący pliki .yaml w folderach, żeby kod i jego cel był czytelny i jednoznaczny i nie zawierał popularnych błędów albo nieoptymalnych deklaracji.
- `AGENTS.md` - zbiór zasad dla Agentów AI, które zapewniają pewność, niezawodność oraz czytelność zmian wraz z bezpiecznym ich wdrożeniem
- `renovate.json5` - definiuje zasady zarządzające systemem automatycznych aktualizacji
- `.pre-commit-config.yaml` - konfiguruje `precommit` w sposób uniemożliwiający wypuszczenie kodu niespełniającego konkretnych wymagać poza kopie lokalną. 

### Pozostałe pliki (?)

TODO: idk czy warto
