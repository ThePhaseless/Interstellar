# Dlaczego Grafana i Mimir, a nie Prometheus, kube-prometheus-stack, VictoriaMetrics czy Thanos: argumenty obiektywne

Research 2026-12-15. Repo nie zapisuje powodu wyboru: plan migracji z grudnia 2025 wpisuje Mimira bez porównania z czymkolwiek (sekcja „Historia w repo”), a żadna z alternatyw nigdy nie była wdrożona. Poniższe to więc właściwości rozwiązania, a nie motyw autora. Porównanie z Mimir 3.2.7, Loki 3.7.11, Alloy v1.22.1 i Grafana 13.4.0 (wersje obrazów w repo) oraz z dokumentacją Prometheusa, VictoriaMetrics i Thanosa w wersjach „latest” z 2026-12-15.

Wynik: w tym wdrożeniu nie ma mocnego argumentu za Mimirem przeciw pojedynczemu Prometheusowi ani VictoriaMetrics single-node. Mimir działa tu jako jeden proces z dyskiem lokalnym, czyli bez tego, czym dokumentacja go wyróżnia. Jedyny źródłowy punkt przeciw Prometheusowi dotyczy architektury push: skoro Alloy wypycha metryki, Prometheus jako odbiorca jest wprost odradzany. Nie działa to przeciw VictoriaMetrics ani przeciw Prometheusowi, który sam zbiera metryki. Mocne argumenty dotyczą Grafany (alerty z metryk i logów w jednym miejscu) i odrzucenia Thanosa. Dla N4 liczy się ustawiona retencja i kopia zapasowa, a obie działałyby tak samo przy Prometheusie.

## Argument mocny (dla Grafany, nie dla Mimira): reguły alertów na metrykach i logach w jednym miejscu

