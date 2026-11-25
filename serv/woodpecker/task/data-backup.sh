#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="woodpecker-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# No separate database container, Woodpecker's own embedded sqlite
# database lives under "/var/lib/woodpecker" together with everything else.
mkdir -p $folder_backups

echo "Exporting ..."
# NOTE:
# The server image is built from scratch, it ships no "tar", so "docker exec ... tar"
# dies with exit 127. "docker cp" streams the folder as a tar from the daemon instead.
docker cp $container_web:/var/lib/woodpecker/. - | gzip \
  > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
