#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="sealskin"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_server || exit 0

# NOTE:
# "/config" holds the users, keys and certificates,
# "/storage" holds the users' files and is left out, it can be large.
mkdir -p $folder_backups

echo "Generating: $timestamp-config.tar.gz ..."
docker exec $container_server tar -czf - -C / config > $folder_backups/$timestamp-config.tar.gz

echo -e "\nBackup Complete!\n"
