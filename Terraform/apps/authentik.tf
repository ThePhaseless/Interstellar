data "authentik_flow" "default-authorization-flow" {
  slug = "default-provider-authorization-implicit-consent"
}

data "authentik_flow" "default-invalidation-flow" {
  slug = "default-invalidation-flow"
}

data "authentik_certificate_key_pair" "default" {
  name = "authentik Self-signed Certificate"
}

data "authentik_property_mapping_provider_scope" "oauth2" {
  managed_list = [
    "goauthentik.io/providers/oauth2/scope-openid",
    "goauthentik.io/providers/oauth2/scope-email",
    "goauthentik.io/providers/oauth2/scope-profile",
  ]
}

# user_write creates "external" users by default, who cannot open the admin or user interface.

resource "authentik_flow" "google_enrollment" {
  name        = "google-source-enrollment"
  title       = "Enroll via Google"
  slug        = "google-source-enrollment"
  designation = "enrollment"
}

resource "authentik_stage_user_write" "google_enrollment" {
  name      = "google-enrollment-user-write"
  user_type = "internal"
}

resource "authentik_flow_stage_binding" "google_enrollment_write" {
  target = authentik_flow.google_enrollment.uuid
  stage  = authentik_stage_user_write.google_enrollment.id
  order  = 10
}

# The stock default-source-authentication flow only logs the user in, so mapped
# properties are recomputed each login and discarded. The user_write below is what
# persists them, which also refreshes name and email from Google on every sign-in.
resource "authentik_flow" "google_source_auth" {
  name        = "google-source-authentication"
  title       = "Sign in with Google"
  slug        = "google-source-authentication"
  designation = "authentication"
  # Matches the stock source-authentication flow this replaces; without it an
  # already-signed-in user can re-enter the login flow.
  authentication = "require_unauthenticated"
}

# never_create: this flow only ever runs with an already-linked user pending, and
# create_when_required would silently enroll around the enrollment flow.
resource "authentik_stage_user_write" "google_source_auth" {
  name               = "google-auth-user-write"
  user_creation_mode = "never_create"
}

resource "authentik_flow_stage_binding" "google_source_auth_write" {
  target = authentik_flow.google_source_auth.uuid
  stage  = authentik_stage_user_write.google_source_auth.id
  order  = 10
}

resource "authentik_stage_user_login" "google_source_auth" {
  name = "google-auth-user-login"
}

resource "authentik_flow_stage_binding" "google_source_auth_login" {
  target = authentik_flow.google_source_auth.uuid
  stage  = authentik_stage_user_login.google_source_auth.id
  order  = 20
}

# Authentik's Google source type forwards only email and name from userinfo, so the
# `picture` claim is dropped unless a mapping keeps it.
resource "authentik_property_mapping_source_oauth" "google_avatar" {
  name       = "google-avatar"
  expression = <<-EOT
    return {"attributes": {"avatar": info.get("picture")}}
  EOT
}

resource "authentik_source_oauth" "google" {
  access_token_url  = "https://oauth2.googleapis.com/token"
  authorization_url = "https://accounts.google.com/o/oauth2/v2/auth"
  oidc_jwks_url     = "https://www.googleapis.com/oauth2/v3/certs"
  profile_url       = "https://openidconnect.googleapis.com/v1/userinfo"

  name                = "Google"
  slug                = "google"
  authentication_flow = authentik_flow.google_source_auth.uuid
  enrollment_flow     = authentik_flow.google_enrollment.uuid

  provider_type   = "google"
  consumer_key    = data.bitwarden-secrets_secret.google_oauth_client_id.value
  consumer_secret = data.bitwarden-secrets_secret.google_oauth_client_secret.value

  promoted           = true
  user_matching_mode = "email_link"

  property_mappings = [authentik_property_mapping_source_oauth.google_avatar.id]
}

# Tried left to right per user: the Google picture once the mapping has captured one,
# Gravatar for accounts that have not signed in since, generated initials otherwise.
resource "authentik_system_settings" "default" {
  avatars = "attributes.avatar,gravatar,initials"
}

# Only seeds admins at creation (users is ignored after), so the owner must have
# logged in via Google before the first apply or the group stays empty.
data "authentik_users" "owner" {
  email = data.bitwarden-secrets_secret.owner_email.value
}

