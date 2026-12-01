# Terraform Conventions

## Directory Structure

- `Terraform/` — Main infrastructure: cluster provisioning, cloud resources, DNS, secrets, CI integration
- `Terraform/apps/` — App-level configuration via dedicated providers (Sonarr, Radarr, AdGuard, Authentik)

Each directory is a separate Terraform root with its own backend and state.

## State Backends

- **Main** (`Terraform/`): OCI Object Storage — `backend "oci"` with key `interstellar/terraform.tfstate`
- **Apps** (`Terraform/apps/`): Kubernetes secret — `backend "kubernetes"` in `default` namespace

Bootstrap requires two-phase init: `terraform init -backend=false && terraform apply`, then `terraform init -migrate-state`.

## Secrets Management

Three patterns, all using `bitwarden-secrets_secret`:

### Generated secrets (Terraform creates and owns the value)

```hcl
resource "random_password" "example" {
  length  = 32
  special = false
}

resource "bitwarden-secrets_secret" "example" {
  key        = "example-password"
  value      = random_password.example.result
  project_id = local.bitwarden_generated_project_id
  note       = "Description. Managed by Terraform."
}
```

### App-extracted secrets (pod sidecar updates after initial placeholder)

```hcl
resource "bitwarden-secrets_secret" "sonarr_api_key" {
  key        = "sonarr-api-key"
  value      = "placeholder-will-be-set-by-app"
  project_id = local.bitwarden_generated_project_id
  note       = "Sonarr API key. Initially placeholder, updated by api-extractor sidecar. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}
```

### User-managed secrets (must be filled manually in Bitwarden)

```hcl
resource "bitwarden-secrets_secret" "example_manual" {
  key        = "example-manual-secret"
  value      = ""
  project_id = local.bitwarden_project_id    # Note: manual project, not generated
  note       = "Fill manually in Bitwarden. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
    postcondition {
      condition     = self.value != ""
      error_message = "Secret 'example-manual-secret' is empty. Please fill it in Bitwarden."
    }
  }
}
```

**Key distinctions:**

- `local.bitwarden_generated_project_id` → auto-generated secrets (Terraform or app-managed)
- `local.bitwarden_project_id` → user-managed secrets (manual entry required)
- `lifecycle { ignore_changes = [value] }` on anything where the value changes outside Terraform
- `postcondition` on user-managed secrets to fail early if empty

## Naming

- **Resources**: `kebab-case` (`interstellar-vcn`, `oracle-compute-vnic`)
- **Locals**: `snake_case` (`talos_node_names`, `bitwarden_generated_project_id`)
- **Bitwarden keys**: `kebab-case` (`sonarr-api-key`, `crowdsec-api-key`)
- **Variables**: `snake_case` with descriptive `description` field

## Variables

### Main (`variables.tf`)

Infrastructure config: Proxmox endpoint, cluster VIP, node map (vmid/vcpus/memory/gpu), Talos extensions, domain, Bitwarden token.

### Apps (`apps/variables.tf`)

Two variable categories kept separate:

- **Cluster-internal URLs**: K8s service DNS names (`http://sonarr.media.svc.cluster.local:8989`) — used in app-to-app config
- **Provider URLs**: How Terraform reaches apps (`http://localhost:8989` via port-forward, overridden with `TF_VAR_*` in CI) — used in provider blocks

## Provider Authentication

Providers authenticate via Bitwarden secrets read at plan time:

```hcl
provider "sonarr" {
  url     = var.sonarr_provider_url
  api_key = data.bitwarden-secrets_secret.sonarr_api_key.value
}
```

The `data.bitwarden-secrets_secret` data sources read live values from Bitwarden — these are the API keys that pod sidecars extract and update.

## Resource Patterns

### Conditional resources (dynamic blocks)

```hcl
dynamic "ingress_security_rules" {
  for_each = var.proxy_public_access ? [1] : []
  content { ... }
}
```

### For-each over node map

```hcl
resource "proxmox_virtual_environment_vm" "talos" {
  for_each = var.nodes
  name     = each.key
  ...
}
```

