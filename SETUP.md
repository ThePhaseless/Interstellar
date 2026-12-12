# Setup Guide

## 🔐 Secrets

### GitHub Repository Secret

| Secret            | Description                                                                                                       |
| ----------------- | ----------------------------------------------------------------------------------------------------------------- |
| `BW_ACCESS_TOKEN` | Token of the Terraform machine account (read and write on both Bitwarden projects). CI plans and applies with it. |

`PROXMOX_VE_API_TOKEN` is written by Terraform (`Terraform/github.tf`), and the `BWS_ID_*` repository variables hold Bitwarden secret IDs that Terraform writes.

### Bitwarden projects and machine accounts

1. Create the projects `interstellar` (secrets you create by hand) and `interstellar-generated` (secrets Terraform writes). Terraform looks both up by exact name.
2. Create a machine account for Terraform and CI with read and write on both projects. Its token goes into `.env` as `BWS_ACCESS_TOKEN` and into the GitHub secret `BW_ACCESS_TOKEN`.
3. Create a separate machine account for External Secrets with read-only access on both projects. Its token is the value of `bitwarden-access-token-kubernetes`. Nothing in the cluster writes to Bitwarden.
4. Set `organizationID` and `projectID` in `Kubernetes/bootstrap/external-secrets/bitwarden-store.yaml` (project `interstellar`) and `bitwarden-store-generated.yaml` (project `interstellar-generated`); they are hard-coded there.

### Bitwarden Secrets (Manual)

Create each of these in project `interstellar` before the first `terraform apply`. Terraform only reads them, and stops with an error naming any key that is missing or empty.

