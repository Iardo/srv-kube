#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="pangolin-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# Pangolin has no database container, "/app/config" holds the SQLite file,
# Gerbil's WireGuard key and the logs.
# "docker cp" streams the folder as a tar from the daemon, so it works even if the image has no "tar".
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker cp $container_web:/app/config/. - | gzip \
  > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
