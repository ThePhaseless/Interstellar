# Implementacja

Spowodowane problemem ciągłej odbudowy, projekt był z czasem tworzone i poprawiane zgodnie z konceptem Infrastructure as a Code (w skrócie IaC) - Dzięki czemu jesteśmy odtworzyć naszą infrastrukturę (włącznie z ew. częścią chmurową) w stosunkowo niewielkim czasie i definitywnie mniejszym nakładem wiedzy niż gdybyśmy mieli stawiać wszystko manualnie.

## Układ projektu

Zanim jednak przejdziemy do bezpośredniego stawiania w.w. infrastruktury, musimy zrozumieć jak repozytorium działa, jak jest podzielone ze względu na aplikacje, zależności i kategorie ale również spełnić niektóre wymogi, które zostały nałożone przezemnie jako forma "Best Practices" oraz zapewnienie niezależnego bezpieczeństwa systemów. Projekt podzielony został logicznie i funkcjonalnie na następujące katalogi:

### Zmiany wdrażane bezpośrednio przez dewelopera albo GitHub Actions

- `Terraform/` - Główny folder trzymający pliki deklaracyjne infrastrucktury
  - `apps/` - Deklaracje stanu Aplikacji takich jak `Jellyfin`, `Sonarr` oraz `AdGuard Home`
  - `./` - Deklaracje stanu systemów oraz zasobów zarówno w chmurze: m.in. `oracle OCI`, `proxmox`, `tailscale` oraz `bitwarden-secrets`
- `Ansible/` - W momencie gdy czegoś nie dało się "zadeklarować" w terraformie a nie należy to do bezpośrednich serwisów których będziemy używać (np. zależności do uruchomienia serwisów), to powstawały tzw. _Playbooki Ansible_ - czyli zestaw instrukcji pozwalający dojść do oczekiwanego stanu maszyny poprzez sprawdzanie i zmianę ustawień w określonych warunkach.

### Zmiany wdrażane przez system CI/CD AgroCD oraz Reloader

- `Kubernetes/` - Folder zawierający zasoby w postaci plików YAML bezpośrednio działające na klustrze oraz pliki konfiguracyjne serwisów gdy nie mają swojego providera `Terraform` (`Ansible` służy do przygotowania środowiska a nie konfigurowania go podczas samego użytkowania)
  - `boostrap/` - Usługi z których korzystają serwisy - nie są to rzeczy które są bezpośrednio używane przez użytkownika poza `Traefik`iem, `ArgoCD` oraz `Authentik`iem
  - `apps/` - Główny folder projektu definiujący serwisy działające na klustrze z którymi użytkownik bezpośrednio wchodzi w interakcje

### Pozostałe

- `scripts/` - Folder zawierający skrypty pomocnicze do zarządzania projektem
- `.github/workflows/` - Folder zawierający automatyzacje (_workflowy_) Github Actions do wdrażania zmian na infrastrukturze bez potrzeby ręcznego pobierania sekretów na urządzenie trzecie.

### Pliki ważne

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

## Stawianie środowiska

Instrukcje do poprawnego postawienia środowiska zostały już opisane w ramach przejścia na IaC w pliku `SETUP.md` po angielsku w repozytorium projektu, ale na potrzeby tej pracy opiszę je poniżej:

### Konta zewnętrzne

Pomimo że takie środowisko dałoby się skonfigurować tak, żeby w pełni używać tylko i wyłącznie własnych zasobów, to z praktycznego oraz prywatnościowego punktu widzenia nie ma to większego sensu z uwagi na to, że odbieramy sobie możliwość zabezpieczeń opartych na doświadczeniu i zaawansowaniu firm oraz nie zyskujemy za dużo w kwestii prywatności, bo dane przechodzące przez nie tak są już wtedy szyfrowane lub nie przechodzą przez nie wcale.

Serwisy z których korzysta ten homelab to:

- Cloudflare (z domeną w dowolnym serwisie, w moim przypadku OVH)
- Google Cloud
- Oracle Cloud
- Bitwarden Secrets Manager
- Tailscale
- Hetzer Cloud

### Wymagania wstępne

Podczas tworzenia i rozwijania tego projektu szybko okazało się, że kompletna lub pełna automatyzacja w tym projekcie mija się z jego motywacjami, gdyż wiele akcji jest na tak niskim poziomie i niezmienne, że zadeklarowanie tego w kodzie nie ma sensu lub często nawet bywało niemożliwe, dlatego przed rozpoczęciem integracji, należy również:

