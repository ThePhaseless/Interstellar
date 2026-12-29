locals {
  # Artwork, NFOs and trickplay go to /config (Longhorn, SSD) instead of next
  # to the media, so browsing never has to spin up the HDD pool behind /media.
  # Existing NFOs are still read; only Jellyfin's own writes move.
  jellyfin_media_library_options = {
    save_local_metadata       = false
    metadata_savers           = []
    save_trickplay_with_media = false
  }
}

resource "jellyfin_library" "movies" {
  collection_type = "movies"
  name            = "Movies"
  paths           = ["/media/Movies"]
  library_options = local.jellyfin_media_library_options
}

resource "jellyfin_library" "collections" {
  collection_type = "boxsets"
  name            = "Collections"
  paths           = ["/config/data/collections"]
}

resource "jellyfin_library" "tv_shows" {
  collection_type = "tvshows"
  name            = "TV Shows"
  paths           = ["/media/TVShows"]
  library_options = local.jellyfin_media_library_options
}

resource "jellyfin_plugin_repository" "jellyfin_stable" {
  name = "Jellyfin Stable"
  url  = "https://repo.jellyfin.org/files/plugin/manifest.json"
}

resource "jellyfin_plugin_repository" "jellyfin_security" {
  name = "Jellyfin Security"
  url  = "https://raw.githubusercontent.com/ZL154/JellyfinSecurity/main/manifest.json"
}

resource "jellyfin_plugin_repository" "intro_skipper" {
  name = "intro-skipper"
  url  = "https://intro-skipper.org/manifest.json"
}

resource "jellyfin_plugin_repository" "n00bcodr" {
  name = "n00bcodr"
  url  = "https://raw.githubusercontent.com/n00bcodr/jellyfin-plugins/main/10.11/manifest.json"
}

resource "jellyfin_plugin_repository" "iamparadox" {
  name = "iamparadox"
  url  = "https://www.iamparadox.dev/jellyfin/plugins/manifest.json"
}

resource "jellyfin_plugin" "jellyfin_security" {
  name = "Jellyfin Security"
  # Unpinned: Jellyfin's own plugin auto-update installs the newest build for
  # the running server's ABI, and each refresh adopts the installed version.
  repository = jellyfin_plugin_repository.jellyfin_security
}

# Unpinned like Jellyfin Security: Jellyfin's plugin auto-update owns the version.
resource "jellyfin_plugin" "anilist" {
  name       = "AniList"
  repository = jellyfin_plugin_repository.jellyfin_stable
}

resource "jellyfin_plugin" "thetvdb" {
  name       = "TheTVDB"
  repository = jellyfin_plugin_repository.jellyfin_stable
}

resource "jellyfin_plugin" "tmdb_box_sets" {
  name       = "TMDb Box Sets"
  repository = jellyfin_plugin_repository.jellyfin_stable
}

resource "jellyfin_plugin" "intro_skipper" {
  name       = "Intro Skipper"
  repository = jellyfin_plugin_repository.intro_skipper
}

resource "jellyfin_plugin" "jellyfin_enhanced" {
  name       = "Jellyfin Enhanced"
  repository = jellyfin_plugin_repository.n00bcodr
}

resource "jellyfin_plugin" "file_transformation" {
  name       = "File Transformation"
  repository = jellyfin_plugin_repository.iamparadox
}

resource "jellyfin_plugin" "javascript_injector" {
  name       = "JavaScript Injector"
  repository = jellyfin_plugin_repository.n00bcodr
}

# Jellyfin loads plugins only at startup, so a version change, including one
# Jellyfin's auto-update installed, restarts it to load that build.
resource "jellyfin_restart" "jellyfin_security" {
  # Intro Skipper's Jellyfin 12 build exits the process on an in-process
  # restart, so the pod comes back through the kubelet and the startup probe,
  # which takes longer than the default 120s.
  timeout = 300

  # On a fresh server every plugin loads only after this restart.
  depends_on = [
    jellyfin_plugin.anilist,
    jellyfin_plugin.thetvdb,
    jellyfin_plugin.tmdb_box_sets,
    jellyfin_plugin.intro_skipper,
    jellyfin_plugin.jellyfin_enhanced,
    jellyfin_plugin.file_transformation,
    jellyfin_plugin.javascript_injector,
  ]

  triggers = {
    plugin_version = jellyfin_plugin.jellyfin_security.version
    # Set at install and unchanged by updates: the plugin's configuration below
    # needs it loaded, but its auto-updates can wait for the next restart.
    javascript_injector_id = jellyfin_plugin.javascript_injector.id
  }
}

resource "jellyfin_security_plugin_configuration" "jellyfin_security" {
  plugin_id  = jellyfin_plugin.jellyfin_security.id
  depends_on = [jellyfin_restart.jellyfin_security]

  # Password login stays on as the emergency path for when Authentik is down,
  # and the Jellyfin provider logs in as admin with it (providers.tf). The local
  # admin account must therefore carry a long, unique password and no second factor.
  block_empty_password_login     = true
  disable_password_login         = false
  allow_admin_password_login     = true
  hide_builtin_two_factor_button = true
  hide_builtin_passkey_button    = true
  trust_forwarded_for            = true
  trusted_proxy_cidrs            = ["10.244.0.0/16"]

  oidc_providers = [
    {
      id                          = "authentik"
      display_name                = "Authentik"
      preset                      = "authentik"
      discovery_url               = "https://auth.${var.authentik_domain}/application/o/jellyfin/.well-known/openid-configuration"
      client_id                   = authentik_provider_oauth2.jellyfin.client_id
      scopes                      = ["openid", "profile", "email", "groups"]
      allowed_groups              = ["watchers", "vips", "admins"]
      admin_groups                = ["admins"]
      allow_admin_group_elevation = true
      auto_create_users           = true
      sync_profile_picture        = true
      omit_prompt_login           = true
      force_https                 = false
      allow_private_networks      = true
      additional_allowed_cidrs    = ["192.168.0.0/16"]

      # Without this, omit_prompt_login lets the next sign-in back through
      # with no credentials. The redirect URI stays empty: Authentik 400s a
      # post_logout_redirect_uri without id_token_hint, which the plugin lacks.
      rp_initiated_logout_enabled      = true
      rp_initiated_logout_redirect_uri = ""
    }
  ]

  # Write-only: never stored in state. Bump the version to resend a rotated secret.
  oidc_client_secrets_wo = {
    authentik = authentik_provider_oauth2.jellyfin.client_secret
  }
  oidc_client_secrets_wo_version = 1
}

