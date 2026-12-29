# Kubernetes Manifest Conventions

## App Directory Structure

Each app lives in `Kubernetes/apps/<name>/` with at minimum:

- `kustomization.yaml` — namespace, resources list, labels block
- `deployment.yaml` — container spec, probes, resources
- `service.yaml` — ClusterIP by default

Optional files: `ingress.yaml` (Traefik IngressRoute), `pvc.yaml`, `externalsecret.yaml`, `middleware.yaml`

**Register new apps** by adding the directory to `Kubernetes/apps/kustomization.yaml` resources list.

## Kustomization Pattern

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: media # media | utilities | home | printing | pelican

resources:
  - deployment.yaml
  - service.yaml

labels:
  - pairs:
      app: <name>
    includeSelectors: true
```

- Always set `includeSelectors: true` in the labels block
- Use `configMapGenerator` with `disableNameSuffixHash: true` when adding config files
- Namespaces are declared in `Kubernetes/apps/namespaces.yaml` — don't create new ones in app dirs

## Traefik IngressRoute (not standard Ingress)

This project uses `traefik.io/v1alpha1` IngressRoute CRD. Never use `networking.k8s.io/v1 Ingress`.

```yaml
apiVersion: traefik.io/v1alpha1
kind: IngressRoute
metadata:
  name: <app>
spec:
  entryPoints:
    - websecure
  routes:
    - match: Host(`<subdomain>.nerine.dev`)
      kind: Rule
      services:
        - name: <service>
          port: <port>
      middlewares:
        - name: public-chain
          namespace: traefik
        - name: authentik # Add for SSO-protected routes
          namespace: traefik
  tls:
    certResolver: letsencrypt
    domains:
      - main: nerine.dev
        sans:
          - "*.nerine.dev"
```

**Middleware rules:**

- Global middlewares (`public-chain`, `authentik`, `streaming-chain`) live in `traefik` namespace — always include `namespace: traefik`
- App-specific middlewares go in the app's own namespace
- Streaming apps (Jellyfin) use `streaming-chain` instead of `public-chain` + `authentik`

## ExternalSecrets

Two `ClusterSecretStore` sources:

- `bitwarden-store` — manual secrets (OAuth creds, API tokens, webhooks)
- `bitwarden-store-generated` — Terraform-created secrets (passwords, OIDC clients, API keys)

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: <app>-secrets
spec:
  refreshInterval: 1h
  secretStoreRef:
    name: bitwarden-store-generated # or bitwarden-store for manual
    kind: ClusterSecretStore
  target:
    name: <app>-secrets
    creationPolicy: Owner
  data:
    - secretKey: <local-key>
      remoteRef:
        key: <bitwarden-secret-key> # kebab-case name in Bitwarden
```

For template transformations (mapping remote keys to different local keys):

```yaml
target:
  template:
    data:
      local-name: "{{ .remote_ref }}"
data:
  - secretKey: remote_ref
    remoteRef:
      key: bitwarden-key-name
```

## Deployments

### Required elements

- Named ports (`name: http`) — referenced by services and probes
- Resource requests AND limits on every container
- Liveness and readiness probes with appropriate delays
- `TZ: UTC` env var for timezone-aware apps

### Strategy

- `type: Recreate` for stateful apps, GPU apps, or anything with exclusive volume access
- Default (RollingUpdate) only for truly stateless services

### Common annotations

```yaml
annotations:
  reloader.stakater.com/auto: "false" # Opt out of Reloader autoReloadAll (restart on ConfigMap/Secret change is the default)
  prometheus.io/scrape: "true" # Enable metrics scraping
  prometheus.io/port: "9707" # Metrics port
  ignore-check.kube-linter.io/<check>: "..." # Suppress specific kube-linter checks
```

### GPU workloads

Schedule on GPU node with nodeSelector + resource requests:

```yaml
nodeSelector:
  intel.feature.node.kubernetes.io/gpu: "true"
resources:
  requests:
    gpu.intel.com/xe: "1"
  limits:
    gpu.intel.com/xe: "1"
```

### Servarr apps (Sonarr, Radarr, Prowlarr)

- Init container sets `<AuthenticationMethod>External</AuthenticationMethod>` in `config.xml`
- Each app takes its API key from `<APP>__AUTH__APIKEY` (for example `SONARR__AUTH__APIKEY`), read from the Secret `arr-api-keys`, an ExternalSecret over the Bitwarden keys `<app>-api-key` that `Terraform/secrets.tf` generates. The env var overrides `config.xml`.
- Bazarr has its own Secret, `bazarr-api-key` (`apps/bazarr/externalsecret.yaml`), whose only key is `DYNACONF_AUTH__APIKEY`, set to `@str <key>`. Without `@str `, Dynaconf parses an all-digit or exponent-like key as a number and Bazarr rejects it. The env var overrides `config.yaml`, which keeps the last value if the env var is removed.
- Sidecar `exportarr` exposes Prometheus metrics

## Services

```yaml
# ClusterIP (default, internal access)
spec:
  type: ClusterIP
  ports:
    - name: http
      port: <port>
      targetPort: http

# Cilium LB-IPAM LoadBalancer (LAN static IP)
metadata:
  annotations:
    lbipam.cilium.io/ips: "192.168.1.X"
spec:
  type: LoadBalancer
  externalTrafficPolicy: Local

# Shared LoadBalancer, real client IP via Cilium DSR (TCP and UDP)
metadata:
  annotations:
    lbipam.cilium.io/ips: "192.168.1.X"
    lbipam.cilium.io/sharing-key: "<key>" # same key, same eTP, no port+protocol overlap, same namespace
spec:
  type: LoadBalancer
  externalTrafficPolicy: Cluster

# Tailscale mesh exposure
metadata:
  annotations:
    tailscale.com/expose: "true"
    tailscale.com/hostname: "<app>"
spec:
  type: LoadBalancer
  loadBalancerClass: tailscale
  externalTrafficPolicy: Local
```

Both LB-IPAM patterns keep the real client IP. `Local` is announced only from a node with a live backend (Traefik, AdGuard). `Cluster` is announced from any node, which forwards to a backend on any node, and Cilium's DSR still delivers the client IP for TCP and UDP; use it when backends move between nodes, such as game servers. For `Cluster` Services, expose each backend through one VIP only (several VIPs on one backend is a known Cilium DSR issue), and keep UDP datagrams to at most 1464 bytes of payload (1492-byte IP packets at MTU 1500), since the DSR IP option adds 8 bytes and larger packets are dropped.

## Storage

### Longhorn PVC (app config, databases)

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: <app>-config
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: longhorn
  resources:
    requests:
      storage: 2Gi # Size appropriately: 2Gi config, 3-4Gi databases
