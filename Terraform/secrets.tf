resource "random_password" "crowdsec_bouncer_key" {
  length  = 64
  special = false
}

resource "random_password" "grafana_admin_password" {
  length = 32
}

resource "random_password" "immich_db_password" {
  length  = 32
  special = false
}

resource "random_password" "authentik_secret_key" {
  length  = 50
  special = false
}

resource "random_password" "authentik_postgresql_password" {
  length  = 32
  special = false
}

resource "random_password" "authentik_bootstrap_token" {
  length  = 64
  special = false
}

resource "random_password" "jellyfin_admin_password" {
  length  = 32
  special = false
}

resource "random_password" "adguard_admin_password" {
  length  = 24
  special = false
}

resource "bitwarden-secrets_secret" "crowdsec_api_key" {
  key        = "crowdsec-api-key"
  value      = random_password.crowdsec_bouncer_key.result
  project_id = local.bitwarden_generated_project_id
  note       = "CrowdSec bouncer API key for Traefik plugin. Managed by Terraform."
}

# CrowdSec rejects a CS_LAPI_SECRET under 64 chars (pkg/apiserver/middlewares/v1/jwt.go).
resource "random_password" "crowdsec_lapi_secret" {
  length = 64
}

resource "random_password" "crowdsec_lapi_registration_token" {
  length  = 48
  special = false
}

# Rotate with -replace on the random_passwords: agents re-register with the
# new token and the bouncer uses its own key.
resource "bitwarden-secrets_secret" "crowdsec_lapi_secret" {
  key        = "crowdsec-lapi-secret"
  value      = random_password.crowdsec_lapi_secret.result
  project_id = local.bitwarden_generated_project_id
  note       = "CrowdSec LAPI secret (csLapiSecret). Managed by Terraform; rotate by re-applying."
}

resource "bitwarden-secrets_secret" "crowdsec_lapi_registration_token" {
  key        = "crowdsec-lapi-registration-token"
  value      = random_password.crowdsec_lapi_registration_token.result
  project_id = local.bitwarden_generated_project_id
  note       = "CrowdSec LAPI agent registration token. Managed by Terraform; rotate by re-applying."
}

resource "bitwarden-secrets_secret" "grafana_admin_password" {
  key        = "grafana-admin-password"
  value      = random_password.grafana_admin_password.result
  project_id = local.bitwarden_generated_project_id
  note       = "Grafana admin password (internal admin account, not used for login — Google SSO via Authentik). Managed by Terraform."
}

resource "bitwarden-secrets_secret" "grafana_auth" {
  key        = "grafana-auth"
  value      = "admin:${random_password.grafana_admin_password.result}"
  project_id = local.bitwarden_generated_project_id
  note       = "Grafana auth string (username:password) for Terraform provider. Managed by Terraform."
}

resource "bitwarden-secrets_secret" "jellyfin_admin_password" {
  key        = "jellyfin-admin-password"
  value      = random_password.jellyfin_admin_password.result
  project_id = local.bitwarden_generated_project_id
  note       = "Jellyfin admin password for automated setup wizard. Managed by Terraform."
}

resource "bitwarden-secrets_secret" "adguard_admin_password" {
  key        = "adguard-admin-password"
  value      = random_password.adguard_admin_password.result
  project_id = local.bitwarden_generated_project_id
  note       = "AdGuard Home admin password. Vestigial: AdGuard runs with no users, so it ignores credentials entirely and access is gated by Authentik plus the allow-traefik NetworkPolicy. Kept because the adguard provider rejects an empty username/password. Owned by Terraform; rotate by tainting random_password.adguard_admin_password and re-applying."
}

