#!/bin/sh
# Seeds a minimal config on a fresh volume, so AdGuard never runs its install
# wizard, and strips any users: block, because AdGuard skips its login when the
# config has no users. dns.nerine.dev is already behind Authentik forward-auth,
# whose Remote-User header AdGuard cannot consume. Who can reach it is decided by
# the allow-traefik NetworkPolicy in apps/networkpolicies/home.yaml.
set -eu

CONF=/opt/adguardhome/conf/AdGuardHome.yaml

# Fresh volume: listen addresses only, and no filter lists, because Terraform's
# adguard_list_filter resources add every list and AdGuard rejects a duplicate URL.
if [ ! -f "$CONF" ]; then
  printf 'http:\n  address: 0.0.0.0:3000\ndns:\n  bind_hosts: [0.0.0.0]\n  port: 53\nfilters: []\n' >"$CONF"
  exit 0
fi

grep -q '^users:' "$CONF" || exit 0

# Anchored on indentation rather than `- name:`/`password:` so fields AdGuard
# adds to a user entry are dropped too.
awk '
  /^users:/ { skip = 1; next }
  skip && /^[[:space:]]/ { next }
  { skip = 0; print }
' "$CONF" >"$CONF.tmp" && mv "$CONF.tmp" "$CONF"
