resource "bazarr_sonarr_configuration" "this" {
  ip             = "sonarr"
  port           = 8989
  apikey         = data.bitwarden-secrets_secret.sonarr_api_key.value
  only_monitored = true
}

resource "bazarr_radarr_configuration" "this" {
  ip             = "radarr"
  port           = 7878
  apikey         = data.bitwarden-secrets_secret.radarr_api_key.value
  only_monitored = true
}

resource "bazarr_languages" "this" {
  enabled = ["en", "pl"]
}

resource "bazarr_language_profile" "default" {
  name = "Default"
  languages = [
    { language = "en" },
    { language = "pl" },
  ]

  # Destroying the profile takes it away from every series and movie. This guard
  # goes with the block, so `terraform state rm` the profile before deleting it here.
  lifecycle {
    prevent_destroy = true
  }
}

resource "bazarr_opensubtitlescom_configuration" "this" {
  username = data.bitwarden-secrets_secret.bazarr["bazarr-opensubtitlescom-username"].value
  password = data.bitwarden-secrets_secret.bazarr["bazarr-opensubtitlescom-password"].value
}

# Stored but unused: "addic7ed" is off on purpose. Add it to enabled_providers to turn it on.
resource "bazarr_addic7ed_configuration" "this" {
  username = data.bitwarden-secrets_secret.bazarr["bazarr-addic7ed-username"].value
  password = data.bitwarden-secrets_secret.bazarr["bazarr-addic7ed-password"].value
  cookies  = data.bitwarden-secrets_secret.bazarr["bazarr-addic7ed-cookies"].value
  # Must match the browser the cookies come from.
  user_agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36"
}

resource "bazarr_anidb_configuration" "this" {
  # The provider does not mark api_client as sensitive; the Bitwarden value does.
  api_client     = data.bitwarden-secrets_secret.bazarr["bazarr-anidb-api-client"].value
  api_client_ver = 1
}

resource "bazarr_translator_configuration" "this" {
  translator_type = "gemini"
  gemini_keys     = [data.bitwarden-secrets_secret.bazarr["bazarr-gemini-api-key"].value]
  gemini_model    = "gemini-3-flash-preview"
}

resource "bazarr_general_configuration" "this" {
  use_sonarr = true
  use_radarr = true

  serie_default_enabled = true
  serie_default_profile = bazarr_language_profile.default.id
  movie_default_enabled = true
  movie_default_profile = bazarr_language_profile.default.id

  enabled_integrations = ["anidb"]
  enabled_providers = [
    "animesubinfo",
    "animetosho",
    "embeddedsubtitles",
    "napiprojekt",
    "napisy24",
    "opensubtitlescom",
    "subvault",
    "yifysubtitles",
  ]
  minimum_score       = 85
  minimum_score_movie = 93
  subzero_mods        = ["OCR_fixes", "common", "emoji", "remove_HI"]

  # Bazarr connects as soon as use_sonarr/use_radarr are on, so the addresses come first.
  depends_on = [
    bazarr_sonarr_configuration.this,
    bazarr_radarr_configuration.this,
  ]
}

resource "bazarr_subsync_configuration" "this" {
  use_subsync = true
  engine      = "lapse"
  lapse_url   = "http://subtitle-sync:8080"
  force_audio = false
  debug       = false
}
