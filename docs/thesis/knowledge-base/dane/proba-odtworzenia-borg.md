# Próbne odtworzenie z Borga

Pomiar 2026-12-12, 18:51–19:00 UTC, według [plan/weryfikacja.md](../../plan/weryfikacja.md), część 5, kroki 2–8. Jednorazowy pod `borg-restore-test` w `utilities` na węźle talos-3, usunięty po zakończeniu (`Succeeded`, kod 0). Zdjęcia i zrzut bazy nie opuściły poda; poza pod trafiły tylko liczby i czasy.

| Krok | Start (UTC) | Wynik |
| --- | --- | --- |
| `borg info` | 18:51:03 | repozytorium: 1,07 TB oryginalnie, 981,00 GB po kompresji, 132,69 GB po deduplikacji |
| `borg check -v` (bez `--verify-data`) | 18:51:50 | kod 0 w 419 s; segmenty i 244 archiwa: „no problems found” |
| archiwum | 18:58:49 | `utilities-2026-12-12T12:48:57` (12:48:58–13:10:01, 27 136 plików, 49,40 GB) |
| próbka i `borg extract` | 18:59:02 | katalog pierwszego poziomu `8a` (1 z 256): 120 plików, 288,1 MB, plus `db-dump/immich.dump` (131,0 MB); kod 0 w 83 s |
| porównanie SHA-256 z oryginałami | 19:00:25 | **120 zgodnych, 0 niezgodnych** |
| kompletność | 19:00:32 | 120 plików w oryginale i 120 w próbce; 0 brakujących |
| `pg_restore --list` zrzutu Immicha | 19:00:32 | kod 0, nagłówek `TOC Entries: 655` |
| blokada repozytorium po teście | 19:00:32 | brak (`borg with-lock` przechodzi) |

Całość: 575 s (9 min 35 s).

- Archiwum pochodzi z przebiegu o 12:48 UTC 2026-12-12, nie z nocnego o 03:00 [pomiar]; [wniosek] najpewniej ręczny przebieg przy wdrożeniu kopii skanów tego dnia.
- Odstępstwa od procedury: pod przypięty do talos-3 (38 GiB wolnego dysku na `emptyDir`), katalog próbki wylosowany (`shuf`) z limitem 4 GiB, `ServerAliveInterval=30` w `BORG_RSH` jak w skrypcie kopii.
- Granica [wniosek]: próbka pokazuje, że archiwum da się odszyfrować i że te pliki wracają bajt w bajt; nie pokazuje odtworzenia całych danych do PVC ani bazy do działającego Postgresa.
