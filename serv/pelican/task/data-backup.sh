#!/bin/bash
set -e
set -o pipefail

# Globals
container_panel="pelican-panel"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_panel || exit 0

mkdir -p $folder_backups

# NOTE:
# "/pelican-data" holds the SQLite database and the ".env" with the APP_KEY, one archive keeps them together.
echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_panel tar -czf - -C /pelican-data . > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
