#!/bin/bash
set -e
set -o pipefail

# Fills in empty secret values left by "source/secret.py" with real ones,
# generated on this host and never committed to git.
#
# Only touches lines that are still empty, so it's safe to run on every
# deploy: once a value is filled it's left alone. To rotate one by hand,
# blank it out in ".env-secrets.local" and redeploy.
#
# A "bcrypt:VARNAME" spec hashes another var's own already-resolved value
# instead of generating a new one, used for Caddy's "basic_auth" directive,
# which needs a bcrypt hash, not the plaintext password itself.
# That referenced var must appear earlier in the file, same requirement
# "source/serv.py"'s "envs_list" entries already have to follow.
#
# A "bcrypt-escaped:VARNAME" spec does the same hashing, but doubles every
# "$" in the result twice over (one "$" becomes four), for a value read back
# through a docker-compose "environment:" entry. Getting there crosses two
# separate interpolation passes, each collapsing "$$" to "$": once when this
# very file is loaded as an "additional_env_file", and again when Compose
# substitutes the resolved value into the "${VAR}" reference itself. A single
# doubling only survives one of those passes and still mangles the hash.
#
# Usage:
#   task-fill-secrets.sh <path-to-.env-secrets.local>

file="$1"

if [ ! -f "$file" ]; then
  exit 0
fi

# Same image "serv/caddy" itself runs, only used here to borrow its
# "caddy hash-password" CLI, not to serve any traffic.
CADDY_HASH_IMAGE="caddy:2.10.2"

declare -A resolved

generate() {
  case "$1" in
    hex32) openssl rand -hex 32 ;;
    hex16) openssl rand -hex 16 ;;
    base64-32) echo "base64:$(openssl rand -base64 32)" ;;
    bcrypt:*)
      ref="${1#bcrypt:}"
      value="${resolved[$ref]:-}"
      if [ -z "$value" ]; then
        echo "task-fill-secrets.sh: 'bcrypt:${ref}' needs '${ref}' resolved earlier in the file" >&2
        exit 1
      fi
      docker run --rm "$CADDY_HASH_IMAGE" caddy hash-password --plaintext "$value"
      ;;
    bcrypt-escaped:*)
      ref="${1#bcrypt-escaped:}"
      value="${resolved[$ref]:-}"
      if [ -z "$value" ]; then
        echo "task-fill-secrets.sh: 'bcrypt-escaped:${ref}' needs '${ref}' resolved earlier in the file" >&2
        exit 1
      fi
      docker run --rm "$CADDY_HASH_IMAGE" caddy hash-password --plaintext "$value" | sed 's/\$/$$/g' | sed 's/\$/$$/g'
      ;;
    *) echo "task-fill-secrets.sh: unknown spec '$1'" >&2; exit 1 ;;
  esac
}

changed=0
tmp=$(mktemp)

while IFS= read -r line || [ -n "$line" ]; do
  if [[ "$line" =~ ^([A-Z0-9_]+)=[[:space:]]*#[[:space:]]*generate:[[:space:]]*([A-Za-z0-9_:-]+)[[:space:]]*$ ]]; then
    name="${BASH_REMATCH[1]}"
    spec="${BASH_REMATCH[2]}"
    value=$(generate "$spec")
    echo "${name}=${value}" >> "$tmp"
    resolved[$name]="$value"
    changed=1
  else
    echo "$line" >> "$tmp"
    if [[ "$line" =~ ^([A-Z0-9_]+)=(.*)$ ]]; then
      name="${BASH_REMATCH[1]}"
      value="${BASH_REMATCH[2]}"
      value="${value%%\ #*}"
      resolved[$name]="$value"
    fi
  fi
done < "$file"

if [ "$changed" = "1" ]; then
  mv "$tmp" "$file"
else
  rm -f "$tmp"
fi
