#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="zigbee2mqtt-web"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds the "data" folder, "configuration.yaml" with the Zigbee network key
# and the paired devices' "database.db".
# Restoring it brings the paired devices back without re-pairing.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $backup_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /app

echo -e "\nRestore complete!\n"
