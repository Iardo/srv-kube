#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="hoard-server"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_server || exit 0

# NOTE:
# Hoard has no database container,
# "/var/lib/hoard" holds the SQLite file and every save version,
# "/etc/hoard" holds the config.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_server tar -czf - /var/lib/hoard /etc/hoard > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
