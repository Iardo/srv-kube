#!/bin/bash
set -e
set -o pipefail

# The container runs as "rill" (uid/gid 1001) baked into the image,
# so this has to match that exactly,
# not whichever user happens to run this script (root under Komodo).
fullpath=$(dirname "$0")
rootpath=$(realpath "$fullpath/../")
sys_user=1001
sys_group=1001

if command -v sudo >/dev/null 2>&1; then SUDO="sudo"; else SUDO=""; fi

echo "Setting Permissions: /data/project ..."
$SUDO chown -R $sys_user:$sys_group $rootpath/data/project/