resource "authentik_group" "admins" {
  name         = "admins"
  is_superuser = true
  users        = length(data.authentik_users.owner.users) > 0 ? [data.authentik_users.owner.users[0].pk] : []

  lifecycle {
    ignore_changes = [users]
  }
}

# Every policy that accepts vips also accepts admins, so admins are effectively a
# superset of vips without relying on Authentik group nesting (the groups claim sent
# to Grafana/ArgoCD/Jellyfin lists direct memberships only).
resource "authentik_group" "vips" {
  name  = "vips"
  users = []

  lifecycle {
    ignore_changes = [users]
  }
}

# Game-server players: passes the games.nerine.dev gate and the Pelican OIDC binding.
# Membership is managed in the Authentik UI; panel permissions are set in Pelican.
resource "authentik_group" "gamers" {
  name  = "gamers"
  users = []

  lifecycle {
    ignore_changes = [users]
  }
}

resource "authentik_flow" "google_only_auth" {
  name        = "google-only-authentication"
  title       = "Sign in with Google"
  slug        = "google-only-authentication"
  designation = "authentication"
}

resource "authentik_stage_identification" "google_only" {
  name        = "google-only-identification"
  user_fields = []
  sources     = [authentik_source_oauth.google.uuid]
}

resource "authentik_flow_stage_binding" "google_only_id" {
  target = authentik_flow.google_only_auth.uuid
  stage  = authentik_stage_identification.google_only.id
  order  = 10
}

resource "authentik_brand" "default" {
  domain              = "authentik-default"
  default             = true
  flow_authentication = authentik_flow.google_only_auth.uuid
  branding_title      = "Nerine"
  branding_favicon    = "/static/dist/assets/icons/icon.png"
  branding_logo       = "/static/dist/assets/icons/icon_left_brand.svg"
}

resource "authentik_provider_proxy" "private" {
  name               = "private-proxy"
  mode               = "forward_domain"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  external_host      = "https://auth.${var.authentik_domain}"
  cookie_domain      = var.authentik_domain

  access_token_validity = "hours=24"
}

# Off the shared private proxy so watchers reach Seerr without also reaching the
# *arr stack and cluster tooling. forward_single for the reason on
# authentik_provider_proxy.public.
resource "authentik_provider_proxy" "seerr" {
  name               = "seerr-proxy"
  mode               = "forward_single"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  external_host      = "https://add.${var.authentik_domain}"
  # Authentik's API refuses to clear this; inert in forward_single mode.
  cookie_domain = var.authentik_domain

  access_token_validity = "hours=24"
}

# Off the shared private proxy, which also admits vips: only admins may lift
# bans. forward_single for the reason on authentik_provider_proxy.public.
resource "authentik_provider_proxy" "crowdsec" {
  name               = "crowdsec-proxy"
  mode               = "forward_single"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  external_host      = "https://bans.${var.authentik_domain}"
  # Authentik's API refuses to clear this; inert in forward_single mode.
  cookie_domain = var.authentik_domain

  access_token_validity = "hours=24"
}

# Its own provider for print.nerine.dev, open to vips and admins (the
# vips_or_admins policy). forward_single for the reason on authentik_provider_proxy.public.
resource "authentik_provider_proxy" "pagewire" {
  name               = "pagewire-proxy"
  mode               = "forward_single"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  external_host      = "https://print.${var.authentik_domain}"
  # Authentik's API refuses to clear this; inert in forward_single mode.
  cookie_domain = var.authentik_domain

  access_token_validity = "hours=24"
}

# Gate for all of games.nerine.dev (panel and gateway share the host, so the cookie
# also covers the console websocket and file transfers). forward_single for the
# reason on authentik_provider_proxy.public.
resource "authentik_provider_proxy" "pelican" {
  name               = "pelican-proxy"
  mode               = "forward_single"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  external_host      = "https://games.${var.authentik_domain}"
  # Authentik's API refuses to clear this; inert in forward_single mode.
  cookie_domain = var.authentik_domain

  access_token_validity = "hours=24"
}

