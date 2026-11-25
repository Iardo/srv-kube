#!/bin/bash
set -e
set -o pipefail

# Globals
container_database="infisical-database"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_database || exit 0

mkdir -p $folder_backups

echo "Generating: $timestamp-database.sql ..."
docker exec $container_database pg_dumpall -c -U infisical > $folder_backups/$timestamp-database.sql

echo -e "\nBackup Complete!\n"
