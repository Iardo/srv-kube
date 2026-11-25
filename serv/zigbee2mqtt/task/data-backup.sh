#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="zigbee2mqtt-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# "/app/data" holds "configuration.yaml" (with the Zigbee network key),
# the paired devices' "database.db" and the coordinator backup.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_web tar -czf - -C /app data > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
