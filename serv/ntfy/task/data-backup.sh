#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="ntfy-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_server || exit 0

# NOTE:
# "/var/lib/ntfy" holds the users and tokens, the only data worth keeping.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_server tar -czf - /var/lib/ntfy > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
