#!/bin/bash
set -e
set -o pipefail

fullpath=$(dirname "$0")
rootpath=$(realpath "$fullpath/../")

if command -v sudo >/dev/null 2>&1; then SUDO="sudo"; else SUDO=""; fi

echo "Setting Permissions: /conf ..."
$SUDO chown -R 1000:1000 $rootpath/conf/

echo "Setting Permissions: /data ..."
$SUDO chown -R 1000:1000 $rootpath/data/
