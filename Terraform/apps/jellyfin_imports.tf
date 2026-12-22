# One-time adoption of what was set up on the server by hand, found with
# jellyfin-import. Remove this file after the first apply: on a fresh server
# these objects do not exist yet and the imports would fail the plan.
import {
  to = jellyfin_plugin_repository.jellyfin_stable
  id = "Jellyfin Stable"
}

import {
  to = jellyfin_plugin_repository.intro_skipper
  id = "intro-skipper"
}

import {
  to = jellyfin_plugin_repository.n00bcodr
  id = "n00bcodr"
}

import {
  to = jellyfin_plugin_repository.iamparadox
  id = "iamparadox"
}

import {
  to = jellyfin_plugin.anidb
  id = "a2b2a7edaa284521a64a63d86901f246"
}

import {
  to = jellyfin_plugin.anilist
  id = "1bd2288444be40f3ad95fc4a7834ba2c"
}

import {
  to = jellyfin_plugin.thetvdb
  id = "a677c0dafac54cde941a7134223f14c8"
}

import {
  to = jellyfin_plugin.tmdb_box_sets
  id = "bc4aad2ed3d04725a5e2fd07949e5b42"
}

import {
  to = jellyfin_plugin.intro_skipper
  id = "c83d86bba1e04c35a113e2101cf4ee6b"
}

import {
  to = jellyfin_plugin.jellyfin_enhanced
  id = "f69e946a4b3c4e9a8f0a8d7c1b2c4d9b"
}

import {
  to = jellyfin_plugin.file_transformation
  id = "5e87cc92571a4d8d8d98d2d4147f9f90"
}

import {
  to = jellyfin_api_key.seerr
  id = "Seerr"
}

import {
  to = jellyfin_enhanced_plugin_configuration.this
  id = "f69e946a4b3c4e9a8f0a8d7c1b2c4d9b"
}
