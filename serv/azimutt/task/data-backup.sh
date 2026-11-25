#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="azimutt-web"
container_database="azimutt-database"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web $container_database || exit 0

mkdir -p $folder_backups

echo "Generating: $timestamp-database.sql ..."
docker exec $container_database pg_dumpall -c -U azimutt \
  > $folder_backups/$timestamp-database.sql

echo -e "\nBackup Complete!\n"
