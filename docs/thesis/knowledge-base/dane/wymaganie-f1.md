# Pomiar wymagania F1 (ręczny)

Pomiar 2026-12-13, 21:43 UTC, z VPS `compute` w Oracle Cloud (poza siecią domową). Każda z czterech funkcji F1 dostała jedno zapytanie bez logowania. Ciągły pomiar tych samych usług jest w [dostepnosc-wstepna.md](dostepnosc-wstepna.md). Wymaganie: [plan/technologie.md](../../plan/technologie.md).

| Funkcja | Zapytanie | Wynik |
| --- | --- | --- |
| zdjęcia (Immich) | `curl https://photos.nerine.dev/api/server/ping` | `{"res":"pong"}` |
| pliki (copyparty) | `curl https://files.nerine.dev/public/` | 200 |
| DNS z blokowaniem reklam (AdGuard Home) | `dig @100.104.76.10 example.com` przez tailnet | dwa adresy A |
| | `dig @100.104.76.10 doubleclick.net` | `0.0.0.0` (zablokowane) |
| serwer gry (Valheim) | zapytanie Steam A2S_INFO na UDP 2456 i 2457 | brak odpowiedzi (timeout 4–5 s) |
| | log poda gry | gracz połączył się przez Steam 2026-12-13 21:10:51 UTC, serwer wysłał mu stan świata |

- Pod gry `Running` od 30 h, Service `LoadBalancer` na `192.168.1.13` z portami 2456–2457 TCP/UDP.
- [wniosek] Valheim nie odpowiada na zapytania A2S. Działanie potwierdza połączenie gracza w logu, nie sama sonda.
- Wynik [wniosek]: wszystkie cztery funkcje odpowiadają.
