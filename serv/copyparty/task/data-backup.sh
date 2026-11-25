#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="copyparty-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# Copyparty has no database container,
# "/cfg" holds the config and the file index, "/w" holds the shared files.
# The size of "/w" has no limit, check it before keeping this on a host with big uploads.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_web tar -czf - -C / cfg w > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
