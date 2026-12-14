# Dlaczego Longhorn, a nie Rook-Ceph, OpenEBS, democratic-csi albo local-path/NFS: argumenty obiektywne

Research 2026-12-15. Motyw wyboru nie jest zapisany w repo: commit, który wprowadził Longhorna, nie ma opisu (sekcja „Historia w repo”), a Rook, Ceph, OpenEBS, Mayastor, democratic-csi i local-path nie występują w historii kodu poza `docs/thesis/` (`git log --all -i --grep` i `-S` dla każdej nazwy dają zero wyników; jedyne trafienia `local-path` to `cache-local-path` w akcji CI). Poniższe to więc właściwości rozwiązań wobec tego układu, a nie motyw autora. Longhorn 1.13.0 (chart w `Kubernetes/bootstrap/longhorn/kustomization.yaml:14`), Talos v1.14.8 (`Terraform/variables.tf:116`).

Układ, którego dotyczy porównanie: trzy VM Talos na jednym hoście Proxmox `carbon`, każda 16 GiB RAM, razem 16 vCPU (`Terraform/variables.tf:46-65`), każda z osobnym dyskiem danych 120 GB na `local-zfs` (`Terraform/proxmox.tf:92-103`, `Terraform/variables.tf:75-78`). Media idą przez statyczne PV NFS z hosta (`Kubernetes/apps/common/media-pv.yaml:13-18`), Longhorn trzyma konfiguracje i bazy.

## Stan na żywo (kubectl, 2026-12-15)

- 20 PVC na Longhornie, wszystkie `ReadWriteOnce` i wszystkie w klasie `longhorn` (domyślnej z charta); `longhorn-rwx` i `longhorn-cache` nie ma żaden PVC. Pozostałe 8 PVC to statyczne PV: 7 NFS z `192.168.1.10` i jeden lokalny (`immich-ml-local-cache`).
- 20 wolumenów Longhorna: każdy `numberOfReplicas: 3`, `dataLocality: best-effort`, `healthy`. Klasa `longhorn` ma `numberOfReplicas: "3"`; `defaultSettings.defaultReplicaCount: 2` (`Kubernetes/bootstrap/longhorn/kustomization.yaml:26`, live `default-replica-count {"v1":"2","v2":"2"}`) dotyczy tylko wolumenów tworzonych bez parametru klasy. Zgadza się z komentarzem w `kustomization.yaml:35`.
- Zużycie: 30 podów w `longhorn-system`, razem 310m CPU i 2581 Mi RAM (`kubectl top pods`); największe to trzy `instance-manager`, 525–658 Mi każdy.
- Bazy na Longhornie: Postgres Authentika (`data-authentik-postgresql-0`) i Immicha (`immich-postgres`), SQLite panelu Pelican (`Kubernetes/apps/pelican-panel/deployment.yaml:12`, „SQLite on an RWO volume”), bazy CrowdSec, Loki i Mimir.

## Argument mocny: koszt zasobów wobec Rook-Ceph i Mayastora