1. Zainstalować Proxmox VE na naszej wybranej maszynie.
2. Stworzyć pulę o nazwie `Storage` oraz `SSDStage`.
3. Zmapować kartę graficzną w UI Proxmox'a jako urządzenie o nazwie `gpu`.
4. Zmapować kontroler USB Zigbee z nazwą `zigbee`.
5. Wygenerować sekrety Proxmox `proxmox-user`, `proxmox-token-id` oraz `proxmox-api-token`.
6. Zainstalować i zalogować Tailscale z ew. flagą `--ssh` maszyne z zainstalowanym Proxmox'em i przypisać mu nowy tag `tag:proxmox`.
7. Przypisać w routerze maszynie statyczny adres IP `192.168.1.10` oraz wykluczyć z DHCP zakres `192.168.1.10-192.168.1.20`, `192.168.1.100-192.168.1.120` na odpowiednio serwisy w sieci lokalnej oraz maszyny wirtualne na nasz klaster.
8. Stworzyć nową Aplikację GitHub z dostępem do repozytorium.
9. Stworzyć w Bitwarden Secrets Manager 2 projekty - `interstellar` i `interstellar-generated`.
10. W projektcie `interstellar` uzupełnić sekrety tworząc je zgodnie z dokumentacją producenta wraz z następującymi uprawnieniami:
    - `tailscale-oauth-client-id, tailscale-oauth-secret, tailscale-tailnet`: `devices:core, auth_keys, dns, oauth_keys, policy_file, tag tag:ci`
    - `cloudflare-api-token`: `Zone:Zone:Read`, `Zone:DNS:Edit` na strefę naszej domeny
    - (Hetzner) `hcloud-token`: `Read & Write`
    - (Oracle Cloud Infrastructure) `oci-config`, `oci-private-key`: tenancy (compartment w root, budżet, VCN, instancja, bucket, domena e-mail, poświadczenia SMTP) lub ew. grupa `Administrators`
    - `gh-app-id`, `gh-app-private-key`: `Secrets i Variables (read and write)`, `Metadata (read)`
    - `bitwarden-access-token-kubernetes`: `read` - to **NIE** jest ten sam token którego używamy do terraforma
    - `google-oauth-client-id`, `google-oauth-client-secret`: Bez permisji, zamiast tego Google OAuth redirect URI ustawić na `https://auth.<domain>/source/oauth/callback/google/`
11. Stworzyć i ustawić sekret `BW_ACCESS_TOKEN` dla GitHub Actions (dla bezpieczeństwa - inny od poprzednio stworzonych).
12. Dodać do repozytorium aplikację GitHub `Renovate`.

### Środowisko deweloperskie

W tej części zakładam, że deweloper używa środowiska bazującego na UNIX (Unix-like), czyli MacOS lub dowolna popularna dystrybucja Linux'a bazująca na Debian/Ubuntu albo Fedora a samo repozytorium jest już na dysku użytkownika.

Z racji, że projekt był tworzony na dużej ilości maszyn, od laptopów z MacOS, przez tablety z Windowsem, po komputery z Linux'em, zależało mi również na przenośnej i deklaracyjnej metodzie utrzymania również środowiska deweloperskiego. Po wielu próbach, ostatecznie najwygodniejszym wyborem okazał się `mise`\cite{mise}, który wraz ze standardowym `git`'em jest właśnie jedynym wymaganiem na systemie dewelopera, aby móc kontynuować.

Dwoma komendami - `mise trust & mise install` - instalujemy wszelkie zależności narzędziowe projektu (zdeklarowane wcześniej w `.mise.toml` i `mise.lock`). Uzupełniamy w pliku `.env` skopiowanym z `.env.example` pole `BWS_ACCESS_TOKEN=...` jednym z naszych wcześniej wygenerowanych sekretów do Bitwarden Secrets Manager'a **z permisją do zapisu**.

Pozostałe sekrety znajdują się już w wyżej wymienionym _BWS_, więc wystarczy, że uruchomimy skrypt komendą `source scripts/setup-env.sh` - dzięki niemu wpiszemy pozostałe sekrety do aktualnej powłoki jako zmienne środowiskowe z których niedługo skorzysta Terraform - tutaj ważne jest, że nie zostaną one zapisane na stałe, tylko do końca aktywnej sesji powłoki, więc gdybyśmy mieli uruchomić okno terminala ponownie, ten krok trzeba byłoby ponowić.

### Wdrażanie

