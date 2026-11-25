#!/bin/bash
set -e
set -o pipefail

# Globals
fullpath=$(dirname "$0")
example="$fullpath/../conf/copyparty.example.conf"
target="$fullpath/../data/cfg/copyparty.conf"

# NOTE:
# Needs COPYPARTY_ADMIN_USER and COPYPARTY_ADMIN_PASS,
# read from the host's ".env" and ".env-secrets" when they are not already exported.
if [ -z "$COPYPARTY_ADMIN_PASS" ]; then
  set -a
  [ -f .env ] && source ./.env
  [ -f .env-secrets ] && source ./.env-secrets
  set +a
fi

for name in COPYPARTY_ADMIN_USER COPYPARTY_ADMIN_PASS; do
  if [ -z "${!name}" ]; then
    echo "ERROR: $name is not set, add it to this host's .env-secrets"
    exit 1
  fi
done

if [ -f "$target" ]; then
  exit 0
fi

mkdir -p "$(dirname "$target")"
sed \
  -e "s|__COPYPARTY_ADMIN_USER__|$COPYPARTY_ADMIN_USER|g" \
  -e "s|__COPYPARTY_ADMIN_PASS__|$COPYPARTY_ADMIN_PASS|g" \
  "$example" > "$target"
chmod 600 "$target"
echo "Generated: $target"