# Settings left out keep the value the plugin has.
resource "jellyfin_enhanced_plugin_configuration" "this" {
  plugin_id  = jellyfin_plugin.jellyfin_enhanced.id
  depends_on = [jellyfin_restart.jellyfin_security]

  activity_feed_enabled        = true
  calendar_page_enabled        = true
  calendar_use_native_tab      = true
  calendar_time_format         = "17:00/17:30"
  downloads_page_enabled       = true
  downloads_use_native_tab     = true
  downloads_history_admin_only = true
  recommendations_page_enabled = true
  show_release_dates           = true

  spoiler_strip_series_overview = true
  mdblist_ratings_sources       = "tmdb,tomatoes,popcorn,imdb,trakt,metacritic,metacriticuser,letterboxd,rogerebert,myanimelist,anilist,master"

  jellyseerr_enabled                            = true
  jellyseerr_urls                               = "http://seerr:5055"
  jellyseerr_url_mappings                       = "https://watch.${var.authentik_domain}|https://add.${var.authentik_domain}"
  jellyseerr_auto_import_users                  = true
  jellyseerr_available_poster_links_to_jellyfin = true
  jellyseerr_search_exclude_library_items       = true
  jellyseerr_use_more_info_modal                = false
  auto_movie_request_fallback_on_4k             = true
  trigger_seerr_scan_on_item_added              = true

  arr_tags_sync_enabled = true

  # Terraform cannot read these back: bump a version to resend a changed value.
  tmdb_api_key_wo               = data.bitwarden-secrets_secret.jellyfin_enhanced["tmdb-api-key"].value
  tmdb_api_key_wo_version       = 1
  jellyseerr_api_key_wo         = data.bitwarden-secrets_secret.jellyfin_enhanced["seerr-api-key"].value
  jellyseerr_api_key_wo_version = 1

  # UrlMappings is "<Jellyfin address the browser uses>|<address its links open>".
  sonarr_instances_wo = jsonencode([{
    Name        = "Sonarr"
    Url         = "http://sonarr:8989"
    ApiKey      = data.bitwarden-secrets_secret.sonarr_api_key.value
    UrlMappings = "https://watch.${var.authentik_domain}|https://sonarr.${var.authentik_domain}"
    Enabled     = true
  }])
  sonarr_instances_wo_version = 1
  radarr_instances_wo = jsonencode([{
    Name        = "Radarr"
    Url         = "http://radarr:7878"
    ApiKey      = data.bitwarden-secrets_secret.radarr_api_key.value
    UrlMappings = "https://watch.${var.authentik_domain}|https://radarr.${var.authentik_domain}"
    Enabled     = true
  }])
  radarr_instances_wo_version = 1
}

resource "jellyfin_plugin_configuration" "intro_skipper" {
  plugin_id  = jellyfin_plugin.intro_skipper.id
  depends_on = [jellyfin_restart.jellyfin_security]

  # Keys left out keep the value the plugin has.
  merge = true

  configuration_json = jsonencode({
    # Lets Intro Skipper change the web player's skip button.
    UseFileTransformationPlugin = true
  })
}

resource "jellyfin_plugin_configuration" "javascript_injector" {
  plugin_id  = jellyfin_plugin.javascript_injector.id
  depends_on = [jellyfin_restart.jellyfin_security]

  # Keys left out keep the value the plugin has.
  merge = true

  configuration_json = jsonencode({
    CustomJavaScripts = [{
      Name    = "Default audio language"
      Script  = file("${path.module}/files/jellyfin/default-audio.js")
      Enabled = true
      # Runs after login, when there is a user to configure.
      RequiresAuthentication = true
    }]
  })
}

resource "jellyfin_networking_configuration" "this" {
  known_proxies                  = ["10.244.0.0/16"]
  published_server_uri_by_subnet = ["all=https://watch.${var.authentik_domain}"]
}

resource "jellyfin_branding_configuration" "this" {
  custom_css = file("${path.module}/files/jellyfin/branding/custom.css")
}

resource "jellyfin_encoding_configuration" "this" {
  enable_throttling       = true
  enable_segment_deletion = true
}

resource "jellyfin_system_configuration" "this" {
  remote_client_bitrate_limit = 150000000

  # Authentik-provisioned users have no Jellyfin password, so Quick Connect is
  # their only way to authenticate Seerr against Jellyfin.
  quick_connect_available = true

  # Every write sends each known attribute, so leaving this unmanaged would let
  # a stale state value re-enable the legacy auth Jellyfin 12 turned off.
  enable_legacy_authorization = false
}

resource "jellyfin_api_key" "seerr" {
  app_name = "Seerr"
}

# Sonarr and Radarr's Jellyfin connections (servarr.tf) authenticate with this key.
resource "jellyfin_api_key" "servarr" {
  app_name = "Servarr"

  # Sonarr and Radarr test-connect to Jellyfin when saving their connection.
  depends_on = [jellyfin_restart.jellyfin_security]
}
