#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="outline-web"
container_database="outline-database"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web $container_database || exit 0

mkdir -p $folder_backups

echo "Generating: $timestamp-database.sql ..."
docker exec $container_database pg_dumpall -c -U outline > $folder_backups/$timestamp-database.sql

echo "Generating: $timestamp-storage.tar.gz ..."
docker exec $container_web tar -czf - -C /var/lib/outline/data . \
  > $folder_backups/$timestamp-storage.tar.gz

echo -e "\nBackup Complete!\n"