resource "bitwarden-secrets_secret" "discord_webhook_url" {
  key        = "discord-webhook-url"
  value      = "https://discord.com/api/webhooks/placeholder"
  project_id = local.bitwarden_project_id
  note       = "Discord webhook URL for alerts. Update manually with actual webhook. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "sonarr_api_key" {
  key        = "sonarr-api-key"
  value      = "placeholder-will-be-set-by-app"
  project_id = local.bitwarden_generated_project_id
  note       = "Sonarr API key. Initially placeholder, updated by api-extractor sidecar. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "radarr_api_key" {
  key        = "radarr-api-key"
  value      = "placeholder-will-be-set-by-app"
  project_id = local.bitwarden_generated_project_id
  note       = "Radarr API key. Initially placeholder, updated by api-extractor sidecar. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "prowlarr_api_key" {
  key        = "prowlarr-api-key"
  value      = "placeholder-will-be-set-by-app"
  project_id = local.bitwarden_generated_project_id
  note       = "Prowlarr API key. Initially placeholder, updated by api-extractor sidecar. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "immich_db_password" {
  key        = "immich-db-password"
  value      = random_password.immich_db_password.result
  project_id = local.bitwarden_generated_project_id
  note       = "Immich PostgreSQL database password. Managed by Terraform."
}

resource "bitwarden-secrets_secret" "owner_email" {
  key        = "owner-email"
  value      = "placeholder@example.com"
  project_id = local.bitwarden_project_id
  note       = "Owner email address used across services. Update in Bitwarden. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "bitwarden_access_token_kubernetes" {
  key        = "bitwarden-access-token-kubernetes"
  value      = "fill-me-manually"
  project_id = local.bitwarden_project_id
  note       = "Bitwarden access token used by External Secrets SDK server in Kubernetes. Fill manually in Bitwarden. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "authentik_secret_key" {
  key        = "authentik-secret-key"
  value      = random_password.authentik_secret_key.result
  project_id = local.bitwarden_generated_project_id
  note       = "Authentik secret key for cookie signing and unique user IDs. Do NOT change after first install. Managed by Terraform."
}

resource "bitwarden-secrets_secret" "authentik_postgresql_password" {
  key        = "authentik-postgresql-password"
  value      = random_password.authentik_postgresql_password.result
  project_id = local.bitwarden_generated_project_id
  note       = "Authentik PostgreSQL database password. Managed by Terraform."
}

resource "bitwarden-secrets_secret" "authentik_bootstrap_token" {
  key        = "authentik-bootstrap-token"
  value      = random_password.authentik_bootstrap_token.result
  project_id = local.bitwarden_generated_project_id
  note       = "Authentik API bootstrap token for Terraform provider authentication. Managed by Terraform."
}

resource "bitwarden-secrets_secret" "google_oauth_client_id" {
  key        = "google-oauth-client-id"
  value      = "placeholder-set-google-client-id"
  project_id = local.bitwarden_project_id
  note       = "Google OAuth client ID. Create in GCP Console, update in Bitwarden. Used by Authentik, Grafana, Immich. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "google_oauth_client_secret" {
  key        = "google-oauth-client-secret"
  value      = "placeholder-set-google-client-secret"
  project_id = local.bitwarden_project_id
  note       = "Google OAuth client secret. Create in GCP Console, update in Bitwarden. Used by Authentik, Grafana, Immich. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

# 32 ASCII chars -> "base64:" + base64 of them is a valid Laravel APP_KEY (AES-256).
resource "random_password" "pelican_app_key" {
  length  = 32
  special = false
}

resource "bitwarden-secrets_secret" "pelican_app_key" {
  key        = "pelican-app-key"
  value      = "base64:${base64encode(random_password.pelican_app_key.result)}"
  project_id = local.bitwarden_generated_project_id
  note       = "Pelican Panel Laravel APP_KEY. Do NOT change after first install: it encrypts stored data. Managed by Terraform."
}

# The node token exists only once the panel runs and the node is created in its UI,
# so these start as placeholders; a postcondition would fail every main-branch CI apply until then.
# Reaching Admin -> Nodes needs a root admin first; see the first-admin bootstrap in Kubernetes/AGENTS.md.
resource "bitwarden-secrets_secret" "pelican_node_token_id" {
  key        = "pelican-node-token-id"
  value      = "fill-me-manually"
  project_id = local.bitwarden_project_id
  note       = "Pelican Wings node token_id. Paste from Panel -> Admin -> Nodes -> pelican-k8s -> Configuration. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}

resource "bitwarden-secrets_secret" "pelican_node_token" {
  key        = "pelican-node-token"
  value      = "fill-me-manually"
  project_id = local.bitwarden_project_id
  note       = "Pelican Wings node token. Paste from Panel -> Admin -> Nodes -> pelican-k8s -> Configuration. Managed by Terraform."

  lifecycle {
    ignore_changes = [value]
  }
}
