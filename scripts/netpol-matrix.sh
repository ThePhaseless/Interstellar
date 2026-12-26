#!/usr/bin/env bash

# NetworkPolicy allow/deny matrix. Starts one netshoot probe per source role on
# every node, runs each row's TCP or DNS check from it, and prints a sorted TSV:
#   src_role  src_node  dst  port/proto  result
# result is OK, REFUSED, TIMEOUT, NODNS (name did not resolve) or MISSING
# (target Service, port or pod absent). Capture one run before a datapath
# change and diff it against a run after; the expected column (--list) is for
# human review, the script never judges a result.
#
# Usage: scripts/netpol-matrix.sh          run against the current kubectl context
#        scripts/netpol-matrix.sh --list   print the rows, no cluster access
#
# Probes are bare pods named nettest-<role>-<node>, labelled nettest=probe; the
# exit trap deletes every nettest=probe pod in the cluster.

set -euo pipefail

IMAGE="nicolaka/netshoot:v0.17"

# role  namespace  role label  hostNetwork
ROLES="
traefik              traefik        app=nettest                         false
default              default        app=nettest                         false
media-decluttarr     media          app=decluttarr                      false
media-nettest        media          app=nettest                         false
utilities-borgbackup utilities      app.kubernetes.io/name=borgbackup   false
utilities-nettest    utilities      app=nettest                         false
authentik            authentik      app=nettest                         false
observability        observability  app=nettest                         false
hostnet              kube-system    app=nettest                         true
"

# row  sources (comma list or all)  kind  target  port/proto  expected
# kind svc: nc to <name>.<ns>.svc.cluster.local on the Service port.
# kind dns: dig @<Service ClusterIP> nerine.dev, over UDP or TCP.
# kind pod: nc to the pod IP of the first Running pod matching <ns>/<selector>.
ROWS="
1  traefik                      svc  media/sonarr                                         8989/tcp  allow
1  traefik                      svc  media/radarr                                         7878/tcp  allow
1  traefik                      svc  media/prowlarr                                       9696/tcp  allow
1  traefik                      svc  media/bazarr                                         6767/tcp  allow
1  traefik                      svc  media/seerr                                          5055/tcp  allow
1  traefik                      svc  media/jellyfin                                       8096/tcp  allow
1  traefik                      svc  media/qbittorrent                                    8080/tcp  allow
2  default                      svc  media/sonarr                                         8989/tcp  deny
2  default                      svc  media/radarr                                         7878/tcp  deny
2  default                      svc  media/prowlarr                                       9696/tcp  deny
2  default                      svc  media/bazarr                                         6767/tcp  deny
2  default                      svc  media/seerr                                          5055/tcp  deny
2  default                      svc  media/jellyfin                                       8096/tcp  deny
2  default                      svc  media/qbittorrent                                    8080/tcp  deny
2  default                      svc  media/byparr                                         8191/tcp  deny
2  default                      svc  media/lapse                                          8080/tcp  deny
2  default                      svc  media/subtitle-sync                                  8080/tcp  deny
3  media-decluttarr             svc  media/sonarr                                         8989/tcp  allow
3  media-decluttarr             svc  media/radarr                                         7878/tcp  allow
3  media-decluttarr             svc  media/qbittorrent                                    8080/tcp  allow
3  media-decluttarr             svc  media/jellyfin                                       8096/tcp  deny
3  media-decluttarr             svc  media/prowlarr                                       9696/tcp  deny
3  media-decluttarr             svc  media/byparr                                         8191/tcp  deny
3  media-decluttarr             svc  media/lapse                                          8080/tcp  deny
3  media-decluttarr             svc  media/subtitle-sync                                  8080/tcp  deny
4  media-nettest                svc  media/sonarr                                         8989/tcp  deny
4  media-nettest                svc  media/qbittorrent                                    8080/tcp  deny
5  traefik                      svc  home/adguard                                         3000/tcp  allow
5  default                      svc  home/adguard                                         3000/tcp  deny
5  default                      dns  home/adguard-dns                                     53/udp    allow
5  default                      dns  home/adguard-dns                                     53/tcp    allow
6  traefik                      svc  utilities/copyparty                                  3923/tcp  allow
6  traefik                      svc  utilities/immich                                     3001/tcp  allow
6  default                      svc  utilities/copyparty                                  3923/tcp  deny
6  default                      svc  utilities/immich                                     3001/tcp  deny
6  utilities-nettest,authentik  svc  utilities/postfix                                    587/tcp   allow
6  default                      svc  utilities/postfix                                    587/tcp   deny
6  utilities-borgbackup         svc  utilities/immich                                     5432/tcp  allow
6  default                      svc  utilities/immich                                     5432/tcp  deny
6  default                      svc  utilities/immich-ml                                  3003/tcp  deny
7  traefik                      svc  printing/pagewire                                    8080/tcp  allow
7  default                      svc  printing/pagewire                                    8080/tcp  deny
7  default                      svc  printing/pagewire                                    8081/tcp  deny
7  hostnet                      svc  printing/pagewire                                    8081/tcp  allow
7  hostnet                      pod  printing/app=pagewire                                8081/tcp  allow
8  traefik                      svc  crowdsec/crowdsec-web-ui                             3000/tcp  allow
8  default                      svc  crowdsec/crowdsec-web-ui                             3000/tcp  deny
8  default                      svc  crowdsec/crowdsec-service                            8080/tcp  allow
9  default                      svc  argocd/argocd-repo-server                            8081/tcp  deny
9  default                      svc  argocd/argocd-redis                                  6379/tcp  deny
9  default                      svc  argocd/argocd-server                                 80/tcp    allow
9  default                      pod  argocd/app.kubernetes.io/name=argocd-server          8080/tcp  allow
9  default                      pod  argocd/app.kubernetes.io/name=argocd-application-controller 8082/tcp allow
9  default                      pod  argocd/app.kubernetes.io/name=argocd-repo-server     8084/tcp  allow
10 default                      svc  authentik/authentik-postgresql                       5432/tcp  allow
11 default                      svc  longhorn-system/longhorn-backend                     9500/tcp  deny
11 default                      svc  longhorn-system/longhorn-admission-webhook           9502/tcp  allow
12 observability                svc  longhorn-system/longhorn-backend                     9500/tcp  measure
12 observability                pod  media/app=sonarr                                     9707/tcp  measure
12 observability                pod  media/app=radarr                                     9708/tcp  measure
12 observability                pod  media/app=prowlarr                                   9709/tcp  measure
13 all                          dns  kube-system/kube-dns                                 53/udp    allow
"
# Notes on ports: immich's Service publishes 3001 for container port 2283, the
# port the policy names. argocd-server 8080, controller metrics 8082 and
# repo-server metrics 8084 have no Service here, so they are probed by pod IP.

