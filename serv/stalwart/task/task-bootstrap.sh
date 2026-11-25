#!/bin/bash
set -e
set -o pipefail

# Skips Stalwart's interactive setup wizard on a brand new deploy.
#
# Stalwart enters "bootstrap mode" (wizard only, no mail services) whenever its config.json
# is missing.
# This pre-writes a minimal one (just the data store location),
# starts the image once in "recovery mode" (plain HTTP admin API, no mail services either,
# but no wizard) against the same volumes the real container will use,
# applies the domain/hostname plan below through "stalwart-cli", then exits.
# The real "stalwart" service, started right after this by "docker compose up",
# finds config.json already there and starts straight into normal mode, already configured.
#
# Idempotent the correct way around: config.json is only written right before the plan
# is applied, and deleted again if the apply fails,
# so a half-finished attempt doesn't leave the host stuck thinking it's already bootstrapped.
# Once the plan applies successfully, every later run is a no-op (config.json already exists).
#
# This does NOT publish DNS records (SPF/DKIM/DMARC),
# that's still a manual, one-time step per domain, see readme.md.
#
# Usage:
#   task-bootstrap.sh <path-to-host-.env> <path-to-host-.env-secrets.local>

fullpath=$(dirname "$0")
host_env="$1"
host_secrets="$2"

CLI_IMAGE="docker.io/stalwartlabs/cli@sha256:4380a49b2bcd46094b8e2aa022d9ed94dc36b9dee004d74e9fb94d0668d7360b" # v2.0.1
# Only used as a throwaway shell to read/write a file in "stalwart-etc".
ALPINE_IMAGE="docker.io/library/alpine@sha256:4b7ce07002c69e8f3d704a9c5d6fd3053be500b7f1c69fc0d80990c2ad8dd412" # 3.22.2

read_var() {
  grep -E "^$1=" "$2" 2>/dev/null | tail -n 1 | cut -d= -f2-
}

caddy_domain=$(read_var CADDY_DOMAIN "$host_env")
stalwart_domain=$(read_var STALWART_DOMAIN "$host_env")
recovery_password=$(read_var STALWART_RECOVERY_ADMIN_PASSWORD "$host_secrets")

if [ -z "$caddy_domain" ] || [ -z "$stalwart_domain" ] || [ -z "$recovery_password" ]; then
  echo "task-bootstrap.sh: CADDY_DOMAIN/STALWART_DOMAIN/STALWART_RECOVERY_ADMIN_PASSWORD not resolved yet, skipping" >&2
  exit 0
fi

docker network inspect stalwart >/dev/null 2>&1 || docker network create stalwart >/dev/null
docker volume inspect stalwart-etc >/dev/null 2>&1 || docker volume create stalwart-etc >/dev/null
docker volume inspect stalwart-data >/dev/null 2>&1 || docker volume create stalwart-data >/dev/null

# Private ranges are never a real remote client, but they are what Stalwart sees for anything
# that reaches it through Docker (the bridge gateway for published ports, other containers).
# Its auto-ban would otherwise block that gateway after a few scans and drop every
# connection, including the reverse proxy's, with an empty reply.
# One "AllowedIp" line per range, upserted so applying it again only updates it.
allow_plan=$(printf '%s\n' \
  '{"@type":"upsert","object":"AllowedIp","matchOn":["address"],"value":{"a":{"address":"10.0.0.0/8","reason":"Private network"}}}' \
  '{"@type":"upsert","object":"AllowedIp","matchOn":["address"],"value":{"a":{"address":"172.16.0.0/12","reason":"Private network"}}}' \
  '{"@type":"upsert","object":"AllowedIp","matchOn":["address"],"value":{"a":{"address":"192.168.0.0/16","reason":"Private network"}}}')

