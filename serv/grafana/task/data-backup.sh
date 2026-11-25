#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="grafana-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

mkdir -p $folder_backups

echo "Exporting ..."
docker exec $container_web tar -czf - -C /var/lib/grafana . \
  > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