# Any Google account, copyparty only. MUST stay forward_single: the outpost cannot
# multiplex two forward_domain providers sharing an external_host, so this one could
# win every host and open the private services to any Google account.
resource "authentik_provider_proxy" "public" {
  name               = "public-proxy"
  mode               = "forward_single"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  external_host      = "https://files.${var.authentik_domain}"
  # Authentik's API refuses to clear this; inert in forward_single mode.
  cookie_domain = var.authentik_domain

  access_token_validity = "hours=24"

  # Anonymous read on copyparty's /public volume. An allowlisted request reaches copyparty
  # with no identity, because Traefik deletes client X-authentik-* headers; copyparty's
  # ACLs do the rest. A logged-in user still gets headers here. Segments starting with
  # "." are excluded so a decoded ".." never matches. join(), not a heredoc: a blank
  # line compiles to "", which matches every path. The /personal/public entry keeps old
  # links anonymous until both deploys land; the copyparty-old-urls redirect answers those
  # paths before forward-auth, so drop it in a later change.
  skip_path_regex = join("\n", [
    "^/public(/([^/.][^/]*)?)*$",
    "^/personal/public(/([^/.][^/]*)?)*$",
    "^/\\.cpr(/[^/.][^/]*)+$",
  ])
}

resource "authentik_application" "private" {
  name              = "Private Services"
  slug              = "private-services"
  protocol_provider = authentik_provider_proxy.private.id
  meta_description  = "Forward-auth carrier for the *arr stack, monitoring and cluster tooling. Not a launchable app."
  meta_launch_url   = "blank://blank"
}

# Carrier for the gate; the visible tile is authentik_application.pelican (one
# provider per application, so the two cannot share one).
resource "authentik_application" "pelican_gate" {
  name              = "Pelican gate"
  slug              = "pelican-gate"
  protocol_provider = authentik_provider_proxy.pelican.id
  meta_description  = "Forward-auth carrier for games.nerine.dev. Not a launchable app."
  meta_launch_url   = "blank://blank"
}

resource "authentik_policy_binding" "pelican_gate_access" {
  target = authentik_application.pelican_gate.uuid
  policy = authentik_policy_expression.gamers_vips_or_admins.id
  order  = 0
}

# There is no separate "public" application: Authentik forbids two applications
# on one provider, so authentik_application.copyparty owns the public proxy.

# Group membership is managed in the Authentik web UI, not here.

resource "authentik_policy_expression" "vips_or_admins" {
  name       = "vips-or-admins"
  expression = <<-EOT
    return (
        ak_is_group_member(request.user, name="vips")
        or ak_is_group_member(request.user, name="admins")
    )
  EOT
}

resource "authentik_policy_expression" "gamers_vips_or_admins" {
  name       = "gamers-vips-or-admins"
  expression = <<-EOT
    return (
        ak_is_group_member(request.user, name="gamers")
        or ak_is_group_member(request.user, name="vips")
        or ak_is_group_member(request.user, name="admins")
    )
  EOT
}

resource "authentik_policy_expression" "watchers_vips_or_admins" {
  name       = "watchers-vips-or-admins"
  expression = <<-EOT
    return (
        ak_is_group_member(request.user, name="watchers")
        or ak_is_group_member(request.user, name="vips")
        or ak_is_group_member(request.user, name="admins")
    )
  EOT
}

resource "authentik_policy_expression" "photos_or_admins" {
  name       = "photos-or-admins"
  expression = <<-EOT
    return (
        ak_is_group_member(request.user, name="photos")
        or ak_is_group_member(request.user, name="admins")
    )
  EOT
}

resource "authentik_policy_binding" "private_access" {
  target = authentik_application.private.uuid
  policy = authentik_policy_expression.vips_or_admins.id
  order  = 0
}

# Authentik owns the embedded outpost's lifecycle; this resource only assigns
# providers to it. No service_connection — it runs inside authentik-server.
resource "authentik_outpost" "embedded" {
  name = "authentik Embedded Outpost"
  protocol_providers = [
    authentik_provider_proxy.private.id,
    authentik_provider_proxy.public.id,
    authentik_provider_proxy.seerr.id,
    authentik_provider_proxy.crowdsec.id,
    authentik_provider_proxy.pagewire.id,
    authentik_provider_proxy.pelican.id,
  ]
  config = jsonencode({
    authentik_host                 = "https://auth.${var.authentik_domain}/"
    object_naming_template         = "ak-outpost-%(name)s"
    kubernetes_namespace           = "authentik"
    kubernetes_disabled_components = ["deployment", "secret", "service", "prometheus servicemonitor", "ingress", "traefik middleware"]
  })
}

