terraform {
  required_version = ">= 1.15.1"

  required_providers {
    sonarr = {
      source  = "devopsarr/sonarr"
      version = ">= 3.4.2"
    }
    radarr = {
      source  = "devopsarr/radarr"
      version = ">= 2.3.5"
    }
    prowlarr = {
      source  = "devopsarr/prowlarr"
      version = ">= 3.2.0"
    }
    adguard = {
      source  = "gmichels/adguard"
      version = ">= 1.3.0"
    }
    authentik = {
      source = "goauthentik/authentik"
      # ~> so lock file maintenance (which ignores packageRules) cannot move it across a release; renovate.json5 holds those
      version = "~> 2026.11.0"
    }
    jellyfin = {
      source  = "ThePhaseless/jellyfin"
      version = "0.12.0"
    }
    bazarr = {
      source  = "ThePhaseless/bazarr"
      version = "0.1.0"
    }
    bitwarden-secrets = {
      source  = "bitwarden/bitwarden-secrets"
      version = "1.0.1"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.7.0"
    }
  }
}
