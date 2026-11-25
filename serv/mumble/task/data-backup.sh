#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="mumble-server"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_server || exit 0

# NOTE:
# Mumble has no database container,
# "/data" holds the SQLite file and the TLS certificate.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_server tar -czf - -C / data > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
