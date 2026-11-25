#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="wishlist-cmintey-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# Wishlist has no database container,
# "data" holds the SQLite file and "uploads" the users' images.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_web tar -czf - -C /usr/src/app data uploads > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