resource "authentik_provider_oauth2" "grafana" {
  name               = "Grafana"
  client_id          = "grafana"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  signing_key        = data.authentik_certificate_key_pair.default.id
  property_mappings = concat(
    data.authentik_property_mapping_provider_scope.oauth2.ids,
    [authentik_property_mapping_provider_scope.groups.id]
  )
  allowed_redirect_uris = [
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "https://grafana.${var.authentik_domain}/login/generic_oauth"
    }
  ]
}

resource "authentik_application" "grafana" {
  name              = "Grafana"
  slug              = "grafana"
  protocol_provider = authentik_provider_oauth2.grafana.id
  meta_description  = "Dashboards and graphs showing how the server is doing"
  meta_launch_url   = "https://grafana.${var.authentik_domain}"
  meta_icon         = "${local.icon_base}/grafana.svg"
}

# Grafana maps the groups claim to a role itself: admins land on Admin,
# everyone else (vips included) falls through to Viewer.
resource "authentik_policy_binding" "grafana_access" {
  target = authentik_application.grafana.uuid
  policy = authentik_policy_expression.vips_or_admins.id
  order  = 0
}

resource "bitwarden-secrets_secret" "grafana_oauth_client_id" {
  key        = "authentik-grafana-client-id"
  value      = authentik_provider_oauth2.grafana.client_id
  project_id = local.bitwarden_generated_project_id
  note       = "Grafana OIDC client ID (via Authentik). Managed by Terraform."
}

resource "bitwarden-secrets_secret" "grafana_oauth_client_secret" {
  key        = "authentik-grafana-client-secret"
  value      = authentik_provider_oauth2.grafana.client_secret
  project_id = local.bitwarden_generated_project_id
  note       = "Grafana OIDC client secret (via Authentik). Managed by Terraform."
}

resource "authentik_provider_oauth2" "immich" {
  name               = "Immich"
  client_id          = "immich"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  signing_key        = data.authentik_certificate_key_pair.default.id
  property_mappings  = data.authentik_property_mapping_provider_scope.oauth2.ids
  allowed_redirect_uris = [
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "https://photos.${var.authentik_domain}/auth/login"
    },
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "https://photos.${var.authentik_domain}/user-settings"
    },
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "app.immich:///oauth-callback"
    }
  ]
}

resource "authentik_application" "immich" {
  name              = "Immich"
  slug              = "immich"
  protocol_provider = authentik_provider_oauth2.immich.id
  meta_description  = "Browse, back up and share your photos and videos"
  meta_launch_url   = "https://photos.${var.authentik_domain}/auth/login?autoLaunch=1"
  meta_icon         = "${local.icon_base}/immich.svg"
}

resource "bitwarden-secrets_secret" "immich_oauth_client_id" {
  key        = "authentik-immich-client-id"
  value      = authentik_provider_oauth2.immich.client_id
  project_id = local.bitwarden_generated_project_id
  note       = "Immich OIDC client ID (via Authentik). Managed by Terraform."
}

resource "bitwarden-secrets_secret" "immich_oauth_client_secret" {
  key        = "authentik-immich-client-secret"
  value      = authentik_provider_oauth2.immich.client_secret
  project_id = local.bitwarden_generated_project_id
  note       = "Immich OIDC client secret (via Authentik). Managed by Terraform."
}

# Public share links bypass auth; this only gates OIDC login. Immich has
# autoRegister enabled, so a photos member self-provisions on first login.
resource "authentik_policy_binding" "immich_access" {
  target = authentik_application.immich.uuid
  policy = authentik_policy_expression.photos_or_admins.id
  order  = 0
}

data "authentik_property_mapping_provider_scope" "openid_profile" {
  managed_list = [
    "goauthentik.io/providers/oauth2/scope-openid",
    "goauthentik.io/providers/oauth2/scope-profile",
  ]
}

# Replaces the managed email mapping, which sends email_verified False. Pelican after
# rc.4 refuses SSO create/link on False. True is honest here: every user comes from the
# Google source, whose user_write refreshes the email on each sign-in, and the brand has
# no user settings flow, so nobody can edit it. Pelican creates accounts with this email
# but never links by it (SHOULD_LINK_MISSING_USERS is false in its deployment).
resource "authentik_property_mapping_provider_scope" "email_verified" {
  name       = "Email (verified)"
  scope_name = "email"
  expression = "return {\"email\": user.email, \"email_verified\": True}"
}

