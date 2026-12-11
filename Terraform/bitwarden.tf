provider "bitwarden-secrets" {
  api_url      = "https://api.bitwarden.com"
  identity_url = "https://identity.bitwarden.com"
}

data "bitwarden-secrets_projects" "all" {}
data "bitwarden-secrets_list_secrets" "all" {}

locals {
  secret_key_to_id = { for s in data.bitwarden-secrets_list_secrets.all.secrets : s.key => s.id }

  bitwarden_project_id           = [for p in data.bitwarden-secrets_projects.all.projects : p.id if p.name == "interstellar"][0]
  bitwarden_generated_project_id = [for p in data.bitwarden-secrets_projects.all.projects : p.id if p.name == "interstellar-generated"][0]

  manual_secret_keys = toset([
    "bitwarden-access-token-kubernetes",
    "cloudflare-api-token",
    "discord-webhook-url",
    "gh-app-id",
    "gh-app-private-key",
    "google-oauth-client-id",
    "google-oauth-client-secret",
    "hcloud-token",
    "oci-config",
    "oci-private-key",
    "owner-email",
    "proxmox-api-token",
    "proxmox-token-id",
    "proxmox-user",
    "tailscale-oauth-client-id",
    "tailscale-oauth-secret",
    "tailscale-tailnet",
  ])
}

# Created by hand in project "interstellar" before the first apply (SETUP.md); Terraform only reads them.
data "bitwarden-secrets_secret" "manual" {
  for_each = local.manual_secret_keys
  id       = local.secret_key_to_id[each.key]

  lifecycle {
    precondition {
      condition     = contains(keys(local.secret_key_to_id), each.key)
      error_message = "Secret '${each.key}' is missing. Create it in Bitwarden project 'interstellar' (see SETUP.md)."
    }
    postcondition {
      condition     = self.value != ""
      error_message = "Secret '${each.key}' is empty. Fill it in Bitwarden project 'interstellar' (see SETUP.md)."
    }
  }
}

resource "bitwarden-secrets_secret" "tf_state_bucket" {
  key        = "tf-state-bucket"
  value      = "tf-state"
  project_id = local.bitwarden_project_id
  note       = "Name of the OCI bucket for Terraform state."
  lifecycle {
    ignore_changes = [value]
    postcondition {
      condition     = self.value != ""
      error_message = "Secret 'tf-state-bucket' is empty. Please fill it in Bitwarden."
    }
  }
}

resource "bitwarden-secrets_secret" "talosconfig" {
  key        = "talosconfig"
  value      = data.talos_client_configuration.cluster.talos_config
  note       = "Talosconfig for talosctl CLI access"
  project_id = local.bitwarden_generated_project_id
}

resource "bitwarden-secrets_secret" "oci_objectstorage_namespace" {
  key        = "oci-namespace"
  value      = data.oci_objectstorage_namespace.ns.namespace
  note       = "OCI Object Storage namespace for Terraform state bucket"
  project_id = local.bitwarden_generated_project_id
}

resource "bitwarden-secrets_secret" "cluster_vip" {
  key        = "cluster-vip"
  value      = var.cluster_vip
  note       = "Talos/Kubernetes control-plane virtual IP"
  project_id = local.bitwarden_generated_project_id
}

locals {
  tailscale_tailnet = data.bitwarden-secrets_secret.manual["tailscale-tailnet"].value

  oci_tenancy_ocid = regex("tenancy=([^\n]+)", data.bitwarden-secrets_secret.manual["oci-config"].value)[0]
  oci_user_ocid    = regex("user=([^\n]+)", data.bitwarden-secrets_secret.manual["oci-config"].value)[0]
  oci_region       = regex("region=([^\n]+)", data.bitwarden-secrets_secret.manual["oci-config"].value)[0]
}

# Forget these addresses without deleting the Bitwarden secrets; data.bitwarden-secrets_secret.manual reads them.
removed {
  from = bitwarden-secrets_secret.tailscale_oauth_client_id

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.tailscale_oauth_secret

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.tailscale_tailnet

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.cloudflare_api_token

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.oci_config

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.oci_private_key

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.hcloud_token

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.proxmox_user

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.proxmox_token_id

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.proxmox_api_token

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.gh_app_id

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.gh_app_private_key

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.discord_webhook_url

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.owner_email

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.bitwarden_access_token_kubernetes

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.google_oauth_client_id

  lifecycle {
    destroy = false
  }
}

removed {
  from = bitwarden-secrets_secret.google_oauth_client_secret

  lifecycle {
    destroy = false
  }
}
