#!/usr/bin/env bash
# Fails when the Talos release in Terraform/variables.tf does not support the Kubernetes
# version set next to it. The limits come from the Talos source at that release's tag.

set -euo pipefail

VARIABLES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/Terraform/variables.tf"

variable_default() {
    sed -n "/^variable \"$1\"/,/^}/s/^ *default *= *\"\(.*\)\"/\1/p" "$VARIABLES"
}

talos="$(variable_default talos_version)"
kubernetes="$(variable_default kubernetes_version)"

[[ "$talos" =~ ^v[0-9]+\.[0-9]+\. ]] || { echo "::error::Cannot read talos_version from $VARIABLES"; exit 1; }
[[ "$kubernetes" =~ ^[0-9]+\.[0-9]+\. ]] || { echo "::error::Cannot read kubernetes_version from $VARIABLES"; exit 1; }

package="talos$(cut -d. -f1,2 <<<"${talos#v}" | tr -d .)"
source="$(curl -fsSL --retry 5 "https://raw.githubusercontent.com/siderolabs/talos/${talos}/pkg/machinery/compatibility/${package}/${package}.go")"

limit() {
    sed -n "s/^var $1KubernetesVersion = semver.MustParse(\"\(.*\)\")/\1/p" <<<"$source"
}

min="$(limit Minimum)"
max="$(limit Maximum)"
[[ -n "$min" && -n "$max" ]] || { echo "::error::No Kubernetes limits found in the Talos ${talos} source"; exit 1; }

if [[ "$(printf '%s\n' "$min" "$kubernetes" "$max" | sort -V)" != "$min"$'\n'"$kubernetes"$'\n'"$max" ]]; then
    echo "::error::Talos ${talos} supports Kubernetes ${min} to ${max}, not ${kubernetes}"
    exit 1
fi

echo "Talos ${talos} supports Kubernetes ${kubernetes} (${min} to ${max})"
