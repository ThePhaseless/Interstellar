# Dlaczego Borg przy Hetzner Storage Box: argumenty obiektywne

Research 2026-12-13. Autor nie pamięta, dlaczego wybrał Borga, a nie restic czy Kopię [autor, 2026-12-13], więc poniższe to właściwości rozwiązania, a nie motyw autora. Cytaty sprawdzone na stronach źródłowych 2026-12-13. Klient: Borg 1.4.5 (Alpine 3.25).

## Argument mocny (źródło pierwotne, użyty w konfiguracji, restic i Kopia na tym celu go nie mają)

- Storage Box uruchamia Borga po swojej stronie, w kilku wersjach wybieranych przez `--remote-path`: „Borg 1.2 / borg-1.2 / Yes … Borg 1.4 / borg-1.4 / No” (<https://docs.hetzner.com/storage/storage-box/access/access-ssh-rsync-borg/>). Operacje na repozytorium idą wtedy po stronie serwera: `borg check` „the checks run on the server and do not cause significant network traffic” (<https://borgbackup.readthedocs.io/en/stable/usage/check.html>); `borg compact` „does not need a key” (<https://borgbackup.readthedocs.io/en/stable/usage/compact.html>; że działa w procesie serwera: [wniosek]). Restic po SFTP przy usuwaniu danych „must download the file from the repository storage and re-upload” (<https://restic.readthedocs.io/en/stable/060_forget.html>).
- W konfiguracji: `prune` i `compact` po każdym przebiegu (`Kubernetes/apps/borgbackup/scripts/borg-backup.sh:110-116`, `:146-147`); żaden CronJob nie robi `borg check`.

## Argument słabszy

- Hetzner opisuje Borga osobno (tabela wersji, append-only, poradnik <https://community.hetzner.com/tutorials/install-and-configure-borgbackup>); restic ma jedno zdanie. To argument o dokumentacji, nie o technice.

## Nie są przewagą Borga

- Deduplikacja, szyfrowanie po stronie klienta i kompresja zstd: restic (kompresja od 0.14) i Kopia mają to samo.
- Append-only: konfiguracja go nie używa (klucz w `Terraform/hetzner.tf:46-48` bez ograniczeń, ten sam klucz robi `prune` i `compact`, co według dokumentacji Borga unieważnia ten tryb); restic ma odpowiednik przez `rclone serve restic --append-only` na Storage Boxie. Ochroną przed przejętym klientem są migawki Storage Boxa (`hetzner.tf:36-44`, commit `b6b0e81`).

## Kontrargumenty dotyczące tego wdrożenia

- Borg trzyma wyłączną blokadę przy tworzeniu archiwów; zadania czekają (`--lock-wait 3600`), a przerwany klient zostawia blokadę (`borg break-lock`). Restic pozwala na równoległe zapisy.
- Jedno repozytorium dla wszystkich zadań, cache w `emptyDir`, bez trwałego `~/.config/borg` (`Kubernetes/apps/borgbackup/cronjob.yaml:159-161`): przy AES-CTR w Borgu 1.x klient przy wielu klientach jednego repo albo po utracie danych lokalnych musi zaufać licznikowi nonce od serwera (Borg FAQ: „You can't do much about this except not having multiple clients per repo”). Restic losuje IV dla każdego pliku. To ograniczenie warte wzmianki w ryzykach [wniosek].
- Pusty cache przy każdym przebiegu wymusza jego przebudowę (Borg FAQ: „This rebuild can be quite time consuming”).
- Skrypt nie podaje `--remote-path`, więc po stronie serwera działa domyślny `borg-1.2` przy kliencie 1.4.5; wersje współpracują, ale Hetzner zaleca podać wersję jawnie.

## Wniosek do pracy

Podać jako właściwość narzędzia: Storage Box utrzymuje Borga po stronie serwera, więc sprawdzanie i kompaktowanie repozytorium nie przesyła danych przez łącze, a restic przez SFTP musi je pobrać i wysłać ponownie. Nie podawać deduplikacji, szyfrowania, kompresji ani append-only jako przewagi.
