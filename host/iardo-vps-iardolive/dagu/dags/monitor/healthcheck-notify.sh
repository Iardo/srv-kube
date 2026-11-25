#!/bin/sh
# Usage: healthcheck-notify.sh <host>
# Needs UNHEALTHY and DAGU_NTFY_TOKEN in the environment.
# Sends at most one notification per day while containers stay unhealthy.
host="$1"
state="/var/lib/dagu/healthcheck-notified-$host"
today=$(date +%F)

if [ -z "$UNHEALTHY" ]; then
  rm -f "$state"
  exit 0
fi

[ "$(cat "$state" 2>/dev/null)" = "$today" ] && exit 0

curl -sS --fail-with-body -X POST \
  -H "Authorization: Bearer $DAGU_NTFY_TOKEN" \
  -H "Title: Unhealthy containers on iardo-vps-$host" \
  -H "Priority: high" \
  -H "Tags: warning" \
  -d "$UNHEALTHY" \
  https://ntfy.iardo.live/servers-monitoring &&
  echo "$today" > "$state"