```

### NFS shared storage

NFS PVs are defined in `Kubernetes/apps/common/media-pv.yaml`. Mount options: `nfsvers=4.2,noatime`, reclaim: `Retain`, access: `ReadWriteMany`.

The NFS server IP uses placeholder `REPLACED_BY_KUSTOMIZE` — the root `Kubernetes/kustomization.yaml` performs the replacement. Never hardcode the NFS IP.

Reference existing PVCs (`media-pvc`, `downloads-pool-pvc`, `personal-pvc`) in deployments — don't create new NFS PVs unless adding a new share.

## Volumes pattern

```yaml
volumes:
  - name: config
    persistentVolumeClaim:
      claimName: <app>-config # Longhorn
  - name: media
    persistentVolumeClaim:
      claimName: media-pvc # Shared NFS
  - name: cache
    emptyDir:
      sizeLimit: 10Gi # Ephemeral cache
  - name: scripts
    configMap:
      name: <app>-scripts
      defaultMode: 0755 # Executable scripts
  - name: secrets
    secret:
      secretName: <app>-secrets
```

## Key Gotchas

- **Jellyfin's `/health` stays 200 while the entire web UI serves 500s**: an in-process restart (`jellyfin_restart` in `Terraform/apps/jellyfin.tf`) disposes the DI container, but plugin assemblies loaded before it stay resident, so a File Transformation callback registered by the old assembly keeps a closure over the dead `IServiceProvider` and throws `ObjectDisposedException` on every `/web/*` static file. Any plugin file change plus an in-process restart reproduces it, including the designed `jellyfin_plugin` → `jellyfin_restart` flow, so disabling Jellyfin's plugin auto-update does not prevent it. Deleting the pod clears the stale assembly. The liveness probe targets `/web/index.html` rather than `/health` precisely because that path goes through the transformation pipeline — keep it that way or the next occurrence again goes unnoticed until a person reports it.
- **decluttarr's `tracker.deleted` is only cleared when the *arr queue is completely empty** (`job_manager.py/_queue_has_items`), so one stuck download poisons it indefinitely: a download it removed once is silently skipped on every later pass — no log line, while strikes keep climbing past `max_strikes` and it prints the "keeps coming back" tip forever. The trigger is a re-grab of the same torrent hash, which `rejectBlocklistedTorrentHashesWhileGrabbing` blocks (see `Terraform/AGENTS.md`), but an already-poisoned tracker needs `kubectl -n media rollout restart deploy/decluttarr` — it lives in memory only.
- **Recyclarr `qualities:` order is preference order (first = most preferred) and drives manual-search sort + cutoff in Radarr/Sonarr, but the v4 API returns profile items in quality-id order so it's not visible via API — always mirror the TRaSH guide's best-first order in YAML.** Also: guide-backed profiles inherit the guide's `minFormatScore` (e.g. `[Anime] Remux-1080p` got 100 from the guide) even when the YAML omits it — an explicit `min_format_score` overrides it. Note that `min_format_score: 0` still hard-rejects any release with a *negative* CF score (LQ, x265-HD, BR-DISK, 3D, etc., which the Golden Rule scores -10000); the way to truly 'prefer better but never filter' is a large negative `min_format_score` (e.g. -1000000) so negative CFs only rank releases lower. Only the disallowed *qualities* (CAM/TELESYNC/BR-DISK etc.) then act as hard filters. `qualities` omitted = only the listed qualities are allowed; qualities not listed are disabled, which silently blocks grabs for old/niche content with only 720p/480p/SD releases.
- **Sonarr and Radarr ignore a custom format's optional conditions once a required condition of the same type matches, so the language rule needs two formats with every condition required**: conditions are grouped by type, a group matches when no required condition fails and at least one condition passes, and the groups are ANDed. `apps/recyclarr/configs/no-english-*.json` therefore hold "no English and no original" and "no English, Polish or Japanese" separately. Only the second carries the condition that counts DUAL as English, because the first already rejects names that state only other languages. A foreign title whose release names the original plus Polish or Japanese gets past both. Leave that gap: a release's languages come from its name but a file's come from its audio tracks, so a stricter rule would score files already in the library as rejected and grab them again.
- **Serial console logs live on carbon, and only talos-1's is non-empty**: `vm-<vmid>-serial-logger.service` (managed in `Ansible/setup-proxmox.yaml`, VM list `serial_logger_vmids`) uses `socat` to append each VM's serial socket to `/var/log/vm-<vmid>-serial.log`, rotated weekly. Only the GPU image schematic in `Terraform/talos.tf` boots with `console=ttyS0`, so the talos-2/3 logs (111/112) stay empty until the base schematic gets it too. Read crash logs with `tailscale ssh root@carbon 'tail -100 /var/log/vm-110-serial.log'`.
- Talos static control-plane pod logs under `/var/log/pods/kube-system_kube-{apiserver,controller-manager,scheduler}-*/*/*.log` are not reliably picked up by the generic Promtail `kubernetes_sd` pod scrape here; add explicit file globs if you need those logs in Loki or alerting.
- One-shot or TTL-cleaned `Job` resources should not stay in ArgoCD steady-state `resources:` lists here; once Kubernetes garbage-collects them, Argo will keep the app `OutOfSync` trying to recreate the missing Job.
- Helm hook resources that should not persist after a successful sync need `helm.sh/hook-delete-policy` to include `hook-succeeded`; otherwise leftover hook RBAC or ServiceAccounts can keep `app-of-apps` falsely unhealthy even though the actual hook already finished.
- **ArgoCD's compare ignores `argocd.argoproj.io/tracking-id` (`bootstrap/argocd/patches/argocd-cm.yaml`), and the 69 live chart CRDs (Traefik, Longhorn, Tailscale, pelican-k8s, …) are Synced only through that ignore**: they carry no tracking-id. Dropping the ignore makes ArgoCD re-apply them client-side, which fails for any CRD over the 256 KiB annotation limit.
- **ESO's CRDs come from its chart (`installCRDs: true`) and carry `ServerSideApply=true,Prune=false,Delete=false`**: `clustersecretstores` and `secretstores` exceed the client-side annotation limit, and deleting any ESO CRD deletes its objects and every Secret ESO created. Chart bumps upgrade the CRDs in place and can tighten validation (new `required` fields, CEL rules); check new rules against the live stores and ExternalSecrets before merging an ESO bump.
- **`app-of-apps` retries a failed sync forever (`retry.limit: -1`) and moves to the newest commit (`refresh: true`)**: that lets a fresh cluster converge while CRDs are still being established and the ESO webhook is not yet serving. A broken commit therefore retries every 3 minutes until a fix lands.

- **A cgroup OOM in an s6-overlay (linuxserver.io) container reports `Reason: Completed`, `Exit Code: 0` — not `OOMKilled`**: cgroup v2 `memory.oom.group` kills every process in the container cgroup including s6 PID 1, so kubelet never sees the OOM flag and the pod looks like it exited cleanly. Bazarr hit this every ~5h — baseline ~250Mi plus a ~320Mi `ffprobe` from the knowit refiner scanning a 2160p file exceeded its 512Mi limit. Diagnose with `container_memory_working_set_bytes` in Mimir (a sawtooth pegging the limit right before each restart) plus `talosctl -n <node> dmesg | grep oom-kill`; kubelet logs are useless here because the probe-failure message is `V(1)`-gated and Talos runs kubelet at verbosity 0.

- **Loki 3.7 rejects ALL pushes with 500 `"Ingester is shutting down"` when the WAL volume exceeds 90%** (`ingester.wal.disk_full_threshold` default 0.9; log: `wal.go:215 msg="disk usage exceeded threshold, throttling writes"`). It is NOT a real shutdown — queries and `/ready` stay healthy and the pod keeps Running. The throttle releases automatically once usage drops below 90% (per-push check), so the fix is freeing space or expanding the PVC (`loki-data`, Longhorn RWO supports online expansion), not restarting the pod. Keep the Loki PVC well under 90% or the whole cluster's log collection silently dies.

- **Authentik's audit trail exists in Loki only as its info log lines, so a Loki rule that shortens info retention deletes it**: Authentik writes every audit event to stdout as an info JSON line with `"event": "Created Event"` and the keys `action`, `client_ip`, `user` and `context`; query it with `{namespace="authentik", container=~"server|worker"} |= "Created Event"`. A `retention_stream` on `{log_level="info"}` cuts that history, and the Traefik access logs with it, to that stream's retention. Failed logins, `password_set` and the `*_exception` events are alerted by Authentik's own event rules in `Terraform/apps/authentik.tf` (to Discord), not by Grafana.

- **LogQL label filters after `| json` (`| ip=~"..."`) are anchored at both ends, like Prometheus matchers**: a prefix regex such as `^10\.` never matches a full IP such as `10.244.1.5`; write `10\..*` instead. Line filters (`|~`) are not anchored, which is why the same regex appears to work there.

- **AdGuard deliberately has no login of its own — do not "fix" the missing password by re-adding a user**: it cannot consume the `Remote-User` header Authentik forward-auth injects, so a second credential would be un-SSO-able. The `disable-admin-auth` init container strips the `users:` block from `AdGuardHome.yaml` on every start (AdGuard skips auth entirely when that block is absent, and does *not* re-run the install wizard). On a fresh volume the same init container writes a minimal config (listen addresses and `filters: []`), so the wizard never runs and Terraform's `adguard_list_filter` resources add every filter list. Access control therefore rests on exactly two things: the Authentik middleware on the `dns.nerine.dev` IngressRoute, and the `allow-traefik` NetworkPolicy that makes `traefik` the only namespace allowed to reach port 3000. Never add the web port to a Service such as `adguard-tailscale`: that puts the admin UI on the tailnet with no forward-auth, and serves no DoH because `tls.enabled` is false. The Terraform `gmichels/adguard` provider is unaffected — it authenticates per-request with basic auth, which AdGuard ignores when no users exist (its `/control/login` endpoint *does* return 403 in that state, but the provider does not depend on it), though the provider still refuses to start with an empty username/password, so `adguard-admin-password` stays in Bitwarden only to satisfy that check.

- **Cilium enforces NetworkPolicy by identity, which differs from vanilla expectations in three places**: (1) `ipBlock` never matches pods, and matches nodes and hostNetwork pods only because `policyCIDRMatchMode: [nodes]` is set; that setting is global, so any `ipBlock` covering `192.168.1.0/24` or `0.0.0.0/0` also admits nodes. (2) Traffic from the pod's own node (kubelet probes, hostNetwork pods there) is the `host` identity and always allowed; a hostNetwork pod on another node arrives as `remote-node`. (3) LoadBalancer traffic from outside arrives as `world` with the real client IP, while a pod calling a ClusterIP or LoadBalancer IP is translated to the backend before policy applies, so egress rules select the backend pods and their target port (for Traefik on `192.168.1.11:443`, Traefik pods on 8443). Read drops with `hubble observe --verdict DROPPED` inside the cilium-agent container of the node in question (find the pod with `kubectl -n kube-system get pods -l k8s-app=cilium -o wide`). Check every policy change with `scripts/netpol-matrix.sh`: save its TSV before and after, and diff them.

- **Cilium puts Hubble's `prometheus.io/port: 9965` annotation on the `hubble-metrics` Service, not on a pod**: the cilium-agent pod carries no scrape annotation at all unless the chart's `prometheus.enabled` is set, and Alloy's generic scrape reads only pod annotations, so Hubble metrics come from the dedicated `hubble` endpoints job in `bootstrap/observability/config/alloy.alloy`. Do not add a 9965 pod annotation to "fix" discovery: both jobs would scrape it and every `hubble_*` series would be counted twice.

- **A `Degraded` app-of-apps with every resource Synced and healthy is usually a CronJob, and the failed Job is already gone**: ArgoCD's CronJob health check reports `CronJob has not completed its last execution successfully` whenever `lastSuccessfulTime` is older than `lastScheduleTime`, which makes the whole root app Degraded. `ttlSecondsAfterFinished: 120` deletes the failed Job and its events minutes later, so `kubectl get jobs` and the event log both come back clean and the cause looks invisible — compare the *date* of `lastScheduleTime` vs `lastSuccessfulTime` across all CronJobs (`kubectl get cronjob -A`) and read the pod's logs from Loki, which outlive the Job. Do not try to infer the culprit from `Application.status.resources`: ArgoCD 3.x does not persist per-resource `health` there (every entry is nil), and the app's own `status.health` carries no message field to read. The status is genuinely recomputed each cycle, so a hard refresh, a controller restart, and patching `status.health` all fail to clear it — a successful run clears it, and `kubectl create job --from=cronjob/<name>` is enough — verified on 2026-09-21, when manual runs of `mimir-backup`, `traefik-backup` and `crowdsec-backup` each set `lastSuccessfulTime` and took `app-of-apps` back to Healthy.

- **A wedged NFS client takes out every mount to that server on the node, and the node then cannot reboot**: the Linux client keys transports per *server*, so one stuck connection to carbon hangs `/media`, `/downloads` and everything else on that node while other nodes stay fine — the symptom looks app-specific but is not. It was triggered by two things together: the `Storage` pool passing ~90% capacity, which stalls nfsd behind very slow ZFS writes (`nfs: server not responding, still trying`), and then a bulk deletion through the mergerfs union producing `NFS: server error: fileid changed`. Recovery is the trap: with `hard` mounts the pending RPCs never give up, so pods stick in `Terminating`, `talosctl reboot` stalls after stopping etcd and kubelet, and `talosctl reboot --mode powercycle` does nothing because machined is wedged on the same unmounts. Restarting `nfs-kernel-server` clears nothing on the affected node (though it is safe for healthy ones). Before resorting to a reset, try expiring the node's NFSv4 client state on the server: find its id in `/proc/fs/nfsd/clients/*/info` (match `address:` to the node, the record also names the host) and `echo expire > /proc/fs/nfsd/clients/<id>/ctl`. That forces the client to re-establish and unwedged talos-3 in seconds on 2026-09-21 without a reboot — `procs_blocked` went 36 → 0 and load 55 → 1.2. Note the server is no help in *diagnosing* it: the wedged client still renews its lease every few seconds and shows `status: confirmed`. If expiring does not clear it, the exit is a hypervisor reset — `qm reset <vmid>` on carbon — which is safe once the node is drained, since etcd stops cleanly well before the hang. Prevention is capacity discipline: keep `Storage` under 80%, and delete torrents in batches rather than hundreds at once.

- **A large Longhorn rebuild can livelock on the 8s `engine-replica-timeout`, and raising the setting does not affect engines already running**: a replica answering rebuild reads on top of live IO passes 8s, the engine logs `R/W Timeout. No response received in 8s` (`dataconn.(*Client).loop`) and marks it ERR, which schedules another rebuild, adds load, and makes the next timeout likelier — so recovery oscillates for hours instead of converging. Disk utilisation stays low throughout (11-20%, queue depth <1), which rules out saturation and is the tell that this is a timeout problem, not a throughput one. Longhorn passes the value to the engine process at launch, so patching the Setting or the `longhorn-default-setting` ConfigMap only takes effect for engines started afterwards; the message keeps saying `8s` while the Setting reads 30. Existing volumes need a detach/reattach (restart the consuming pod) to pick it up. Diagnose with the engines' `replicaModeMap`, not volume `robustness`: a volume reads `degraded` merely because a rebuild is in flight, so counting RW replicas per engine is the only way to see which volumes are actually down to one copy.

- **Break a Longhorn rebuild livelock by pausing rebuilds, not by adding capacity or restarting workloads**: when many replicas need rebuilding at once, the rebuild IO makes replicas miss `engine-replica-timeout`, the engine faults them, and each fault schedules another rebuild — so the cluster does more and more work and converges less. Setting `concurrent-replica-rebuild-per-node-limit` to `0` lets the in-flight rebuilds finish with nothing new competing, and on 2026-09-21 that took timeouts from 5-7/min to zero and single-copy volumes from 7 to 0 in three minutes, after hours of oscillation. Restore it to `1` afterwards so the remaining replicas rebuild on a quiet cluster. Check node reachability before blaming rebuild IO, though: on 2026-09-21 the replicas were missing the timeout because talos-3 held a duplicate IP and could not answer at all, and raising `engine-replica-timeout` on the IO theory changed nothing. This needs no workload downtime, unlike reloading engines, which is the other way to escape the loop and requires detaching every volume.
- **Backup coverage is split across four different mechanisms, so a CronJob that mounts no PVC is not evidence that nothing is backed up**: `media-backup` is an *orchestrator* — it lists PVCs in its namespace labelled `backup.interstellar/enabled=true` and spawns one borg Job per PVC, so its own pod spec has no volumes; `borgbackup` (utilities) backs up *logical dumps* written by `pg_dump` init containers, which is why authentik's and immich's Postgres PVCs never appear as mounts, and it also mounts `media-pvc` with `subPath: Scans` for the Pagewire scans; `games-backup` (in `pelican`) lists `pelican-k8s.io/component=data` PVCs in `pelican-servers`, starts a keyless pod `games-backup-<uuid>` on the agent's node and streams `tar` over `kubectl exec` into `borg import-tar`, so the borg key stays out of `pelican-servers`, where the chart's gateway and operator Roles read every Secret; only `observability`, `traefik` and `crowdsec` mount their PVCs directly. Check `kubectl get cronjob -A -o json` for `.status.lastSuccessfulTime` rather than reading pod specs — a job whose last success predates today failed silently, because `ttlSecondsAfterFinished: 120` deletes the failed Job before you can inspect it.

- **Alloy does not watch its config file, so an `alloy-config` edit takes effect only once the DaemonSet rolls**: the DaemonSet runs `alloy run /etc/alloy/config.alloy` with no `--config.watch`, so kubelet propagates the new file to disk while the running pipeline keeps the old one — the config looks correct in `exec ... cat` and the metric still never arrives. Reloader's `autoReloadAll` rolls the DaemonSet when the ConfigMap's data changes, so the new config lands when that rollout finishes. To apply it without a restart, send `POST /-/reload` on port 12345; the Alloy image has no `curl`, so issue it from another pod against the Alloy pod IP. Its `prometheus.relabel` step is an explicit allowlist of metric names, so any new alert querying a metric not already listed needs that name added there first, or the rule evaluates against nothing and silently sits at NoData.
- **Removing a key from the Longhorn chart's `defaultSettings` does not reset the live `Setting`**: Longhorn applies the `longhorn-default-setting` ConfigMap only for keys it contains, so a deleted key leaves the existing `Setting` CR at its old value with `status.applied: true` — the repo reads reverted while the cluster is unchanged. Verify with `kubectl -n longhorn-system get settings.longhorn.io <name> -o jsonpath='{.value}'` and patch the CR back to the default explicitly; nothing fights it once the key is gone from the ConfigMap.
- **The Longhorn chart renders its `longhorn-manager` NetworkPolicy whenever `networkPolicies.restrictInternalTraffic` is true (the default), even with `networkPolicies.enabled: false`**: that policy times out Alloy's scrape of longhorn-manager on 9500 unless Alloy is admitted, and then `longhorn_*` metrics are missing from Mimir and every Longhorn alert sits silently at NoData. Alloy gets in through `networkPolicies.metricsScrapeSources` in `bootstrap/longhorn/kustomization.yaml`, which the chart appends as a second ingress rule limited to TCP 9500. Keep that peer as narrow as Alloy pods (namespace and pod selector in one item): 9500 is also longhorn-manager's unauthenticated REST API.
- **`app-of-apps` reading `Degraded` with no message while every resource looks healthy usually means a CronJob's latest run failed**: ArgoCD v3 has a built-in CronJob health check, the app aggregates health from the full tree (`status.resourceHealthSource: appTree`), and per-resource health is not persisted in `status.resources`, so `kubectl get app -o json` shows nothing wrong and the Degraded survives controller and Redis restarts. On 2026-09-22 failed backup runs held it Degraded for 15h; it went Healthy one second after `home-backup` next succeeded. Read the real per-node health with `kubectl -n argocd exec argocd-application-controller-0 -- argocd app get app-of-apps --core --app-namespace argocd -o tree=detailed` — core mode uses the pod's service account, so it works although admin login is disabled. A failed CronJob run is cleared by a successful one, e.g. `kubectl create job --from=cronjob/<name>`.
- **Reloader runs with `autoReloadAll`, so a data change to a ConfigMap or Secret rolls every Deployment, StatefulSet and DaemonSet that references it, and a comment-only edit to a `configMapGenerator` file counts**: the edit changes the ConfigMap's data and rolls every consumer not excluded below. Treat every file listed in a `configMapGenerator` as deployed content, not source, as with Ansible `content:` blocks. A roll of sonarr, radarr, prowlarr or bazarr can race the `Terraform Apps` CI job, whose plan reads the *arr APIs over port-forwards and then fails with `EOF` on `localhost:8989`/`7878`/`6767`; re-run it once the pods are Ready, and check pod age before assuming a change is at fault. Opt a workload out with `reloader.stakater.com/auto: "false"` on its `metadata.annotations`, as qbittorrent and jellyfin do; restart those by hand at a quiet time. `Kubernetes/bootstrap/reloader/kustomization.yaml` also excludes Jobs and CronJobs, because on reload Reloader recreates a Job and fires a CronJob run, which would kill or start a borg backup, and the `kube-system`, `tailscale` and `pelican-servers` namespaces: Talos owns `kube-system` (CoreDNS hot-reloads its Corefile), each Tailscale proxy StatefulSet mounts its own state Secret (`TS_KUBE_SECRET=$(POD_NAME)`), which tailscaled rewrites on every start, so reloading it loops forever, and the pelican-k8s operator owns the `pelican-servers` StatefulSets and the ConfigMap/Secrets they mount. Give any new workload that writes to a ConfigMap or Secret it also mounts the opt-out annotation, or it loops the same way. Chart workloads that already carry `checksum/*` pod-template annotations (crowdsec, authentik and its Postgres, argocd, node-feature-discovery) roll twice on a chart config change, once from Reloader and once when the new checksum is applied (by the Terraform apply for argocd, by ArgoCD for the rest); that is expected and harmless. crowdsec-appsec rolls surge-first (`RollingUpdate`, `maxUnavailable: 0`, readiness on the WAF port 7422) and its old pod sleeps 5 s in `preStop` before SIGTERM, so a roll does not leave the bouncer without a backend; an eviction (node drain, descheduler) or an in-place container restart, such as an OOM kill, still leaves a window of 403s, because the Deployment has one replica and no PodDisruptionBudget.
- **A Longhorn volume faults in a loop when its last healthy replica disagrees with the volume on `revisionCounterDisabled`**: the engine logs `Revision Counter Disabled setting mismatch at engine true, replica tcp://...: false, mark this replica as ERR`, rejects the only good copy, hits `no backend available`, dies, and auto-salvage restarts the cycle, so the volume never attaches. Older replicas can still carry `false` after the setting became `true`; that is harmless while newer replicas carry the load and surfaces only when they are all lost, as on 2026-10-02 when two rolling node reboots left talos-2's old replicas as the sole survivors of `adguard-data` and `sonarr-config`. Find mixed volumes with `kubectl -n longhorn-system get replicas.longhorn.io -o json | jq` grouped by `spec.volumeName` over `spec.revisionCounterDisabled`; fix by patching the surviving replica's `spec.revisionCounterDisabled` to match the volume, which changes only a startup flag and leaves the data untouched.
- **Longhorn gives disk space back only when told to: trim a volume after its data shrinks, and delete orphans after removing a volume or losing a node**: ext4 never reports freed blocks, so a replica keeps its peak size (on 2026-12-02 `loki-data` held 10.2 GiB for 0.3 GB of files, `jellyfin-config` 13.2 GiB for 5.3 GB), and there is deliberately no `filesystem-trim` RecurringJob. After a cleanup that frees a lot inside a volume, trim it while it is attached: Longhorn UI → Volume → Trim Filesystem, or `kubectl -n longhorn-system port-forward svc/longhorn-frontend 19580:80` and `curl -X POST 'localhost:19580/v1/volumes/<pv-name>?action=trimFilesystem'` (a port-forward to `longhorn-backend:9500` hangs, because the manager NetworkPolicy admits only Alloy). `removeSnapshotsDuringFilesystemTrim` lets the trim reach system snapshots too; it stops at a user-created snapshot, so delete stale ones such as `jellyfin-pre12` first. Replica directories that no replica uses (left by a deleted volume, or by a rebuild after a node failure) become `orphans.longhorn.io` and stay on disk forever, because `orphanResourceAutoDeletion` is deliberately unset; on 2026-12-02 talos-3 held 9 of them (~16 GB). List them with `kubectl -n longhorn-system get orphans.longhorn.io` and `kubectl delete` each one: that removes its directory immediately. Neither step changes the scheduling limit, which counts PVC sizes, not data.
- **Longhorn `instance-manager` PodDisruptionBudgets can stay at 0 allowed disruptions after every volume is detached, even with `node-drain-policy` set to `always-allow`, so `kubectl drain` hangs**: `kubectl drain --disable-eviction` (it deletes pods instead of evicting them) gets past the PDBs, and is safe only once every Longhorn-backed workload is scaled to 0. Set `node-drain-policy` back to `block-if-contains-last-replica` afterwards.
- **CrowdSec can ban the home public IP, which locks every device at home out of every `*.nerine.dev` site, and the `192.168.1.0/24` whitelist cannot prevent it**: a LAN device that resolves the public A record (any client on tailnet DNS does) goes out to the router and back through its hairpin NAT, which rewrites the source to the WAN address, so Traefik and CrowdSec see the home IP rather than `192.168.1.x`. On 2026-10-05 a single Jellyfin page load — 52 extension-less `/Items/<id>/Images/...` requests in 6s — tripped `crowdsecurity/http-crawl-non_statics`, and the bouncer answered every host with an empty-body 403. The `local/home-ip` postoverflow whitelist in `crowdsec/values.yaml` resolves `nerine.dev` with `LookupHost` when a scenario overflows, so the dynamic IP stays out of git. Lift a ban with `cscli decisions delete --ip <ip>` in the LAPI pod or at `bans.nerine.dev` (admins only); the bouncer polls in stream mode, so the 403 lingers for a few seconds after the delete.
- **CrowdSec AppSec memory scales with concurrent request bodies, and an AppSec OOM turns into 403s for every external visitor**: the Traefik bouncer forwards up to `crowdsecAppsecBodyLimit` (default 10 MB) of each body to AppSec, and the first in-flight 10 MB body lifts its RSS from an idle 42 MiB to ~210-230 MiB while each further concurrent body adds only ~15-40 MiB (6 parallel uploads peaked at 317 MiB). At 500m CPU it was also throttled and took 0.61 s per 10 MB body, against 0.30 s with 2 CPUs. Under a 256Mi limit 4 parallel uploads OOM-kill it (measured 2026-10-06), and while it restarts the bouncer logs `appsecQuery:unreachable` and returns 403, because `crowdsecAppsecFailureBlock` defaults to true. LAN clients that resolve `*.nerine.dev` to the public IP arrive hairpinned from the WAN address, so they are inspected too. Watch `process_resident_memory_bytes` on the pod's `:6060/metrics`: `container_memory_max_usage_bytes` only records the peak since the last restart.
- **HTTP/3 on `websecure` is off because it made uploads slower, not faster**: on 2026-10-06 Chrome on home WiFi uploaded the same 50 MB body through the same router at 181 Mbit/s over HTTP/2 and 69-76 Mbit/s over HTTP/3, and every WebUI upload used HTTP/3 because Traefik advertised it. QUIC also cost Traefik ~15x the CPU per byte (1.6 Gbit/s ceiling vs 4.1 Gbit/s for HTTP/2 from carbon), since Go 1.25+ sizes `GOMAXPROCS` to the 1-CPU limit (`go_sched_gomaxprocs_threads 1`), so the pod never shows CFS throttling while it sits at its ceiling. The Mercusys router's per-client UDP drops (root `AGENTS.md`) are a further reason to keep QUIC off. Measuring QUIC with curl needs several parallel clients: one ngtcp2 client saturates a core at ~850 Mbit/s and looks like a server limit.
- **Stock `crowdsecurity/http-dos-random-uri` bans ordinary Jellyfin users, because a bare numeric ID passes its "random URI" test**: the scenario counts GETs whose last path segment is 6 characters with `Upper(x) == x`, which every 6-digit number satisfies. Jellyfin Enhanced fetches `/JellyfinEnhanced/{jellyseerr,tmdb}/movie/<tmdb-id>` for each poster while scrolling, so one person browsing the library passes the 30-event bucket in seconds and loses access for 4h (first seen 2026-10-06). The `local/jellyfin-enhanced-whitelist` parser in `Kubernetes/bootstrap/crowdsec/values.yaml` drops those paths at `s02-enrich`, before any scenario counts them. When a new client-side plugin causes bans, check `cscli alerts inspect <id> -d` for the `target_uri` pattern before blaming the visitor.
- **CrowdSec agent and appsec pods restart without re-registering, through `bootstrap/crowdsec/register-once-patch.yaml`**: a pod keeps its name across a node reboot and reruns init containers, and LAPI rejects a known name with `403 user already exist`, so the chart's script would crash-loop the pod (reported as `Unknown`) after every reboot, undrained or not. The patch reuses the credentials in the `emptyDir`, which survives reboots. A chart bump that changes the script fails `kustomize build` on the patch's `test` op: port the patch to the new script. To rerun init containers without rebooting, kill the sandbox: `talosctl -e <ip> -n <ip> restart --namespace cri crowdsec/<pod>`.
- **CrowdSec agent and appsec pods refresh hub items only when their container starts, and only because `/etc/crowdsec/hub` and `/var/lib/crowdsec/data` are `emptyDir` mounts** (`bootstrap/crowdsec/values.yaml`): the image's `/docker_start.sh` runs `cscli hub update` only when the index file sits on a mounted volume and `cscli hub upgrade` only when the data directory does; without the mounts it logs `Skipping hub update, index file is not in a volume` and installs `COLLECTIONS` at the versions baked in at image build. A new pod starts with empty volumes and always fetches the index; the `crowdsec-hub-refresh` CronJob rolls both workloads weekly for that reason; a failed run keeps `app-of-apps` Degraded until the next weekly run succeeds and no alert covers it, so clear it with `kubectl -n crowdsec create job --from=cronjob/crowdsec-hub-refresh manual-refresh`. A container restart in the same pod (OOM kill, node reboot) keeps both volumes and fetches the index only when it is older than 24 h (`Skipping hub update, index file is recent`). A failed hub fetch is swallowed (`|| true`) and the pod runs what it has until its next start, so judge a refresh by `kubectl -n crowdsec exec deploy/crowdsec-appsec -- stat -c %y /etc/crowdsec/hub/.index.json`, not by the pod being Ready.
- **`cs_alerts` and `cs_active_decisions` are gauges, not counters**: `cs_alerts` counts the alerts currently stored in the LAPI database and `cs_active_decisions` the bans in force, so both drop whenever LAPI flushes old alerts or decisions expire. `increase()` or `rate()` on them reads each drop as a counter reset and invents spikes; plot them with `sum by (...)` as they are. `cs_appsec_block_total` is the counter to rate.
- **Prowlarr's native FlareSolverr proxy (tag 1 → Byparr) is enough for Cloudflare-fronted indexers, because Prowlarr keeps the solved `cf_clearance` per indexer for 30 days**: `HttpIndexerBase` stores the request's cookies with `UpdateCookies(request.HttpRequest.Cookies, DateTime.Now.AddDays(30))` after every non-challenge fetch (`src/NzbDrone.Core/Indexers/HttpIndexerBase.cs:710`), so after one solve, searches reach the site directly without launching a Byparr browser (0 launches across 12 searches on 2026-11-05). The 30 days slide, because each successful search rewrites them, and when they do lapse, or Cloudflare rejects the clearance sooner, the FlareSolverr interceptor (`src/NzbDrone.Core/IndexerProxies/FlareSolverr/FlareSolverr.cs`, `PostResponse`) re-solves that one request through Byparr and the new cookies are stored again: one browser launch, not a failed search, unless Byparr is down. The solved user agent is cached only in memory (`src/NzbDrone.Core/IndexerProxies/FlareSolverr/FlareSolverr.cs:74`), so expect one re-solve per indexer after every Prowlarr restart. Before adding a custom Byparr proxy or Cardigann definitions to fix a Cloudflare block, check that the native indexer actually fails.
- **Sonarr's `Season Pack` custom format scores 2000 and WEB-DL/WEBRip share one quality group per resolution on purpose — a workaround for Sonarr v4, not a mistake to revert to the guide**: v4 grabs the best-ranked release and skips anything overlapping it, so one higher-scored single pushed a live pack out, and it rejects a pack for a part-filled season unless the pack upgrades every episode on disk; the result was seasons stuck with gaps (Grey's Anatomy S06-S08, 2026-11). The full reasoning sits beside the values in `apps/recyclarr/configs/sonarr.yaml`. Sonarr v5's Season Pack Upgrade = `Any` fixes this at the source: when moving to stable v5, set that in Sonarr and return the score toward the guide's 10.
- **A root process that writes into the media trees must hand files to the media group, or Radarr/Sonarr cannot delete them**: unlinking needs write on the *directory*, so one root-owned `755` folder under `Movies/` aborts a Radarr bulk delete. On 2026-11-23 a folder uploaded through copyparty (`0:1000 2755`) stopped a bulk delete at `folder.jpg` and left 16 movies' files on disk. copyparty (root) therefore sets `uid`/`gid` 1000, `chmod-f: 664` and `chmod-d: 775` in `apps/copyparty/copyparty.conf`. `2775` there would not set setgid, because mkdir(2) drops that digit; new folders inherit it from `Movies`/`TVShows`. Jellyfin (root, saves artwork/NFO next to media) starts under `umask 002` through its container `command`. Audit from the copyparty pod: `find /media/Movies /media/TVShows /downloads \( ! -group 1000 -o ! -perm -020 \) ! -type l ! -name '.nfs*'`.
- **`pelican-servers` belongs to the Pelican panel, not git**: everything there except the chart's own objects is created at runtime by the panel through pelican-k8s, plus the nightly `games-backup-<uuid>` pods, which `games-backup` deletes after each run. ArgoCD leaves those objects alone only because annotation tracking does not mark them, so keep them out of git. The namespace and both pelican-k8s CRDs carry `Prune=false`, because deleting either deletes every game volume (`deletionPolicy: Delete`). Reloader and the descheduler skip the namespace.
- **`games.nerine.dev` carries both the Pelican panel and the pelican-k8s gateway, split by path in `Kubernetes/apps/pelican-panel/ingress.yaml`**: the gateway owns `/api/servers`, `/api/system`, `/api/update`, `/api/transfers`, `/api/diagnostics`, `/api/backups`, `/api/deauthorize-user`, `/upload/file`, `/download/file` and `/download/backup`; everything else goes to the panel. The priority-300 bypass routes skip Authentik only for a pod-CIDR `ClientIP` on server-side paths, and they exclude exactly `^/api/servers/[^/]+/ws$` (the browser websocket), never the whole `/ws` prefix, because the panel itself calls `POST /api/servers/{uuid}/ws/deny`. A new gateway path missing from the priority-200 route lands on the panel and breaks that feature silently. If the pod CIDR changes, update the bypass, `TRUSTED_PROXIES` and the CrowdSec `clientTrustedIPs` together.
- **Game UDP ports work only while Cilium runs `loadBalancer.mode: dsr`**: the pelican-k8s operator's per-game NetworkPolicy admits game ports only from `ipBlock 0.0.0.0/0`, which Cilium maps to the `world` identity. Under `hybrid` or `snat`, UDP forwarded from the L2-announcing node to a pod on another node arrives from a node IP (`remote-node`), so the policy drops it and the real client IP is lost. TCP keeps working, so it looks like a game bug. L2 Leases are per Service, so the game Services sharing `.13` can be answered by different nodes; that is harmless only because games use `externalTrafficPolicy: Cluster` with DSR.
- **Cilium's L2 docs call `externalTrafficPolicy: Local` unsupported, yet `.11`/`.12` rely on it**: in the 1.20.5 source (`pkg/l2announcer`, `hasLocalBackends`) a node joins a Service's Lease election only while it has a live local backend, so only the Traefik or AdGuard pod's node answers ARP and client IPs are kept. Re-verify on every Cilium bump: the `holderIdentity` of `kubectl -n kube-system get lease cilium-l2announce-<ns>.<svc>` (dot between namespace and name) must be the pod's node.
- **LB-IPAM removes a Service's IP from status as soon as no enabled pool with a matching `serviceSelector` covers it** (`stripOrImportIngresses`), and the IP leaves the network with it: deleting, shrinking or re-selecting a pool in `bootstrap/cilium-lb/` takes `.11`/`.12` offline, and editing a pool can reassign IPs (cilium/cilium#40358).
- **Pelican bootstraps itself through the `pelican-sync` sidecar, except allocations and eggs, and syncs the Root Admin and `VIP` roles**: a sidecar in `apps/pelican-panel/deployment.yaml` runs `apps/pelican-panel/scripts/pelican-sync.php` every 60 s. It ensures the node `pelican-k8s` (matched by name or by fqdn `games.nerine.dev`); memory, disk and CPU limits are set only when it creates the node, so Admin > Nodes edits stick, while FQDN, scheme, behind-proxy and connect port are reset to git's values. It copies the node token into Secret `pelican-gateway-token`, which is in git with no data on purpose because the sidecar may only get and patch it, never create it; a "reset token" in the panel reaches the gateway within a minute through Reloader. It grants or revokes Root Admin so the panel's Root Admins match the active members of Authentik `admins`, matched on the Authentik uid that Pelican stores in `users.oauth.authentik` (the OIDC `sub`). It never matches on email, because a panel user can edit their own. So the owner signs in once with Google and is admin within a minute. It changes nothing on an Authentik error or an empty group and never revokes the last Root Admin. The sidecar also keeps a role `VIP` with exactly six permissions (`viewList server`, `create server`, `viewList egg`, `view egg`, `create egg`, `import egg`; the list is `VIP_PERMISSIONS` in the script, and a permission or node-scope change in Admin > Roles is reset within a minute; renaming the role is not, because the sidecar then creates a new `VIP` and the renamed role keeps its permissions and members) and gives it to the active members of Authentik `vips`, matched on the same uid. An empty `vips` revokes it from everyone; an Authentik error or unexpected reply changes nothing. VIPs create servers in Admin > Servers > Create and own them in the client panel (console, files, power, startup variables, image among the egg's images, rename, reinstall, subusers), while every edit or delete page for servers, eggs, nodes, users, roles, settings and plugins returns 403. Accepted side effects on panel v1.0.0-rc.4 (re-check them and the permission set on any panel bump): `create server` also opens Admin > Backups (list, download and create-from-backup for every backup on the node, no delete); the create form's owner picker lists every user's email and accepts any owner; the create form accepts a custom image, docker labels and mounts; `import egg` overwrites an egg with the same UUID and allows update-from-URL on any egg; the client panel lists every server on the node by name, though only owned or shared ones open. The role is unscoped, so it covers any future node. Removing someone from `vips` leaves them the servers they own. A VIP adding a subuser by an email with no panel account creates an unlinked account that blocks that person's Google sign-in, so add people as subusers only after their first sign-in. `OAUTH_AUTHENTIK_SHOULD_LINK_MISSING_USERS` is `false`: with linking on, an account that took an admin's email before that admin's first sign-in would receive the admin's Authentik identity and then Root Admin. So an account exists only through a first Google sign-in, and an account created any other way (`p:user:make`, Admin > Users) with someone's email makes that person's sign-in fail with "No linked User found". The way out is deleting that unlinked account in Admin > Users (or with `php artisan tinker` when no admin can sign in), so the next Google sign-in creates a linked one. List unlinked accounts with `kubectl -n pelican exec deploy/pelican-panel -c panel -- php artisan tinker --execute='echo App\Models\User::all()->filter(fn($u)=>empty($u->oauth["authentik"]))->pluck("email");'`. Each pass also sets `is_managed_externally` on every user, which locks email and username in the profile from the first pass after an account is created, so squatting a future user's email (which would block that person's first sign-in) is possible only in that first minute, hides the delete-account button (an admin deletes accounts in Admin > Users), and turns the "Managed externally" toggle in Admin > Users back on within a minute. There are no Bitwarden or artisan steps. Still by hand: the game allocations `192.168.1.13:25565-25600` on that node (Admin > Nodes > Allocations) and eggs (Admin > Eggs > Import), which a VIP can import too. Break-glass, when the sidecar cannot grant: the person signs in with Google first, then `kubectl -n pelican exec deploy/pelican-panel -c panel -- php artisan tinker --execute='App\Models\User::whereEmail("<google email>")->firstOrFail()->assignRole(App\Models\Role::getRootAdmin());'`; a working sidecar revokes it again unless that person is in `admins` or is the last Root Admin. Logs: `kubectl -n pelican logs deploy/pelican-panel -c pelican-sync`, one line per change; an error prints once and `<section>: recovered` when it clears.
- **The Pelican image keeps Laravel's file cache inside each container (`/var/www/html/storage/framework/cache`, not on `/pelican-data`), and spatie/laravel-permission caches role permissions there for 24 h**: a role or permission change made in one container (the `pelican-sync` sidecar) stays invisible to the other until both mount the shared `laravel-cache` emptyDir at that path in `apps/pelican-panel/deployment.yaml`; reproduced on the rc.4 image on 2026-12-01. User-to-role assignment is not cached; keep the mount on both containers or `VIP` permission resets take up to a day to reach the panel.
- **pelican-k8s storage and IP placement**: the chart's default `scratch.type: Ephemeral` gives every agent pod a second Longhorn PVC as large as the game PVC (times 3 replicas), so scratch is `EmptyDir` (5 GiB), and local Pelican backups vanish when the agent pod moves; that is expected (off-site copies come from `games-backup`). Each game PVC is the panel disk + 10%, and disk `0` requests 22Gi. The upload size limit lives in two places that must agree: the agent enforces `agent.uploadLimitMiB` in `apps/pelican-k8s/values.yaml` (chart default 100 MiB, so a larger node `upload_size` alone still rejects big files), and the panel's file manager checks the node's `upload_size`, which `pelican-sync.php` sets only when it creates the node; both are 1 TiB (effectively unlimited). Nothing caps game storage or memory on purpose (one node, trusted users): no ResourceQuota, and the node limits are 0 (unlimited). Longhorn schedules a replica only while the disk's scheduled total (PVC size, not data written) plus the new volume stays under (max − reserved) × `storageOverProvisioningPercentage`; otherwise the volume sits `faulted` with `ReplicaSchedulingFailure: insufficient storage` and the agent pod hangs in `Init` with `FailedAttachVolume` (the first Valheim server on 2026-12-02, at 100%). Check `storageScheduled` against that limit in `kubectl -n longhorn-system get nodes.longhorn.io -o yaml` before giving a server a big disk. `192.168.1.13` sits in the Cilium pool `games-pool`, which selects only namespace `pelican-servers` (and `cluster-pool` excludes that namespace); game Services request it through the operator's `lbipam.cilium.io/ips` annotation and share it under `lbipam.cilium.io/sharing-key` `pelican-192.168.1.13`. A LoadBalancer Service elsewhere never gets it, and a game allocation on any other IP stays `<pending>`. A manual test workload in `pelican-servers` gets no traffic without its own NetworkPolicy, because the chart's `default-deny` covers the namespace; a missing policy looks like an L2 or DSR failure.
- **A local Traefik plugin that fails to load disables every plugin, and every router that uses a plugin middleware then answers 404**: on a load error Traefik logs `Plugins are disabled because an error has occurred` and starts with no plugin at all, so `crowdsec-bouncer` goes too and no router on `public-chain` or `streaming-chain` is built, which is nearly every host. The `authentik-challenge` plugin (`Kubernetes/bootstrap/traefik/plugins/authentik-challenge/`, mounted from the `traefik-plugin-authentik-challenge` ConfigMap, used by the `authentik` chain) is interpreted by Yaegi at startup, so a Go error, a missing `.traefik.yml` field (`displayName`, `summary`, `testData`) or a Yaegi change in a new Traefik version all trigger it. Run `./scripts/test-traefik-plugin.sh` (needs Go on PATH, e.g. `mise x go@latest -- ./scripts/test-traefik-plugin.sh`) before pushing a plugin change or a Traefik bump; it loads the plugin in the image the chart renders, and CI runs it too. After the rollout, `kubectl -n traefik logs deploy/traefik | grep -i plugins` must show `Plugins loaded`. The plugin answers a non-browser request without credentials with `401` rather than a `302` redirect, and CrowdSec's `LePresidente/http-generic-401-bf` (from `crowdsecurity/base-http-scenarios`) counts `POST` + `401` per source IP, so a ban from that scenario on a host behind the `authentik` chain means a non-browser client POSTed repeatedly without preemptive Basic credentials; make the client send them on the first request.
- **Deleting `serviceAccountName` from a manifest does not reset a live Deployment, because the API server refills it from the deprecated `serviceAccount` field**: ArgoCD's client-side apply removes only fields recorded in `last-applied-configuration`, and `serviceAccount` never is, so it keeps the old name and the next rollout fails with `error looking up service account ...: not found` (Pagewire, 2026-12-11, after its ServiceAccount was pruned; `Recreate` had already stopped the old pod). When a workload drops its own ServiceAccount, remove both fields live in one JSON patch: `kubectl patch deploy <name> --type=json -p '[{"op":"remove","path":"/spec/template/spec/serviceAccount"},{"op":"remove","path":"/spec/template/spec/serviceAccountName"}]'`.
- **Immich keeps its job queues only in the `redis` sidecar of the `immich` pod, which has no volume, so any restart of that pod drops every queued job**: a resource or image change in `apps/immich/deployment.yaml` while a big job runs (smart search, face detection, a metadata refresh) empties the queues with no error, and the Jobs page then shows nothing waiting. Data is safe; requeue with "Missing" in Administration > Jobs (seen 2026-12-20, 11k smart-search jobs). A job started with "All" has to be started again by hand, because "Missing" skips assets that already have a result. The `immich-ml` pod keeps no queue and can restart freely.
- **subtitle-sync keeps its models on NFS (`/media/.subtitle-sync`), because a 4 GB write to talos-1's system disk starved etcd**. The transcript is only a timing reference and must never leave the worker process: not in a response, a log or a file. List the subtitles it left alone in Loki (kept 30 days) with `{namespace="media", app="subtitle-sync"} | json | msg="skipped"`, and problems with `| json | level=~"WARNING|ERROR"`; the reason `no improvement` mostly means the file was already in sync. It no longer calls LAPSE, which stays deployed only for a quick rollback.
- **Changing a `containerPort` that is declared for both TCP and UDP collapses the pair into one live entry while ArgoCD still reports Synced**: client-side apply merges `ports` by `containerPort` alone, so moving qBittorrent from 6881 to 49016 left a single `bittorrent-tcp` entry with protocol UDP (2026-12-29). A Service with a named `targetPort` then gets an EndpointSlice with no ports, and Cilium never announces its LoadBalancer IP. Point Services for such ports at the number, and check the `PORTS` column of `kubectl get endpointslice`.

## Lint validation

Run `scripts/lint-kubernetes.sh` after changes — it builds with kustomize and runs kube-linter. CI runs the same check on PRs touching `Kubernetes/`.

## Emergency Recovery

### Longhorn volume in `emergency_ro` (read-only filesystem)

**Never delete the PVC as a first step.** The filesystem is locked read-only by the kernel to prevent further damage, but the data is still readable. Deleting the PVC destroys the only copy of the data.

**Correct recovery sequence:**

1. **Scale the StatefulSet/Deployment to `0`** — this releases the mount so the volume can be manipulated safely
2. **Wait for Longhorn to detach the volume** — check `kubectl get volume -n longhorn-system <volume-name>`, wait for `status.state: detached`
3. **Attach the volume to a node** — `kubectl patch volume -n longhorn-system <volume-name> --type=merge -p '{"spec":{"nodeID":"<node>"}}'`
4. **Copy data to safety** — run a privileged pod on that node mounting the raw block device read-only, `cp -a` everything to a safe location (another PVC, NFS share, or temporary location)
5. **Attempt repair** — install `e2fsprogs` in the pod and run `e2fsck -y /dev/longhorn/<volume-name>`
6. **If fsck succeeds**, scale the app back up — Kubernetes will re-mount the volume read-write
7. **Only if fsck fails and data is confirmed lost**, then delete the PVC and let the StatefulSet recreate it

**Alternative: use Longhorn snapshots.** Before any destructive action, check `kubectl get snapshot -n longhorn-system -l longhornvolume=<volume-name>` — if a recent healthy snapshot exists, revert to it (`kubectl patch volume -n longhorn-system <volume-name> --type=merge -p '{"spec":{"snapshot":"<snapshot-name>"}}'`), then re-attach.