# Runs inside a probe. stdin: "kind addr port proto dst" per line; $1 role, $2 node.
# shellcheck disable=SC2016 # expanded by the probe's sh, not here
INPOD='
check() {
  if [ "$1" = dns ]; then
    t=+notcp; [ "$4" = tcp ] && t=+tcp
    out=$(dig +time=2 +tries=1 "$t" @"$2" nerine.dev 2>&1)
  else
    out=$(nc -vz -w3 "$2" "$3" 2>&1)
  fi
  rc=$?
  if [ "$rc" -eq 0 ]; then r=OK
  else
    case $out in
      *[Rr]efused*) r=REFUSED ;;
      *getaddrinfo*|*"not resolve"*) r=NODNS ;;
      *) r=TIMEOUT ;;
    esac
  fi
  printf "%s\t%s\t%s\t%s/%s\t%s\n" "$role" "$node" "$5" "$3" "$4" "$r"
}
role=$1 node=$2
while read -r kind addr port proto dst; do check "$kind" "$addr" "$port" "$proto" "$dst" & done
wait
'

# Prints "row src_role kind target port/proto expected", sources expanded.
expand_rows() {
    local roles row src kind target port expected s
    roles=$(awk 'NF {print $1}' <<<"$ROLES" | paste -sd, -)
    while read -r row src kind target port expected; do
        [[ -z "$row" ]] && continue
        [[ "$src" == all ]] && src="$roles"
        IFS=, read -ra srcs <<<"$src"
        for s in "${srcs[@]}"; do
            printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$row" "$s" "$kind" "$target" "$port" "$expected"
        done
    done <<<"$ROWS"
}

dst_name() { # kind target
    if [[ "$1" == pod ]]; then
        local ns="${2%%/*}" sel="${2#*/}"
        echo "${ns}/${sel#*=}@podip"
    else
        echo "$2"
    fi
}

if [[ "${1:-}" == --list ]]; then
    printf 'row\tsrc_role\tdst\tport/proto\texpected\n'
    expand_rows | while IFS=$'\t' read -r row src kind target port expected; do
        printf '%s\t%s\t%s\t%s\t%s\n' "$row" "$src" "$(dst_name "$kind" "$target")" "$port" "$expected"
    done
    exit 0
