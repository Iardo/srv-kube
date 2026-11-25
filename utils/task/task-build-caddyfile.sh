#!/bin/bash
set -e
set -o pipefail

# Regenerates a host's "caddyfile" on the host itself, from its own already
# deployed ".env"/".env-secrets.local" (the real values, filled in by
# "task-fill-secrets.sh" on this same host).
#
# A deploy only ever commits "caddyfile" from whatever a developer's local
# ".env-secrets.local" had at the time, which can drift from the real,
# live secrets this host generates for itself. Rebuilding it here, from the
# live secrets, removes that drift instead of relying on the committed file
# staying in sync by hand.
#
# Usage:
#   task-build-caddyfile.sh <host>  (e.g. "host/iardo-vps-iardolive")

host="$1"

python3 -c "
from source.caddy import Caddy
from source.host import Host

host = '$host'
conf = Host.conf_read(host, ('docker-compose.yml', 'komodo-dpl.yml'))
Caddy.build(host, conf)
"
