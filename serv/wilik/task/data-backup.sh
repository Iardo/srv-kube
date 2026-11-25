#!/bin/bash
set -e
set -o pipefail

# Globals
container_backend="wilik-backend"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_backend || exit 0

# NOTE:
# Wilik has no database container,
# "/app/instance" holds the SQLite file.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_backend tar -czf - -C /app instance > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
