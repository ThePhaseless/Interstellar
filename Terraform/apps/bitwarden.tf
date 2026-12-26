provider "bitwarden-secrets" {
  api_url      = "https://api.bitwarden.com"
  identity_url = "https://identity.bitwarden.com"
}

data "bitwarden-secrets_list_secrets" "all" {}

data "bitwarden-secrets_projects" "all" {}

locals {
  secret_key_to_id               = { for s in data.bitwarden-secrets_list_secrets.all.secrets : s.key => s.id }
  bitwarden_generated_project_id = [for p in data.bitwarden-secrets_projects.all.projects : p.id if p.name == "interstellar-generated"][0]
}

data "bitwarden-secrets_secret" "sonarr_api_key" {
  id = local.secret_key_to_id[var.bitwarden_sonarr_api_key_name]

  lifecycle {
    postcondition {
      condition     = can(regex("^[0-9a-f]{32}$", self.value))
      error_message = "Sonarr API key '${var.bitwarden_sonarr_api_key_name}' is not a 32-character lowercase hex API key."
    }
  }
}

data "bitwarden-secrets_secret" "radarr_api_key" {
  id = local.secret_key_to_id[var.bitwarden_radarr_api_key_name]

  lifecycle {
    postcondition {
      condition     = can(regex("^[0-9a-f]{32}$", self.value))
      error_message = "Radarr API key '${var.bitwarden_radarr_api_key_name}' is not a 32-character lowercase hex API key."
    }
  }
}

data "bitwarden-secrets_secret" "prowlarr_api_key" {
  id = local.secret_key_to_id[var.bitwarden_prowlarr_api_key_name]

  lifecycle {
    postcondition {
      condition     = can(regex("^[0-9a-f]{32}$", self.value))
      error_message = "Prowlarr API key '${var.bitwarden_prowlarr_api_key_name}' is not a 32-character lowercase hex API key."
    }
  }
}

data "bitwarden-secrets_secret" "bazarr_api_key" {
  id = local.secret_key_to_id[var.bitwarden_bazarr_api_key_name]

  lifecycle {
    postcondition {
      condition     = can(regex("^[0-9a-f]{32}$", self.value))
      error_message = "Bazarr API key '${var.bitwarden_bazarr_api_key_name}' is not a 32-character lowercase hex API key."
    }
  }
}

data "bitwarden-secrets_secret" "jellyfin_admin_password" {
  id = local.secret_key_to_id["jellyfin-admin-password"]
}

data "bitwarden-secrets_secret" "adguard_admin_password" {
  id = local.secret_key_to_id["adguard-admin-password"]
}

data "bitwarden-secrets_secret" "authentik_bootstrap_token" {
  id = local.secret_key_to_id["authentik-bootstrap-token"]
}

data "bitwarden-secrets_secret" "google_oauth_client_id" {
  id = local.secret_key_to_id["google-oauth-client-id"]
}

data "bitwarden-secrets_secret" "google_oauth_client_secret" {
  id = local.secret_key_to_id["google-oauth-client-secret"]
}

data "bitwarden-secrets_secret" "owner_email" {
  id = local.secret_key_to_id["owner-email"]
}

data "bitwarden-secrets_secret" "discord_webhook_url" {
  id = local.secret_key_to_id["discord-webhook-url"]
}

# Bazarr's logins and keys, created by hand in project "interstellar" (SETUP.md); Terraform only reads them.
data "bitwarden-secrets_secret" "bazarr" {
  for_each = toset([
    "bazarr-addic7ed-cookies",
    "bazarr-addic7ed-password",
    "bazarr-addic7ed-username",
    "bazarr-anidb-api-client",
    "bazarr-gemini-api-key",
    "bazarr-opensubtitlescom-password",
    "bazarr-opensubtitlescom-username",
  ])
  id = local.secret_key_to_id[each.key]

  lifecycle {
    postcondition {
      condition     = self.value != ""
      error_message = "Secret '${each.key}' is empty. Fill it in Bitwarden project 'interstellar' (see SETUP.md)."
    }
  }
}

# Jellyfin Enhanced's keys, created by hand like Bazarr's.
data "bitwarden-secrets_secret" "jellyfin_enhanced" {
  for_each = toset(["seerr-api-key", "tmdb-api-key"])
  id       = local.secret_key_to_id[each.key]

  lifecycle {
    postcondition {
      condition     = self.value != ""
      error_message = "Secret '${each.key}' is empty. Fill it in Bitwarden project 'interstellar' (see SETUP.md)."
    }
  }
}
