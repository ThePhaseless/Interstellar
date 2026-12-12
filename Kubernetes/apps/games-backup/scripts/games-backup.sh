#!/bin/sh
# Game volumes live in pelican-servers, where the pelican-k8s gateway and operator Roles read every Secret, so the borg key
# stays in pelican, and a keyless pod there streams each volume over `kubectl exec` into `borg import-tar`.
set -eu
# shellcheck disable=SC3040 # busybox ash has pipefail
set -o pipefail

info() { printf '\n%s %s\n\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >&2; }
# All backup jobs share one repo and borg 1.4 waits 1s for its lock (there is no env var for it), so an overrunning job fails the next one.
borg() { command borg --lock-wait 3600 "$@"; }
# borg exits 1 for warnings; the archive is still complete.
warn_ok() { "$@" || [ $? -eq 1 ]; }

: "${BORG_PASSPHRASE:?BORG_PASSPHRASE required}"
: "${BORG_REPO:?BORG_REPO required}"
: "${BORG_SERVER_HOST:?BORG_SERVER_HOST required}"

info "Installing borgbackup, kubectl and jq..."
apk add --no-cache borgbackup openssh-client kubectl jq >/dev/null 2>&1
borg --version

info "Configuring SSH..."
mkdir -p ~/.ssh
chmod 700 ~/.ssh
cp /secrets/ssh/id_ed25519 ~/.ssh/id_ed25519
chmod 600 ~/.ssh/id_ed25519
ssh-keyscan -p 23 "$BORG_SERVER_HOST" >>~/.ssh/known_hosts 2>/dev/null

cat >~/.ssh/config <<EOF
Host ${BORG_SERVER_HOST}
    Port 23
    IdentityFile ~/.ssh/id_ed25519
    StrictHostKeyChecking accept-new
    ServerAliveInterval 30
    ServerAliveCountMax 5
EOF
chmod 600 ~/.ssh/config

NS=pelican-servers
WORKERS=""
# Worker pods run no borg, so deleting them never leaves the repo locked. Never delete or kill this pod's own borg.
# shellcheck disable=SC2329 # called by the EXIT trap
cleanup() {
    for worker in $WORKERS; do
        kubectl -n "$NS" delete pod "$worker" --wait=false --ignore-not-found >/dev/null 2>&1 || true
    done
}
trap cleanup EXIT
# ash runs no EXIT trap on a signal, and defers a trap until the foreground command ends, so long steps run as `& wait`.
trap 'exit 143' INT TERM

claims=$(
    kubectl -n "$NS" get pvc -l pelican-k8s.io/component=data -o json |
        jq -r '.items[] | select(.status.phase == "Bound") | [.metadata.name, .metadata.labels["pelican-k8s.io/server-uuid"] // ""] | @tsv'
)
if [ -z "$claims" ]; then
    # Zero servers is a valid state; failing here would turn app-of-apps Degraded.
    info "No game volumes"
    exit 0
fi

FAILED=0
exec_rc_file=$(mktemp)
# Heredoc loop keeps variable updates in the current shell (no subshell).
while IFS="$(printf '\t')" read -r claim uuid; do
    if [ -z "$uuid" ]; then
        info "Skipping '$claim': no pelican-k8s.io/server-uuid label"
        FAILED=1
        continue
    fi

    node=$(
        kubectl -n "$NS" get pods -l "pelican-k8s.io/server-uuid=$uuid" -o json |
            jq -r --arg claim "$claim" '
              .items[]
              | select(.status.phase == "Running")
              | select(any(.spec.volumes[]?; .persistentVolumeClaim.claimName == $claim))
              | .spec.nodeName // empty
            ' |
            sed -n '1p'
    )

    pod="games-backup-$uuid"
    WORKERS="$WORKERS $pod"
    info "Starting worker '$pod' for '$claim' on node '${node:-any}'"
    kubectl -n "$NS" delete pod "$pod" --ignore-not-found --wait=true
    if ! sed -e "s/__UUID__/$uuid/" -e "s/__CLAIM__/$claim/" -e "s/__NODE__/$node/" /scripts/worker-pod.yaml | kubectl create -f - ||
        ! { kubectl -n "$NS" wait --for=condition=Ready "pod/$pod" --timeout=600s & wait $!; }; then
        info "Worker '$pod' did not start"
        FAILED=1
        kubectl -n "$NS" delete pod "$pod" --wait=false --ignore-not-found || true
        continue
    fi

    name="gs-${uuid}-$(date -u +%Y-%m-%dT%H:%M:%S)"
    info "Backing up '$claim' as '$name'"
    # GNU tar exits 1 when a file changed or shrank during the read and pads it; that is a warning, as in borg-backup.sh.
    # shellcheck disable=SC2016
    if {
        kubectl -n "$NS" exec "$pod" -- sh -c 'tar --numeric-owner -C / -cf - data; rc=$?; [ "$rc" -le 1 ] || exit 2'
        echo $? >"$exec_rc_file"
    } | borg import-tar --stats --show-rc --compression zstd "::$name" - & wait $!; then
        rc=0
    else
        rc=$?
    fi
    exec_rc=$(cat "$exec_rc_file")

    if [ "$exec_rc" -ne 0 ]; then
        # tar fatal = 2, kubectl transport loss = 1: the stream may be cut short.
        info "Streaming '$claim' failed (exec rc $exec_rc); dropping '$name'"
        FAILED=1
        borg delete "::$name" || true
    elif [ "$rc" -ge 2 ]; then
        FAILED=1
    fi
    kubectl -n "$NS" delete pod "$pod" --wait=false --ignore-not-found || true

    info "Pruning 'gs-${uuid}-*' archives..."
    warn_ok borg prune --list --show-rc --glob-archives "gs-${uuid}-*" \
        --keep-daily 7 --keep-weekly 4 --keep-monthly 6 || FAILED=1
done <<EOF
$claims
EOF

info "Compacting repository..."
warn_ok borg compact || FAILED=1

exit "$FAILED"