### OIDC app registration (Authentik → Bitwarden → ExternalSecret → Pod)

```hcl
resource "authentik_provider_oauth2" "app" {
  name      = "App"
  client_id = "app"
  ...
}

resource "bitwarden-secrets_secret" "app_client_id" {
  key        = "authentik-app-client-id"
  value      = authentik_provider_oauth2.app.client_id
  project_id = local.bitwarden_generated_project_id
}
```

## Lint & CI

```bash
scripts/lint-terraform.sh    # tflint --init && tflint
cd Terraform && terraform plan
```

CI runs `terraform plan` on PRs touching `Terraform/` (not `Terraform/apps/`). Apps Terraform has a separate workflow triggered by `Terraform/apps/**`.

## Key Gotchas

- **`talos_machine` (provider 0.12.0) reports every successful OS upgrade as failed after a 15-minute wait unless TCP keepalive is shortened**: on the v1.13.9 → v1.14.1 rollout each node rebooted into the new version, committed it (`removing fallback entry` in dmesg) and was Ready within a minute, yet the provider's reboot tracker never saw its expected event and returned `waiting for node after reboot: reboot sequence completed; timeout`. The deferred uncordon still ran and Terraform moved on to the next node, so the rollout itself is correct but takes ~20 minutes per node and ends with exit 1 — a Renovate-driven CI apply will go red. State keeps the new `image`; the config re-apply the error cut short (install image tag) shows up as an in-place `talos_machine` change on the next plan and applies without a reboot. Cause: Talos stops `ext-tailscale` (`stopServicesForUpgrade`) ~10s before `apid`, so over a Tailscale endpoint apid's FIN never reaches the client, and the tracker's receive-only event stream sits half-open; Talos' client leaves TCP keepalive at the kernel default (7200s) and sets no gRPC keepalive, so nothing notices before the 15m wait expires. The CI apply job shortens `net.ipv4.tcp_keepalive_*` to fail the dead stream in ~60s; a local apply needs the same `sudo sysctl -w net.ipv4.tcp_keepalive_time=30 net.ipv4.tcp_keepalive_intvl=10 net.ipv4.tcp_keepalive_probes=3` first. Upstream fixed it in Talos machinery v1.14.1 (`bf31b2811`, explicit 30s/10s keepalive), which provider 0.12.0 predates; remove the workaround once the provider picks that up.
- **Swapping the Talos ISO leaves a pending `boot: order=scsi0;ide0` on every VM**: Proxmox appends the re-attached CD-ROM to the boot order as a *pending* change, so a `boot_order = ["scsi0"]` config then plans a VM update to undo it — and the bpg provider's default `reboot_after_update = true` can turn that into an undrained reboot of all three nodes at once. `boot_order` therefore lists `ide0` second, matching what Proxmox does; disk still boots first.
- **`lifecycle.ignore_changes` on a VM's `cdrom` silently rots the ISO reference**: `file_name` embeds `talos_version` and `proxmox_download_file` replaces the ISO in place on a bump, so ignoring `cdrom` leaves every VM pointing at a filename that no longer exists. Proxmox only rejects that at boot, so the whole cluster fails to start on the next reboot — weeks after the upgrade, with nothing linking cause to effect. `cdrom` is deliberately absent from the ignore list now; do not re-add it.
- **Adding or removing any PCIe device renumbers IOMMU groups and breaks GPU passthrough on next boot**: `/etc/pve/mapping/pci.cfg` pins `iommugroup`, and `qm start` then fails with `PCI device mapping invalid (hardware probably changed): 'iommugroup' does not match for 'gpu' (34 != 32)`. Installing one NVMe moved the Arc GPU from group 32 to 34. The mapping is *not* managed by Terraform (the VM only references it via `hostpci.mapping`), and codifying the group number would make Terraform fight the hardware instead — after a change the plan would want to restore the stale value. Check `readlink -f /sys/bus/pci/devices/<addr>/iommu_group` and update the mapping by hand after any PCIe change; only talos-1 is affected, since it is the only VM with passthrough.
- **`rejectBlocklistedTorrentHashesWhileGrabbing` is a Prowlarr setting, not a Sonarr/Radarr one**: `sync_level = "fullSync"` rebuilds every synced indexer from Prowlarr's definition, so a value set on the *arr side (UI or API) is reverted on the next sync. The switch lives on the Prowlarr application as `syncRejectBlocklistedTorrentHashesWhileGrabbing`, which `devopsarr/prowlarr` 3.2.1 does not expose — `terraform_data.prowlarr_reject_blocklisted_hashes` in `apps/servarr.tf` sets it over the API. A `prowlarr_application` update sends only the fields the provider knows and resets the rest to defaults, so that resource has to re-run after any application change. Without it, decluttarr removes a stalled torrent and Sonarr immediately re-grabs the identical hash under a different release title.
- **`talosctl upgrade` transiently crash-loops kubelet on every node carrying `shutdownGracePeriodByPodPriority`**: on first boot Talos starts kubelet with stock defaults (`shutdownGracePeriod: 30s`) before the machine config converges, so kubelet fails validation with `Cannot specify both shutdownGracePeriodByPodPriority and shutdownGracePeriod at the same time` and restarts for ~30s until the config lands. This looks identical to the incident that downed the cluster but is self-healing — wait for `Aborting restart sequence` followed by a clean start, and only intervene if the node does not reach Ready.
- **`longhorn-cache` volumes permanently block `kubectl drain` under the `block-if-contains-last-replica` node-drain-policy**: the StorageClass is `numberOfReplicas: 1` by design, so whichever node holds one always holds "the last replica" and drain hangs until timeout (seen on talos-1 with `utilities/immich-ml-cache`, which has since moved to a node-local PV for exactly this reason). Cordoning also strands the workload, since the single replica cannot follow it. Fix: confirm the volume is detached with a stopped replica, temporarily `kubectl -n longhorn-system patch settings.longhorn.io node-drain-policy --type=merge -p '{"value":"always-allow"}'`, drain and upgrade, then restore `block-if-contains-last-replica`. The value is pinned as `nodeDrainPolicy` in the Longhorn chart's `defaultSettings`, and Longhorn re-applies that ConfigMap about hourly, so a manual override reverts on its own within the hour; finish the drain before then. No volume uses `longhorn-cache` today; if single-replica volumes become routine, switch the pinned value to `block-for-eviction-if-contains-last-replica`, which moves the lone replica off the node before draining instead of blocking.
- **Terraform cannot change `cluster.network.*`; only `talosctl upgrade-k8s` re-applies bootstrap manifests**: after `terraform apply` set `cni.flannel.kubeNetworkPoliciesEnabled`, all three nodes regenerated the `05-flannel` Manifest resource to version 2, but `k8s.ManifestApplyController` ran for under 20ms with no errors and the live DaemonSet stayed at generation 1. Talos updates its internal manifest resource on config change and pushes it to the API server only during `upgrade-k8s`. Any CNI/CoreDNS/kube-proxy manifest change made through Terraform is silently inert until `talosctl upgrade-k8s --to <k8s-version>` runs. `upgrade-k8s` also prunes every object in `kube-system/talos-bootstrap-manifests-inventory` that the config no longer generates: that is how Flannel, kube-network-policies and kube-proxy were removed once `cni.name` became `none` and `proxy.disabled` became `true`. Run it with `--dry-run` first, and with `--with-docs=false --with-examples=false`, since both default to true and patch every machine config. Cilium is not in that inventory; ArgoCD owns it (`Kubernetes/bootstrap/cilium/`).
- **Provider URLs differ between local and CI**: Locally use `localhost` via `scripts/port-forward-apps.sh`; CI overrides with `TF_VAR_*` pointing to Tailscale MagicDNS names.
- **AdGuard `adguard_config` must keep a syntactically valid disabled DHCP block**: the provider replays DHCP settings during DNS updates, and AdGuard rejects blank DHCPv4 IP fields even when DHCP is disabled.
- **Talos devices are tagged `tag:node`; `tag:cluster` is retired**: `talos.tf` advertises `--advertise-tags=tag:node` and no live device carries `tag:cluster`, so ACL rules naming it are dead weight rather than a safety net. `Ansible/inventory_tailscale.py` still maps it as a legacy fallback.
- **Talos Longhorn data disk selection should use the visible `/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_drive-scsi1` symlink**: Proxmox has `serial=lh-data-*`, but Talos 1.13 does not expose it in the Disks API or sysfs for these `scsi-hd` VM disks.
- **Talos and Kubernetes provider endpoints default to LAN IPs (nodes) and the cluster VIP (API); CI must override them**: GitHub runners join the tailnet but nothing advertises `192.168.1.0/24` there, so the LAN defaults are unreachable from CI. `terraform.yaml` resolves live Tailscale IPs via `scripts/resolve-talos-api-endpoint.sh` and passes `TF_VAR_talos_api_endpoints` (map node→IP) and `TF_VAR_kubernetes_api_host`. Keep `data.talos_client_configuration` on MagicDNS hostnames — that is the user-facing talosconfig, used from anywhere on the tailnet.
- **In CI, prefer `talos-2` over `talos-1` when picking a Kubernetes API node**: `talos-1` is the GPU node and is recreated more often during hardware/GPU experiments; its Tailscale identity does not survive reinstallation. `resolve-talos-api-endpoint.sh` probes for a reachable node; do not hardcode `talos-1`.
- **The Talos ISOs deliberately do not follow `talos_version`**: `proxmox_download_file` ignores `url` and `file_name`, so a version or schematic bump keeps the ISO already on `local` and the VMs keep a valid `cdrom` reference; only a from-scratch deploy downloads the then-current version. That is safe because the ISO only seeds a fresh install — `talos_machine` upgrades every node from the installer image, including a new node that boots an older ISO. The limit is Talos' upgrade floor (`MinimumHostUpgradeVersion`, v1.12.0 for v1.14): once `talos_version` is more than about two minors ahead of the ISO, a rebuilt node cannot jump straight to it, so `terraform apply -replace='proxmox_download_file.talos_iso_base' -replace='proxmox_download_file.talos_iso_gpu[0]'` refreshes both before a rebuild.
- **Cloudflare provider uses conditional token**: Falls back to dummy token `"0000..."` when secret is empty (bootstrap phase). Same pattern for Tailscale provider.
- **Tailscale tailnet auth key values are create-time only**: Bitwarden secrets that store `tailscale_tailnet_key.*.key` must ignore later `value` drift, or refresh will plan to overwrite the stored auth key with `null`.
- **GitHub Actions runners should connect to Tailscale with `--accept-dns=false`**: tailnet DNS is intentionally AdGuard-only, so accepting it during CI can break public DNS resolution before Terraform has a chance to apply ACL/DNS fixes.
- **Root Terraform CI resolves Proxmox through Tailscale status**: with tailnet DNS disabled in CI, workflow steps must set `TF_VAR_proxmox_endpoint` to the unique `carbon` Tailscale IPv4 address before running plan/apply.
- **OCI auth via environment**: Uses `OCI_CONFIG` and `OCI_PRIVATE_KEY` env vars sourced from Bitwarden by `scripts/setup-env.sh`, not `~/.oci/config` file.
- **GitHub secrets sync**: BWS secret IDs (not values) are stored as GitHub Actions variables; the CI runner resolves them at runtime via `bws secret get`.
- **The Discord event transport posts a custom payload built by `authentik_property_mapping_notification.discord`**: `mode = "webhook"` with `webhook_mapping_body` replaces the entire POST body, so the alert can name the account — `apps/files/authentik/discord-notification.py` re-reads the user with `ak_user_by`, because the event context stores `model_to_dict`'s display name, not the username. It needs the bare `discord-webhook-url` secret; only `mode = "webhook_slack"` requires the `/slack` variant, and Discord returns 400 whenever the payload shape and the URL disagree, which Authentik surfaces only as a failed background task. An expression that raises drops the notification with no Discord message at all, so test after every change with `POST /api/v3/events/transports/<uuid>/test/` (a 200 body of `{"messages":["200","ok"]}` is Discord's own status echoed back; that test sends a Notification with **no event**, the case the expression guards first), and confirm a rule end-to-end in the worker log — `authentik.events.tasks.notification_transport` finishing with `exc: null`. `/api/v3/events/notifications/` only lists the *calling* user's notifications, so it looks empty even when the rule fired for someone else.
- **An Authentik application with no policy binding is denied to everyone, not allowed**: `PolicyAccessView.user_has_access` seeds the engine with `empty_result = AppAccessWithoutBindings.get()`, which reads the tenant flag `core_default_app_access` (stored in `Tenant.flags`, key not managed by this repo). It is `False` here, so a binding-less application answers `/application/o/authorize/` with "Request has been denied" for every user, admins included — while `PolicyEngine(app, user)` in `ak shell` still reports `passing=True`, because that default only applies inside the view. Any app meant to be open to all authenticated users needs an explicit binding to `authentik_policy_expression.any_user`. Read the flag with `kubectl -n authentik exec deploy/authentik-server -- ak shell -c "from authentik.core.apps import AppAccessWithoutBindings; print(AppAccessWithoutBindings.get())"`.
- **Authentik's `default-invalidation-flow` (slug `default-invalidation-flow`) performs full user logout, while `default-provider-invalidation-flow` does not**: the provider invalidation flow has 0 stages and only displays "Logged out of application" without invalidating the Authentik session. Providers meant to terminate the central IdP session must use `default-invalidation-flow`. Additionally, Authentik's `EndSessionView` strictly requires `id_token_hint` if a `post_logout_redirect_uri` is supplied and registered on the provider (returning 400 `id_token_hint_missing` otherwise); clients that do not retain ID tokens (such as Jellyfin Security) must omit the post-logout redirect URI so Authentik executes the invalidation flow and redirects cleanly to root.
- **`skip_path_regex` on an Authentik proxy provider is split on `\n` and every piece compiled, so a trailing newline (any heredoc) adds the regex `""`, which matches every path and turns forward auth off site-wide**: build it with `join("\n", [...])`. In `forward_single` mode it matches the URL-decoded path only, and a skipped path never redirects to login: users must log in through a non-skipped URL (for copyparty, `https://files.nerine.dev/`), or they silently browse as anonymous.
- **A local apply that upgrades a node hangs about 15 minutes after the reboot and then errors, even though the upgrade succeeded**: the talos provider (v0.12.0 and its `main`) still embeds Talos v1.14.0, whose action tracker waits on an event stream that dies without a FIN when the node reboots, so it sits out its 15-minute timeout before uncordoning. Talos v1.14.1 fixed it (`bf31b2811`); the provider has not picked that up yet. CI avoids it with its "Shorten TCP keepalive" step, so run upgrades through CI. If a local run is stuck there, `kubectl uncordon` the node once it is Ready on the new version and interrupt the apply: the next run sees the version already matches and only reconciles state.
- **talos-1 keeps `fbcon=map:9` in the GPU schematic so fbcon never binds the `simpledrm` boot framebuffer**: after the 2026-11-02 OVMF/QEMU upgrade, fbcon's `drm_fb_helper_damage_work` spun `kworker/0:0` at 100% of cpu0 on talos-1 only, so etcd there failed its health check about 4 times an hour and Talos kept removing the control-plane static pods. It looks like etcd or disk trouble; `/proc/pressure/cpu` near 70% on one node with idle disks is the tell, per-thread `/proc/*/task/*/stat` sampling names the kworker, and `echo l > /proc/sysrq-trigger` from a privileged pod prints its stack. `echo 0 > /sys/class/vtconsole/vtcon1/bind` from a privileged pod clears it until the next boot. `initcall_blacklist` cannot do this here: the Talos kernel is Clang-LTO, so initcall names carry per-build stub prefixes.
