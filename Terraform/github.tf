provider "github" {
  owner = split("/", var.github_repository)[0]
}

locals {
  github_repo_name = split("/", var.github_repository)[1]

  bws_id_map = {
    "OCI_CONFIG"             = data.bitwarden-secrets_secret.manual["oci-config"].id
    "OCI_PRIVATE_KEY"        = data.bitwarden-secrets_secret.manual["oci-private-key"].id
    "OCI_NAMESPACE"          = bitwarden-secrets_secret.oci_objectstorage_namespace.id
    "TF_STATE_BUCKET"        = bitwarden-secrets_secret.tf_state_bucket.id
    "TS_CI_OAUTH_CLIENT_ID"  = bitwarden-secrets_secret.oauth_client_id["ci"].id
    "TS_CI_OAUTH_SECRET"     = bitwarden-secrets_secret.oauth_client_secret["ci"].id
    "HCLOUD_TOKEN"           = data.bitwarden-secrets_secret.manual["hcloud-token"].id
    "ORACLE_SSH_PRIVATE_KEY" = bitwarden-secrets_secret.oracle_ssh_private_key.id
    "GH_APP_ID"              = data.bitwarden-secrets_secret.manual["gh-app-id"].id
    "GH_APP_PRIVATE_KEY"     = data.bitwarden-secrets_secret.manual["gh-app-private-key"].id
    "DISCORD_WEBHOOK_URL"    = data.bitwarden-secrets_secret.manual["discord-webhook-url"].id
  }
}

resource "github_actions_variable" "bws_id" {
  for_each      = local.bws_id_map
  repository    = local.github_repo_name
  variable_name = "BWS_ID_${each.key}"
  value         = each.value
}

resource "github_actions_secret" "proxmox_token" {
  repository  = local.github_repo_name
  secret_name = "PROXMOX_VE_API_TOKEN"
  value       = "${data.bitwarden-secrets_secret.manual["proxmox-user"].value}!${data.bitwarden-secrets_secret.manual["proxmox-token-id"].value}=${data.bitwarden-secrets_secret.manual["proxmox-api-token"].value}"
}