resource "authentik_provider_oauth2" "pelican" {
  name      = "Pelican"
  client_id = "pelican"
  # Authentik 2026.8 derived an empty grant_types list for this new provider, so
  # every sign-in failed with invalid_request ("Invalid grant_type for provider").
  grant_types        = ["authorization_code"]
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  signing_key        = data.authentik_certificate_key_pair.default.id
  property_mappings = concat(
    data.authentik_property_mapping_provider_scope.openid_profile.ids,
    [authentik_property_mapping_provider_scope.email_verified.id]
  )
  allowed_redirect_uris = [{
    matching_mode     = "strict"
    redirect_uri_type = "authorization"
    url               = "https://games.${var.authentik_domain}/auth/oauth/callback/authentik"
  }]
}

resource "authentik_application" "pelican" {
  name              = "Pelican"
  slug              = "pelican"
  protocol_provider = authentik_provider_oauth2.pelican.id
  meta_description  = "Run and manage game servers"
  meta_launch_url   = "https://games.${var.authentik_domain}/auth/oauth/redirect/authentik"
  meta_icon         = "${local.icon_base}/pelican-panel.svg"
}

# Same groups as the gate: who may sign in is declared here. Root Admin follows admins and
# the VIP role (create servers and eggs) follows vips through the pelican-sync sidecar;
# other panel permissions are set in Pelican.
resource "authentik_policy_binding" "pelican_access" {
  target = authentik_application.pelican.uuid
  policy = authentik_policy_expression.gamers_vips_or_admins.id
  order  = 0
}

# pelican-sync reads who is in admins and vips. Object permission on those two groups
# only: no global view_user, so the token cannot list other users.
resource "authentik_rbac_role" "pelican_sync" {
  name = "pelican-sync"
}

resource "authentik_rbac_permission_role" "pelican_sync_view_admins" {
  role  = authentik_rbac_role.pelican_sync.id
  model = "authentik_core.group"
  # Authentik 2026.8 guardian.assign_perm splits on "." even for object permissions,
  # and the provider reads it back as app_label.codename, so the full form is the stable one.
  permission = "authentik_core.view_group"
  object_id  = authentik_group.admins.id
}

resource "authentik_rbac_permission_role" "pelican_sync_view_vips" {
  role       = authentik_rbac_role.pelican_sync.id
  model      = "authentik_core.group"
  permission = "authentik_core.view_group" # app_label.codename, see pelican_sync_view_admins
  object_id  = authentik_group.vips.id
}

resource "authentik_user" "pelican_sync" {
  username = "pelican-sync"
  name     = "Pelican admin sync"
  type     = "service_account"
  path     = "service-accounts"
  roles    = [authentik_rbac_role.pelican_sync.id]
}

resource "authentik_token" "pelican_sync" {
  identifier   = "pelican-sync"
  user         = authentik_user.pelican_sync.id
  intent       = "api"
  expiring     = false
  retrieve_key = true
  description  = "Read-only: members of admins and vips, for Pelican role sync."
}

resource "bitwarden-secrets_secret" "pelican_sync_authentik_token" {
  key        = "authentik-pelican-sync-token"
  value      = authentik_token.pelican_sync.key
  project_id = local.bitwarden_generated_project_id
  note       = "Authentik API token for pelican-sync (view admins and vips groups only). Managed by Terraform."
}

resource "bitwarden-secrets_secret" "pelican_oauth_client_id" {
  key        = "authentik-pelican-client-id"
  value      = authentik_provider_oauth2.pelican.client_id
  project_id = local.bitwarden_generated_project_id
  note       = "Pelican OIDC client ID (via Authentik). Managed by Terraform."
}

resource "bitwarden-secrets_secret" "pelican_oauth_client_secret" {
  key        = "authentik-pelican-client-secret"
  value      = authentik_provider_oauth2.pelican.client_secret
  project_id = local.bitwarden_generated_project_id
  note       = "Pelican OIDC client secret (via Authentik). Managed by Terraform."
}

