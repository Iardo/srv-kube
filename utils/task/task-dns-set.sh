#!/bin/bash
set -e
set -o pipefail

# Adds public DNS servers next to the provider's, see "docs/guides/vps-dns.md".
# It only touches the system when the file changes, containers keep the old
# setup until they restart.
file_conf="/etc/systemd/resolved.conf.d/dns.conf"
content=$'[Resolve]\nDNS=1.1.1.1 8.8.8.8\nFallbackDNS=9.9.9.9'

if [ "$(id -u)" -eq 0 ]; then SUDO=""; else SUDO="sudo -n"; fi

if [ "$(cat "$file_conf" 2>/dev/null)" = "$content" ]; then
  exit 0
fi

echo "Setting DNS: $file_conf ..."
# A failure here must not block the deploy, the next deploy tries again.
{
  $SUDO mkdir -p "$(dirname "$file_conf")" &&
  echo "$content" | $SUDO tee "$file_conf" > /dev/null &&
  $SUDO systemctl restart systemd-resolved
} || echo "WARNING: could not set the DNS, it needs root or passwordless sudo."
exit 0