- Longhorn, minimum dla silnika V1: „3 nodes”, „4 vCPUs per node”, „4 GiB per node” (<https://longhorn.io/docs/1.13.0/best-practices/>, sekcja „Minimum Recommended Hardware”, sprawdzone curl 2026-12-15).
- Ceph, minimum na demon: dla `ceph-osd` „>= 4 GiB per OSD” i „4 minimum, 6 recommended per NVMe SSD OSD” (wątki); dla `ceph-mon` „>= 5 GB per daemon (large / production clusters need more)” i „100 GB per daemon, SSD strongly urged” (<https://docs.ceph.com/en/latest/start/minimum-hardware/>, sprawdzone curl 2026-12-15; strona ma dopisek „This document is for a development version of Ceph”).
- Sidero o Ceph: „Ceph can be rather slow for small clusters. It relies heavily on CPUs and massive parallelization for performance. If your cluster is small, just running Ceph may eat up a significant amount of the resources you have available.” (<https://docs.siderolabs.com/kubernetes-guides/csi/storage>, sekcja „Rook/Ceph”, sprawdzone curl 2026-12-15).
- OpenEBS Mayastor: każdy węzeł z `io-engine` musi mieć „free and available for exclusive use by that pod: Two CPU cores, 1GiB RAM, HugePage support, A minimum of 2GiB of huge pages” (<https://openebs.io/docs/quickstart-guide/prerequisites>, sekcja „Replicated PV Mayastor Prerequisites”, sprawdzone curl 2026-12-15). Na Talosie to dodatkowo `vm.nr_hugepages: "1024"` w konfiguracji maszyny (<https://openebs.io/docs/Solutioning/openebs-on-kubernetes-platforms/talos>, sprawdzone curl 2026-12-15).
- W repo: trzy węzły po 16 GiB, razem 48 GiB i 16 vCPU (`Terraform/variables.tf:46-65`); `kubectl top nodes` 2026-12-15 pokazuje 44–56% pamięci zajętej. Pamięć była już wąskim gardłem: talos-2 i talos-3 podniesiono z 12 do 16 GiB, bo serwer Valheim czekał w Pending (commit `d361923`, 2026-12-02), a CLAUDE.md opisuje zabójstwa przez `OOMController` Talosa przy presji pamięci.
- [wniosek] Ceph z trzema OSD i trzema monitorami potrzebuje według samego minimum ok. 12 GiB + 15 GB, czyli ponad połowę RAM, który dziś jest wolny, i 100 GB na monitor przy dyskach danych 120 GB. Mayastor zabrałby na wyłączność 6 z 16 vCPU i 9 GiB RAM (3 × (1 GiB + 2 GiB hugepages)). Longhorn mieści się w swoim minimum i zużywa zmierzone 2,5 GiB na cały klaster.
- Zastrzeżenie: liczby to minima z dokumentacji, nie pomiar Cepha ani Mayastora na tym sprzęcie. Longhorn V2 (SPDK) ma te same wymagania co Mayastor: „Additional 2 GiB memory per node reserved for huge pages” (strona Best Practices); repo używa V1 (`dataEngine: v1` w parametrach klasy `longhorn`).

## Argument mocny: wolumen nie jest przywiązany do węzła

- local-path-provisioner: „By default, PersistentVolumes created by the provisioner use the `kubernetes.io/hostname` label for node affinity. This ensures the volume is only accessible on the node where it was provisioned.” (<https://raw.githubusercontent.com/rancher/local-path-provisioner/master/README.md>, sprawdzone curl 2026-12-15).
- Longhorn: „Longhorn creates a dedicated storage controller for each volume and synchronously replicates the volume across multiple replicas stored on multiple nodes.” (<https://longhorn.io/docs/1.13.0/concepts/>, sprawdzone curl 2026-12-15).
- W repo: aktualizacje Talosa idą węzeł po węźle i każda czeka, aż wszystkie wolumeny Longhorna będą zdrowe (`Terraform/modules/talos-node/main.tf:19-21` i `:50`, akcja `longhorn_healthy`); przed planowanym restartem węzeł się drenuje (CLAUDE.md, sekcja Workflow). Pody z PVC Longhorna przechodzą wtedy na inne węzły.
- [wniosek] Z local-path pod z danymi czeka w Pending, aż jego węzeł wróci, więc każda aktualizacja Talosa wyłącza aplikacje przypięte do tego węzła. Tak było w E3 (k3s): PVC bez `storageClassName` (np. `Kubernetes/home/adguardhome/pvc.yaml` w `bc916664~1`) dostawał domyślną klasę k3s, czyli local-path.
- Zastrzeżenie: nie chroni to przed awarią hosta ani jego dysku, bo wszystkie repliki leżą na tym samym `local-zfs` (sekcja „Słabe strony”).

## Argument słabszy: nie wymaga dostępu z klastra do ZFS hosta (wobec democratic-csi)

- democratic-csi dla zwykłego ZFS (`zfs-generic-nfs`, `zfs-generic-iscsi`): „Ensure ssh and zfs is installed on the nfs/iscsi server and that you have installed `targetcli`.” oraz „The driver executes many commands over an ssh connection.” (<https://raw.githubusercontent.com/democratic-csi/democratic-csi/master/README.md>, sekcja „ZoL”, sprawdzone curl 2026-12-15). Na Talosie wariant iSCSI wymaga tego samego rozszerzenia `iscsi-tools` co Longhorn i przestrzeni nazw `privileged` (ten sam README, sekcja „Talos”).
- W repo: host `carbon` trzyma pule `Storage` (HDD, media) i `rpool` (NVMe, dyski VM i etcd), a także `/SSDStorage` (`Kubernetes/apps/common/media-pv.yaml:82`). Manifesty w `Kubernetes/` wspominają `carbon` tylko w komentarzach i nie trzymają do niego poświadczeń; hosta konfiguruje Ansible spoza klastra (`Ansible/setup-proxmox.yaml`).
- [wniosek] democratic-csi wymaga klucza SSH z prawem do `zfs create`/`destroy` na hoście, który trzyma wszystkie dane domowe, zapisanego jako Secret w klastrze wystawionym do internetu. To argument bezpieczeństwa, nie wydajności; uprawnienia da się zawęzić delegacją ZFS (README linkuje issue #151), ale klaster nadal sterowałby pulą hosta.
- Zastrzeżenie: democratic-csi ma tu realne przewagi (niżej), więc to argument słabszy.

## Argument słabszy: bazy danych poza NFS hosta

- Sidero: „NFS is slow, has all kinds of bottlenecks involving contention, distributed locking, single points of service, and more.” (<https://docs.siderolabs.com/kubernetes-guides/csi/storage>, sekcja „NFS”, sprawdzone curl 2026-12-15).
- SQLite: „this locking mechanism might not work correctly if the database file is kept on an NFS filesystem. This is because fcntl() file locking is broken on many NFS implementations. You should avoid putting SQLite database files on NFS if multiple processes might try to access the file at the same time.” (<https://www.sqlite.org/faq.html>, pytanie 5, sprawdzone curl 2026-12-15).
- W repo: zawieszony klient NFSv4 na Talosie blokuje każdą operację na montowaniu na zawsze (`hard` jest domyślne, PV mają tylko `nfsvers=4.2,noatime`; CLAUDE.md:97). Konfiguracje i bazy na Longhornie są blokowymi urządzeniami ext4 w VM, więc taki incydent dotyka tylko mediów.
- [wniosek] Statyczne PV NFS dla konfiguracji działałyby, ale łączyłyby bazy z tym samym serwerem NFS co media. Zastrzeżenie: SQLite ostrzega przed dostępem wielu procesów naraz, a PVC tu są RWO z jednym podem, więc ryzyko blokad jest mniejsze, niż sugeruje cytat.

## Nie są przewagą Longhorna

- Wsparcie Talosa: Sidero wymienia jako działające z Talosem Longhorn, Rook/Ceph, SeaweedFS, Mayastor i Piraeus/LINSTOR („The following projects are known to work with Talos Linux”, <https://docs.siderolabs.com/kubernetes-guides/csi/storage>). Longhorn opisuje Sidero jako „Simple, reliable, easy-to-use Kubernetes storage with easy replication and snapshots”, Ceph jako „Enterprise-scale, distributed, multi-tenant storage”; to opis, nie ranking.
- Brak rozszerzeń: Longhorn na Talosie wymaga dwóch rozszerzeń systemu, „siderolabs/iscsi-tools” i „siderolabs/util-linux-tools” (<https://longhorn.io/docs/1.13.0/advanced-resources/os-distro-specific/talos-linux-support/>, sekcja „System Extensions”, sprawdzone curl 2026-12-15), oraz „pod security enforce: "privileged"” (ta sama strona). W repo oba rozszerzenia są w `Terraform/variables.tf:91` i `:93`. Mayastor po NVMe/TCP nie potrzebuje rozszerzenia: „nvme_tcp is built into the base image” (strona OpenEBS dla Talosa).
- Osobny dysk: Sidero zaleca go dla każdego storage’u („Sidero Labs recommends having separate disks (separate from the Talos install disk) dedicated for storage.”); w repo jest od 2026-05-19 (`Terraform/talos.tf:175-189`, UserVolumeConfig `longhorn`).
- RWX: Longhorn robi RWX przez serwer NFSv4 w podzie share-manager („exposing regular Longhorn volumes via NFSv4 servers that reside in share-manager pods”, <https://longhorn.io/docs/1.13.0/nodes-and-volumes/volumes/rwx-volumes/>). Repo z tego zrezygnowało (wszystkie PVC są RWO), a pliki współdzielone idą przez NFS hosta.

## Słabe strony Longhorna w tym układzie

- Repliki nie chronią przed awarią hosta ani dysku: wszystkie trzy dyski danych są zvolami na tym samym `local-zfs` jednego hosta (`Terraform/proxmox.tf:92-103`). [wniosek] Każdy zapis trafia trzy razy na tę samą pulę NVMe; democratic-csi albo NFS z ZFS dałyby jedną kopię z sumami kontrolnymi i snapshotami ZFS.
- Odbudowy replik konkurują z etcd: „etcd's WAL and the Longhorn data disks are both zvols on the rpool NVMe mirror, so rebuild concurrency is bounded by fsync latency” (commit `a3383c16`, 2026-09-21); odczyty odbudowy 270 + 371 MB/s dawały błędy IO i przemontowanie ext4 tylko do odczytu (commit `f75a932f`, 2026-09-22). Zastrzeżenie: przyczyną tamtej burzy okazał się konflikt IP talos-3 (commit `0b25106`, 2026-09-22); mechanizm livelocku opisuje `Kubernetes/AGENTS.md:276`.
- `emergency_ro`: aplikacje dostają `Read-only file system` i trzeba ręcznie naprawiać ext4 (CLAUDE.md:76, procedura w `Kubernetes/AGENTS.md:316`).
- `nodeAffinity` PV jest niezmienne, więc przeniesienie na nowy węzeł wymaga odtworzenia PV (CLAUDE.md:87).
- RWX przez share-manager wydłużał zamykanie węzła o ok. 12 minut na montowanie bez drenażu (CLAUDE.md:142); dlatego dane observability wróciły z RWX na RWO (commit `fb226ed`, 2026-08-19).
- Planowanie liczy rozmiar PVC × liczba replik, a nie dane: wolumen Valheima 22 GiB się nie zmieścił, dopóki nadprzydziału nie podniesiono do 200% (`Kubernetes/bootstrap/longhorn/kustomization.yaml:21-23`, commit `c07b2c4`, 2026-12-02).

## Historia w repo

- 2025-12-17, `bc916664` „prepare for migration”: plan migracji k3s → Talos (`.github/prompts/plan-k3sToTalosOsMigration.prompt.md`, dziś usunięty). Sekcja „3.2 LongHorn (Storage)”: „Distributed block storage backed by Proxmox iSCSI targets” i „Replicated volumes for high availability”. Sekcja 5.2 planowała zvole ZFS jako LUN-y iSCSI przez `targetcli` (`Storage/k8s/media-lun` 5T, `configs-lun` 100G, `personal-lun` 500G), a 5.3 klasy `longhorn-media`, `longhorn-configs`, `longhorn-personal`. Uzasadnienia wyboru Longhorna plan nie podaje.
- 2026-02-01, `67577196` „migrate” (bez opisu): pierwsze manifesty `Kubernetes/bootstrap/longhorn/` (surowy `longhorn.yaml` v1.7.2, klasy `longhorn` i `longhorn-rwx` z 3 replikami i `dataLocality: disabled`). Ten sam commit dodaje w `Ansible/setup-proxmox.yaml` instalację `targetcli-fb`, zvol `{{ zfs_pool_name }}/k8s/storage` o rozmiarze `zfs_storage_size: 8T` w puli `Storage` (HDD) i target `iqn.2026-01.dev.nerine:k8s`, a w Terraform mount `/var/lib/iscsi` „iSCSI configuration for LongHorn” i zmienną `iscsi_target_iqn`. Zmienna jest zadeklarowana, ale nigdzie nie użyta, a konfiguracja Talosa nie ma kroku, który by ten LUN podłączał; [wniosek] plan iSCSI nie został doprowadzony do końca.
- 2026-02-16, `5be1a613` „kubernetes”: zadania `targetcli` usunięte z Ansible; plan iSCSI znika z kodu. Na `main` Longhorn trafia 2026-02-26 (`327eff31`, merge gałęzi migracyjnej).
- 2026-02-24, `b4e151ce`: Longhorn z surowego manifestu na chart Helm (v1.7.2).
- 2026-05-19, `94d70a4f`: osobny dysk danych `scsi1` na każdej VM i `defaultDataPath: /var/mnt/longhorn`; wcześniej dane leżały na dysku systemowym Talosa.
- Co zastąpił: w E3 (k3s, do `bc916664~1`) konfiguracje trzymały PVC bez klasy, czyli local-path k3s, oraz `hostPath` w części aplikacji (`Kubernetes/media/*/deployment.yaml`, `Kubernetes/home/scanservjs/deployment.yaml` w `bc916664~1`). Plan opisuje to jako „Config data in LXC container at `/Storage` mount”.
- Inne storage’e: Rook, Ceph, OpenEBS/Mayastor, democratic-csi i local-path nigdy nie były w kodzie ani w planie. Poza Longhornem był tylko dynamiczny `nfs-csi` dla udziałów NFS (`Kubernetes/bootstrap/nfs-csi/`, dodany w `6cba7880` 2026-02-16, usunięty w `a338df4a` 2026-02-20: „replace NFS CSI dynamic provisioner with static PV/PVCs”), oraz MinIO jako cel kopii Longhorna, dodany i wycofany 2026-06-03 (`145f097`, `59a11a8`).

## Wpisy do bibliografii (propozycja)

`longhorn-concepts` już jest w `docs/thesis/bibliography.bib` (cytat o synchronicznej replikacji można podpiąć pod niego).

```bibtex
@misc{longhorn-best-practices,
  key = {LonghornBestPractices},
  author = {{The Longhorn Authors}},
  title = {{Best Practices}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://longhorn.io/docs/1.13.0/best-practices/} [Dostęp: 2026.12.15]},
}

@misc{talos-storage,
  key = {TalosStorage},
  author = {{Sidero Labs}},
  title = {{Storage}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://docs.siderolabs.com/kubernetes-guides/csi/storage} [Dostęp: 2026.12.15]},
}

@misc{ceph-minimum-hardware,
  key = {CephMinimumHardware},
  author = {{Ceph Authors and Contributors}},
  title = {{Minimum Hardware per Daemon}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://docs.ceph.com/en/latest/start/minimum-hardware/} [Dostęp: 2026.12.15]},
}
```
