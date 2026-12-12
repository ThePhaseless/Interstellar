# Dostępność, wynik wstępny

Pomiar 2026-12-12 ok. 18:45 UTC z Mimira (dane historyczne). Okres: od pierwszej próbki 2026-11-17 00:01 UTC do 2026-12-12 18:41 UTC (25,8 doby). Wynik ostateczny da eksport w tygodniu 5 ([plan/weryfikacja.md](../../plan/weryfikacja.md), część 3); ten plik stosuje tę samą metodę na krótszym okresie.

## SLI 1: żądania na Traefiku bez błędu 5xx

Zapytanie: `sum(increase(traefik_service_requests_total{service=~"<usługa>"}[okres]))`, i to samo z `code=~"5.."`.

| Usługa | Żądania | 5xx | SLI |
| --- | --- | --- | --- |
| Immich | 6 305 | 7 | 99,889% |
| copyparty | 450 | 0 | 100,000% |
| AdGuard (panel WWW) | 6 | 0 | 100,000% |
| Pelican (4 trasy) | 17 642 | 0 | 100,000% |
| Authentik (serwer) | 73 307 | 2 | 99,997% |

[wniosek] Przy małej liczbie żądań (AdGuard 6, copyparty 450) SLI z żądań mówi mało. Zapytania DNS do AdGuarda nie przechodzą przez Traefika.

## SLI 2: gotowość poda aplikacji (co minutę, bez podów Jobów)

Zapytanie: `avg_over_time((max(kube_pod_status_ready{namespace=..., pod=~..., condition="true"} * on(namespace,pod) group_left() max by (namespace,pod)(kube_pod_owner{owner_kind!="Job"})) or vector(0))[okres:1m])`. Minuta bez próbki liczy się jako niedostępność.

| Usługa | Od | Gotowość | Przestój |
| --- | --- | --- | --- |
| Immich | 2026-11-17 | 99,900% | ok. 0,6 h z 619 h |
| copyparty | 2026-11-17 | 99,960% | ok. 0,3 h z 619 h |
| AdGuard | 2026-11-17 | 99,825% | ok. 1,1 h z 619 h |
| Pelican (panel) | 2026-12-01 04:15 | 99,958% | ok. 0,1 h z 278 h |
| Authentik (serwer) | 2026-11-17 | 99,903% | ok. 0,6 h z 619 h |

- Luki w monitoringu: 37 105 minut z próbkami na 37 120 oczekiwanych, czyli 15 minut bez danych, liczonych jako przestój.
- Węzły w stanie Ready (średnio): talos-1 99,500%, talos-2 96,324%, talos-3 98,515%.
- [wniosek] AdGuard ma jedną replikę i co noc jest zatrzymywany na czas `home-backup` (04:30 UTC); to wchodzi w jego przestój.
- Średnia `kube_pod_status_ready` liczona po całej przestrzeni nazw (79–89%) jest myląca, bo wlicza pody zakończonych Jobów kopii zapasowych, które nigdy nie są gotowe.

Wynik wobec N4 (SLO 99%) [wniosek]: wszystkie pięć usług przekracza 99% w obu SLI.
