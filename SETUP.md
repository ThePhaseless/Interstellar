# Setup Guide

## 🔐 Secrets

### GitHub Repository Secret

| Secret            | Description                                                                                                                       |
| ----------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `BW_ACCESS_TOKEN` | CI's own access token of the Terraform machine account (read and write on both Bitwarden projects). CI plans and applies with it. |

`PROXMOX_VE_API_TOKEN` is written by Terraform (`Terraform/github.tf`), and the `BWS_ID_*` repository variables hold Bitwarden secret IDs that Terraform writes.

### Bitwarden projects and machine accounts

1. Create the projects `interstellar` (secrets you create by hand) and `interstellar-generated` (secrets Terraform writes). Terraform looks both up by exact name.
2. Create a machine account for Terraform and CI with read and write on both projects. Give each consumer its own access token, so one can be revoked without the others: one for CI in the GitHub secret `BW_ACCESS_TOKEN`, and one per workstation in its `.env` as `BWS_ACCESS_TOKEN`.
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
| `bazarr-opensubtitlescom-username`  | OpenSubtitles.com username                                                                    | Bazarr's subtitle provider. The apps root (step E) reads all `bazarr-*` keys of this table.                                                                                                         |
| `bazarr-opensubtitlescom-password`  | OpenSubtitles.com password                                                                    | -                                                                                                                                                                                                   |
| `bazarr-addic7ed-username`          | Addic7ed username                                                                             | -                                                                                                                                                                                                   |
| `bazarr-addic7ed-password`          | Addic7ed password                                                                             | -                                                                                                                                                                                                   |
| `bazarr-addic7ed-cookies`           | `Cookie` header of a browser logged in to Addic7ed                                            | It expires. It works only with that browser's user agent, set in `Terraform/apps/bazarr.tf`.                                                                                                        |
| `bazarr-anidb-api-client`           | Name of the API client registered at AniDB                                                    | Client version 1                                                                                                                                                                                    |
| `bazarr-gemini-api-key`             | Gemini API key                                                                                | For subtitle translation                                                                                                                                                                            |
| `tmdb-api-key`                      | TMDB API key                                                                                  | For Jellyfin Enhanced. The apps root (step E) reads it.                                                                                                                                             |
| `seerr-api-key`                     | API key from Seerr, Settings > General                                                        | For Jellyfin Enhanced. Seerr generates it, so add it after Seerr's first start and before step E.                                                                                                   |