if docker run --rm -v stalwart-etc:/etc/stalwart "$ALPINE_IMAGE" test -f /etc/stalwart/config.json 2>/dev/null; then
  # Already bootstrapped: keep the allowlist in place on a host that predates it.
  # Only possible while "stalwart" is up, on its first deploy the plan below carries it.
  if [ -n "$(docker ps -q -f name=^stalwart$ -f status=running)" ]; then
    allow_file=$(mktemp)
    echo "$allow_plan" > "$allow_file"
    chmod 644 "$allow_file"
    live_cli() {
      docker run --rm \
        --network container:stalwart \
        -v "$allow_file:/plan.ndjson:ro" \
        -e STALWART_URL=http://127.0.0.1:8080 \
        -e STALWART_USER=admin \
        -e STALWART_PASSWORD="$recovery_password" \
        "$CLI_IMAGE" "$@"
    }
    live_cli apply --file /plan.ndjson --quiet >/dev/null 2>&1 \
      || echo "task-bootstrap.sh: couldn't apply the private-network allowlist, continuing" >&2
    # A private address banned before the allowlist existed stays banned, so lift it too.
    blocked_ids=$(live_cli query BlockedIp --json 2>/dev/null \
      | grep -E '"address":"(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)' \
      | grep -oE '"id":"[^"]+"' | cut -d'"' -f4 || true)
    for blocked_id in $blocked_ids; do
      live_cli delete BlockedIp --ids "$blocked_id" >/dev/null 2>&1 || true
    done
    # Stalwart keeps the ban list in memory, a restart is what makes the removal take effect.
    if [ -n "$blocked_ids" ]; then
      docker restart stalwart >/dev/null 2>&1 || true
    fi
    rm -f "$allow_file"
  fi
  exit 0
fi

echo "Stalwart: first-run bootstrap (domain: $caddy_domain, hostname: $stalwart_domain) ..."

image=$(grep -oP '(?<=image: )\S+' "$fullpath/../docker-compose.yml" | head -n 1)

fail() {
  echo "task-bootstrap.sh: $1" >&2
  docker run --rm -v stalwart-etc:/etc/stalwart "$ALPINE_IMAGE" rm -f /etc/stalwart/config.json >/dev/null 2>&1 || true
  exit 1
}

cleanup() {
  docker rm -f stalwart-bootstrap >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker run --rm -v stalwart-etc:/etc/stalwart "$ALPINE_IMAGE" sh -c \
  "echo '{\"@type\":\"RocksDb\",\"path\":\"/var/lib/stalwart/\"}' > /etc/stalwart/config.json"

# A previous, still-running "stalwart" (stuck in its own bootstrap mode,
# with no config.json of its own, exactly the state this script fixes) would otherwise
# hold RocksDB's single-writer lock on "stalwart-data",
# and this recovery-mode container would fail to open it.
# Compose brings "stalwart" back up normally right after this script exits.
docker stop stalwart >/dev/null 2>&1 || true

docker rm -f stalwart-bootstrap >/dev/null 2>&1 || true
docker run -d --name stalwart-bootstrap \
  --network stalwart \
  -v stalwart-etc:/etc/stalwart \
  -v stalwart-data:/var/lib/stalwart \
  -e STALWART_RECOVERY_MODE=1 \
  -e STALWART_RECOVERY_ADMIN="admin:${recovery_password}" \
  "$image" -c /etc/stalwart/config.json >/dev/null \
  || fail "couldn't start the recovery-mode container"

plan=$(mktemp)
cat > "$plan" <<PLAN
{"@type":"upsert","object":"Domain","matchOn":["name"],"value":{"dom-a":{"name":"${caddy_domain}","certificateManagement":{"@type":"Manual"},"dkimManagement":{"@type":"Automatic"},"dnsManagement":{"@type":"Manual"}}}}
{"@type":"update","object":"SystemSettings","value":{"defaultHostname":"${stalwart_domain}","defaultDomainId":"#dom-a"}}
${allow_plan}
PLAN
# "stalwart-cli"'s image runs as a non-root, fixed UID, mktemp's default
# 0600 would leave it unable to read this bind-mounted file.
chmod 644 "$plan"

applied=0
for i in $(seq 1 20); do
  if docker run --rm \
    --network stalwart \
    -v "$plan:/plan.ndjson:ro" \
    -e STALWART_URL=http://stalwart-bootstrap:8080 \
    -e STALWART_USER=admin \
    -e STALWART_PASSWORD="$recovery_password" \
    "$CLI_IMAGE" apply --file /plan.ndjson --quiet 2>/dev/null; then
    applied=1
    break
  fi
  sleep 1
done
rm -f "$plan"

[ "$applied" = "1" ] || fail "stalwart-cli apply didn't succeed after 20 tries"

echo "Stalwart: bootstrap plan applied. DNS records (SPF/DKIM/DMARC) for ${caddy_domain} still need to be published by hand, see readme.md"