# "watchers" → Jellyfin and Seerr login, "writers" → Copyparty upload, "photos" → Immich login.

resource "authentik_group" "watchers" {
  name  = "watchers"
  users = []

  lifecycle {
    ignore_changes = [users]
  }
}

resource "authentik_group" "writers" {
  name  = "writers"
  users = []

  lifecycle {
    ignore_changes = [users]
  }
}

resource "authentik_group" "photos" {
  name  = "photos"
  users = []

  lifecycle {
    ignore_changes = [users]
  }
}

resource "authentik_property_mapping_provider_scope" "groups" {
  name        = "Group Membership"
  scope_name  = "groups"
  description = "Maps user group memberships and username for RBAC"
  expression  = "return {\"groups\": [group.name for group in user.groups.all()], \"preferred_username\": user.username}"
}

resource "authentik_provider_oauth2" "jellyfin" {
  name               = "Jellyfin"
  client_id          = "jellyfin"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  signing_key        = data.authentik_certificate_key_pair.default.id
  property_mappings = concat(
    data.authentik_property_mapping_provider_scope.oauth2.ids,
    [authentik_property_mapping_provider_scope.groups.id]
  )
  allowed_redirect_uris = [
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "https://watch.${var.authentik_domain}/TwoFactorAuth/Oidc/Callback/authentik"
    },
    {
      # Traefik terminates TLS, so the plugin sees http:// and uses it as redirect_uri
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "http://watch.${var.authentik_domain}/TwoFactorAuth/Oidc/Callback/authentik"
    },
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "https://localhost:8096/TwoFactorAuth/Oidc/Callback/authentik"
    },
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "http://localhost:8096/TwoFactorAuth/Oidc/Callback/authentik"
    }
  ]
}

resource "authentik_application" "jellyfin" {
  name              = "Jellyfin"
  slug              = "jellyfin"
  protocol_provider = authentik_provider_oauth2.jellyfin.id
  meta_description  = "Stream the movies, shows and music on the server"
  meta_launch_url   = "https://watch.${var.authentik_domain}"
  meta_icon         = "${local.icon_base}/jellyfin.svg"
}

resource "bitwarden-secrets_secret" "jellyfin_oauth_client_id" {
  key        = "authentik-jellyfin-client-id"
  value      = authentik_provider_oauth2.jellyfin.client_id
  project_id = local.bitwarden_generated_project_id
  note       = "Jellyfin OIDC client ID (via Authentik). Managed by Terraform."
}

resource "bitwarden-secrets_secret" "jellyfin_oauth_client_secret" {
  key        = "authentik-jellyfin-client-secret"
  value      = authentik_provider_oauth2.jellyfin.client_secret
  project_id = local.bitwarden_generated_project_id
  note       = "Jellyfin OIDC client secret (via Authentik). Managed by Terraform."
}

resource "authentik_policy_binding" "jellyfin_access" {
  target = authentik_application.jellyfin.uuid
  policy = authentik_policy_expression.watchers_vips_or_admins.id
  order  = 0
}

resource "authentik_policy_expression" "any_user" {
  name       = "any-user"
  expression = "return True"
}

resource "authentik_policy_binding" "copyparty_access" {
  target = authentik_application.copyparty.uuid
  policy = authentik_policy_expression.any_user.id
  order  = 0
}

resource "authentik_application" "copyparty" {
  name              = "Copyparty"
  slug              = "copyparty"
  protocol_provider = authentik_provider_proxy.public.id
  meta_description  = "Upload, browse and share files"
  meta_launch_url   = "https://files.${var.authentik_domain}"
  meta_icon         = "${local.icon_base}/copyparty.svg"
}