Gdy wszystkie sekrety zostały już załadowane, możemy zaczynać ze stawianiem zasobów. Przechodzimy do folderu `Terraform` i uruchamiamy `terraform init -backend=false`, który pobierze łączniki (tzw. _dostawcy_/_providers_) do wszelkich naszych serwisów. Flaga `-backend=false` powoduje jedynie pobranie providerów bez weryfikowania go względem pliku stanu, który jeszcze nie istnieje.

Komendą `terraform plan` możemy zweryfikować gdzie, co i w jakiej kolejności zostanie stworzone. Ta komenda służy również do sprawdzenia jakie konsekwencje będą miały nasze ewentualne zmiany w przyszłości.

Następnie wykonujemy zwykłe `terraform apply`. Ta komenda najpierw również wykona planowanie zmian (możemy również zamiast tego podać wygenerowany wcześniej plan przy pomocy `terraform plan -out=PLIK`) a potem faktycznie wykonuje dane polecenia na zasobach (`CREATE`, `DESTROY`, `MODIFY`, `IMPORT` etc.). Dzięki temu uzyskujemy:

#### Terraform

- Sekrety w BWS w projekcie `interstellar-generated` - ten projekt zawiera wszystkie sekrety, których użytkownik nie powinien modyfikować, gdyż zgodnie z nazwą są one wygenerowane przez krok `apply` ale również przez same w sobie serwisy.
- Tailscale ACL (_Access Control List_/Lista kontroli dostępów) - ten krok nie definiuje reguł, jedynie upewnia się, że:
    a) plik/zasady które wymusza Tailscale są takie same jak plik w repozytorium
    b) blokuje możliwość ręcznej edycji zasad na stronie organizacji aby przeciwdziałać
- Klucze Tailscale `cluster` oraz `files` - pozwalają dodawać serwisy w kubernetesie jako maszyny w tailscale dla dostępu jak z sieci lokalnej
- W OCI (serwisie Oracle) stworzą się następujące zasoby:
  - maszyna wirtualna na użytek własny, który wcześniej pełniła funkcję serwera pośredniczącego do łączenia sieci zewnętrznej do Homelab'a
  - wirtualne interfejsy sieciowe oraz zasady zapory sieciowej dla maszyny wirtualnej
  - kontener (_Bucket_) na plik stanu terraform
  - serwis SMTP skonfigurowany tak, aby móc wysyłać wiadomości e-mail z naszej domeny
  - ustawienia budżetu, który powstrzyma usługi po błędnej zmianie konfiguracji przed zużyciem dużej ilości pieniędzy bez wiedzy właściciela
- Hetzner Storage Box o pojemności 1TB - tania ale niezbyt szybka przestrzeń dyskowa, idealnie wpasowywująca się jako zewnętrzna kopia zapasowa.
- Zmienne i sekrety GitHub Actions aby CI/CD mogło również samo wdrażać zmiany bez potrzeby trzymania klucza BWS lokalnie
- TalosOS, czyli kluczowa część tego projektu, ma zdefiniowane:
  - Obraz fabryczny (czyli informacja które komponenty takie jak sterowniki oraz argumenty jądra oraz wersja samego systemu ma pobrać instalator): `iscsi-tools`, `qemu-guest-agent`, `util-linux-tools`, `tailscale`. Dodatkowo dla maszyny wirtualnej z dostępem do GPU: `mei`, `xe`, `i915`
- Proxmox, na którym uruchamiamy nasze maszyny z talosem:
  - pobiera plik (po jednym na konfiguracje z i bez karty graficznej) instalacyjny systemu TalosOS
  - 3 maszyny wirtualne:
    - z podłączonym nośnikiem wirtualnym zawierający instalator
    - przypisanym statycznym adresem IP 192.168.1.<_id maszyny w proxmox_>
    - wspólnym wirtualnym IP klastra 192.168.1.100
    - konfiguracją `talos_cluster`  która łączy wszystkie maszyny ze sobą i ostatecznie tworzy klaster do którego możemy się łączyć i używać oraz plikami `talos_cluster_kubeconfig` oraz `talosconfig` który zawiera w sobie konfigurację wymaganą do narzędzi konfiguracji klastra.

    Maszyny zostały od siebie uzależnione w Terraformie, ponieważ w momencie aktualizacji TalosOS maszyny będą aktualizowane po kolei zamiast na raz co zapobiega przerwom technicznym, ponieważ gdy jedna maszyna przechodzi aktualizacje, pozostałe są w stanie przejąć jej pracę.

- Klaster dostaje następujące obiekty:
  - namespace `external-secrets` który będzie przechowywać sekrety z BWS
  - Secret `bitwarden-access-token-kubernetes` z tokenem do BWS dla łącznika `External Secrets Operator` (ESO)

#### Ansible
