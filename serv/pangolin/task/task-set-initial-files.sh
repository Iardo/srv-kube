#!/bin/bash
set -e
set -o pipefail

# Globals
fullpath=$(dirname "$0")
folder_conf="$fullpath/../conf"

# NOTE:
# Needs PANGOLIN_BASE_DOMAIN, PANGOLIN_DASHBOARD_DOMAIN and PANGOLIN_LETSENCRYPT_EMAIL,
# read from the host's ".env" and ".env-secrets" when they are not already exported.
if [ -z "$PANGOLIN_DASHBOARD_DOMAIN" ]; then
  set -a
  [ -f .env ] && source ./.env
  [ -f .env-secrets ] && source ./.env-secrets
  set +a
fi

for name in PANGOLIN_BASE_DOMAIN PANGOLIN_DASHBOARD_DOMAIN PANGOLIN_LETSENCRYPT_EMAIL; do
  if [ -z "${!name}" ]; then
    echo "ERROR: $name is not set, add it to this host's .env-secrets"
    exit 1
  fi
done

generate() {
  local example="$1"
  local target="${example/.example/}"
  if [ -f "$target" ]; then
    return
  fi
  sed \
    -e "s|__PANGOLIN_BASE_DOMAIN__|$PANGOLIN_BASE_DOMAIN|g" \
    -e "s|__PANGOLIN_DASHBOARD_DOMAIN__|$PANGOLIN_DASHBOARD_DOMAIN|g" \
    -e "s|__PANGOLIN_LETSENCRYPT_EMAIL__|$PANGOLIN_LETSENCRYPT_EMAIL|g" \
    "$example" > "$target"
  echo "Generated: $target"
}

mkdir -p "$fullpath/../data/letsencrypt"
generate "$folder_conf/config.example.yml"
generate "$folder_conf/traefik/traefik_config.example.yml"
generate "$folder_conf/traefik/dynamic_config.example.yml"