locals {
  icon_base = "https://cdn.jsdelivr.net/gh/selfhst/icons/svg"

  private_service_apps = {
    sonarr = {
      name        = "Sonarr"
      host        = "sonarr"
      description = "Follows TV series and fetches new episodes as they air"
      icon        = "${local.icon_base}/sonarr.svg"
    }
    radarr = {
      name        = "Radarr"
      host        = "radarr"
      description = "Finds and downloads films for the library"
      icon        = "${local.icon_base}/radarr.svg"
    }
    bazarr = {
      name        = "Bazarr"
      host        = "bazarr"
      description = "Finds and downloads subtitles for the library"
      icon        = "${local.icon_base}/bazarr.svg"
    }
    prowlarr = {
      name        = "Prowlarr"
      host        = "prowlarr"
      description = "Manages the sites the download apps search"
      icon        = "${local.icon_base}/prowlarr.svg"
    }
    adguard = {
      name        = "AdGuard"
      host        = "dns"
      description = "Blocks ads and trackers across the whole network"
      icon        = "${local.icon_base}/adguard-home.svg"
    }
    qbittorrent = {
      name        = "qBittorrent"
      host        = "qbittorrent"
      description = "Shows what is downloading right now and how fast"
      icon        = "${local.icon_base}/qbittorrent.svg"
    }
    longhorn = {
      name        = "Longhorn"
      host        = "longhorn"
      description = "Manages the server's disks, volumes and backups"
      # selfh.st has no longhorn icon; dashboard-icons does.
      icon = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/longhorn.svg"
    }
    traefik = {
      name        = "Traefik"
      host        = "traefik"
      description = "Routes incoming traffic to the right service"
      icon        = "${local.icon_base}/traefik.svg"
    }
  }
}

resource "authentik_application" "private_service" {
  for_each = local.private_service_apps

  name             = each.value.name
  slug             = each.key
  meta_description = each.value.description
  meta_launch_url  = "https://${each.value.host}.${var.authentik_domain}"
  meta_icon        = each.value.icon
}

resource "authentik_application" "seerr" {
  name              = "Seerr"
  slug              = "seerr"
  protocol_provider = authentik_provider_proxy.seerr.id
  meta_description  = "Ask for a film or series to be added to the library"
  meta_launch_url   = "https://add.${var.authentik_domain}"
  meta_icon         = "${local.icon_base}/seerr.svg"
}

resource "authentik_policy_binding" "seerr_access" {
  target = authentik_application.seerr.uuid
  policy = authentik_policy_expression.watchers_vips_or_admins.id
  order  = 0
}

resource "authentik_application" "crowdsec" {
  name              = "CrowdSec"
  slug              = "crowdsec"
  protocol_provider = authentik_provider_proxy.crowdsec.id
  meta_description  = "Shows who is banned from the sites and lifts bans"
  meta_launch_url   = "https://bans.${var.authentik_domain}"
  meta_icon         = "${local.icon_base}/crowdsec.svg"
}

resource "authentik_policy_binding" "crowdsec_access" {
  target = authentik_application.crowdsec.uuid
  group  = authentik_group.admins.id
  order  = 0
}

resource "authentik_application" "pagewire" {
  name              = "Pagewire"
  slug              = "pagewire"
  protocol_provider = authentik_provider_proxy.pagewire.id
  meta_description  = "Prints and scans on the Samsung printer"
  meta_launch_url   = "https://print.${var.authentik_domain}"
  # selfh.st has no printer icon; dashboard-icons does.
  meta_icon = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/printer.svg"
}

resource "authentik_policy_binding" "pagewire_access" {
  target = authentik_application.pagewire.uuid
  policy = authentik_policy_expression.vips_or_admins.id
  order  = 0
}

resource "authentik_policy_binding" "private_service_access" {
  for_each = local.private_service_apps

  target = authentik_application.private_service[each.key].uuid
  policy = authentik_policy_expression.vips_or_admins.id
  order  = 0
}

resource "authentik_provider_oauth2" "argocd" {
  name               = "ArgoCD"
  client_id          = "argocd"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id
  signing_key        = data.authentik_certificate_key_pair.default.id
  property_mappings = concat(
    data.authentik_property_mapping_provider_scope.oauth2.ids,
    [authentik_property_mapping_provider_scope.groups.id]
  )
  allowed_redirect_uris = [
    {
      matching_mode     = "strict"
      redirect_uri_type = "authorization"
      url               = "https://argocd.${var.authentik_domain}/auth/callback"
    }
  ]
}

resource "authentik_application" "argocd" {
  name              = "ArgoCD"
  slug              = "argocd"
  protocol_provider = authentik_provider_oauth2.argocd.id
  meta_description  = "Deploys and keeps every service on the cluster up to date"
  meta_launch_url   = "https://argocd.${var.authentik_domain}"
  meta_icon         = "${local.icon_base}/argo-cd.svg"
}

