#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="silo"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

mkdir -p $folder_backups

echo "Exporting ..."
# NOTE:
# The image ships no "tar", so "docker exec ... tar" dies with exit 127.
# "docker cp" streams the folder as a tar from the daemon, no tool needed inside.
docker cp $container_web:/data/. - | gzip \
  > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
