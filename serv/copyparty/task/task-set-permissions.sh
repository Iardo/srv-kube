#!/bin/bash
set -e
set -o pipefail

# The container runs as 1000:1000 (see "user:" in docker-compose.yml),
# so this has to match that exactly, not whichever user runs this script (root under Komodo).
fullpath=$(dirname "$0")
rootpath=$(realpath "$fullpath/../")
sys_user=1000
sys_group=1000

if [ "$(id -u)" -eq 0 ]; then SUDO=""; elif command -v sudo >/dev/null 2>&1; then SUDO="sudo"; else SUDO=""; fi

echo "Setting Permissions: /data ..."
$SUDO chown -R $sys_user:$sys_group $rootpath/data/