- Grafana: „Grafana-managed alert rules can query a wide range of backend data sources, including multiple data sources in a single alert rule.” (<https://grafana.com/docs/grafana/latest/alerting/fundamentals/alert-rules/>, sprawdzone curl 2026-12-15).
- Prometheus sam nie wysyła powiadomień: „Another layer is needed to add summarization, notification rate limiting, silencing and alert dependencies on top of the simple alert definitions. In Prometheus's ecosystem, the Alertmanager takes on this role.” (<https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/>, sprawdzone curl 2026-12-15).
- W repo: 22 reguły w `Kubernetes/bootstrap/observability/config/grafana-alerting.yaml`, 19 pyta Mimira (`datasourceUid: mimir`), 3 pytają Lokiego (linie 654, 692, 733); żadna reguła nie łączy obu źródeł. Powiadomienia rozsyła jedna polityka: wszystko na Discord, alerty `severity=critical` dodatkowo e-mailem (punkty kontaktowe i `policies` od linii 795). Źródła danych: `Kubernetes/bootstrap/observability/config/grafana-datasources.yaml:3-14`. Alertmanagera w repo nie ma (`grep -ril alertmanager Kubernetes Terraform` poza vendorowanymi chartami jest puste).
- [wniosek] Bez alertów Grafany reguły metryk siedziałyby w Prometheusie, reguły logów w rulerze Lokiego, a routing powiadomień w Alertmanagerze. Ten argument nie zależy od magazynu metryk: Grafana podpina Prometheusa albo VictoriaMetrics tym samym typem źródła `prometheus`.

## Argument mocny (przeciw Thanosowi): Thanos jest na skalę, której tu nie ma

- Thanos o sobie: „Do not scale out Prometheus unless necessary. A single Prometheus instance is already efficient. We recommend using Thanos when you need to scale out your Prometheus instance.” Składa się z osobnych komponentów: „Sidecar: connects to Prometheus, reads its data for query and/or uploads it to cloud storage. Store Gateway: serves metrics inside of a cloud storage bucket. Compactor: compacts, downsamples and applies retention on the data stored in the cloud storage bucket.” (<https://thanos.io/tip/thanos/quick-tutorial.md/>, sprawdzone curl 2026-12-15).
- W repo: metryki nie trafiają do żadnego bucketu, Mimir trzyma bloki na dysku lokalnym (`Kubernetes/bootstrap/observability/config/mimir.yaml:10-21`), a aktywnych serii jest 4256 (zapytanie `count({__name__=~".+"})` do Mimira, 2026-12-15).
- Mimir w trybie monolitycznym: „Monolithic mode runs all required components in a single process.” (<https://grafana.com/docs/mimir/latest/references/architecture/deployment-modes/>, sprawdzone curl 2026-12-15).
- [wniosek] Thanos to Prometheus plus osobne komponenty z cytatu i bucket, a Mimir tutaj to jeden proces. Ten sam cytat Thanosa przemawia jednak za zwykłym Prometheusem, nie za Mimirem.

## Argument słabszy (przeciw Prometheusowi jako odbiorcy): Mimir jest zbudowany pod `remote_write`

- Prometheus o swoim odbiorniku: „This is not considered an efficient way of ingesting samples. Use it with caution for specific low-volume use cases. It is not suitable for replacing the ingestion via scraping and turning Prometheus into a push-based metrics collection system.” (<https://prometheus.io/docs/prometheus/latest/querying/api/>, sekcja „Remote Write Receiver”, sprawdzone curl 2026-12-15).
- W repo: dokładnie taki układ, czyli Alloy zbiera na każdym węźle i wypycha do Mimira przez `prometheus.remote_write` (`config/alloy.alloy:188-192`).
- [wniosek] Przy tej architekturze Prometheus jest odbiorcą, którego jego dokumentacja odradza. Alternatywą byłby Prometheus, który sam zbiera metryki bez Alloya, a wtedy argument znika. VictoriaMetrics przyjmuje `remote_write` jako zwykłą ścieżkę (niżej), więc przeciw niemu argument nie działa.

## Argument słabszy: domyślnie Mimir niczego nie kasuje

- Mimir: „By default, metrics that are stored in the object storage are never deleted, and the storage utilization will increase over time.” (<https://grafana.com/docs/mimir/latest/configure/configure-metrics-storage-retention/>, sprawdzone curl 2026-12-15); parametr `compactor_blocks_retention_period` ma „default = 0s” (<https://grafana.com/docs/mimir/latest/configure/configuration-parameters/>).
- Prometheus: „If neither this flag nor storage.tsdb.retention.size is set, the retention time defaults to 15d.” (<https://prometheus.io/docs/prometheus/latest/storage/>, sprawdzone curl 2026-12-15).
- VictoriaMetrics: „Default retention is 1 month (31 days).” (<https://docs.victoriametrics.com/victoriametrics/single-server-victoriametrics/>, sprawdzone curl 2026-12-15).
- W repo: retencja ustawiona jawnie, `compactor_blocks_retention_period: 90d` (`Kubernetes/bootstrap/observability/config/mimir.yaml:46`).
- [wniosek] Różnica wychodzi tylko przy braku ustawienia. Przy jawnym 90d wszystkie trzy trzymają tyle samo.

## Argument słabszy: zbieracz, logi i metryki od jednego dostawcy

- Grafana Agent jest wycofany: „Grafana Agent has reached End-of-Life (EOL) on November 1, 2025.” (<https://grafana.com/docs/agent/latest/>, sprawdzone curl 2026-12-15). Następca: „Grafana Alloy has native pipelines for leading telemetry signals, such as Prometheus and OpenTelemetry, and databases such as Loki and Pyroscope.” (<https://grafana.com/docs/alloy/latest/>, sprawdzone curl 2026-12-15).
- W repo: Alloy jako DaemonSet (`Kubernetes/bootstrap/observability/alloy.yaml:2`), każdy pod zbiera tylko ze swojego węzła (`Kubernetes/bootstrap/observability/config/alloy.alloy:13-15`) i wysyła przez `prometheus.remote_write` do Mimira (`config/alloy.alloy:188-192`). Konfiguracje Lokiego i Mimira mają ten sam układ: `common.storage.filesystem`, pierścień `inmemory`, jedna replika (`config/loki.yaml:6-15`, `config/mimir.yaml:10-13`, `27-32`).
- [wniosek] To argument za Alloyem zamiast Grafana Agenta, a nie za Mimirem: `remote_write` przyjmuje też Prometheus i VictoriaMetrics (niżej).

## Argument słabszy: droga do skalowania bez zmiany zbieraczy

- Mimir: „Grafana Mimir is an open source software project that provides horizontally scalable, highly available, multi-tenant, long-term storage for Prometheus and OpenTelemetry metrics.” (<https://grafana.com/docs/mimir/latest/>, sprawdzone curl 2026-12-15). Tryb monolityczny rośnie przez kolejne repliki: „You can horizontally scale monolithic mode by deploying multiple Mimir binaries with -target=all.” (<https://grafana.com/docs/mimir/latest/references/architecture/deployment-modes/>, sprawdzone curl 2026-12-15).
- [wniosek] Przejście na bucket albo kilka replik zmienia tylko konfigurację Mimira, a Alloy dalej pisze pod ten sam adres. Tej drogi nikt tu nie użył, więc to możliwość, a nie korzyść.

## Nie są przewagą Mimira (w tym wdrożeniu)

- Wysoka dostępność, skalowanie, wielu najemców: konfiguracja je wyłącza. `multitenancy_enabled: false` (`config/mimir.yaml:1`), `replication_factor: 1` i pierścień `inmemory` (`config/mimir.yaml:27-32`), jeden pod StatefulSetu bez `replicas` (`Kubernetes/bootstrap/observability/mimir.yaml`). Bez flagi `-target` Mimir startuje w trybie `all` („[target: <string> | default = "all"]”, strona parametrów wyżej), a o tym trybie dokumentacja pisze: „This mode is ideal for getting started or running Grafana Mimir in a development environment.” (strona trybów wyżej).
- Trwałość danych: o Prometheusie dokumentacja pisze, że „a limitation of local storage is that it is not clustered or replicated. Thus, it is not arbitrarily scalable or durable in the face of drive or node outages” (<https://prometheus.io/docs/prometheus/latest/storage/>, sprawdzone curl 2026-12-15). Ten Mimir ma to samo ograniczenie: jedna kopia w procesie, na wolumenie `mimir-data` (`Kubernetes/bootstrap/observability/mimir-pvc.yaml:12`, 10Gi). Trwałość dają Longhorn (żywy wolumen ma 3 repliki, `kubectl -n longhorn-system get volumes.longhorn.io pvc-c7e56411-…`, 2026-12-15) i nocny borg o 03:30 (`Kubernetes/bootstrap/observability/backup-cronjob.yaml:9`, `--keep-daily 7 --keep-weekly 4 --keep-monthly 6` w `scripts/borg-backup.sh:114-116`). Prometheus na tym samym wolumenie miałby to samo.
- Długa retencja: Prometheus też ją ma: „With proper architecture, it is possible to retain years of data in local storage.” (ta sama strona).
- Przyjmowanie danych wypychanych jest technicznie możliwe: „The built-in remote write receiver can be enabled by setting the --web.enable-remote-write-receiver command line flag.” (ta sama strona). Dokumentacja API odradza jednak taki układ (argument słabszy wyżej).
- PromQL w Grafanie: źródło Mimira ma typ `prometheus` (`config/grafana-datasources.yaml:10`). VictoriaMetrics: „It can be used as a drop-in replacement for Prometheus in Grafana” (strona VictoriaMetrics wyżej).
- VictoriaMetrics single-node też by tu pasowało. Przyjmuje „Prometheus remote_write API”, ma retencję jedną flagą `-retentionPeriod` i potrafi sam zbierać metryki (`-promscrape.config`). Replikacji nie ma: „Single-node VictoriaMetrics doesn’t support application-level replication. Use cluster version instead.”, ale tutejszy Mimir też jej nie używa. Zdanie „up to 7x less RAM than Prometheus, Thanos or Cortex” to deklaracja producenta i nie wymienia Mimira. Tutejszy Mimir zużywa 181 MiB RAM (`kubectl top pod`, 2026-12-15) przy limicie 2Gi (`mimir.yaml:57`), więc oszczędność byłaby niewielka w liczbach bezwzględnych.
- kube-prometheus-stack: chart „Installs core components of the kube-prometheus stack … with Prometheus using the Prometheus Operator” (<https://raw.githubusercontent.com/prometheus-community/helm-charts/main/charts/kube-prometheus-stack/README.md>, sprawdzone curl 2026-12-15). Repo instaluje osobno jego eksportery: node-exporter z charta `prometheus-node-exporter` (`Kubernetes/bootstrap/observability/kustomization.yaml:7-13`) i kube-state-metrics (`Kubernetes/bootstrap/observability/kube-state-metrics.yaml`), bez operatora. Zasobów `ServiceMonitor` ani `PodMonitor` w repo nie ma: `grep -rl` w `Kubernetes/` i `Terraform/` znajduje je tylko w szablonach vendorowanych chartów (`/charts/`) Ciliuma i ArgoCD. Odejście od kube-prometheus-stack nie wynika więc z Mimira, tylko z tego, że cele są wykrywane przez adnotacje `prometheus.io/*` w Alloyu (`config/alloy.alloy:18-35`).

## Słabe strony obecnego stosu

- Promtail nie jest wspierany: „Promtail is end of life (EOL) as of March 2, 2026. Commercial support has ended. No future support or updates will be provided. All future feature development will occur in Grafana Alloy.” (<https://grafana.com/docs/loki/latest/send-data/promtail/>, sprawdzone curl 2026-12-15). W repo dalej działa `grafana/promtail:3.6.11` (`Kubernetes/bootstrap/observability/promtail.yaml:51`) i zbiera wszystkie logi podów; Alloy obsługuje tylko metryki (w `config/alloy.alloy` nie ma komponentów `loki.*`). Plik `config/promtail.yaml` jest w użyciu, nie jest pozostałością.
- Backend `filesystem`: parametry Mimira go wymieniają („Supported backends are: s3, gcs, azure, swift, filesystem.”), ale strona o magazynie obiektów jako „supported backends” podaje tylko Amazon S3, Google Cloud Storage, Azure Blob Storage i Swift (<https://grafana.com/docs/mimir/latest/configure/configure-object-storage-backend/>, sprawdzone curl 2026-12-15). Wprost „nie do produkcji” dokumentacja nie pisze.
- Mimir na jednym procesie jest wrażliwy na własne sondy: `/ready` pod kompakcją przekracza sekundę, stąd `timeoutSeconds: 10` (`mimir.yaml:58-65`, commit `60468386` z 2026-09-21 „fix(observability): stop mimir killing itself and paging on NoData”).
- Lista metryk w Alloyu to biała lista (`config/alloy.alloy:179-186`). Metryki spoza niej nie trafiają do Mimira, więc nie da się ich odczytać wstecz.

## Znaczenie dla N4 (SLO 99%)

- Retencja w czasie: brak ustawienia, czyli domyślnie bez kasowania (`67577196`, 2026-02-01) → 31d (`8ec86931`, 2026-02-28, „limit mimir ingestion to dashboard and alert metrics”) → 14d (`142f2143`, 2026-03-06, w opisie „Reduce Mimir retention 31d -> 14d (top disk consumer)”) → 90d (`0fbff913`, w main jako `ba035dc7` (#793), 2026-12-01).
- Najstarsza próbka w Mimirze to 2026-11-17 (zapytanie `min_over_time(timestamp(kube_node_status_condition{condition="Ready",status="true"})[90d:1d])`, 2026-12-15; to samo podaje `dostepnosc-wstepna.md:3`). To dokładnie 2026-12-01 minus 14 dni: przy zmianie na 90d starsze bloki były już skasowane. Danych sprzed 2026-11-17 nie ma.
- [wniosek] Pełne okno 90 dni będzie dopiero od 2027-02-15. Pomiar N4 obejmie najwyżej okres od 2026-11-17.
- Wolumen `mimir-data` utworzono na nowo 2026-08-19 (`creationTimestamp` PVC; commit `fb226ed4` „refactor(observability): move data volumes off RWX onto RWO”). Przy retencji 14d nie wpływa to na obecny zakres.
- Zajętość: 392 MB z 10,5 GB 2026-12-15, 223 MB 13 dni wcześniej (`kubelet_volume_stats_used_bytes{persistentvolumeclaim="mimir-data"}`, bieżące i `offset 13d`). [wniosek] Przy liniowym wzroście, około 13 MB na dobę, 90 dni zajmie około 1,2 GB, więc 10Gi wystarcza z zapasem.
- Kopia: CronJob `mimir-backup` archiwizuje cały `/data` bez wykluczeń (w `backup-cronjob.yaml` nie ma `BORG_EXCLUDES` ani `BORG_PATTERNS`); ostatni udany przebieg 2026-12-14 03:31 UTC (`kubectl -n observability get cronjob mimir-backup`, `lastSuccessfulTime`). Próba odtworzenia z `proba-odtworzenia-borg.md` Mimira nie obejmowała.
- [wniosek] Archiwa sprzed 2026-12-01 zawierają po około 14 dni danych każde, więc miesięczne archiwa (`--keep-monthly 6`) dają rozłączne okna, a nie ciągłą historię sprzed 2026-11-17. Ciągłość od 2026-11-17 zapewnia sam Mimir z retencją 90d. Odtworzenia Mimira z kopii nikt nie sprawdził.
- Logi dla porównania: Loki trzyma 720h (`config/loki.yaml:29`), linie `log_level="debug"` 48h, a przepływy Hubble 168h (`config/loki.yaml:34-41`). Wolumeny: `loki-data` 10Gi (`loki-pvc.yaml:12`, zajęte 538 MB 2026-12-15), `grafana-data` 2Gi (`grafana-pvc.yaml:12`). Liczniki `hubble_*` zostają w Mimirze na 90d (komentarz `config/loki.yaml:38`).

## Historia w repo

Szukano w `git log --branches --remotes --tags`, bez `--all`, bo `--all` obejmuje refy checkpointów T3 (`refs/t3/...`), które dublują commity z `docs/thesis`.

- Przed 2025-12-17 w repo nie ma Grafany, Prometheusa, Lokiego ani Mimira: `git log --before=2025-12-17 -i -G 'grafana|prometheus|loki|mimir'` jest puste. Innych narzędzi monitoringu nie szukano.
- `bc916664`, 2025-12-17, „prepare for migration”: plan `.github/prompts/plan-k3sToTalosOsMigration.prompt.md`, sekcja „3.7 Observability Stack (Grafana LGTM)”. Tabela wymienia Grafanę, Lokiego, Mimira („Metrics (Prometheus-compatible)”), Promtail i Alloy („Metrics collector (replaces agent)”), a jako instalację Mimira podaje chart Helm `mimir-distributed` z backendem `filesystem`. Uzasadnienia ani porównania z Prometheusem nie ma.
- `67577196`, 2026-02-01, „migrate”: pierwszy katalog `Kubernetes/bootstrap/observability/` z `alloy.yaml`, `grafana.yaml`, `loki.yaml`, `mimir.yaml` (`grafana/mimir:2.15.0`, wolumen 50Gi, bez retencji) i `promtail.yaml`. Wdrożono własny StatefulSet zamiast planowanego `mimir-distributed`. Stos niczego nie zastąpił: wcześniej żadnego z tych narzędzi w repo nie było.
- `7a100a61`, 2026-02-24: przebudowa, konfiguracje wydzielone do `config/` (w tym `config/alloy.alloy` i `config/promtail.yaml`).
- `8ec86931`, 2026-02-28: biała lista metryk w Alloyu i retencja 31d; tego samego dnia wolumen 10Gi → 16Gi → 10Gi (`06093fff`, `5dd5867b`).
- Promtail nigdy nie został zastąpiony Alloyem: `git log -G 'loki\.write|loki\.source' -- Kubernetes` jest puste, Alloy nigdy nie wysyłał logów.
- VictoriaMetrics, vmagent, Thanos, kube-prometheus-stack, Prometheus Operator, Cortex i samodzielny serwer Prometheusa (`prom/prometheus`, `quay.io/prometheus/prometheus`) nigdy nie były w repo: `git log -i -G 'victoria|vmagent|thanos|kube-prometheus|prometheus-operator|cortex|prom/prometheus|quay.io/prometheus/prometheus'` poza `docs/thesis/` i vendorowanymi chartami jest puste.

## Wpisy do bibliografii (propozycja)

```bibtex
@misc{prometheusStorage,
  key = {Prometheus},
  author = {{Prometheus Authors}},
  title = {{Storage}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://prometheus.io/docs/prometheus/latest/storage/} [Dostęp: 2026.12.15]},
}

@misc{mimirDeploymentModes,
  key = {Mimir},
  author = {{Grafana Labs}},
  title = {{Grafana Mimir deployment modes}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://grafana.com/docs/mimir/latest/references/architecture/deployment-modes/} [Dostęp: 2026.12.15]},
}

@misc{grafanaAlertRules,
  key = {Grafana},
  author = {{Grafana Labs}},
  title = {{Alert rules}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://grafana.com/docs/grafana/latest/alerting/fundamentals/alert-rules/} [Dostęp: 2026.12.15]},
}
```