| Key                                 | Description                                                                                   | Notes                                                                                                                                                                                               |
| ----------------------------------- | --------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `oci-config`                        | The `[DEFAULT]` profile of `~/.oci/config` with `user`, `fingerprint`, `tenancy` and `region` | The scripts rewrite `key_file`. The user must be in the tenancy's `Administrators` group, because Terraform creates a compartment.                                                                  |
| `oci-private-key`                   | The matching OCI API key (PEM)                                                                | -                                                                                                                                                                                                   |
| `tailscale-oauth-client-id`         | Tailscale OAuth client ID                                                                     | Write scopes `devices:core`, `auth_keys`, `dns`, `oauth_keys` and `policy_file`, tag `tag:ci`. The scope list is in `Terraform/tailscale.tf`.                                                       |
| `tailscale-oauth-secret`            | Secret of that OAuth client                                                                   | -                                                                                                                                                                                                   |
| `tailscale-tailnet`                 | Tailnet name as shown in the admin console                                                    | -                                                                                                                                                                                                   |
| `cloudflare-api-token`              | Cloudflare API token                                                                          | `Zone:Zone:Read` and `Zone:DNS:Edit` on the zone                                                                                                                                                    |
| `proxmox-user`                      | Proxmox user, for example `root@pam`                                                          | -                                                                                                                                                                                                   |
| `proxmox-token-id`                  | Proxmox API token name                                                                        | -                                                                                                                                                                                                   |
| `proxmox-api-token`                 | Proxmox API token secret                                                                      | Create the token with Privilege Separation off. The user needs `VM.*`, `Datastore.Allocate*`, `Datastore.Audit`, `Mapping.Use`, `SDN.Use`, `SDN.Audit` and `Sys.Audit`; `root@pam` has all of them. |
| `hcloud-token`                      | Hetzner Cloud project token, Read & Write                                                     | For the Storage Box (off-site backups)                                                                                                                                                              |
| `discord-webhook-url`               | Discord channel webhook URL                                                                   | The plain URL, without `/slack`                                                                                                                                                                     |
| `owner-email`                       | The owner's Google account email                                                              | It becomes the Authentik admin.                                                                                                                                                                     |
| `gh-app-id`                         | The GitHub App's Client ID                                                                    | CI passes it as `client-id` to `actions/create-github-app-token`.                                                                                                                                   |
| `gh-app-private-key`                | A private key generated for that App (PEM)                                                    | -                                                                                                                                                                                                   |
| `bitwarden-access-token-kubernetes` | Access token of the read-only External Secrets machine account                                | Never reuse `BWS_ACCESS_TOKEN`.                                                                                                                                                                     |
| `google-oauth-client-id`            | Google OAuth Client ID                                                                        | [Create in GCP Console](https://console.cloud.google.com/apis/credentials)                                                                                                                          |
| `google-oauth-client-secret`        | Google OAuth Client Secret                                                                    | Same as above                                                                                                                                                                                       |

On a fresh tailnet, first add `"tagOwners": {"tag:ci": ["autogroup:admin"]}` to the tailnet policy in the admin console. Tags exist only once `tagOwners` defines them (https://tailscale.com/docs/features/tags), and the OAuth client needs `tag:ci`. Terraform later replaces the whole policy with `Tailscale/policy.hujson`.

Create the GitHub App on the repository owner's account with repository permissions Secrets: Read and write, Variables: Read and write, Metadata: Read, and install it on the repository.

**Google OAuth redirect URIs:**

- `https://auth.<domain>/source/oauth/callback/google/`
- `https://grafana.<domain>/login/google`

### Auto-generated Secrets

`terraform apply` generates everything else into project `interstellar-generated`, including the Sonarr, Radarr and Prowlarr API keys (the apps read them from the Secret `arr-api-keys`) and `jellyfin-admin-password`, the password of the Jellyfin admin `admin`, which the Jellyfin provider creates the first time the apps root runs (plan or apply). The one value Terraform writes into `interstellar` is `tf-state-bucket` (`tf-state`). See [Terraform/secrets.tf](Terraform/secrets.tf) and [Terraform/bitwarden.tf](Terraform/bitwarden.tf).

## 🚀 Bootstrap

### Prerequisites

1. Domain in Cloudflare, Oracle Cloud account, Proxmox VE 8+ (IOMMU), Bitwarden SM, Tailscale, Hetzner Cloud, Google Cloud OAuth
2. **mise** installed and activated in your shell (for zsh: `eval "$(mise activate zsh)"`; replace `zsh` with your shell as needed)
3. System CLIs not managed by this repo: `tailscale`, `openssl` and `gh`

Mise installs the pinned repo toolchain (`terraform`, `bws`, `kubectl`, `kustomize`, `helm`, `jq`, `talosctl`, `tflint`, `kube-linter`, `yq`, `uv`), and `mise run install` syncs the Python-based tools from `uv.lock` into `.venv`.

### 1. Environment Setup

```bash
git clone https://github.com/ThePhaseless/Interstellar.git && cd Interstellar

# One-time shell activation (zsh example; skip if already configured in your shell startup)
eval "$(mise activate zsh)"

# Trust repo config, install CLIs, and sync Python dependencies
mise trust
mise install
mise run install

# Set BWS_ACCESS_TOKEN via export or .env file (.env is auto-loaded by mise)
echo 'BWS_ACCESS_TOKEN="<your-token>"' > .env

# Load Bitwarden-backed secrets into the current shell when needed
source scripts/setup-env.sh
export GITHUB_TOKEN="$(gh auth token)"  # the GitHub provider writes Actions variables; needs admin on the repository
```

With mise shell activation enabled, entering the repo auto-loads `.env` and activates `.venv`. `scripts/setup-env.sh` remains a manual step because it exports dynamic Bitwarden and Terraform variables into the current shell.

### 2. Bootstrap Runbook

#### A. Terraform (local backend first)

```bash
cd Terraform
cat > backend_override.tf <<'EOF'
terraform {
  backend "local" {}
}
EOF
terraform init
terraform import tailscale_acl.main acl
terraform apply
```

The import adopts the tailnet policy you edited for `tagOwners`; the Tailscale provider refuses to create its ACL over a policy that is no longer the default. `backend_override.tf` is gitignored and keeps state local until step C.

#### B. Ansible

```bash
cd ../Ansible
ansible-playbook setup-proxmox.yaml
```

#### C. Migrate Terraform state to OCI

```bash
cd ../Terraform
rm backend_override.tf
cat > backend.auto.hcl <<EOF
bucket    = "tf-state"
namespace = "$(bws secret list --output json --color no | tr -cd '[:print:]\t\n' | jq -r '.[] | select(.key=="oci-namespace") | .value')"
EOF
terraform init -migrate-state -backend-config=backend.auto.hcl  # type "yes"
```

#### D. Bitwarden SDK TLS certificates

```bash
cd ..
./scripts/setup-kubeconfig.sh
bash scripts/generate-bitwarden-tls.sh
```

`setup-kubeconfig.sh` writes `~/.talos/config` and `~/.kube/config` from the `talosconfig` secret. The TLS script needs them, because it stores its certificates in the cluster with `kubectl`.

#### E. Kubernetes bootstrap

Talos ships no CNI and no kube-proxy here, so the nodes stay NotReady until Phase 0 installs Cilium. Run Phase 0 from the repo root, inside the mise-trusted checkout that provides `kustomize`, `helm` and `yq`. If step A's `terraform apply` is still waiting for the cluster to become healthy, run Phase 0 from a second shell.

The `yq` step stamps each object with the tracking ID that ArgoCD would set, so ArgoCD takes the objects over later. When ArgoCD first syncs in step H, `app-of-apps` must point at a revision that contains `Kubernetes/bootstrap/cilium`. If it does not, ArgoCD prunes Cilium and the pod network goes down. Install Cilium only this way: `apply-kubernetes.sh` would apply it without the tracking ID, and ArgoCD would never own or prune those objects.

```bash
# Phase 0 — CNI
kustomize build --enable-helm Kubernetes/bootstrap/cilium \
  | yq '.metadata.annotations["argocd.argoproj.io/tracking-id"] = "app-of-apps:" + (.apiVersion | sub("^[^/]*$"; "") | sub("/[^/]*$"; "")) + "/" + .kind + ":" + (.metadata.namespace // "argocd") + "/" + .metadata.name' \
  | kubectl apply --server-side -f -
kubectl -n kube-system rollout status ds/cilium --timeout=5m

cd Kubernetes

# Phase 1 — Foundation
kubectl -n kube-system rollout status deploy/cilium-operator --timeout=5m # the operator registers the LB-IPAM CRDs
kubectl wait --for=condition=established crd/ciliumloadbalancerippools.cilium.io crd/ciliuml2announcementpolicies.cilium.io --timeout=120s
../scripts/apply-kubernetes.sh bootstrap/cilium-lb
../scripts/apply-kubernetes.sh bootstrap/reloader

# Phase 2 — Storage & Secrets
../scripts/apply-kubernetes.sh bootstrap/longhorn
../scripts/apply-kubernetes.sh bootstrap/external-secrets
kubectl -n external-secrets wait --for=condition=ready pod -l app.kubernetes.io/name=external-secrets --timeout=180s
../scripts/apply-kubernetes.sh bootstrap/external-secrets

# Phase 3 — Networking & Security
../scripts/apply-kubernetes.sh bootstrap/traefik
../scripts/apply-kubernetes.sh bootstrap/crowdsec
../scripts/apply-kubernetes.sh bootstrap/tailscale-operator

# Phase 4 — Identity, Observability & Workloads
../scripts/apply-kubernetes.sh bootstrap/longhorn   # re-apply for IngressRoute
../scripts/apply-kubernetes.sh bootstrap/intel-gpu-operator
../scripts/apply-kubernetes.sh bootstrap/observability
../scripts/apply-kubernetes.sh bootstrap/metrics-server
../scripts/apply-kubernetes.sh bootstrap/authentik
../scripts/apply-kubernetes.sh bootstrap/coredns-override
```

#### F. Deploy applications

```bash
../scripts/apply-kubernetes.sh apps
```

On a fresh volume, AdGuard's init container writes a minimal config, so AdGuard skips its install wizard and step G configures it.

#### G. Configure apps via Terraform

```bash
../scripts/port-forward-apps.sh &
cd ../Terraform/apps
terraform init -backend-config=../backend.auto.hcl && terraform apply
```

`../backend.auto.hcl` is the file step C wrote; its `bucket` and `namespace` override the values hard-coded in `backend.tf`. On a fresh Jellyfin, the provider completes the startup wizard and creates the admin `admin` with the `jellyfin-admin-password` secret the first time the apps root runs (plan or apply).

#### H. Bootstrap ArgoCD

```bash
cd ../../Kubernetes
../scripts/apply-kubernetes.sh bootstrap/argocd
```

### 3. Validation

```bash
kubectl get nodes -o wide
talosctl health
kubectl get pods --all-namespaces
kubectl get clustersecretstore bitwarden-store bitwarden-store-generated
kubectl -n argocd get applications
```

## Restore from Backups

### Prerequisites

Retrieve secrets from Bitwarden:

```bash
source scripts/setup-env.sh
bws_get() { bws secret list --output json --color no | tr -cd '[:print:]\t\n' | jq -r --arg k "$1" '.[] | select(.key==$k) | .value'; }
BORG_REPO=$(bws_get borg-repo-url)
BORG_PASSPHRASE=$(bws_get borg-passphrase)
BORG_SERVER_HOST=$(bws_get borg-server-host)
BORG_SSH_KEY=$(bws_get borg-ssh-private-key)
```

Set up SSH:

```bash
mkdir -p ~/.ssh
echo "$BORG_SSH_KEY" > ~/.ssh/id_ed25519_borg
chmod 600 ~/.ssh/id_ed25519_borg
ssh-keyscan -p 23 "$BORG_SERVER_HOST" >> ~/.ssh/known_hosts

export BORG_RSH="ssh -p 23 -i ~/.ssh/id_ed25519_borg"
export BORG_PASSPHRASE
export BORG_REPO
```

### List available archives

```bash
borg list "$BORG_REPO"
```

Filter by app:

```bash
borg list "$BORG_REPO" | grep '^sonarr-'
borg list "$BORG_REPO" | grep '^jellyfin-'
```

### Archive families

| Archive prefix | Contents |
| --- | --- |
| `sonarr-*` | Sonarr config |
| `radarr-*` | Radarr config |
| `prowlarr-*` | Prowlarr config |
| `bazarr-*` | Bazarr config |
| `qbittorrent-*` | qBittorrent config |
| `pelican-*` | Pelican panel data |
| `seerr-*` | Seerr config |
| `jellyfin-*` | Jellyfin config |
| `utilities-*` | Immich photos, personal library, Immich DB dump, Authentik DB dump |
| `scans-*` | Pagewire scans (`/Storage/Media/Scans`) |
| `home-*` | AdGuard Home data |
| `observability-mimir-*` | Mimir data |
| `observability-grafana-*` | Grafana data |
| `observability-loki-*` | Loki data |
| `traefik-*` | Traefik data (`/data`) |
| `crowdsec-*` | CrowdSec config and database |
| `gs-<uuid>-*` | Game server volume `gs-<uuid>` from `pelican-servers`, stored as a tar stream under `data/` |

To restore a game volume, stop the server in the panel. The volume is RWO, so a pod that still mounts it holds it on that pod's node: run the restore pod, which mounts the PVC read-write at `/data`, with `nodeName` set to the node that `kubectl -n pelican-servers get pod -l pelican-k8s.io/server-uuid=<uuid> -o wide` lists (any node when none is listed). Empty `/data` first, because tar never deletes files missing from the archive, then stream `borg export-tar ::<archive> -` into `tar -C / -xf -` in that pod.