On a fresh tailnet, first add `"tagOwners": {"tag:ci": ["autogroup:admin"], "tag:proxmox": ["autogroup:admin"]}` to the tailnet policy in the admin console. Tags exist only once `tagOwners` defines them (https://tailscale.com/docs/features/tags), the OAuth client needs `tag:ci`, and the Ansible inventory finds the Proxmox host by `tag:proxmox`. Terraform later replaces the whole policy with `Tailscale/policy.hujson`.

Create the GitHub App on the repository owner's account with repository permissions Secrets: Read and write, Variables: Read and write, Metadata: Read, and install it on the repository.

**Google OAuth redirect URIs:**

- `https://auth.<domain>/source/oauth/callback/google/`
- `https://grafana.<domain>/login/google`

### Auto-generated Secrets

`terraform apply` generates everything else into project `interstellar-generated`, including the Sonarr, Radarr, Prowlarr and Bazarr API keys (the apps read them from the Secrets `arr-api-keys` and `bazarr-api-key`) and `jellyfin-admin-password`, the password of the Jellyfin admin `admin`, which the Jellyfin provider creates the first time the apps root runs (plan or apply). The one value Terraform writes into `interstellar` is `tf-state-bucket` (`tf-state`). See [Terraform/secrets.tf](Terraform/secrets.tf) and [Terraform/bitwarden.tf](Terraform/bitwarden.tf).

## 🚀 Bootstrap

### Prerequisites

1. Domain in Cloudflare, Oracle Cloud account, Proxmox VE 8+ (IOMMU), Bitwarden SM, Tailscale, Hetzner Cloud, Google Cloud OAuth
2. **mise** installed and activated in your shell (for zsh: `eval "$(mise activate zsh)"`; replace `zsh` with your shell as needed)
3. System CLIs not managed by this repo: `tailscale` and `gh`

Mise installs the pinned repo toolchain (`terraform`, `bws`, `kubectl`, `kustomize`, `helm`, `jq`, `talosctl`, `tflint`, `kube-linter`, `yq`, `uv`), and `mise run install` syncs the Python-based tools from `uv.lock` into `.venv` and installs the Ansible collections from `Ansible/requirements.yaml`.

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
terraform apply -target=talos_machine_secrets.cluster
terraform apply
```

The first apply only generates the cluster secrets: the `restful` provider builds its client certificate from them, and planning fails while they are unknown. `backend_override.tf` is gitignored and keeps state local until step C.

Once the cluster answers, the same apply installs Cilium and Argo CD with `app-of-apps` (`Terraform/kubernetes.tf`), rendering `Kubernetes/bootstrap/cilium` and `Kubernetes/bootstrap/argocd` with the Helm 3 that mise pins. Before Argo CD, it creates the `external-secrets` namespace, the Bitwarden token and the `bitwarden-sdk-server` TLS certificate (Secret `bitwarden-tls-certs`, renewed by later applies). Argo CD then syncs the rest of `Kubernetes/` from `main` by itself.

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

#### D. Wait for Argo CD

```bash
cd ..
./scripts/setup-kubeconfig.sh
kubectl -n argocd wait application/app-of-apps --for=jsonpath='{.status.sync.status}'=Synced --timeout=30m
kubectl -n media wait deploy/sonarr deploy/radarr deploy/prowlarr deploy/bazarr deploy/jellyfin --for=condition=Available --timeout=30m
kubectl -n home wait deploy/adguard --for=condition=Available --timeout=30m
kubectl -n authentik wait deploy/authentik-server deploy/authentik-worker --for=condition=Available --timeout=30m
```

`setup-kubeconfig.sh` writes `~/.talos/config` and `~/.kube/config` from the `talosconfig` secret. Argo CD applies all of `Kubernetes/` in one sync, CRDs first. The first attempts fail while the CRDs are being established and the ESO webhook starts; `app-of-apps` retries every failed sync, at most every 3 minutes, on the newest commit ([auto-sync retry](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/)), so nothing needs re-running. The Deployment waits come after the Synced wait because the Deployments exist only once that sync has applied them. They cover what step E talks to: the apps that `scripts/port-forward-apps.sh` forwards, plus the Authentik worker, which runs the bootstrap blueprint that creates the API token the `authentik` provider signs in with ([automated install](https://docs.goauthentik.io/install-config/automated-install/)). `app-of-apps` turns Healthy only after step E: the ExternalSecrets that read keys `Terraform/apps` writes fail until then, and so do Grafana, Immich, Pelican and the CrowdSec web UI, whose pods need those Secrets to start. Those keys are the OIDC clients of Argo CD, Grafana, Immich and Pelican, the Pelican sync token and the CrowdSec web UI password.

#### E. Configure apps via Terraform

```bash
./scripts/port-forward-apps.sh &
cd Terraform/apps
terraform init -backend-config=../backend.auto.hcl && terraform apply
```

This step stays manual because it configures the running apps over their HTTP APIs, through the port-forwards. `../backend.auto.hcl` is the file step C wrote; its `bucket` and `namespace` override the values hard-coded in `backend.tf`. On a fresh Jellyfin, the provider completes the startup wizard and creates the admin `admin` with the `jellyfin-admin-password` secret the first time the apps root runs (plan or apply). On a fresh volume, AdGuard's init container writes a minimal config, so AdGuard skips its install wizard and this step configures it.

### 3. Validation

```bash
kubectl -n argocd wait application/app-of-apps --for=jsonpath='{.status.health.status}'=Healthy --timeout=30m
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

| Archive prefix            | Contents                                                                                    |
| ------------------------- | ------------------------------------------------------------------------------------------- |
| `sonarr-*`                | Sonarr config                                                                               |
| `radarr-*`                | Radarr config                                                                               |
| `prowlarr-*`              | Prowlarr config                                                                             |
| `bazarr-*`                | Bazarr config                                                                               |
| `qbittorrent-*`           | qBittorrent config                                                                          |
| `pelican-*`               | Pelican panel data                                                                          |
| `seerr-*`                 | Seerr config                                                                                |
| `jellyfin-*`              | Jellyfin config                                                                             |
| `utilities-*`             | Immich photos, personal library, Immich DB dump, Authentik DB dump                          |
| `scans-*`                 | Pagewire scans (`/Storage/Media/Scans`)                                                     |
| `home-*`                  | AdGuard Home data                                                                           |
| `observability-mimir-*`   | Mimir data                                                                                  |
| `observability-grafana-*` | Grafana data                                                                                |
| `observability-loki-*`    | Loki data                                                                                   |
| `traefik-*`               | Traefik data (`/data`)                                                                      |
| `crowdsec-*`              | CrowdSec config and database                                                                |
| `gs-<uuid>-*`             | Game server volume `gs-<uuid>` from `pelican-servers`, stored as a tar stream under `data/` |

To restore a game volume, stop the server in the panel. The volume is RWO, so a pod that still mounts it holds it on that pod's node: run the restore pod, which mounts the PVC read-write at `/data`, with `nodeName` set to the node that `kubectl -n pelican-servers get pod -l pelican-k8s.io/server-uuid=<uuid> -o wide` lists (any node when none is listed). Empty `/data` first, because tar never deletes files missing from the archive, then stream `borg export-tar ::<archive> -` into `tar -C / -xf -` in that pod.
