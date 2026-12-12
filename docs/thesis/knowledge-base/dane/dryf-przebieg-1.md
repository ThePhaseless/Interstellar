# Dryf, przebieg 1

Pomiar 2026-12-12, 00:44–00:47 (CET), z maszyny `compute` (VPS Oracle w tailnecie), bez `apply`.

Commit (stan opisu pracy): [`191ce85f`](https://github.com/ThePhaseless/Interstellar/commit/191ce85f7f609fea2d45821a0bcc639d5ca091fe), 2026-12-12 00:24 (CET). Zmiany od poprzednich commitów dotyczą tylko `docs/`.

| Sprawdzenie | Polecenie | Wynik |
| --- | --- | --- |
| `Terraform/` | `terraform plan -detailed-exitcode` | kod 0: „No changes. Your infrastructure matches the configuration.” |
| `Terraform/apps/` | `terraform plan -detailed-exitcode` | kod 2: `Plan: 0 to add, 1 to change, 0 to destroy` (`adguard_config.main`) |
| Argo CD | `kubectl -n argocd get application app-of-apps` | Synced, Healthy, rewizja `191ce85f` |

## Różnica w `Terraform/apps/`

`adguard_config.main will be updated in-place`. Terraform chce:

- wyczyścić ustawienia DHCP AdGuarda: `gateway_ip 192.168.1.1 → ""`, `range_start 192.168.1.2 → ""`, `range_end 192.168.1.254 → ""`, `subnet_mask 255.255.255.0 → ""`, `lease_duration 86400 → 0`;
- zamienić puste listy `dns.allowed_clients` i `dns.disallowed_clients` z `[]` na `null`;
- odświeżyć pola tylko do odczytu (`last_updated`, pola `tls.*` jako „known after apply”).

[`Terraform/apps/adguard.tf`](../../../../Terraform/apps/adguard.tf) nie deklaruje bloków `dhcp` ani `tls`, a AdGuard przechowuje dla nich wartości. Przyczyna sprawdzona w kodzie providera `gmichels/adguard` 1.8.0 i w odpowiedziach AdGuarda v1.0.1 [pomiar 2026-12-12]: (1) DHCP: blok `dhcp` (wyłączony DHCP z pulą 192.168.1.2–254) był obejściem błędu providera #177; PR #820 usunął go z `adguard.tf`, a AdGuard zachował te wartości. Od wersji 1.7.1 (PR #178 providera) provider przy wyłączonym DHCP nic nie zapisuje, a plan porównuje stan z domyślnymi wartościami schematu (puste pola, dzierżawa 0, choć AdGuard domyślnie ma 86400), więc `apply` niczego nie zmienia i różnica wraca. (2) Listy: AdGuard zwraca `allowed_clients`/`disallowed_clients` jako `[]`, provider oczekuje `null`, a walidator nie pozwala wpisać `[]` w konfiguracji. Aktualizacja nie pomaga: 1.8.0 to najnowszy provider, AdGuard v1.0.2 tego nie zmienia. Zgłoszenia nie ma; ten sam objaw opisywały zamknięte w 2023 issues #64 (DHCP) i #50 (listy). Ta sama różnica wraca po każdym planie (stały dryf; znany przed pomiarem). Decyzja autora (2026-12-12): ten dryf to znany błąd providera, nie błąd projektu; zostaje bez naprawy przed przebiegiem 2 i w pracy jest opisany jako ograniczenie narzędzia. Błąd tokenu `pelican-sync` (`date_joined`), znany z wcześniejszych planów, w tym przebiegu się nie pojawił.

## Warunki uruchomienia

`compute` nie rozwiązuje nazw z tailnetu ani nie widzi sieci domowej, więc plan dostał to samo, co dostaje CI:

- `-var proxmox_endpoint=https://100.100.232.73:8006` (adres `carbon` w tailnecie zamiast nazwy `carbon`);
- `TF_VAR_kubernetes_api_host=talos-1.fold-hen.ts.net` i wpis `100.97.64.56 talos-1.fold-hen.ts.net` w `/etc/hosts` (jak krok „Resolve Talos API endpoint” w [`terraform.yaml`](../../../../.github/workflows/terraform.yaml));
- `scripts/setup-env.sh` (sekrety z Bitwardena) i `scripts/port-forward-apps.sh` dla `Terraform/apps/`;
- `terraform init` w `Terraform/apps/` (brakowało providerów w lokalnym `.terraform`); zmianę w `.terraform.lock.hcl` po `init` cofnięto.

Zmienne zmieniają tylko adres, pod którym Terraform łączy się z API, a nie opisane zasoby.
