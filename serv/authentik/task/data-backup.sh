#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="authentik-web"
container_database="authentik-database"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web $container_database || exit 0

mkdir -p $folder_backups

echo "Generating: $timestamp-database.sql ..."
docker exec $container_database pg_dumpall -c -U authentik > $folder_backups/$timestamp-database.sql

echo "Generating: $timestamp-media.tar.gz ..."
docker exec $container_web tar -czf - -C /media . \
  > $folder_backups/$timestamp-media.tar.gz

echo "Generating: $timestamp-templates.tar.gz ..."
docker exec $container_web tar -czf - -C /templates . \
  > $folder_backups/$timestamp-templates.tar.gz

echo -e "\nBackup Complete!\n"
