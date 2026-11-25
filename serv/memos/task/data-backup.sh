#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="memos-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# Memos has no database container,
# "/var/opt/memos" holds the SQLite file and the uploaded attachments.
# "docker cp" streams the folder as a tar from the daemon, so it works even if the image has no "tar".
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker cp $container_web:/var/opt/memos/. - | gzip \
  > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
