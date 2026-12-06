#!/usr/bin/env bash
# Tests the local Traefik plugin and loads it in the Traefik image the chart deploys.
# A plugin that fails to load disables every Traefik plugin, CrowdSec's included
# (see Kubernetes/AGENTS.md), so run this before a plugin change or a Traefik bump ships.
# shortcut: proves the plugin loads, not how it behaves inside Traefik; add a request
# through a test router when the plugin grows beyond one response rewrite.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TRAEFIK_DIR="${REPO_ROOT}/Kubernetes/bootstrap/traefik"
PLUGIN_DIR="${TRAEFIK_DIR}/plugins/authentik-challenge"
CONFIGMAP="traefik-plugin-authentik-challenge"
MODULE="$(awk '$1 == "module" {print $2}' "${PLUGIN_DIR}/go.mod")"
CONTAINER="traefik-plugin-test-$$"

go -C "${PLUGIN_DIR}" vet ./...
go -C "${PLUGIN_DIR}" test ./...

RENDERED="$(kustomize build --enable-helm "${TRAEFIK_DIR}")"

# The container below mounts the directory, the pod mounts the ConfigMap: a file
# missing from configMapGenerator would pass here and break Traefik in the cluster.
# Subdirectories are listed too: a ConfigMap is flat and cannot ship a sub-package.
shipped="$(NAME="${CONFIGMAP}" yq 'select(.kind == "ConfigMap" and .metadata.name == strenv(NAME)) | .data | keys | .[]' <<<"${RENDERED}" | LC_ALL=C sort)"
present="$(find "${PLUGIN_DIR}" -mindepth 1 -maxdepth 1 ! -name '*_test.go' -printf '%f\n' | LC_ALL=C sort)"
if [[ "${shipped}" != "${present}" ]]; then
    LC_ALL=C comm -13 <(echo "${shipped}") <(echo "${present}") | sed -n "/./s|^|✗ missing from ConfigMap ${CONFIGMAP}: |p"
    LC_ALL=C comm -23 <(echo "${shipped}") <(echo "${present}") | sed -n "/./s|^|✗ in ConfigMap ${CONFIGMAP} but not in ${PLUGIN_DIR}: |p"
    exit 1
fi

IMAGE="$(yq 'select(.kind == "Deployment" and .metadata.name == "traefik") | .spec.template.spec.containers[0].image' <<<"${RENDERED}")"
echo "Loading ${MODULE} in ${IMAGE}"

trap 'docker rm -f "${CONTAINER}" >/dev/null 2>&1 || true' EXIT
# Same user, capabilities and read-only root as the rendered pod.
docker run -d --name "${CONTAINER}" --read-only --user 65532:65532 --cap-drop ALL \
    -v "${PLUGIN_DIR}:/plugins-local/src/${MODULE}:ro" \
    "${IMAGE}" --log.level=INFO --entrypoints.web.address=:8000 \
    "--experimental.localPlugins.authentik-challenge.moduleName=${MODULE}" >/dev/null

for _ in $(seq 1 30); do
    logs="$(docker logs "${CONTAINER}" 2>&1)"
    if grep -q "Plugins loaded" <<<"${logs}"; then
        echo "✓ Traefik loaded the plugin"
        exit 0
    fi
    if grep -q "Plugins are disabled" <<<"${logs}" || [[ -z "$(docker ps -q -f "name=${CONTAINER}")" ]]; then
        tail -n 5 <<<"${logs}"
        echo "✗ Traefik failed to load the plugin"
        exit 1
    fi
    sleep 1
done

tail -n 5 <<<"${logs}"
echo "✗ Traefik logged no plugin result within 30s"
exit 1
