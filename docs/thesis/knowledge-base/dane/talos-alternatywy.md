# Czy Talos to jedyny system pod te wymagania

Research 2026-12-13, cytaty sprawdzone curl/grep na stronach źródłowych. Repo: provider `siderolabs/talos` 0.12.0, zasób `talos_machine`, Talos v1.14.8, wersję Kubernetesa podnosi `talos_cluster.kubernetes_version` (`Terraform/talos.tf:335`), rozszerzenia przez `talos_image_factory_schematic` (`Terraform/talos.tf:27-55`).

## Inne systemy robione pod Kubernetesa (teza „jedyny” odpada)

- Bottlerocket: „there's no SSH server in a Bottlerocket image, and not even a shell”, ustawienia przez API (<https://github.com/bottlerocket-os/bottlerocket/blob/develop/README.md>). Warianty Kubernetes tylko dla EKS i VMware (węzły robocze); „Bare metal variants for Kubernetes” na liście „no longer supported”. Brak wariantu z control plane i obrazu pod Proxmox [wniosek].
- Kairos: „The immutable Linux meta-distribution for edge Kubernetes”, w obrazie K3s albo k0s (<https://github.com/kairos-io/kairos>, <https://kairos.io/docs/reference/artifacts/>). Konfiguracja przez cloud-config i SSH, aktualizacje przez zasób Kubernetesa, nie Terraform (<https://kairos.io/docs/upgrade/kubernetes/>).
- k3OS: „no longer maintained and has been superceeded by Elemental” (<https://github.com/rancher/k3os>).

## Systemy kontenerowe ogólnego przeznaczenia (bez Kubernetesa w obrazie)

- Flatcar: Ignition działa raz przy pierwszym starcie; w Terraformie „Changes to the User Data attribute should normally destroy the node and recreate it so that Ignition runs again” (<https://www.flatcar.org/docs/latest/fb-provision/infrastructure/>); Kubernetes przez kubeadm i sysext.
- Fedora CoreOS: „does not include a specific container orchestrator (or version of Kubernetes) by default”, Ignition raz (<https://docs.fedoraproject.org/en-US/fedora-coreos/>); Proxmox oficjalnie wspierany.
- openSUSE MicroOS i Ubuntu Core: niezmienne, konfiguracja przy pierwszym starcie albo snapy; bez Kubernetesa.

## Co wyróżnia Talosa w tym układzie

- Tylko Kubernetes, control plane i etcd w systemie; „We have no shell. We have no SSH.”; jedno deklaratywne API gRPC (`talos-what`, `talos-philosophy`).
- Provider Terraform od producenta (Sidero Labs, tier partner-premier): `talos_machine` stosuje konfigurację na działającym węźle i aktualizuje system, `talos_cluster` przeprowadza `upgrade-k8s`.
- [wniosek] Spośród sprawdzonych tylko Talos łączy: Kubernetes z control plane w obrazie, Proxmox, zdalne API zamiast jednorazowego Ignition albo SSH, provider Terraform stosujący konfigurację i aktualizacje. Brak providerów u innych sprawdzony tylko dla Bottlerocket, Kairos, Flatcar i Ignition (rejestr zwraca 404). Niesprawdzone: SUSE Leap Micro, Elemental, Kairos na Proxmoxie.