elif [[ $# -gt 0 ]]; then
    echo "Usage: $0 [--list]" >&2
    exit 1
fi

tmp=$(mktemp -d)
cleanup() {
    kubectl delete pod -A -l nettest=probe --ignore-not-found --wait=true >/dev/null || true
    rm -rf "$tmp"
}
trap cleanup EXIT

mapfile -t nodes < <(kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}')
[[ ${#nodes[@]} -gt 0 ]] || { echo "no nodes found" >&2; exit 1; }

kubectl get svc -A -o json >"$tmp/svc.json"
declare -A svc_ip svc_ports
while IFS=$'\t' read -r key ip ports; do
    svc_ip[$key]="$ip"
    svc_ports[$key]=" $ports "
done < <(jq -r '.items[] | [.metadata.namespace + "/" + .metadata.name, .spec.clusterIP,
    ([.spec.ports[]? | "\(.port)/\(.protocol | ascii_downcase)"] | join(" "))] | @tsv' "$tmp/svc.json")

# Safety: a Service that selects a probe would route real traffic to it.
while read -r role ns label hostnet; do
    [[ -z "$role" ]] && continue
    labels=$(jq -cn --arg k "${label%%=*}" --arg v "${label#*=}" '{nettest: "probe", ($k): $v}')
    hits=$(jq -r --arg ns "$ns" --argjson l "$labels" '.items[]
        | select(.metadata.namespace == $ns and ((.spec.selector // {}) | length > 0)
                 and (.spec.selector | to_entries | all(.value == $l[.key])))
        | .metadata.name' "$tmp/svc.json")
    if [[ -n "$hits" ]]; then
        echo "abort: Service(s) in $ns select probe labels $labels: $hits" >&2
        exit 1
    fi
done <<<"$ROLES"

# Create the probes.
for node in "${nodes[@]}"; do
    while read -r role ns label hostnet; do
        [[ -z "$role" ]] && continue
        dns=ClusterFirst
        [[ "$hostnet" == true ]] && dns=ClusterFirstWithHostNet
        jq -n --arg name "nettest-$role-$node" --arg ns "$ns" --arg node "$node" \
            --arg k "${label%%=*}" --arg v "${label#*=}" --argjson hostnet "$hostnet" \
            --arg dns "$dns" --arg image "$IMAGE" '{
            apiVersion: "v1", kind: "Pod",
            metadata: {name: $name, namespace: $ns, labels: {nettest: "probe", ($k): $v}},
            spec: {nodeName: $node, hostNetwork: $hostnet, dnsPolicy: $dns,
                   restartPolicy: "Never", terminationGracePeriodSeconds: 0,
                   automountServiceAccountToken: false,
                   tolerations: [{operator: "Exists"}],
                   containers: [{name: "probe", image: $image, command: ["sleep", "infinity"]}]}}'
    done <<<"$ROLES"
done | jq -s '{apiVersion: "v1", kind: "List", items: .}' | kubectl create -f - >/dev/null

while read -r ns; do
    kubectl wait -n "$ns" --for=condition=Ready pod -l nettest=probe --timeout=180s >/dev/null
done < <(awk 'NF {print $2}' <<<"$ROLES" | sort -u)

# Resolve each target once and build per-role task lists.
declare -A addr_of
: >"$tmp/results"
while IFS=$'\t' read -r _row src kind target port expected; do
    num="${port%/*}" proto="${port#*/}"
    dst=$(dst_name "$kind" "$target")
    key="$kind $target $port"
    if [[ -z "${addr_of[$key]+x}" ]]; then
        addr=""
        case "$kind" in
        svc | dns)
            if [[ "${svc_ports[$target]:-}" == *" $port "* ]]; then
                ns="${target%%/*}" name="${target#*/}"
                if [[ "$kind" == svc ]]; then
                    addr="$name.$ns.svc.cluster.local"
                elif [[ "${svc_ip[$target]}" != None ]]; then
                    addr="${svc_ip[$target]}"
                fi
            fi
            ;;
        pod)
            addr=$(kubectl get pods -n "${target%%/*}" -l "${target#*/}" \
                --field-selector=status.phase=Running -o json |
                jq -r '[.items[].status.podIP | select(.)][0] // empty')
            ;;
        esac
        addr_of[$key]="$addr"
    fi
    addr="${addr_of[$key]}"
    if [[ -z "$addr" ]]; then
        for node in "${nodes[@]}"; do
            printf '%s\t%s\t%s\t%s\tMISSING\n' "$src" "$node" "$dst" "$port" >>"$tmp/results"
        done
    else
        printf '%s %s %s %s %s\n' "$kind" "$addr" "$num" "$proto" "$dst" >>"$tmp/tasks.$src"
    fi
done < <(expand_rows)

# Run every probe's checks at once; each probe runs its own checks in parallel.
pids=()
for node in "${nodes[@]}"; do
    while read -r role ns label hostnet; do
        [[ -z "$role" || ! -s "$tmp/tasks.$role" ]] && continue
        kubectl exec -i -n "$ns" "nettest-$role-$node" -- sh -c "$INPOD" probe "$role" "$node" \
            <"$tmp/tasks.$role" >"$tmp/out.$role.$node" &
        pids+=($!)
    done <<<"$ROLES"
done
for pid in "${pids[@]}"; do
    wait "$pid" || { echo "a probe exec failed; results incomplete" >&2; exit 1; }
done

printf 'src_role\tsrc_node\tdst\tport/proto\tresult\n'
cat "$tmp/results" "$tmp"/out.* | LC_ALL=C sort