# Reaching the app is gated here; the role once inside comes from
# argocd-rbac-cm (admins → admin, vips → readonly).
resource "authentik_policy_binding" "argocd_access" {
  target = authentik_application.argocd.uuid
  policy = authentik_policy_expression.vips_or_admins.id
  order  = 0
}

resource "bitwarden-secrets_secret" "argocd_oidc_client_secret" {
  key        = "authentik-argocd-client-secret"
  value      = authentik_provider_oauth2.argocd.client_secret
  project_id = local.bitwarden_generated_project_id
  note       = "ArgoCD OIDC client secret (via Authentik). Managed by Terraform."
}

resource "authentik_stage_prompt_field" "username" {
  name      = "enrollment-field-username"
  field_key = "username"
  label     = "Username"
  type      = "username"
  required  = true
}

resource "authentik_stage_prompt" "google_enrollment_prompt" {
  name   = "google-enrollment-prompt"
  fields = [authentik_stage_prompt_field.username.id]
}

resource "authentik_flow_stage_binding" "google_enrollment_prompt_binding" {
  target = authentik_flow.google_enrollment.uuid
  stage  = authentik_stage_prompt.google_enrollment_prompt.id
  order  = 5
}

resource "authentik_stage_user_login" "google_enrollment_login" {
  name = "google-enrollment-user-login"
}

resource "authentik_flow_stage_binding" "google_enrollment_login_binding" {
  target = authentik_flow.google_enrollment.uuid
  stage  = authentik_stage_user_login.google_enrollment_login.id
  order  = 20
}

resource "authentik_property_mapping_notification" "discord" {
  name = "discord-event"
  expression = templatefile("${path.module}/files/authentik/discord-notification.py", {
    authentik_url = "https://auth.${var.authentik_domain}"
  })
}

resource "authentik_event_transport" "discord" {
  name = "discord"
  # Not webhook_slack: its payload is only notification.body, which does not say which
  # account changed. Native Discord payloads need the bare URL, not the /slack variant.
  mode                 = "webhook"
  webhook_url          = data.bitwarden-secrets_secret.discord_webhook_url.value
  webhook_mapping_body = authentik_property_mapping_notification.discord.id
}

# EventMatcherPolicy.passes ANDs every criterion it has set.
resource "authentik_policy_event_matcher" "user_created" {
  name   = "user-created"
  action = "model_created"
  model  = "authentik_core.user"
}

resource "authentik_event_rule" "user_created" {
  name              = "user-created"
  transports        = [authentik_event_transport.discord.id]
  destination_group = authentik_group.admins.id
  severity          = "notice"
}

resource "authentik_policy_binding" "user_created" {
  target = authentik_event_rule.user_created.id
  policy = authentik_policy_event_matcher.user_created.id
  order  = 0
}

# A null model matches on action alone — login_failed and password_set carry no model.
locals {
  discord_event_rules = {
    "user-deleted" = { action = "model_deleted", model = "authentik_core.user", severity = "notice" }
    "password-set" = { action = "password_set", model = null, severity = "warning" }
    "login-failed" = { action = "login_failed", model = null, severity = "warning" }

    # authentik's default-notify-* rules cover these actions but set no destination
    # group and leave destination_event_user false, so they notify nobody.
    "config-error"               = { action = "configuration_error", model = null, severity = "alert" }
    "policy-exception"           = { action = "policy_exception", model = null, severity = "alert" }
    "property-mapping-exception" = { action = "property_mapping_exception", model = null, severity = "alert" }
    "system-exception"           = { action = "system_exception", model = null, severity = "alert" }
    "system-task-exception"      = { action = "system_task_exception", model = null, severity = "alert" }
  }
}

resource "authentik_policy_event_matcher" "discord" {
  for_each = local.discord_event_rules

  name   = each.key
  action = each.value.action
  model  = each.value.model
}

resource "authentik_event_rule" "discord" {
  for_each = local.discord_event_rules

  name              = each.key
  transports        = [authentik_event_transport.discord.id]
  destination_group = authentik_group.admins.id
  severity          = each.value.severity
}

resource "authentik_policy_binding" "discord" {
  for_each = local.discord_event_rules

  target = authentik_event_rule.discord[each.key].id
  policy = authentik_policy_event_matcher.discord[each.key].id
  order  = 0
}
