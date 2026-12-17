# Technologie: przechowywanie danych, kopie zapasowe, sekrety i obserwowalność

Plik opisuje warstwę danych homelaba: gdzie leżą dane, jak są kopiowane, skąd biorą się sekrety i jak autor widzi stan systemu. Każda technologia ma rolę, datę wprowadzenia, poprzednika, alternatywy oraz ograniczenia, które wyszły w praktyce. Stan obecny odczytano z brancha `main` (tip [`e51499c`](https://github.com/ThePhaseless/Interstellar/commit/e51499c), 2026-12-07) i uzupełniono o zmiany z PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)); pierwsza wersja pliku opisywała tip [`9b1d576`](https://github.com/ThePhaseless/Interstellar/commit/9b1d576) z 2026-11-25. Nazwy okresów E1-E5 są wspólne dla całej bazy wiedzy.

Oznaczenia dowodów: [commit `hash`, data], [plik `ścieżka`], [PR #N], [wniosek], [źródło: URL, dostęp 2026-11-27], [nieznane].

## Mapa warstwy danych (stan na 2026-12-07)

| Warstwa | Technologia | Co trzyma | Gdzie fizycznie |
| --- | --- | --- | --- |
| Pule dyskowe hosta | ZFS na Proxmoxie (`carbon`) | wszystko | pula `Storage` (HDD, RAIDZ1 z 5 dysków), `rpool` (system Proxmoxa i dyski VM), `SSDStage` (NVMe na pobierane torrenty; do 2026-11-30 pod nazwą `ssdstage`) |
| Udziały plikowe dla klastra | NFS v4.2 z hosta + statyczne PV | media, pobrane pliki, pliki osobiste, zdjęcia Immich | `/Storage/Media`, `/Storage/Photos`, `/SSDStorage`, `/srv/downloads` |
| Pula pobierania | mergerfs (NVMe najpierw, HDD jako przelew) | torrenty w trakcie i seedowane | `/SSDStage/Downloads` + `/Storage/Downloads` (do 2026-11-30 także stara gałąź `/Storage/Media/Downloads`) |
| Wolumeny aplikacji | Longhorn CSI | konfiguracje aplikacji, bazy, dane observability | dysk `scsi1` każdej VM Talos, zvol na `local-zfs` (`rpool`) |
| Kopia poza domem | BorgBackup → Hetzner Storage Box (BX11) | konfiguracje, zrzuty Postgresa, zdjęcia, pliki osobiste | Hetzner, repozytorium `backups/interstellar` |
| Sekrety | Bitwarden Secrets Manager + External Secrets Operator | hasła, klucze, tokeny | chmura Bitwarden, synchronizowane do `Secret` w klastrze |
| Obserwowalność | Grafana, Loki, Mimir, Alloy, Promtail, node-exporter, kube-state-metrics, talos-kmsg-shipper | metryki, logi, przepływy sieciowe z Hubble (Cilium), alerty | wolumeny Longhorn w namespace `observability` |
| Restart po zmianie konfiguracji | Stakater Reloader | - | Deployment w namespace `reloader` |

Źródła tabeli: [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)], [plik [`Ansible/vars/proxmox.yaml`](../../../../Ansible/vars/proxmox.yaml)], [plik [`Kubernetes/apps/common/media-pv.yaml`](../../../../Kubernetes/apps/common/media-pv.yaml)], [plik [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../../Kubernetes/bootstrap/longhorn/kustomization.yaml)], [plik [`Terraform/proxmox.tf`](../../../../Terraform/proxmox.tf)], [plik [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf)], [plik [`Kubernetes/bootstrap/observability/kustomization.yaml`](../../../../Kubernetes/bootstrap/observability/kustomization.yaml)]. Układ RAIDZ1 z 5 dysków pochodzi z wpisu Key Gotchas o kontrolerze ASMedia [plik [`CLAUDE.md`](../../../../CLAUDE.md)]; sama pula nie jest tworzona przez repo (zob. pytania).

## 1. ZFS na hoście Proxmox

### Rola

ZFS daje redundancję dysków, sumy kontrolne, snapshoty i zbiory danych (datasety) z osobnymi ustawieniami. Pule: `Storage` (HDD, biblioteka mediów, zdjęcia, pobrane pliki), `rpool` (root Proxmoxa: `root=ZFS=rpool/ROOT/pve-1`; na nim datastore `local-zfs` z dyskami VM), `SSDStage` (NVMe do pobierania) [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)], [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)]. Pula NVMe nazywała się do 2026-11-30 `ssdstage`; tego dnia zaimportowano ją ponownie jako `SSDStage` [commit [`1a09367`](https://github.com/ThePhaseless/Interstellar/commit/1a09367), 2026-11-30].

### Od kiedy

W E1 skrypt instalacyjny budował programowy RAID10 na `mdadm` [commit [`d998e1b`](https://github.com/ThePhaseless/Interstellar/commit/d998e1b), 2024-01-20]. 2024-03-26 zastąpił go skrypt `setup_raidz10.sh`, który robi `zpool create ... mirror d0 d1 mirror d2 d3`, czyli ZFS-owy odpowiednik RAID10 na 4 dyskach, montowany w `/public/Storage` [commit [`d68bcf6`](https://github.com/ThePhaseless/Interstellar/commit/d68bcf6), 2024-03-26]. Kiedy pula zmieniła się w obecny RAIDZ1 z 5 dysków i kiedy serwer przeszedł na Proxmoxa: [nieznane]. Repo nie tworzy puli, tylko ją konfiguruje.

### Co zastąpił i dlaczego

mdadm + ext4 (stary skrypt robił `mkfs.ext4 /dev/md0` i wpis w `/etc/fstab`) [plik `DMZ/setup_raid10.sh` @ `d68bcf6^`]. Commit nie podaje powodu („Update RAID10 setup script to use ZFS”). [wniosek] Skrypt ZFS ma 36 linii zamiast 154, bo ZFS sam łączy RAID, system plików i montowanie, ale to obserwacja, nie deklarowany motyw. Pytanie do autora.

### Strojenie w repo (Ansible)

| Ustawienie | Wartość | Po co | Dowód |
| --- | --- | --- | --- |
| `atime` na `Storage` | `off` | odczyt nie zapisuje metadanych, więc dyski mogą zasnąć | [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)], gotcha w [plik [`CLAUDE.md`](../../../../CLAUDE.md)] |
| `zfs_txg_timeout` | 30 s (domyślnie 5) | rzadsze commity grup transakcji, dyski mogą zasnąć | [commit [`5615611`](https://github.com/ThePhaseless/Interstellar/commit/5615611), 2026-06-18] (gotcha) |
| `hd-idle -i 600 -c ata` | usypianie HDD po 10 min | `-c scsi` nigdy nie usypia dysków SATA, które zostawały w `IDLE_A/B` | [commit [`55389fa`](https://github.com/ThePhaseless/Interstellar/commit/55389fa), 2026-06-14] (wprowadzenie, jeszcze z `-c scsi`), [commit [`0eb5f62`](https://github.com/ThePhaseless/Interstellar/commit/0eb5f62), 2026-06-18] (zmiana na `-c ata`), [commit [`5615611`](https://github.com/ThePhaseless/Interstellar/commit/5615611), 2026-06-18], [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)] |
| `zfs_arc_max` | 4 GiB | limit pamięci ARC na hoście, który dzieli RAM z VM | [commit [`aeca5da`](https://github.com/ThePhaseless/Interstellar/commit/aeca5da), 2026-07-20] |
| `zfs_vdev_async_write_max_active=32`, `..._min_dirty_percent=10` | - | kolejka zapisów rośnie, zanim ZFS zacznie dławić piszącego (NFS) | [commit [`61c109d`](https://github.com/ThePhaseless/Interstellar/commit/61c109d), 2026-08-31] |
| `zfs_dirty_data_max` | 256 MiB | txg na `rpool` synchronizuje się w ułamku sekundy, więc etcd nie traci lidera | [commit [`34899c2`](https://github.com/ThePhaseless/Interstellar/commit/34899c2), 2026-09-21], [commit [`d795946`](https://github.com/ThePhaseless/Interstellar/commit/d795946), 2026-09-21], [commit [`cca052c`](https://github.com/ThePhaseless/Interstellar/commit/cca052c), 2026-09-22] |
| `compression=zle` na datasetach pobierania | - | `off` wyłącza też wykrywanie bloków zerowych; `zle` je zostawia | [commit [`064f440`](https://github.com/ThePhaseless/Interstellar/commit/064f440), 2026-09-02] |
| `sync=disabled`, `recordsize=1M` na `SSDStage/Downloads`, `Storage/Downloads` (do 2026-11-30 `ssdstage/dl`, `Storage/dl`) | - | szybkie zapisy na danych, które da się pobrać ponownie | [commit [`0bdd584`](https://github.com/ThePhaseless/Interstellar/commit/0bdd584), 2026-09-01], [commit [`1a09367`](https://github.com/ThePhaseless/Interstellar/commit/1a09367), 2026-11-30], [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)] |
| `quota=2T` na `Storage/Downloads` | - | pobieranie nie zapełni puli do poziomu, przy którym ZFS zwalnia | [plik [`Ansible/vars/proxmox.yaml`](../../../../Ansible/vars/proxmox.yaml)], [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)] |
| ZED + smartd → Discord | - | alerty dyskowe hosta (Postfix na hoście wyłączony) | [commit [`dc32b4e`](https://github.com/ThePhaseless/Interstellar/commit/dc32b4e), 2026-10-26] |

### Ograniczenia napotkane w repo

Studia przypadków z Key Gotchas [plik [`CLAUDE.md`](../../../../CLAUDE.md)]:
- `atime=on` (domyślne) nie pozwala dyskom HDD zasnąć; każdy odczyt zapisuje do wszystkich vdevów.
- `zfs_txg_timeout=5` (domyślne) też trzyma dyski w ruchu.
- `hd-idle -c scsi` na dyskach SATA nie usypiał ich wcale; pierwsza konfiguracja miała właśnie tę opcję, więc talerze kręciły się bez przerwy. Poprawne jest `-c ata` dla SATA i `-c scsi` dla SAS. Smartd pomaga sprawdzić, czy dyski spały: `STANDBY` w logu oznacza sen, a komunikat „spins up disk” nie oznacza wybudzenia [commit [`957d2a2`](https://github.com/ThePhaseless/Interstellar/commit/957d2a2), 2026-11-19].
- Parametry modułu ZFS są globalne. Strojenie pod usypianie HDD (`txg_timeout=30`, duży `dirty_data_max`) objęło też pulę NVMe z etcd. Sync trwał 6-25 s, etcd zgłaszał `apply request took too long`, przegrywał wybory lidera, a za nim padały wszystkie kontrolery z leader election [commit [`34899c2`](https://github.com/ThePhaseless/Interstellar/commit/34899c2), 2026-09-21]. Naprawa: `zfs_dirty_data_max=256MiB` (sync ok. 0,4 s) [commit [`cca052c`](https://github.com/ThePhaseless/Interstellar/commit/cca052c), 2026-09-22].
- Zmiana `/etc/modprobe.d/zfs.conf` wymaga `update-initramfs -u`, bo moduł ładuje się z initramfs ze starymi opcjami.
- `compression=off` wyłącza wykrywanie bloków zerowych. Kopiowanie mergerfs przez `sendfile()` nie zna dziur, więc rzadki torrent (0,9 GiB danych) zajął 79 GiB i zapełnił limit 2 TiB ówczesnego `Storage/dl` [commit [`064f440`](https://github.com/ThePhaseless/Interstellar/commit/064f440), 2026-09-02].
- Utknięte (wedged) klienty NFSv4 w VM Talos po kilkusekundowych przestojach hypervisora; skutek tego samego strojenia txg [commit [`034599f`](https://github.com/ThePhaseless/Interstellar/commit/034599f), 2026-09-21].

### Alternatywy

| Opcja | Licencja | Ograniczenia istotne tutaj | Źródło |
| --- | --- | --- | --- |
| OpenZFS (wybrane) | CDDL; niezgodna z GPLv2 jądra, więc ZFS nie może wejść do binarnego jądra Linuksa i jest dystrybuowany jako osobny moduł | ARC zajmuje RAM hosta, strojenie modułu jest globalne (zob. wyżej) | [źródło: https://openzfs.github.io/openzfs-docs/License.html, dostęp 2026-11-27], [źródło: https://github.com/openzfs/zfs/blob/master/LICENSE, dostęp 2026-11-27] |
| btrfs | [wniosek] część jądra Linuksa (GPL), licencji nie weryfikowano osobno | profil RAID5/6 ma status „unstable” i „should not be used in production” (brak dziennika zapisu, write hole) | [źródło: https://btrfs.readthedocs.io/en/latest/Status.html, dostęp 2026-11-27], [źródło: https://btrfs.readthedocs.io/en/latest/btrfs-man5.html, dostęp 2026-11-27] |
| mdadm + ext4 (używane w E1) | GPL-2.0 | md nie sumuje kontrolnie danych; brudna, zdegradowana macierz RAID5/6 może mieć niewykrywalną korupcję | [źródło: https://raw.githubusercontent.com/md-raid-utilities/mdadm/main/COPYING, dostęp 2026-11-27], [źródło: https://docs.kernel.org/admin-guide/md.html, dostęp 2026-11-27] |
| Unraid | komercyjna, wieczysta: Starter 49 USD (6 urządzeń), Unleashed 109 USD, Lifetime 249 USD | [wniosek] osobny system operacyjny hosta, więc wykluczałby Proxmoxa na tej samej maszynie | [źródło: https://account.unraid.net/buy, dostęp 2026-11-27] |
| SnapRAID (+ mergerfs) | GPL-3.0 | parzystość tylko na żądanie („similar to a backup”), odtworzenie do stanu ostatniego `sync`; „primarily suited for data that rarely changes” | [źródło: https://www.snapraid.it/compare, dostęp 2026-11-27], [źródło: https://www.snapraid.it/manual, dostęp 2026-11-27] |

### Kiedy wybrać coś innego

[wniosek] Przy jednym hoście z dyskami różnej wielkości, które mają być dokładane pojedynczo, lepiej pasuje Unraid albo SnapRAID + mergerfs (parzystość nie wymaga równych dysków, a każdy dysk z osobna da się odczytać). Gdy ważniejsza jest zgodność z jądrem niż funkcje, mdadm + ext4/XFS. Gdy pamięć RAM hosta jest bardzo mała, ARC trzeba mocno ograniczać (tu 4 GiB), więc przewaga ZFS maleje.

## 2. NFS v4.2 z hosta i statyczne PV

### Rola

Host Proxmox eksportuje przez `nfs-kernel-server` katalogi `/Storage`, `/SSDStorage`, `/SSDStage` i `/srv/downloads` (union mergerfs, z wymuszonym `fsid=72`) tylko dla trzech węzłów Talos i localhosta [plik [`Ansible/vars/proxmox.yaml`](../../../../Ansible/vars/proxmox.yaml)]. Eksportu `/SSDStage` żaden PV już nie montuje, bo unia sięga puli NVMe przez `/srv/downloads`. Został, ponieważ jego usunięcie wymaga ręcznej edycji `/etc/exports` na `carbon`: Ansible dopisuje i poprawia linie, ale żadnej nie kasuje [plik [`Ansible/vars/proxmox.yaml`](../../../../Ansible/vars/proxmox.yaml)], [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)]. W klastrze są statyczne PV/PVC: `media-pvc` (8 Ti), `personal-pvc` (`/SSDStorage`), `downloads-pool-pvc` (`/srv/downloads`), `immich-upload` (`/Storage/Photos`), z opcjami `nfsvers=4.2,noatime` [plik [`Kubernetes/apps/common/media-pv.yaml`](../../../../Kubernetes/apps/common/media-pv.yaml)]. Do 2026-11-30 były jeszcze `downloads-pvc` (`/Storage/Media/Downloads`) i nieużywany już wtedy `downloads-ssd-pvc` (`/ssdstage/downloads`); wycofano je razem ze starą gałęzią unii [commit [`1a09367`](https://github.com/ThePhaseless/Interstellar/commit/1a09367), 2026-11-30]. Adres serwera podstawia root `kustomization.yaml` [plik [`CLAUDE.md`](../../../../CLAUDE.md)].

### Od kiedy i co zastąpił

- E1-E2 (docker-compose): kontenery montowały ścieżki hosta bezpośrednio (`STORAGE_PATH`, `/public/Storage`) [commit [`5171ff5`](https://github.com/ThePhaseless/Interstellar/commit/5171ff5), 2024-01-19], [commit [`d68bcf6`](https://github.com/ThePhaseless/Interstellar/commit/d68bcf6), 2024-03-26].
- E3 (k3s, 2025-08 → 2026-01): aplikacje mediów montowały `hostPath: /Storage` albo `/Storage/Media`, a konfiguracje trzymały w PVC bez `storageClassName` [plik `Kubernetes/media/*/deployment.yaml` @ [`ba45059`](https://github.com/ThePhaseless/Interstellar/commit/ba45059), 2026-01-14]. k3s działał na kontenerach Proxmoxa wykrywanych przez Tailscale, w grupach `server` i `agent` [plik `Ansible/k3s.yaml` @ `ba45059`]. [wniosek] PVC bez klasy trafiały do domyślnej klasy k3s, czyli local-path-provisionera (`local-path`, dane w `/var/lib/rancher/k3s/storage`, wolumin trwale wiąże pod z węzłem) [źródło: https://raw.githubusercontent.com/k3s-io/docs/main/docs/add-ons/storage.md, dostęp 2026-11-27]. Skąd węzły k3s miały `/Storage` dla hostPath (np. bind mount do kontenera) i ile ich było: [nieznane].
- E4: po przejściu na trzy VM Talos hostPath przestał wystarczać. 2026-02-16 dodano dynamiczny `nfs-csi` [commit [`6cba788`](https://github.com/ThePhaseless/Interstellar/commit/6cba788), 2026-02-16], a 4 dni później zastąpiono go 5 statycznymi parami PV/PVC [commit [`a338df4`](https://github.com/ThePhaseless/Interstellar/commit/a338df4), 2026-02-20]. Commit opisuje co, nie dlaczego. [wniosek] Dynamiczny provisioner tworzył katalogi z UUID (commit wspomina „Fix Jellyfin media mount (movies/tv/downloads instead of UUID dirs)”), a biblioteka mediów musi mieć stałe, czytelne ścieżki.

### Ograniczenia napotkane w repo

- Opcja `hard` jest domyślna w kliencie NFS, więc po przestoju VM wszystkie operacje na montowaniu wiszą bez końca; `talosctl processes` tego nie pokazuje [plik [`CLAUDE.md`](../../../../CLAUDE.md)], [commit [`034599f`](https://github.com/ThePhaseless/Interstellar/commit/034599f), 2026-09-21].
- Jeden zablokowany transport do serwera blokuje wszystkie montowania z tego serwera na danym węźle [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)], [commit [`36e6157`](https://github.com/ThePhaseless/Interstellar/commit/36e6157), 2026-09-01].
- Serwer NFS musi wstać przed VM i zatrzymać się po nich (override `Before=pve-guests.service`) [plik [`CLAUDE.md`](../../../../CLAUDE.md)].
- Udział FUSE (mergerfs) wymaga stałego `fsid`, inaczej klienci dostają `ESTALE` po każdym ponownym połączeniu [plik [`Ansible/vars/proxmox.yaml`](../../../../Ansible/vars/proxmox.yaml)].
- Proces działający jako root, który zapisuje w drzewach mediów, musi oddawać pliki grupie mediów (gid 1000). Usunięcie pliku wymaga prawa zapisu do katalogu, więc jeden katalog roota z prawami `755` w `Movies/` przerywa masowe usuwanie w Radarrze. 2026-11-23 folder wgrany przez copyparty (`0:1000 2755`) zatrzymał takie usuwanie i zostawił na dysku pliki 16 filmów. Od tej poprawki copyparty zapisuje nowe pliki jako `1000:1000` z prawami 664/775, a Jellyfin startuje z `umask 002` [commit [`3692ecb`](https://github.com/ThePhaseless/Interstellar/commit/3692ecb), 2026-11-27], [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)].

### Alternatywy

[wniosek] Dla jednego hosta z pulą ZFS zamiennikami są: SMB (słabsze uprawnienia POSIX dla kontenerów), `democratic-csi` (dynamiczne datasety ZFS przez NFS/iSCSI, zob. tabelę Longhorn) albo przeniesienie dysków do VM i Longhorn/Ceph (traci się ZFS i usypianie HDD). Statyczne PV są najprostsze, gdy udziałów jest kilka i rzadko się zmieniają.

## 3. mergerfs i pula pobierania SSD

### Rola

qBittorrent pobiera i seeduje z unii mergerfs `/srv/downloads`: najpierw NVMe (`/SSDStage/Downloads`), przy braku miejsca HDD (`/Storage/Downloads`). Do 2026-11-30 unia miała trzecią gałąź, starą `/Storage/Media/Downloads` w trybie `NC` (bez tworzenia nowych plików). Kiedy się opróżniła, wypadła z unii, a katalog usunięto. Przy okazji zmieniono nazwy: `Storage/dl` to teraz `Storage/Downloads`, a pulę `ssdstage` zaimportowano ponownie jako `SSDStage` z datasetem `SSDStage/Downloads` [commit [`1a09367`](https://github.com/ThePhaseless/Interstellar/commit/1a09367), 2026-11-30]. Aplikacje nadal widzą unię pod `/downloads` [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)]. Opcje: `category.create=ff`, `minfreespace=25G` (dla NVMe 75G), `moveonenospc=true`, `inodecalc=path-hash`, `noforget` [plik [`Ansible/vars/proxmox.yaml`](../../../../Ansible/vars/proxmox.yaml)], [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)].

### Od kiedy

2026-09-01 [commit [`0bdd584`](https://github.com/ThePhaseless/Interstellar/commit/0bdd584), 2026-09-01]; wcześniej (2026-08-31) przez krótki czas niepełne pliki trafiały na NVMe bez unii [commit [`b4744b4`](https://github.com/ThePhaseless/Interstellar/commit/b4744b4), 2026-08-31].

### Co zastąpił i dlaczego

Pobieranie wprost na HDD. Dokument podaje zmierzony efekt: `write_cache_overload` 44% → 0%, `queued_io_jobs` 6018 → 0, 106 torrentów wznowionych bez ponownego sprawdzania [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)]. Ten sam dokument mówi, że Radarr/Sonarr kopiują pliki zamiast tworzyć hardlinki, i nazywa to świadomie przyjętym kosztem.

### Ograniczenia napotkane w repo

- mergerfs nigdy nie przenosi pliku z powrotem na szybszą gałąź; nie ma rebalancera, `moveonenospc` przenosi tylko w dół [plik [`CLAUDE.md`](../../../../CLAUDE.md)].
- Zmiana nazwy przez mergerfs zmienia `st_ino` (`path-hash`), co psuje klientów NFS z otwartym plikiem (`fileid changed`). Stąd wyłączenie dopisywania `.!qB` w qBittorrent [commit [`bfeb1c6`](https://github.com/ThePhaseless/Interstellar/commit/bfeb1c6), 2026-09-01], [commit [`3804899`](https://github.com/ThePhaseless/Interstellar/commit/3804899), 2026-09-02].
- Usunięcie pliku otwartego przez NFS zostawia osierocone `.nfs*` pełnej wielkości (95 GB znalezione). Wyzwala to „Mark as failed” w Sonarr/Radarr na seedowanym torrencie [commit [`957d2a2`](https://github.com/ThePhaseless/Interstellar/commit/957d2a2), 2026-11-19].
- Relokacja przez `sendfile()` zapisuje dziury jako zera (zob. ZFS `zle`).
- Narzut FUSE+NFS ok. 20% (139 vs 168 MB/s) przy obciążeniu do ok. 60 MB/s [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)].
- Od 2026-11-30 nie ma już taniego wycofania. Wcześniej wystarczyło przepiąć aplikacje z powrotem na `downloads-pvc`, bo stare dane nie opuszczały `/Storage/Media/Downloads`. Teraz powrót do zwykłego katalogu na HDD wymaga nowego PV i przeniesienia danych z unii [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)], [commit [`1a09367`](https://github.com/ThePhaseless/Interstellar/commit/1a09367), 2026-11-30].

### Alternatywy

mergerfs ma licencję ISC i nie dzieli danych na paski ani fragmenty („does not stripe or shard data”); przenoszenie między gałęziami robi użytkownik sam [źródło: https://github.com/trapexit/mergerfs/blob/master/LICENSE, dostęp 2026-11-27], [źródło: https://trapexit.github.io/mergerfs/latest/faq/usage_and_functionality/, dostęp 2026-11-27]. [wniosek] Zamiennikami są: osobny dataset na NVMe z ręcznym przenoszeniem (qBittorrent „incomplete → complete”, czyli wersja z [commit [`b4744b4`](https://github.com/ThePhaseless/Interstellar/commit/b4744b4), 2026-08-31]), L2ARC/special vdev ZFS (przyspiesza odczyt i metadane, nie zapis danych) albo zwykłe pobieranie na HDD. Unia wygrała, bo jedna ścieżka NFS obsługuje oba poziomy i nie trzeba było przenosić 2,4 TiB istniejących torrentów [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)].

## 4. Longhorn (wolumeny aplikacji)

### Rola

Rozproszony blokowy storage w klastrze. Klasy: `longhorn` (domyślna z charta, 3 repliki), `longhorn-rwx` (2 repliki, NFS share-manager), `longhorn-cache` (1 replika, `dataLocality: best-effort`). PVC w repo używają tylko `longhorn` (albo `""` dla statycznych PV); `longhorn-rwx` i `longhorn-cache` nie ma dziś żaden PVC [commit [`fb226ed`](https://github.com/ThePhaseless/Interstellar/commit/fb226ed), 2026-08-19], [commit [`e690d6b`](https://github.com/ThePhaseless/Interstellar/commit/e690d6b), 2026-09-24]. Dane w `/var/mnt/longhorn` na osobnym dysku `scsi1` każdej VM [plik [`Kubernetes/bootstrap/longhorn/storageclass.yaml`](../../../../Kubernetes/bootstrap/longhorn/storageclass.yaml)], [plik [`Terraform/talos.tf`](../../../../Terraform/talos.tf)]. Chart 1.13.0 [plik [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../../Kubernetes/bootstrap/longhorn/kustomization.yaml)].

Uwaga o liczbie replik: `defaultSettings.defaultReplicaCount: 2` dotyczy wolumenów tworzonych bez parametru klasy. Klasa `longhorn` bierze `persistence.defaultClassReplicaCount`, którego repo nie nadpisuje, a w charcie 1.13.0 wynosi on 3. To zgadza się z komentarzem „Every volume has 3 replicas on 3 nodes” w kustomizacji [plik [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../../Kubernetes/bootstrap/longhorn/kustomization.yaml)], [źródło: https://raw.githubusercontent.com/longhorn/longhorn/v1.13.0/chart/values.yaml, dostęp 2026-11-27].

### Od kiedy

2026-02-01, w jednym commicie „migrate” razem z ESO i observability [commit [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719), 2026-02-01] (gałąź migracyjna; na `main` od 2026-02-26, [`327eff3`](https://github.com/ThePhaseless/Interstellar/commit/327eff3)). Commit nie ma opisu.

### Co zastąpił i dlaczego

[wniosek] W E3 (k3s) konfiguracje trzymał local-path-provisioner (PVC bez klasy, zob. sekcja 2), a taki wolumin nie opuszcza węzła. Przejście na trzy VM Talos wymagało storage'u, który przeżyje przeniesienie poda na inny węzeł. Motyw wyboru Longhorna zamiast Rook-Ceph czy OpenEBS nie jest zapisany w repo; pytanie do autora.

### Ważne zastrzeżenie architektoniczne

Wszystkie trzy VM Talos stoją na jednym hoście `carbon` (`proxmox_node = "carbon"`), a ich dyski `scsi1` są zvolami na tym samym `local-zfs` [plik [`Terraform/variables.tf`](../../../../Terraform/variables.tf)], [plik [`Terraform/proxmox.tf`](../../../../Terraform/proxmox.tf)]. [wniosek] Repliki Longhorna chronią więc przed awarią lub restartem pojedynczej VM, a nie przed awarią dysku czy hosta. Przed tym chroni dopiero redundancja `rpool` (jej układ: [nieznane]) i kopia Borg poza domem. Dane są też zapisywane wielokrotnie: 3 repliki × zapis ZFS na tych samych nośnikach.

### Historia zmian i incydenty

| Data | Co | Dowód |
| --- | --- | --- |
| 2026-02-26 | przypięcie charta do 1.7.2, potem 1.8.2 i 1.11.0, usunięcie joba uninstall i hooków | [commit `657cc68`], [commit `2a4c717`], [commit `2aa6c62`], [commit `bcf28ca`] |
| 2026-03-06 | 17 zawieszonych VolumeSnapshot (ok. 36 GiB) usuniętych, presja dysku; nadprzydział (`storageOverProvisioningPercentage`) zmniejszony z 200 do 100% | [commit [`142f214`](https://github.com/ThePhaseless/Interstellar/commit/142f214), 2026-03-06] |
| 2026-03-10 | PVC Loki zmniejszony do 1 Gi, żeby zmieścić się w wolnym miejscu Longhorna | [commit [`5ecd2fe`](https://github.com/ThePhaseless/Interstellar/commit/5ecd2fe), 2026-03-10] |
| 2026-05-23 | procedura awaryjna dla `emergency_ro` | [commit [`91c55e5`](https://github.com/ThePhaseless/Interstellar/commit/91c55e5), 2026-05-23] |
| 2026-06-03 | dane observability RWO → RWX, żeby jeden job backupu mógł je zamontować | [commit [`1ff0808`](https://github.com/ThePhaseless/Interstellar/commit/1ff0808), 2026-06-03] |
| 2026-08-19 | z powrotem RWX → RWO: share-manager NFS powodował 12-minutowe zawieszenie zamykania węzła | [commit [`fb226ed`](https://github.com/ThePhaseless/Interstellar/commit/fb226ed), 2026-08-19] |
| 2026-09-21/22 | burza odbudów replik, timeouty `engine-replica-timeout`; przyczyną okazał się konflikt IP talos-3, a dławienie odbudów cofnięto | [commit `7c1a8e3`], [commit [`9903e08`](https://github.com/ThePhaseless/Interstellar/commit/9903e08), 2026-09-22], [commit [`0b25106`](https://github.com/ThePhaseless/Interstellar/commit/0b25106), 2026-09-22] |
| 2026-09-24 | cache modeli Immich ML z Longhorna na lokalny PV węzła GPU | [commit [`e690d6b`](https://github.com/ThePhaseless/Interstellar/commit/e690d6b), 2026-09-24] |
| 2026-10-02 | aktualizacje Talos węzeł po węźle, każda czeka na zdrowe wolumeny Longhorna | [commit [`feb2ee9`](https://github.com/ThePhaseless/Interstellar/commit/feb2ee9), 2026-10-02] |
| 2026-12-01 | NetworkPolicy `longhorn-manager` z charta blokowała Alloyowi scrape portu 9500, więc metryk `longhorn_*` nie było w Mimirze, a wszystkie alerty Longhorna tygodniami stały w NoData. Chart renderuje tę politykę zawsze, gdy `restrictInternalTraffic` jest włączone (domyślnie), nawet przy `enabled: false`. Poprawka wpuszcza przez `metricsScrapeSources` tylko pody Alloya, bo 9500 to też nieuwierzytelnione REST API managera | [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01], [PR #793], [plik [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../../Kubernetes/bootstrap/longhorn/kustomization.yaml)], [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)] |
| 2026-12-02 | nadprzydział z 100 z powrotem do 200%. Wolumen 22 GiB serwera Valheim (Pelican) się nie mieścił: każdy węzeł miał 80 GB zaplanowane przy limicie 89 GB, a trzymał 42-60 GB danych. Do tego `removeSnapshotsDuringFilesystemTrim: true` i opisana ręczna procedura trim oraz usuwania sierot | [commit [`c07b2c4`](https://github.com/ThePhaseless/Interstellar/commit/c07b2c4), 2026-12-02], [PR #804], [plik [`Kubernetes/bootstrap/longhorn/kustomization.yaml`](../../../../Kubernetes/bootstrap/longhorn/kustomization.yaml)] |

### Ograniczenia napotkane w repo

Źródła: [plik [`CLAUDE.md`](../../../../CLAUDE.md)], [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)].

- `emergency_ro`: aplikacje zgłaszają `Read-only file system`; trzeba odłączyć wolumen, skopiować dane z surowego urządzenia i uruchomić `e2fsck` [commit [`91c55e5`](https://github.com/ThePhaseless/Interstellar/commit/91c55e5), 2026-05-23].
- `nodeAffinity` PV jest niezmienne. Przeniesienie obciążenia na nowy węzeł wymaga dodania repliki, odłączenia, usunięcia PV z `Retain` i `pvCreate` [commit [`d96741f`](https://github.com/ThePhaseless/Interstellar/commit/d96741f), 2026-06-14].
- RecurringJob: etykieta `recurring-job-group.longhorn.io/default` wraca przez webhook, choć grupa jest pusta. Wcześniejsza diagnoza, że ręczne snapshoty znikają po sekundach [commit [`1ff0808`](https://github.com/ThePhaseless/Interstellar/commit/1ff0808), 2026-06-03], została sprostowana pomiarem (snapshot przetrwał 30 min) [commit [`2924c95`](https://github.com/ThePhaseless/Interstellar/commit/2924c95), 2026-09-22]. Nadaje się do pracy jako przykład poprawionej diagnozy.
- Usunięcie klucza z `defaultSettings` nie resetuje żywego `Setting`, więc repo i klaster mogą się rozjechać [commit [`d10f74a`](https://github.com/ThePhaseless/Interstellar/commit/d10f74a), 2026-09-22].
- Livelock odbudowy replik przy 8-sekundowym `engine-replica-timeout`; według gotchy trzeba wtedy wstrzymać odbudowy, dokładanie zasobów nie pomaga [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)]. Zastrzeżenie: obserwacje z 2026-09-21 okazały się skutkiem konfliktu IP talos-3 [commit [`0b25106`](https://github.com/ThePhaseless/Interstellar/commit/0b25106), 2026-09-22], a timeout wrócił do 8 s [commit [`b11c5b1`](https://github.com/ThePhaseless/Interstellar/commit/b11c5b1), 2026-09-22]. To opis mechanizmu, nie problem, który dziś występuje.
- RWX przez share-manager NFS wydłuża zamykanie węzła (ok. 12 min na montowanie bez drenażu) [commit [`fb226ed`](https://github.com/ThePhaseless/Interstellar/commit/fb226ed), 2026-08-19], [plik [`CLAUDE.md`](../../../../CLAUDE.md), sekcja Workflow]. Ten czas zmierzono jeszcze na Flannelu i kube-proxy, przed 2026-12-01; według `CLAUDE.md` na Ciliumie trzeba go zmierzyć ponownie, bo datapath BPF działa dłużej niż kontener agenta.
- Niezgodność `revisionCounterDisabled` między repliką a wolumenem daje pętlę błędów [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)].
- Planowanie replik liczy rozmiar PVC razy liczbę replik, a nie zapisane dane. Wolumen, który nie mieści się pod limitem (pojemność − rezerwa) × `storageOverProvisioningPercentage`, stoi jako `faulted` z `ReplicaSchedulingFailure: insufficient storage`, a pod czeka w `Init` z `FailedAttachVolume`. Tak skończył pierwszy serwer Valheim 2026-12-02, przy nadprzydziale 100% [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)], [commit [`c07b2c4`](https://github.com/ThePhaseless/Interstellar/commit/c07b2c4), 2026-12-02].
- Longhorn nie oddaje miejsca sam. ext4 nie zgłasza zwolnionych bloków, więc replika zostaje przy swoim największym rozmiarze: 2026-12-02 `loki-data` zajmował 10,2 GiB przy 0,3 GB plików, a `jellyfin-config` 13,2 GiB przy 5,3 GB. Repo celowo nie ma RecurringJob `filesystem-trim` ani automatycznego usuwania sierot (`orphanResourceAutoDeletion`), więc trim i kasowanie osieroconych katalogów replik robi się ręcznie; na talos-3 leżało ich 9, ok. 16 GB. Żadna z tych czynności nie zmienia limitu planowania, który liczy rozmiary PVC [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)], [commit [`c07b2c4`](https://github.com/ThePhaseless/Interstellar/commit/c07b2c4), 2026-12-02].
- PodDisruptionBudgety `instance-manager` potrafią zostać przy 0 dozwolonych zakłóceniach po odłączeniu wszystkich wolumenów, nawet z `node-drain-policy` ustawionym na `always-allow`, i wtedy `kubectl drain` wisi. `kubectl drain --disable-eviction` przechodzi dalej, ale jest bezpieczny dopiero po zeskalowaniu do 0 wszystkich obciążeń z wolumenami Longhorna [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)], [commit [`6c8a50e`](https://github.com/ThePhaseless/Interstellar/commit/6c8a50e), 2026-12-01].

### Alternatywy

| Opcja | Licencja, status | Wymagania i ograniczenia | Źródło |
| --- | --- | --- | --- |
| Longhorn (wybrane) | Apache-2.0, v1.13.0 z 2026-09-29 | zalecane minimum: 3 węzły po 4 vCPU i 4 GiB RAM, SSD/NVMe, sieć 10 Gbps; zalecana domyślna liczba replik: 2; silnik V1 potrzebuje open-iscsi, RWX klienta NFSv4 (na Talosie dodatkowa konfiguracja); oficjalnie wspiera dyski ext4 i xfs | [źródło: https://api.github.com/repos/longhorn/longhorn/releases/latest, dostęp 2026-11-27], [źródło: https://longhorn.io/docs/latest/best-practices/, dostęp 2026-11-27], [źródło: https://longhorn.io/docs/latest/deploy/install/, dostęp 2026-11-27], [źródło: https://github.com/longhorn/longhorn/issues/5106, dostęp 2026-11-27] |
| Rook-Ceph | Apache-2.0, v1.21.3 z 2026-11-24 | wymaga surowych urządzeń lub partycji bez systemu plików i modułu `rbd` | [źródło: https://rook.io/docs/rook/latest-release/Getting-Started/Prerequisites/prerequisites/, dostęp 2026-11-27] |
| OpenEBS (Local PV ZFS/LVM/Hostpath, Mayastor) | Apache-2.0, v4.6.2, CNCF Sandbox | Local PV działa na jednym węźle; Mayastor wymaga 3 węzłów, 2 rdzeni na io-engine, 2 GiB hugepages, `nvme-tcp`, jądra ≥ 5.13 | [źródło: https://github.com/openebs/openebs, dostęp 2026-11-27], [źródło: https://openebs.io/docs/quickstart-guide/prerequisites, dostęp 2026-11-27] |
| local-path-provisioner (E3, k3s) | Apache-2.0, v0.0.37 | ignoruje limit pojemności, wolumin dostępny tylko na węźle, na którym powstał | [źródło: https://github.com/rancher/local-path-provisioner, dostęp 2026-11-27], [źródło: https://raw.githubusercontent.com/k3s-io/docs/main/docs/add-ons/storage.md, dostęp 2026-11-27] |
| democratic-csi | MIT, ostatnie wydania oznaczone jako prerelease (v1.1.0 z 2026-10-01) | dynamiczne datasety ZFS przez NFS/iSCSI (TrueNAS, ZoL, lokalny ZFS); część sterowników eksperymentalna | [źródło: https://github.com/democratic-csi/democratic-csi, dostęp 2026-11-27] |

Dokumentacja Longhorna ostrzega, że przy miękkiej anty-afinicji „one node down event may bring down more than one replicas of a volume” [źródło: https://longhorn.io/docs/latest/best-practices/, dostęp 2026-11-27]. Fizycznych domen awarii (kilka VM na jednym hoście) dokumentacja nie omawia [nieznane].

### Kiedy wybrać coś innego

[wniosek] Przy jednym fizycznym hoście replikacja między VM nie daje odporności sprzętowej, więc prostsze byłyby `local-path` albo `democratic-csi` (datasety ZFS hosta przez NFS/iSCSI), a ochronę dałyby snapshoty ZFS i Borg. Longhorn zaczyna się opłacać przy kilku fizycznych maszynach. Ceph (Rook) przy co najmniej trzech hostach z dedykowanymi dyskami i szybką siecią.

## 5. MinIO (epizod 2026-06-03)

Dodany jako lokalny cel S3 dla backupów Longhorna („replaces the broken media-backup and observability-backup CronJobs, which could not mount RWO Longhorn PVCs from different nodes”) [commit [`145f097`](https://github.com/ThePhaseless/Interstellar/commit/145f097), 2026-06-03] i wycofany tego samego dnia. Powód zapisany w commicie: Borg zostaje, bo deduplikacja na poziomie bloków i kompresja zstd dają mniejsze kopie niż natywne backupy Longhorna, które zapisują pełne dane wolumenu [commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), 2026-06-03]. Problem montowania RWO rozwiązano później inaczej: jeden job na wolumen, przypięty do węzła aplikacji [commit [`59022fc`](https://github.com/ThePhaseless/Interstellar/commit/59022fc), 2026-06-04], [commit [`fb226ed`](https://github.com/ThePhaseless/Interstellar/commit/fb226ed), 2026-08-19].

Stan projektu dziś: MinIO (AGPL-3.0) ma repozytorium zarchiwizowane z dopiskiem „THIS REPOSITORY IS NO LONGER MAINTAINED” (archiwizacja 2026-04-25), ostatnie wydanie z 2025-10-16, a wersja społecznościowa jest dostępna tylko jako kod źródłowy [źródło: https://github.com/minio/minio, dostęp 2026-11-27], [źródło: https://api.github.com/repos/minio/minio/releases/latest, dostęp 2026-11-27]. Usunięcie funkcji administracyjnych z konsoli w 2025 potwierdza tylko prasa branżowa [źródło: https://blocksandfiles.com/2025/06/19/minio-removes-management-features-from-basic-community-edition-object-storage-code/, dostęp 2026-11-27]. [wniosek] Rezygnacja z 2026-06-03 okazała się korzystna także z tego powodu, choć autor podał inny motyw.

## 6. BorgBackup do Hetzner Storage Box

### Rola

Jedyna kopia poza domem. Wszystkie joby piszą do jednego repozytorium Borg (`repokey`, kompresja zstd) przez SSH na port 23 Storage Boxa [plik [`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)], [plik [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf)].

### Od kiedy

- E1: Duplicati w docker-compose [commit [`8f3e37d`](https://github.com/ThePhaseless/Interstellar/commit/8f3e37d), 2024-01-15], przeniesiony do stosu Immich [commit [`8d6dcf4`](https://github.com/ThePhaseless/Interstellar/commit/8d6dcf4), 2024-02-10], znika przy restrukturyzacji DMZ [commit [`06b7e79`](https://github.com/ThePhaseless/Interstellar/commit/06b7e79), 2024-02-26]. Co zastąpiło Duplicati między 2024-02 a 2026-02: [nieznane] (pytanie).
- E4: Storage Box BX11 w Terraformie z kluczem SSH ED25519 i hasłem generowanymi przez Terraform i zapisanymi w Bitwarden [commit [`2b33dec`](https://github.com/ThePhaseless/Interstellar/commit/2b33dec), 2026-02-24]; pierwszy CronJob `borgbackup` (Immich) [commit [`16fdd8f`](https://github.com/ThePhaseless/Interstellar/commit/16fdd8f), 2026-02-24].
- Rozbudowa: media/home/observability [commit [`441eb36`](https://github.com/ThePhaseless/Interstellar/commit/441eb36), 2026-05-23], wspólny skrypt i archiwa per aplikacja, repo przemianowane `backups/immich` → `backups/interstellar` [commit [`a3e6c50`](https://github.com/ThePhaseless/Interstellar/commit/a3e6c50), 2026-06-04], orkiestrator sterowany etykietami PVC [commit [`59022fc`](https://github.com/ThePhaseless/Interstellar/commit/59022fc), 2026-06-04], Traefik i CrowdSec [commit [`771beb5`](https://github.com/ThePhaseless/Interstellar/commit/771beb5), 2026-09-21].

### Dlaczego Borg

Jedyny zapisany motyw to deduplikacja i kompresja w porównaniu z backupem Longhorna [commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), 2026-06-03]. Dlaczego Borg, a nie restic/Kopia/Velero, i dlaczego Hetzner: [nieznane], pytanie do autora. [wniosek] Storage Box obsługuje Borga natywnie przez SSH, więc nie trzeba utrzymywać serwera kopii.

### Ograniczenia napotkane w repo

- Jedno repo dla wszystkich jobów, a Borg 1.4 czeka na blokadę domyślnie 1 s. Nachodzące na siebie joby padały. Pierwsza poprawka użyła nieistniejącej zmiennej `BORG_LOCK_WAIT` [commit [`aa8466b`](https://github.com/ThePhaseless/Interstellar/commit/aa8466b), 2026-09-21]; działa dopiero `--lock-wait 3600` [commit [`db85464`](https://github.com/ThePhaseless/Interstellar/commit/db85464), 2026-11-09]. To drugi przykład poprawionej poprawki.
- Zabity pod zostawia blokadę w repo, trzeba `borg break-lock` [commit [`171f04b`](https://github.com/ThePhaseless/Interstellar/commit/171f04b), 2026-08-09].
- `--exclude-from` (styl `fm:`) nie umie ponownie dołączać ścieżek, a `*` przechodzi tam przez `/`; reguły `+` muszą trafić do `--patterns-from` [commit [`2ca87ba`](https://github.com/ThePhaseless/Interstellar/commit/2ca87ba), 2026-08-09], [commit [`0412179`](https://github.com/ThePhaseless/Interstellar/commit/0412179), 2026-08-09].
- Kod wyjścia 1 (ostrzeżenie: plik zmienił się w trakcie, np. WAL Lokiego) oznaczał job jako nieudany, więc skrypt traktuje 1 jako sukces [commit [`782e2fa`](https://github.com/ThePhaseless/Interstellar/commit/782e2fa), 2026-08-31].
- `concurrencyPolicy: Forbid` bez limitu czasu: zawieszony `apk add` blokował kolejne kopie przez 13 h i nic nie alarmowało. Dodano `activeDeadlineSeconds` [commit [`7780f83`](https://github.com/ThePhaseless/Interstellar/commit/7780f83), 2026-09-22] i alert „Backup Not Succeeding” (ponad 36 h od ostatniego sukcesu) [commit [`c37bf8b`](https://github.com/ThePhaseless/Interstellar/commit/c37bf8b), 2026-09-22], [plik [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml)].
- Reloader nie może restartować CronJobów z backupem, bo przerwałby trwającą kopię i zostawił blokadę [commit [`700a268`](https://github.com/ThePhaseless/Interstellar/commit/700a268), 2026-11-12].
- Skrypt przy każdym uruchomieniu instaluje `borgbackup` przez `apk` (obraz `alpine`), więc kopia zależy od dostępności mirrorów Alpine [plik [`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)]. Właśnie `apk add` zawiesił się na sieci 2026-09-22 [commit [`7780f83`](https://github.com/ThePhaseless/Interstellar/commit/7780f83), 2026-09-22].

### Alternatywy

| Opcja | Licencja, status | Ograniczenia | Źródło |
| --- | --- | --- | --- |
| BorgBackup (wybrane) | BSD-3-Clause; stabilna seria 1.4 (1.4.5), Borg 2.0 „currently in testing, do not use it in production” | Storage Box obsługuje Borga przez SSH na porcie 23 [źródło: https://docs.hetzner.com/storage/storage-box/access/access-ssh-rsync-borg/, dostęp 2026-11-27]; blokada repo przy wielu klientach (zob. wyżej, dowody z repo) | [źródło: https://github.com/borgbackup/borg/blob/master/LICENSE, dostęp 2026-11-27], [źródło: https://www.borgbackup.org/releases/, dostęp 2026-11-27] |
| restic | BSD-2-Clause, v0.20.0 z 2026-11-19 | backendy: local, SFTP, REST, S3, B2, Azure, GCS, rclone; utrata hasła oznacza nieodwracalną utratę danych | [źródło: https://restic.readthedocs.io/en/stable/030_preparing_a_new_repo.html, dostęp 2026-11-27] |
| Kopia | Apache-2.0, v0.23.1 z 2026-06-16 | brak kontroli dostępu przy współdzielonym repo, nie odtworzy uszkodzonego pliku danych, rclone eksperymentalny | [źródło: https://kopia.io/docs/features/, dostęp 2026-11-27] |
| Velero | Apache-2.0, v1.19.0 z 2026-11-23 | kopiuje obiekty Kubernetes i wolumeny (snapshoty CSI albo File System Backup na Kopii); FSB nie daje kopii z jednego punktu w czasie, nie obsługuje hostPath, wymaga uprawnień root | [źródło: https://velero.io/docs/main/, dostęp 2026-11-27], [źródło: https://velero.io/docs/main/file-system-backup/, dostęp 2026-11-27] |
| Duplicati (używane w E1) | MIT (poza katalogiem `proprietary/`), aktywny, v2.4.1.1 z 2026-11-25 | [nieznane] | [źródło: https://github.com/duplicati/duplicati/blob/master/LICENSE, dostęp 2026-11-27], [źródło: https://api.github.com/repos/duplicati/duplicati/releases, dostęp 2026-11-27] |

[wniosek] Velero rozwiązywałby inny problem niż obecne joby: odtwarza obiekty Kubernetes, a tu manifesty są w Git i odtwarza je ArgoCD. Kopie potrzebne są tylko dla danych.

### Kiedy wybrać coś innego

[wniosek] restic albo Kopia, gdy celem ma być S3/B2 zamiast serwera SSH, albo gdy wiele klientów ma pisać równolegle (Borg serializuje je blokadą). Velero, gdy klaster nie jest w całości w GitOps.

### Alternatywy celu kopii

| Cel | Cena (stan 2026-11-27) | Uwagi | Źródło |
| --- | --- | --- | --- |
| Hetzner Storage Box BX11 (wybrane) | 3,20 EUR/mies. netto za 1 TB, 10 snapshotów; BX21 (5 TB) 10,90 EUR | protokoły: SFTP, SCP, SMB, BorgBackup, restic, rclone, rsync, WebDAV; SSH na porcie 23 bez pełnej powłoki | [źródło: https://www.hetzner.com/storage/storage-box/, dostęp 2026-11-27], [źródło: https://docs.hetzner.com/storage/storage-box/access/access-ssh-rsync-borg/, dostęp 2026-11-27] |
| Backblaze B2 | 6,95 USD/TB/mies.; pobieranie darmowe do 3× średniej przechowywanej ilości | brak minimalnego okresu przechowywania; [wniosek] wymaga narzędzia z obsługą S3/B2, np. restic | [źródło: https://www.backblaze.com/cloud-storage/pricing, dostęp 2026-11-27] |
| AWS S3 Standard (us-east-1) | 0,023 USD/GB/mies. (ok. 23 USD/TB) | | [źródło: https://b0.p.awsstatic.com/pricing/2.0/meteredUnitMaps/s3/USD/current/s3.json, dostęp 2026-11-27] |
| S3 Glacier Deep Archive | 0,00099 USD/GB/mies. (ok. 1 USD/TB) | minimum 180 dni przechowywania; [wniosek] nie nadaje się do codziennej deduplikowanej kopii | [źródło: https://aws.amazon.com/s3/storage-classes/glacier/, dostęp 2026-11-27], [źródło: https://aws.amazon.com/s3/pricing/, dostęp 2026-11-27] |

## 7. Strategia kopii (3-2-1?)

### Co jest kopiowane, kiedy i jak

Wszystkie joby: Borg, `--compression zstd`, retencja `--keep-daily 7 --keep-weekly 4 --keep-monthly 6` per prefiks archiwum, potem `borg compact` [plik [`Kubernetes/apps/borgbackup/scripts/borg-backup.sh`](../../../../Kubernetes/apps/borgbackup/scripts/borg-backup.sh)] (skrypt identyczny we wszystkich 7 kopiach, sprawdzone sumą md5; siódma doszła z `pelican-backup`).

| Godz. (UTC [wniosek]: CronJoby nie ustawiają `timeZone`) | CronJob (namespace) | Prefiks archiwum | Źródło | Spójność | Dowód |
| --- | --- | --- | --- | --- | --- |
| 03:00 | `borgbackup` (utilities) | `utilities-` | `immich-upload` (`/Storage/Photos`, bez miniatur i transkodów), `personal-pvc` (`/SSDStorage`, bez `.hist` i `public/` poza `public/safe`), `pg_dump -Fc` Immich i Authentik | zrzuty logiczne Postgresa; pliki na żywo | [plik [`Kubernetes/apps/borgbackup/cronjob.yaml`](../../../../Kubernetes/apps/borgbackup/cronjob.yaml)] |
| 03:30 / 03:35 / 03:40 | `mimir-backup`, `grafana-backup`, `loki-backup` (observability) | `observability-mimir-`, `-grafana-`, `-loki-` | PVC `mimir-data`, `grafana-data`, `loki-data` | odczyt na żywo, crash-consistent | [plik [`Kubernetes/bootstrap/observability/backup-cronjob.yaml`](../../../../Kubernetes/bootstrap/observability/backup-cronjob.yaml)], [commit [`fb226ed`](https://github.com/ThePhaseless/Interstellar/commit/fb226ed), 2026-08-19] |
| 03:45 | `traefik-backup` (traefik) | `traefik-` | PVC `traefik` | na żywo | [plik [`Kubernetes/bootstrap/traefik/backup-cronjob.yaml`](../../../../Kubernetes/bootstrap/traefik/backup-cronjob.yaml)] |
| 03:50 | `crowdsec-backup` (crowdsec) | `crowdsec-` | `crowdsec-config-pvc`, `crowdsec-db-pvc` | na żywo | [plik [`Kubernetes/bootstrap/crowdsec/backup-cronjob.yaml`](../../../../Kubernetes/bootstrap/crowdsec/backup-cronjob.yaml)] |
| 04:00 | `media-backup` (media) | nazwa PVC bez `-config` | każdy PVC z etykietą `backup.interstellar/enabled=true`: bazarr, jellyfin, prowlarr, qbittorrent, radarr, seerr, sonarr; wykluczenia z adnotacji (cache, logi, MediaCover, Backups) | na żywo, job przypięty do węzła poda | [plik [`Kubernetes/apps/media-backup/scripts/media-backup-orchestrator.sh`](../../../../Kubernetes/apps/media-backup/scripts/media-backup-orchestrator.sh)], [plik `Kubernetes/apps/*/pvc.yaml`] |
| 04:30 | `home-backup` (home) | `home-` | PVC `adguard-data` (bez `querylog.json*`) | AdGuard skalowany do 0 na czas kopii, więc spójna | [plik [`Kubernetes/apps/home-backup/scripts/home-backup.sh`](../../../../Kubernetes/apps/home-backup/scripts/home-backup.sh)], [commit [`c664dd4`](https://github.com/ThePhaseless/Interstellar/commit/c664dd4), 2026-06-19] |
| 04:45 | `pelican-backup` (pelican), od 2026-12-01 | `pelican-` | PVC `pelican-data` (1 Gi, dane panelu Pelican z bazą SQLite) | na żywo, crash-consistent; job woli węzeł panelu, bo wolumen jest RWO | [plik [`Kubernetes/apps/pelican-backup/cronjob.yaml`](../../../../Kubernetes/apps/pelican-backup/cronjob.yaml)], [commit [`4c6442c`](https://github.com/ThePhaseless/Interstellar/commit/4c6442c), 2026-12-01], [PR #794] |

Wszystkie dziewięć CronJobów pasuje do wyrażenia `.*backup.*` w alercie „Backup Not Succeeding”, więc każdy jest monitorowany [plik [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml)].

Snapshoty po stronie Hetznera: co tydzień (niedziela, godz. 6, strefa wg API Hetznera), maks. 10, czyli okno ok. 10 tygodni. Uzasadnienie w commicie: snapshoty mają przetrwać zniszczenie repo przez przejętego klienta, bo pod backupu ma klucz SSH z prawem zapisu, a snapshotów tym kluczem usunąć się nie da. Cel 6 miesięcy wymagałby BX31 [commit [`b6b0e81`](https://github.com/ThePhaseless/Interstellar/commit/b6b0e81), 2026-08-20]. Storage Box ma `delete_protection` i `prevent_destroy` [plik [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf)].

### Czego nie ma w kopii

| Dane | Gdzie | Status | Dowód / komentarz |
| --- | --- | --- | --- |
| Biblioteka mediów (filmy, seriale) | `/Storage/Media` (8 Ti PV) | brak kopii | żaden job tego nie montuje; [wniosek] dane da się pobrać ponownie, decyzja do potwierdzenia |
| Pobierane torrenty | `/SSDStage/Downloads`, `/Storage/Downloads` | brak kopii | z założenia „re-downloadable” [plik [`docs/ssd-download-pool.md`](../../../ssd-download-pool.md)] |
| Pagewire | `pagewire-data` (namespace `printing`) | brak kopii | brak etykiety, a orkiestrator przegląda tylko namespace `media` [plik [`Kubernetes/apps/pagewire/pvc.yaml`](../../../../Kubernetes/apps/pagewire/pvc.yaml)]; aplikacja z 2026-11-25. Drugi PVC, `pagewire-blobs` (pliki producentów, np. wtyczka HP), usunięto 2026-12-06: te pliki trzyma teraz pod urządzenia [commit [`7567e40`](https://github.com/ThePhaseless/Interstellar/commit/7567e40), 2026-12-06]. Od 2026-11-27 skany leżą poza Longhornem, na NFS w `/Storage/Media/Scans` (PVC `pagewire-scans`, 100 Gi), czyli w bibliotece mediów, która też nie ma kopii [commit [`e7ae5da`](https://github.com/ThePhaseless/Interstellar/commit/e7ae5da), 2026-11-27] |
| Serwery gier (Pelican) | PVC w `pelican-servers` na Longhornie, tworzone przez panel w czasie działania (dysk z panelu + 10%) | brak kopii Borg | żaden job ich nie montuje. Lokalne kopie Pelicana trafiają do katalogu roboczego agenta, który jest `EmptyDir` (5 GiB), więc znikają, gdy pod agenta zmieni węzeł; repo nazywa to stanem oczekiwanym [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)], [plik [`Kubernetes/apps/pelican-k8s/values.yaml`](../../../../Kubernetes/apps/pelican-k8s/values.yaml)]. Kopią objęty jest tylko panel (`pelican-backup`) |
| clips-sftp | `clips-sftp-state` (utilities) | brak kopii | nie jest w `BORG_BACKUP_TARGETS` [plik [`Kubernetes/apps/clips-sftp/pvc.yaml`](../../../../Kubernetes/apps/clips-sftp/pvc.yaml)] |
| CrowdSec web UI | `crowdsec-web-ui-data` | brak kopii | [plik [`Kubernetes/bootstrap/crowdsec/web-ui/pvc.yaml`](../../../../Kubernetes/bootstrap/crowdsec/web-ui/pvc.yaml)] |
| Cache Immich ML | `immich-ml-local-cache` | brak kopii | cache, odtwarzalny |
| VM Home Assistant | Proxmox | brak w repo | repo nie zawiera vzdump ani Proxmox Backup Server; [nieznane], czy HA robi własne kopie |
| Konfiguracja hosta Proxmox | `carbon` | częściowo jako kod | Ansible odtwarza NFS, ZFS-tuning, zasilanie [plik [`Ansible/setup-proxmox.yaml`](../../../../Ansible/setup-proxmox.yaml)]; samej puli ani instalacji Proxmoxa repo nie tworzy |
| Snapshoty ZFS na hoście | - | brak w repo | żadnego `zfs snapshot`, sanoid ani zrepl w repo |
| PVC renderowane przez Helm (Authentik, ArgoCD i inne charty) | - | nie sprawdzono | wyliczenie objęło tylko PVC zapisane wprost w manifestach; Postgres Authentika jest kopiowany przez `pg_dump`, CrowdSec i Traefik mają własne joby |
| Backupy Longhorna | - | brak | brak `RecurringJob` i backup targetu [commit [`2924c95`](https://github.com/ThePhaseless/Interstellar/commit/2924c95), 2026-09-22], [commit [`59a11a8`](https://github.com/ThePhaseless/Interstellar/commit/59a11a8), 2026-06-03] |

Poza Borgiem, ale odtwarzalne z innego miejsca:
- stan Terraform w OCI Object Storage z włączonym wersjonowaniem [plik [`Terraform/oracle.tf`](../../../../Terraform/oracle.tf)], [plik [`Terraform/backend.tf`](../../../../Terraform/backend.tf)];
- sekrety w Bitwarden SM (chmura);
- manifesty i konfiguracja w Git (GitHub).

### Ocena względem 3-2-1

[wniosek] Reguła 3-2-1: trzy kopie, na dwóch rodzajach nośników, w tym jedna poza siedzibą.

| Kryterium | Stan | Komentarz |
| --- | --- | --- |
| Liczba kopii | 2 | produkcyjna (ZFS/Longhorn w domu) i repo Borg u Hetznera. Snapshoty Hetznera to wersje tego samego repo w tym samym centrum danych, więc nie liczą się jako trzecia kopia. Repliki Longhorna leżą na tych samych dyskach `rpool`, więc też się nie liczą |
| Rodzaje nośników | 2 | dom i Hetzner |
| Kopia poza domem | jest | Hetzner |
| Wynik | raczej „2-2-1” | przed przejęciem klienta chronią snapshoty, których klucz poda nie usunie (okno 10 tygodni) |
| Retencja | 7 dziennych, 4 tygodniowe, 6 miesięcznych w Borgu | plus 10 tygodniowych snapshotów Hetznera |

Spójność kopii. Bazy Postgres (Immich, Authentik) są zrzucane logicznie, a AdGuard zatrzymywany. Pozostałe wolumeny (Mimir, Loki, Grafana, Traefik, CrowdSec, aplikacje *arr i panel Pelican z bazami SQLite) są kopiowane na żywo, czyli crash-consistent [commit [`fb226ed`](https://github.com/ThePhaseless/Interstellar/commit/fb226ed), 2026-08-19]. [wniosek] Bazy SQLite aplikacji *arr mogą po odtworzeniu wymagać naprawy. Aplikacje mają własne katalogi `Backups`, ale adnotacje `excludes` wyłączają je z kopii. AdGuard ma jedną replikę [plik [`Kubernetes/apps/adguard/deployment.yaml`](../../../../Kubernetes/apps/adguard/deployment.yaml)], więc [wniosek] na czas `home-backup` (od 04:30) DNS w LAN przestaje odpowiadać, o ile klienci nie mają zapasowego resolvera.

Zależność cykliczna przy odtwarzaniu. Hasło repo i klucz SSH istnieją w Bitwarden i w stanie Terraform (generują je `random_password` i `tls_private_key`) [plik [`Terraform/hetzner.tf`](../../../../Terraform/hetzner.tf)]. Procedura odtwarzania pobiera je z Bitwarden po kluczu: od 2026-12-11 funkcją `bws_get`, która filtruje wynik `bws secret list` przez `jq`, bo `bws secret get` przyjmuje identyfikator sekretu, a nie klucz, i wcześniejsze polecenia `bws secret get borg-repo-url` itd. nie mogły zadziałać [plik [`SETUP.md`](../../../../SETUP.md), sekcja Restore from Backups], [plik [`SETUP.md`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/SETUP.md) w `e51499c`]. [wniosek] Bez dostępu do Bitwarden i do stanu Terraform w OCI archiwów nie da się odszyfrować. Czy autor ma kopię offline: pytanie.

Test odtwarzania. Do 2026-12-11 `SETUP.md` miał polecenia odtwarzania pojedynczej aplikacji i baz [plik [`SETUP.md`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/SETUP.md) w `e51499c`], ale żadne z nich nie mogło zadziałać: `kubectl cp … sonarr-0:/config` celował w nazwę poda, której Deployment nigdy nie nadaje, a `pg_restore … /tmp/immich.dump` czytał zrzut, którego nikt wcześniej nie skopiował do poda. PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) je usunął. W sekcji „Restore from Backups” zostały wymagania wstępne, listowanie archiwów i tabela rodzin archiwów, uzupełniona o `pelican-*` [plik [`SETUP.md`](../../../../SETUP.md)]. Przetestowana procedura odtwarzania to osobne, jeszcze niezrobione zadanie. Gotcha wspomina testowe archiwa `verifytest-*` [commit [`171f04b`](https://github.com/ThePhaseless/Interstellar/commit/171f04b), 2026-08-09]. Repo nie zawiera zapisu pełnego testu odtwarzania z datą i zmierzonym czasem (RTO). [wniosek] Taki test to materiał na rozdział „Odtwarzanie po awarii”.

## 8. Sekrety: Bitwarden Secrets Manager + External Secrets Operator

### Rola

Wszystkie sekrety klastra i CI pochodzą z Bitwarden SM. Dwa projekty:
- `interstellar`: sekrety zakładane ręcznie przed pierwszym `terraform apply`. Od PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) jest ich 17: `bitwarden-access-token-kubernetes`, `cloudflare-api-token`, `discord-webhook-url`, `gh-app-id`, `gh-app-private-key`, `google-oauth-client-id`, `google-oauth-client-secret`, `hcloud-token`, `oci-config`, `oci-private-key`, `owner-email`, `proxmox-api-token`, `proxmox-token-id`, `proxmox-user`, `tailscale-oauth-client-id`, `tailscale-oauth-secret`, `tailscale-tailnet`. Terraform ich nie zapisuje, tylko czyta (`local.manual_secret_keys` i jeden blok `data "bitwarden-secrets_secret" "manual"` z `for_each`). `precondition` zatrzymuje plan, gdy klucza nie ma, a `postcondition`, gdy wartość jest pusta; oba komunikaty podają nazwę klucza. Jedyny wpis, który Terraform zapisuje w tym projekcie, to `tf-state-bucket` (`tf-state`, z `ignore_changes = [value]`). Projekt musi się nazywać dokładnie `interstellar`;
- `interstellar-generated`: sekrety tworzone przez Terraform (`random_password`, `random_bytes`, `tls_private_key` → `bitwarden-secrets_secret`).

[plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf)], [plik [`Terraform/secrets.tf`](../../../../Terraform/secrets.tf)], [plik [`SETUP.md`](../../../../SETUP.md), sekcje Bitwarden projects and machine accounts i Bitwarden Secrets (Manual)]

Do 2026-12-11 sekrety ręczne były zasobami `bitwarden-secrets_secret` z wartością startową (`""` albo np. `placeholder@example.com`, `fill-me-manually`) i `ignore_changes = [value]`. Te z pustą wartością startową miały `postcondition`. Na pustym koncie Bitwarden start od zera przez to nie przechodził: próbny `terraform plan` z 2026-12-10 skończył się 10 błędami `Resource postcondition failed` (plus błędy providerów hcloud i Proxmox), więc `apply` nie utworzyłby żadnego wpisu [commit [`7a03e56`](https://github.com/ThePhaseless/Interstellar/commit/7a03e56), 2026-12-10], [KB [odtwarzanie-i-koszty](../odtwarzanie-i-koszty.md) §B.4]. Do tego `cloudflare.tf` i `tailscale.tf` podstawiały pod pusty token wartości zastępcze (`"0000…"`, `"unset"`), wyszukanie projektu miało rezerwę `projects[0]`, a `certSANs` serwera API w `talos.tf` brały adres VIP odczytany z powrotem z Bitwarden (`local.cluster_vip`) zamiast wprost z `var.cluster_vip` [pliki `Terraform/bitwarden.tf`, `secrets.tf`, `cloudflare.tf`, `tailscale.tf`, `talos.tf` w [`e51499c`](https://github.com/ThePhaseless/Interstellar/tree/e51499c/Terraform)]. PR porządków usunął te obejścia, więc luka jest zamknięta od 2026-12-11. Wpis `cluster-vip` w `interstellar-generated` Terraform nadal zapisuje, tylko już go nie czyta [plik [`Terraform/bitwarden.tf`](../../../../Terraform/bitwarden.tf)], [plik [`Terraform/talos.tf`](../../../../Terraform/talos.tf)].

Klucze API Sonarra, Radarra i Prowlarra od 2026-12-11 generuje Terraform: `random_bytes` (16 bajtów; `.hex` daje 32 małe znaki szesnastkowe i jest oznaczone jako wrażliwe) → `bitwarden-secrets_secret` w `interstellar-generated` → ExternalSecret `arr-api-keys` → zmienne `SONARR__AUTH__APIKEY`, `RADARR__AUTH__APIKEY`, `PROWLARR__AUTH__APIKEY`, które mają pierwszeństwo przed `config.xml` [plik [`Terraform/secrets.tf`](../../../../Terraform/secrets.tf)], [plik [`Kubernetes/apps/common/externalsecrets.yaml`](../../../../Kubernetes/apps/common/externalsecrets.yaml)], [plik [`Kubernetes/apps/sonarr/deployment.yaml`](../../../../Kubernetes/apps/sonarr/deployment.yaml)], [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)]. Klucz nie ma `ignore_changes`, więc jego właścicielem jest Terraform; rotacja to `terraform apply -replace=random_bytes.<app>_api_key`, wymuszone odświeżenie ExternalSecretu, restart aplikacji przez Reloader i `apply` w `Terraform/apps`. Bazarr i Seerr trzymają własne kopie klucza, zmieniane w ich interfejsie [plik [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md)]. Wcześniej w Bitwarden leżał placeholder `placeholder-will-be-set-by-app`, a sidecar `api-extractor` (obraz `bitnami/kubectl`, konto `arr-configurator`) czytał klucz z `config.xml` i łatał nim tylko Secret Kubernetesa `arr-api-keys`, którym zarządza ExternalSecret. Do Bitwarden nic nie zapisywał, choć `Kubernetes/AGENTS.md` twierdził, że aktualizuje sekret w Bitwarden [plik [`Kubernetes/apps/common/scripts/extract-api-key.sh`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/Kubernetes/apps/common/scripts/extract-api-key.sh) w `e51499c`], [plik [`Kubernetes/apps/common/rbac.yaml`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/Kubernetes/apps/common/rbac.yaml) w `e51499c`], [plik [`Kubernetes/AGENTS.md`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/Kubernetes/AGENTS.md) w `e51499c`]. PR porządków usunął sidecar, RBAC, ConfigMap `arr-scripts` i nieużywany skrypt `configure-seerr.sh`.

W klastrze ESO (chart 2.15.0, 2 repliki) z `bitwarden-sdk-server` czyta je przez dwa `ClusterSecretStore`: `bitwarden-store` i `bitwarden-store-generated` [plik [`Kubernetes/bootstrap/external-secrets/kustomization.yaml`](../../../../Kubernetes/bootstrap/external-secrets/kustomization.yaml)]. CI (GitHub Actions) pobiera sekrety przez `bitwarden/sm-action` [commit [`c75ff53`](https://github.com/ThePhaseless/Interstellar/commit/c75ff53), 2026-04-29]; lokalnie [`scripts/setup-env.sh`](../../../../scripts/setup-env.sh) [plik [`CLAUDE.md`](../../../../CLAUDE.md)]. Od 2026-12-11 `SETUP.md` opisuje dwa konta maszynowe Bitwarden: konto Terraformu i CI z odczytem i zapisem w obu projektach (token `BWS_ACCESS_TOKEN` w `.env` i sekret GitHub `BW_ACCESS_TOKEN`) oraz osobne konto ESO tylko z odczytem obu projektów, którego token jest wartością `bitwarden-access-token-kubernetes`. Wcześniej `SETUP.md` dopuszczał, żeby ten token był równy `BWS_ACCESS_TOKEN`; teraz zabrania jego ponownego użycia. Nic w klastrze nie zapisuje do Bitwarden [plik [`SETUP.md`](../../../../SETUP.md)], [plik [`SETUP.md`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/SETUP.md) w `e51499c`]. [wniosek] Zgadza się to z manifestami: w repo nie ma obiektów `PushSecret` ani `ClusterPushSecret`, którymi ESO zapisuje do zewnętrznego magazynu (`grep -rn PushSecret Kubernetes/` trafia tylko w pliki charta ESO).

### Od kiedy

ESO + sdk-server [commit [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719), 2026-02-01] (na `main` od 2026-02-26); token dostępu ESO tworzy Terraform przez provider Kubernetes, co rozwiązuje problem „jajka i kury” (ESO potrzebuje sekretu, żeby czytać sekrety) [commit [`c7e08a1`](https://github.com/ThePhaseless/Interstellar/commit/c7e08a1), 2026-02-18]; `secrets.tf` z generowaniem haseł [commit [`d3f5333`](https://github.com/ThePhaseless/Interstellar/commit/d3f5333), 2026-02-19]; podział na dwa store'y [commit [`0f79e5f`](https://github.com/ThePhaseless/Interstellar/commit/0f79e5f), 2026-02-25]; przeniesienie wszystkich ręcznych sekretów i sekretów GitHub App do Bitwarden [commit [`8019d5b`](https://github.com/ThePhaseless/Interstellar/commit/8019d5b), 2026-02-26], [commit [`228af66`](https://github.com/ThePhaseless/Interstellar/commit/228af66), 2026-02-26]; organizacja Bitwarden założona od nowa [commit [`24834b9`](https://github.com/ThePhaseless/Interstellar/commit/24834b9), 2026-07-19].

### Co zastąpił

- E1: pliki `.env` obok compose. Wzorce `.env.example` miały puste wartości [commit [`6038726`](https://github.com/ThePhaseless/Interstellar/commit/6038726), 2024-01-15]. Przy restrukturyzacji DMZ na kilka godzin trafiły jednak do repo wypełnione pliki `envs/.env.*`; usunięto je tego samego dnia i dopisano do `.gitignore` [commit [`d68685f`](https://github.com/ThePhaseless/Interstellar/commit/d68685f), 2024-02-26].
- E2: `.env` przemianowany na `.env.example` [commit [`c67b548`](https://github.com/ThePhaseless/Interstellar/commit/c67b548), 2024-07-14], później `.env.authentik.example` i `.env.decluttarr.example` [commit [`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd), 2025-02-12].
- E3: `.secrets.exmaple` (sic) dla narzędzia `act` i Terraform (`TF_VAR_*`, `PM_PASS`, `TS_OAUTH_SECRET`) [commit [`dc9916f`](https://github.com/ThePhaseless/Interstellar/commit/dc9916f), 2025-08-02], katalog `Keys/` [commit [`1bb126d`](https://github.com/ThePhaseless/Interstellar/commit/1bb126d), 2025-07-26], sekrety GitHub Actions, a w k3s ręcznie stosowane manifesty `kind: Secret` z placeholderami [plik `Kubernetes/infrastructure/traefik/secret.yaml` @ `ba45059`]. Część sekretów repozytorium z tamtego okresu (`TF_VAR_*`, `PM_PASS`, `TS_OAUTH_*`, `TF_NAMESPACE`) czytał na końcu już tylko workflow `terraform-destroy.yaml`, który PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) usunął [plik [`.github/workflows/terraform-destroy.yaml`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/.github/workflows/terraform-destroy.yaml) w `e51499c`]. Z obecnych workflow korzystają tylko `BW_ACCESS_TOKEN` i `PROXMOX_VE_API_TOKEN` [plik [`SETUP.md`](../../../../SETUP.md)], [wniosek: `grep secrets. .github/workflows`].
- Sprzątanie śladów: usunięcie z repo danych uwierzytelniających zapisanych w `docs/superpowers` i hasła AdGuard zapisanego literałem [commit [`c3bd45f`](https://github.com/ThePhaseless/Interstellar/commit/c3bd45f), 2026-08-13].

### Dlaczego

Motyw wyboru Bitwarden SM zamiast SOPS/Sealed Secrets/Vault nie jest zapisany; pytanie do autora. Historia repo daje dwa przypadki wycieku sekretów do Git: pliki env z 2024-02-26 oraz dane uwierzytelniające i hasło AdGuard usunięte 2026-08-13 (zob. wyżej). [wniosek] Rachunek z repo: jedno źródło dla Terraformu, CI i klastra, generowanie haseł jako kod, brak zaszyfrowanych blobów w publicznym repo i brak własnego serwera sekretów do utrzymania. Dlaczego organizację założono od nowa (2026-07-19): [nieznane].

### Ograniczenia napotkane w repo

- `bitwarden-sdk-server` serwuje tylko HTTPS, a oba `ClusterSecretStore` ufają `ca.crt` z Secretu `external-secrets/bitwarden-tls-certs`. ESO potrzebuje tego certyfikatu, zanim cokolwiek pobierze z Bitwarden, więc nie może go dostać przez ESO. Wystawia go Terraform (`hashicorp/tls` w [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)): CA na 10 lat i certyfikat serwera na 3 lata, zapisane w Secrecie, zanim powstanie Argo CD. `apply` w ostatnim roku ważności odnawia certyfikat z tymi samymi kluczami, a Reloader restartuje serwer. Oba klucze prywatne leżą w stanie Terraformu w OCI, obok innych sekretów, które już tam są [plik [`Terraform/kubernetes.tf`](../../../../Terraform/kubernetes.tf)], [plik [`Kubernetes/bootstrap/external-secrets/kustomization.yaml`](../../../../Kubernetes/bootstrap/external-secrets/kustomization.yaml)], [plik [`Terraform/AGENTS.md`](../../../../Terraform/AGENTS.md)]. Do `68a0bf51` certyfikaty robił skrypt powłoki uruchamiany ręcznie w kroku D `SETUP.md` (CA i certyfikat na 10 lat) [plik [`SETUP.md`](https://github.com/ThePhaseless/Interstellar/blob/68a0bf51/SETUP.md) w `68a0bf51`]. Certyfikat, który 2026-12-14 działał w klastrze (ważny rok, do 2027-06-22, CA `bitwarden-sdk-ca`), nie pochodzi z żadnej wersji tego skryptu w repo i nic go nie odnawiało; Terraform zastępuje go przy migracji [pomiar 2026-12-14, `kubectl get secret`, nie w repo].
- Burze odświeżeń Bitwarden SDK o pełnej godzinie potrafią zabić przez OOM pod CNI na węźle GPU. Do przejścia na Cilium (2026-12-01) tak padał Flannel; obejście: rozrzucić `refreshInterval` [plik [`CLAUDE.md`](../../../../CLAUDE.md)]. Źródła się tu różnią: raport z dochodzenia podaje jako przyczynę restartów węzła GPU stare dane członka etcd, a restarty Flannela nazywa skutkiem ubocznym rebootów [plik [`.opencode/tmp/GPU-Crash-Investigation.md`](https://github.com/ThePhaseless/Interstellar/blob/d033e3c/.opencode/tmp/GPU-Crash-Investigation.md) w `d033e3c`]; zob. `historia/04-przebudowa-gitops.md`.
- Reapply CRD przez Helm przekraczał limit adnotacji, więc od 2026-02-26 do `68a0bf51` było `installCRDs: false` [commit [`3c5ef40`](https://github.com/ThePhaseless/Interstellar/commit/3c5ef40), 2026-02-26]. Dziś CRD instaluje chart (`installCRDs: true`) z `argocd.argoproj.io/sync-options: ServerSideApply=true,Prune=false,Delete=false`: `clustersecretstores` i `secretstores` przekraczają limit adnotacji client-side apply, a usunięcie któregokolwiek CRD ESO kasuje jego obiekty i wszystkie Secrety utworzone przez ESO. Podbicie chartu aktualizuje CRD w miejscu i może zaostrzyć walidację [plik [`Kubernetes/bootstrap/external-secrets/kustomization.yaml`](../../../../Kubernetes/bootstrap/external-secrets/kustomization.yaml)], [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)].
- ExternalSecret wskazujący klucz, którego nie ma jeszcze w Bitwarden, kończy się `SecretSyncedError`; dla byparr-proxy trzeba go było usunąć [commit [`dea8f50`](https://github.com/ThePhaseless/Interstellar/commit/dea8f50), 2026-04-14].
- Zależność od chmury Bitwarden przy starcie od zera (zob. zależność cykliczna w sekcji 7).

### Alternatywy

| Opcja | Licencja, status | Ograniczenia | Źródło |
| --- | --- | --- | --- |
| Bitwarden SM + ESO (wybrane) | ESO: Apache-2.0, v2.15.0; Bitwarden SDK: własna licencja (nie OSI); plan Free: 2 użytkowników, 3 projekty, 3 konta maszynowe, sekrety bez limitu | dostawca Bitwarden w ESO wymaga `bitwarden-sdk-server` działającego po HTTPS; zależność od chmury | [źródło: https://bitwarden.com/products/secrets-manager/, dostęp 2026-11-27], [źródło: https://github.com/bitwarden/sdk-sm/blob/main/LICENSE, dostęp 2026-11-27], [źródło: https://external-secrets.io/latest/provider/bitwarden-secrets-manager/, dostęp 2026-11-27] |
| SOPS | MPL-2.0, v3.13.3, CNCF Sandbox od 2023-05-17 | [wniosek] zaszyfrowane pliki w Git; klucz deszyfrujący trzeba przechowywać i odtwarzać osobno | [źródło: https://api.github.com/repos/getsops/sops/releases/latest, dostęp 2026-11-27], [źródło: https://www.cncf.io/projects/sops/, dostęp 2026-11-27] |
| Sealed Secrets | Apache-2.0, v0.41.2 | klucz prywatny tylko w klastrze, więc kopię trzeba robić samemu; odnowienie klucza nie szyfruje istniejących sekretów | [źródło: https://github.com/bitnami-labs/sealed-secrets, dostęp 2026-11-27] |
| HashiCorp Vault | BSL 1.1 od wersji 1.15.0 (zmiana ogłoszona 2023-08-10) | [wniosek] własny serwer do utrzymania | [źródło: https://www.hashicorp.com/en/blog/hashicorp-adopts-business-source-license, dostęp 2026-11-27], [źródło: https://github.com/hashicorp/vault/blob/main/LICENSE, dostęp 2026-11-27] |
| OpenBao | MPL-2.0, v2.7.3, fork Vaulta pod OpenSSF (Linux Foundation) | [wniosek] jak Vault: własny serwer | [źródło: https://openbao.org/, dostęp 2026-11-27] |
| 1Password Operator + Connect | operator MIT; Business 8,99 USD/użytkownika/mies. | wymaga samodzielnie hostowanego serwera Connect | [źródło: https://github.com/1Password/onepassword-operator, dostęp 2026-11-27], [źródło: https://1password.com/pricing/business, dostęp 2026-11-27] |

[wniosek] Repo używa dwóch projektów Bitwarden (`interstellar`, `interstellar-generated`), więc mieści się w limicie 3 projektów planu Free. Ile kont maszynowych jest w użyciu (CI, ESO, lokalny `bws`): [nieznane].

### Kiedy wybrać coś innego

[wniosek] SOPS (age) albo Sealed Secrets, gdy nie chce się zależności od zewnętrznej usługi i wystarcza szyfrowanie w Git. Vault/OpenBao przy dynamicznych poświadczeniach i wielu zespołach. 1Password, gdy menedżer haseł tej firmy już jest w użyciu.

## 9. Obserwowalność

### Rola i skład

Serwera Prometheus w repo nie ma: metryki zbiera Alloy, a przechowuje Mimir. Skład namespace `observability`:

| Element | Rola | Dowód |
| --- | --- | --- |
| Grafana | dashboardy (cluster, Traefik, media, logi, geo, IP, CrowdSec, Longhorn, od 2026-12-01 także „Security & Incidents”), alerty z kontaktami Discord i e-mail, logowanie przez Authentik OIDC | [plik [`Kubernetes/bootstrap/observability/kustomization.yaml`](../../../../Kubernetes/bootstrap/observability/kustomization.yaml)], [commit [`f5c2493`](https://github.com/ThePhaseless/Interstellar/commit/f5c2493), 2026-02-20], [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01] |
| Mimir | magazyn metryk, `filesystem`, `replication_factor: 1`, retencja 90 dni od 2026-12-01. Najpierw było 31 dni, a od 2026-03-06 14 dni, bo Mimir zajmował najwięcej miejsca na dysku | [plik [`Kubernetes/bootstrap/observability/config/mimir.yaml`](../../../../Kubernetes/bootstrap/observability/config/mimir.yaml)], [commit [`142f214`](https://github.com/ThePhaseless/Interstellar/commit/142f214), 2026-03-06], [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01] |
| Alloy | scrape kubelet/cAdvisor/podów/Longhorna i `remote_write` do Mimira; allowlista metryk tylko pod dashboardy i alerty. Od 2026-12-01 także metryki Hubble z Service `hubble-metrics` (osobny job, bo Cilium stawia adnotację scrape na Service, nie na podzie) i wskaźniki CrowdSec `cs_*`; od 2026-12-02 polityki sieciowe wpuszczają go do sidecarów exportarr w `media` | [plik [`Kubernetes/bootstrap/observability/config/alloy.alloy`](../../../../Kubernetes/bootstrap/observability/config/alloy.alloy)], [commit [`8ec8693`](https://github.com/ThePhaseless/Interstellar/commit/8ec8693), 2026-02-28], [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01], [commit [`31dffaa`](https://github.com/ThePhaseless/Interstellar/commit/31dffaa), 2026-12-02], [PR #808] |
| Loki | logi, `filesystem`, retencja 720 h (30 dni); krócej trzymane są logi `debug` (48 h) i linie przepływów Hubble (`job="hubble-flows"`, 168 h). Do 2026-12-01 retencja wynosiła 168 h, a logi `info` i `debug` znikały po 48 h. Logi dostępu Traefika i dziennik audytu Authentika są na poziomie `info`, więc dopiero teraz zostają na 30 dni | [plik [`Kubernetes/bootstrap/observability/config/loki.yaml`](../../../../Kubernetes/bootstrap/observability/config/loki.yaml)], [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01], [PR #793] |
| Promtail | zbieranie logów podów, wzbogacanie GeoIP dla logów Traefika. Od 2026-12-01 wysyła też eksport przepływów Hubble z każdego węzła (`/var/run/cilium/hubble/events.log`: odrzucone pakiety i ruch ze świata do Pelicana), z GeoIP i limitem 10 linii/s na węzeł i werdykt | [commit [`4491ce8`](https://github.com/ThePhaseless/Interstellar/commit/4491ce8), 2026-02-19], [commit [`517cafd`](https://github.com/ThePhaseless/Interstellar/commit/517cafd), 2026-11-07], [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01] |
| node-exporter, kube-state-metrics | metryki węzłów i obiektów | [commit [`d7f1515`](https://github.com/ThePhaseless/Interstellar/commit/d7f1515), 2026-07-16], [commit [`4491ce8`](https://github.com/ThePhaseless/Interstellar/commit/4491ce8), 2026-02-19] |
| talos-kmsg-shipper | DaemonSet `cat /dev/kmsg` → Loki (Talos nie ma SSH, więc log jądra trzeba wysłać z klastra) | [commit [`70fb7b4`](https://github.com/ThePhaseless/Interstellar/commit/70fb7b4), 2026-06-21] |
| smartd + ZED na hoście | alerty dyskowe prosto na Discord | [commit [`dc32b4e`](https://github.com/ThePhaseless/Interstellar/commit/dc32b4e), 2026-10-26] |

Alerty (Grafana-managed): CPU, pamięć, restarty i crashloopy, Pod Not Ready, PVC prawie pełny, Node Not Ready i flapping, wygasające certyfikaty, Backup Not Succeeding, 6 reguł Longhorna, 5xx i p95 Traefika, błędy I/O w podach, korupcja etcd [plik [`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`](../../../../Kubernetes/bootstrap/observability/config/grafana-alerting.yaml)]. Od 2026-12-01 dochodzą dwa alerty dla serwerów gier: „Game Server Reaching Private Network” (Loki liczy odrzucone przez Hubble próby połączeń z `pelican-servers` do adresów prywatnych, LAN i Tailscale) oraz „Game Server Connection Flood” (Mimir, ponad 200 przepływów/s z zewnątrz do `pelican-servers` i `pelican`) [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01], [PR #793].

### Od kiedy i co zastąpiło

Cały stos przyszedł w [commit [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719), 2026-02-01]. Przed E4 w plikach YAML repo nie ma Prometheusa, Grafany, Uptime Kuma, Netdata ani Scrutiny; w compose był Portainer od [commit [`34a5add`](https://github.com/ThePhaseless/Interstellar/commit/34a5add), 2024-02-08] do [commit [`c8dccdd`](https://github.com/ThePhaseless/Interstellar/commit/c8dccdd), 2025-02-12]. [wniosek] Wcześniej monitoringu jako kodu nie było; jak autor wtedy obserwował serwer: pytanie.

### Dlaczego Mimir zamiast Prometheusa

Nie zapisano; pytanie. [wniosek] Alloy jako agent z `remote_write` i Mimir jako magazyn to układ, w którym metryki i logi idą przez narzędzia jednego dostawcy (Grafana Labs).

### Ograniczenia napotkane w repo

- Szablony powiadomień Grafany używają forka alertmanagera bez części funkcji (`humanizeDuration` itd.); brakująca funkcja wywraca Grafanę przy starcie [commit [`b3eb223`](https://github.com/ThePhaseless/Interstellar/commit/b3eb223), 2026-07-23].
- Plik provisioningu alertów musi być poprawnym YAML-em, a `summary` z `printf` trzeba cytować [commit [`f09c21e`](https://github.com/ThePhaseless/Interstellar/commit/f09c21e), 2026-07-16].
- Loki 3.7 odrzuca wszystkie zapisy, gdy WAL przekroczy 90% wolumenu [commit [`62cdbd0`](https://github.com/ThePhaseless/Interstellar/commit/62cdbd0), 2026-08-08]; PVC powiększony 1 → 10 Gi [commit [`2874089`](https://github.com/ThePhaseless/Interstellar/commit/2874089), 2026-08-08]. Do 2026-12-01 97% wolumenu logów robił `kube-network-policies` na `--v=2`, a Promtail odrzucał te linie osobnym etapem `match` [plik [`Kubernetes/AGENTS.md`](https://github.com/ThePhaseless/Interstellar/blob/ba035dc/Kubernetes/AGENTS.md) w `ba035dc^`]. Po przejściu na Cilium ten kontener zniknął, a etap usunięto [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01].
- [wniosek] Retencja Lokiego wzrosła z 168 do 720 h, a Mimira z 14 do 90 dni, przy tych samych PVC po 10 Gi (`loki-data`, `mimir-data`) [plik [`Kubernetes/bootstrap/observability/loki-pvc.yaml`](../../../../Kubernetes/bootstrap/observability/loki-pvc.yaml)], [plik [`Kubernetes/bootstrap/observability/mimir-pvc.yaml`](../../../../Kubernetes/bootstrap/observability/mimir-pvc.yaml)]. Część miejsca zwolniło zniknięcie logów `kube-network-policies`, ale czy 10 Gi wystarczy na 30 dni logów, pokaże dopiero alert „PVC Almost Full” (próg 85%). Przy Lokim to ważne, bo powyżej 90% wolumenu WAL odrzuca wszystkie zapisy.
- Init container Promtaila pobierał bazę GeoIP `dbip-city-lite` z bieżącego miesiąca, którą db-ip publikuje dopiero kilka godzin po początku miesiąca. Do tego czasu każdy pod Promtaila stał w `Init:CrashLoopBackOff` i żadne logi nie trafiały do Lokiego. Teraz w takiej sytuacji bierze bazę z poprzedniego miesiąca [commit [`15a8ebe`](https://github.com/ThePhaseless/Interstellar/commit/15a8ebe), 2026-12-01], [PR #792].
- Polityka sieciowa Longhorna przez kilka tygodni odcinała Alloyowi metryki, więc alerty Longhorna stały w NoData i niczego nie zgłaszały (zob. sekcja 4, wiersz z 2026-12-01) [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01].
- `cs_alerts` i `cs_active_decisions` z CrowdSec to wskaźniki (gauge), a nie liczniki: spadają, gdy LAPI czyści stare alerty albo wygasają bany. `rate()` czy `increase()` czyta każdy spadek jako reset licznika i pokazuje skoki, których nie było; licznikiem do `rate()` jest `cs_appsec_block_total` [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)].
- Dziennik audytu Authentika istnieje w Lokim wyłącznie jako linie logu `info` z `"event": "Created Event"`, więc każda reguła skracająca retencję `info` kasuje też ten dziennik. Tak było do 2026-12-01, kiedy reguła na `{log_level="info"}` przycinała go razem z logami dostępu Traefika do 48 h [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)], [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01].
- Alloy nie obserwuje swojego pliku konfiguracyjnego, więc zmiana działa dopiero po restarcie DaemonSetu [commit [`d10f74a`](https://github.com/ThePhaseless/Interstellar/commit/d10f74a), 2026-09-22].
- Metryka potrzebna alertowi backupu była odcinana przez allowlistę Alloya [commit [`c37bf8b`](https://github.com/ThePhaseless/Interstellar/commit/c37bf8b), 2026-09-22].
- Odczyty sysfs GPU przez eksportery wybudzają kartę i kosztują 7-8 W, więc eksporterów GPU się nie dodaje [plik [`CLAUDE.md`](../../../../CLAUDE.md)].
- Mimir zabijał się sam i alarmował przy NoData [commit [`6046838`](https://github.com/ThePhaseless/Interstellar/commit/6046838), 2026-09-21].
- Monitoring działa w klastrze, który monitoruje. [wniosek] Przy awarii całego klastra (albo CoreDNS) alerty z Grafany nie wyjdą; niezależne są tylko smartd/ZED na hoście. AdGuard nie leży na tej ścieżce, bo pody rozwiązują nazwy przez CoreDNS i resolvery węzłów (1.1.1.1, 8.8.8.8) [plik [`CLAUDE.md`](../../../../CLAUDE.md)].

### Alternatywy

| Opcja | Licencja, status | Ograniczenia | Źródło |
| --- | --- | --- | --- |
| Grafana | AGPL-3.0 (od 2021-04-20, wcześniej Apache-2.0), v13.3.2 | | [źródło: https://grafana.com/licensing/, dostęp 2026-11-27] |
| Loki | AGPL-3.0, v3.7.10 | indeksuje tylko etykiety, szybkie zapytania wymagają małej liczby etykiet o niskiej kardynalności | [źródło: https://grafana.com/docs/loki/latest/get-started/overview/, dostęp 2026-11-27] |
| Mimir (wybrany zamiast Prometheusa) | AGPL-3.0, v3.2.6 z 2026-11-18 | tryb monolityczny „isn't recommended for large-scale deployments”; backend `filesystem` jest domyślny, ale nie ma go na liście backendów obiektowych | [źródło: https://grafana.com/docs/mimir/latest/configure/configuration-parameters/, dostęp 2026-11-27], [źródło: https://grafana.com/docs/mimir/latest/references/architecture/deployment-modes/, dostęp 2026-11-27], [źródło: https://grafana.com/docs/mimir/latest/configure/configure-object-storage-backend/, dostęp 2026-11-27] |
| Alloy | Apache-2.0, v1.22.0 | | [źródło: https://api.github.com/repos/grafana/alloy/releases/latest, dostęp 2026-11-27] |
| Promtail | „end of life (EOL) as of March 2, 2026”; trzeba migrować do Alloy | w repo nadal używany, więc to dług techniczny | [źródło: https://grafana.com/docs/loki/latest/send-data/promtail/, dostęp 2026-11-27] |
| Prometheus | Apache-2.0, v3.16.0 | lokalna pamięć „is not clustered or replicated” | [źródło: https://prometheus.io/docs/prometheus/latest/storage/, dostęp 2026-11-27] |
| VictoriaMetrics | Apache-2.0, v1.157.0 | downsampling, wiele retencji i vmbackupmanager tylko w Enterprise (kontrakt) | [źródło: https://docs.victoriametrics.com/victoriametrics/enterprise/, dostęp 2026-11-27] |
| Netdata | agent GPL-3.0-or-later; UI zamknięte („Closed-source but free to use”, NCUL1) | | [źródło: https://github.com/netdata/netdata, dostęp 2026-11-27] |
| Uptime Kuma | MIT, 2.5.12 | katalog danych na NFS „NOT supported” | [źródło: https://github.com/louislam/uptime-kuma, dostęp 2026-11-27] |

[wniosek] Promtail po EOL to konkretne zadanie na przyszłość: Alloy już działa w klastrze, więc migracja zbierania logów sprowadza się do zmiany konfiguracji. Od 2026-12-01 przenieść trzeba też potok przepływów Hubble z GeoIP i limitem linii, który dodano do Promtaila już po jego EOL [commit [`ba035dc`](https://github.com/ThePhaseless/Interstellar/commit/ba035dc), 2026-12-01].

### Kiedy wybrać coś innego

[wniosek] Uptime Kuma (albo zewnętrzny pinger) jako uzupełnienie, gdy trzeba wiedzieć o awarii całego klastra. VictoriaMetrics, gdy potrzebny jest jeden prosty serwer metryk na Apache-2.0 bez rozdziału na agenta i magazyn. Netdata, gdy potrzeba gotowych dashboardów hosta bez konfiguracji.

## 10. Stakater Reloader

### Rola

Restartuje Deploymenty, StatefulSety i DaemonSety po zmianie danych w ConfigMap lub Secret, który montują. Dzięki temu rotacja sekretu w Bitwarden (ESO → `Secret`) albo edycja configMapGeneratora dociera do poda [plik [`Kubernetes/bootstrap/reloader/kustomization.yaml`](../../../../Kubernetes/bootstrap/reloader/kustomization.yaml)].

### Od kiedy

[commit [`6757719`](https://github.com/ThePhaseless/Interstellar/commit/6757719), 2026-02-01], najpierw na adnotacjach per aplikacja. Pierwszy raz Reloader pojawia się jednak wcześniej, w `Kubernetes/infrastructure` na gałęzi migracyjnej [commit [`d0ae5b1`](https://github.com/ThePhaseless/Interstellar/commit/d0ae5b1), 2026-01-27]; zob. `historia/03-iac-i-pierwszy-kubernetes.md`. Od [commit [`700a268`](https://github.com/ThePhaseless/Interstellar/commit/700a268), 2026-11-12] `autoReloadAll: true` z wyjątkami: Joby i CronJoby (przerwałyby backup), namespace `kube-system` i `tailscale` (pętla restartów), qBittorrent i Jellyfin z opt-outem (przerwanie pobierania albo odtwarzania). Powód zapisany w commicie: zmiany konfiguracji aplikacji bez adnotacji nie docierały do działającego poda. Od 2026-12-01 Reloader pomija też namespace `pelican-servers`, bo StatefulSety serwerów gier i montowane przez nie ConfigMapy i Secrety należą do operatora pelican-k8s [commit [`4c6442c`](https://github.com/ThePhaseless/Interstellar/commit/4c6442c), 2026-12-01], [plik [`Kubernetes/bootstrap/reloader/kustomization.yaml`](../../../../Kubernetes/bootstrap/reloader/kustomization.yaml)].

### Ograniczenia

Nawet zmiana samego komentarza w pliku configMapGeneratora zmienia dane ConfigMapy i restartuje wszystkie korzystające z niej aplikacje, poza wyłączonymi [plik [`Kubernetes/AGENTS.md`](../../../../Kubernetes/AGENTS.md)]. Do 2026-12-11 przykładem były skrypty `apps/common/scripts/*.sh` w ConfigMapie `arr-scripts`: ich edycja restartowała sonarr, radarr i prowlarr [plik [`Kubernetes/AGENTS.md`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/Kubernetes/AGENTS.md) w `e51499c`]. PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) usunął tę ConfigMapę razem z sidecarem `api-extractor` (sekcja 8).

### Alternatywy

Reloader ma licencję Apache-2.0 (v1.4.25 z 2026-11-20, równolegle bety v2; repo używa charta 2.2.21, do 2026-12-06 2.2.20 [commit [`ee4c2af`](https://github.com/ThePhaseless/Interstellar/commit/ee4c2af), 2026-12-06]) i obsługuje Deployment, StatefulSet, DaemonSet, DeploymentConfig i Argo Rollout [źródło: https://github.com/stakater/Reloader, dostęp 2026-11-27], [źródło: https://api.github.com/repos/stakater/Reloader/releases, dostęp 2026-11-27]. [wniosek] Zamienniki: hash treści w nazwie ConfigMapy (`configMapGenerator` bez `disableNameSuffixHash` robi to samo dla ConfigMap, ale nie dla Secretów z ESO) albo aplikacje, które same przeładowują pliki.

## Pytania do autora

1. Kiedy i dlaczego pula `Storage` zmieniła się z dwóch mirrorów na 4 dyskach (skrypt z 2024-03-26) w RAIDZ1 z 5 dysków? Czy dane przenoszono, czy pulę zbudowano od nowa?
2. Dlaczego w 2024-03 zastąpiłeś mdadm RAID10 ZFS-em?
3. Jaki układ ma `rpool` (mirror czy pojedynczy dysk)? To decyduje, czy Longhorn i etcd przeżyją awarię dysku systemowego.
4. Czego używałeś do kopii zapasowych między wycofaniem Duplicati (2024-02) a Borgiem (2026-02)? Czy w tym czasie była jakakolwiek kopia poza domem?
5. Dlaczego Borg + Hetzner Storage Box, a nie restic/Kopia do B2 lub S3? Czy liczyła się cena, natywna obsługa Borga przez Storage Box czy coś innego?
6. Czy brak kopii biblioteki mediów (`/Storage/Media`) to świadoma decyzja („da się pobrać ponownie”)?
7. Czy Pagewire (`pagewire-data`; `pagewire-blobs` usunięto 2026-12-06) i `clips-sftp-state` mają celowo zostać bez kopii?
8. Czy VM Home Assistant ma jakąkolwiek kopię (vzdump, kopia z HA, nic)?
9. Czy masz offline'ową kopię hasła repo Borg i klucza SSH poza Bitwarden i stanem Terraform? Bez nich archiwa są nie do odczytania.
10. Czy wykonałeś pełny test odtworzenia z Borga (np. archiwa `verifytest-*` z 2026-08)? Jeśli tak: kiedy, co odtwarzałeś i ile to trwało?
11. Dlaczego Longhorn, a nie Rook-Ceph, OpenEBS albo `democratic-csi` na ZFS hosta, skoro wszystkie węzły są VM na jednym hoście?
12. Dlaczego Bitwarden Secrets Manager, a nie SOPS lub Sealed Secrets w Git? Czy wpływ miało to, że używasz już Bitwardena jako menedżera haseł?
13. Dlaczego 2026-07-19 założyłeś organizację Bitwarden od nowa?
14. Dlaczego Mimir + Alloy zamiast zwykłego Prometheusa? Jak monitorowałeś serwer przed 2026-02?
15. Czy dopuszczasz, że alerty nie wyjdą przy awarii całego klastra, czy planujesz zewnętrzny monitoring dostępności?
16. Czy nocne zatrzymanie AdGuarda na czas `home-backup` (od 04:30) powoduje przerwę w DNS w LAN, czy klienci mają zapasowy resolver?
17. Czy przypadki sekretów zapisanych w repo (2024-02-26 i 2026-08-13) wpłynęły na wybór Bitwarden SM + External Secrets zamiast trzymania sekretów w plikach?
18. Czy migracja z Promtaila (EOL 2026-03-02) do Alloya jest zaplanowana?
19. Czy dane serwerów gier (PVC w `pelican-servers`) mają zostać bez kopii poza domem? Kopia Borg obejmuje tylko panel, a lokalne kopie Pelicana znikają, gdy pod agenta zmieni węzeł.

## Do której części pracy

- Technologie: sekcje 1-4, 6, 8-10 z tabelami alternatyw.
- Projekt: mapa warstwy danych, podział NFS (duże pliki) / Longhorn (konfiguracje i bazy), dwa projekty Bitwarden, układ jobów backupu.
- Implementacja: strojenie ZFS, mergerfs, orkiestrator `media-backup`, ESO i bootstrap tokena, Reloader.
- Odtwarzanie po awarii: sekcja 7 (3-2-1, braki w kopii, w tym serwery gier, zależność cykliczna, brak zapisanego testu), procedura z `SETUP.md`, incydenty Longhorna (także planowanie replik i nadprzydział z 2026-12-02).
- Analiza kosztów: Hetzner BX11 vs BX31 (snapshoty), ceny B2/S3 z tabeli celów kopii, wpływ ZFS i hd-idle na pobór prądu.
- Podsumowanie: poprawione diagnozy (RecurringJob, `BORG_LOCK_WAIT`, konflikt IP zamiast awarii Longhorna) jako lekcje.
