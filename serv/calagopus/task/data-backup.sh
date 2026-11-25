#!/bin/bash
set -e
set -o pipefail

# Globals
container_database="calagopus-database"
container_panel="calagopus-panel"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_database || exit 0

mkdir -p $folder_backups

# Single quotes on purpose,
# the variables expand inside the container, not on the host.
echo "Generating: $timestamp-database.sql ..."
docker exec $container_database sh -c 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' > $folder_backups/$timestamp-database.sql

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_panel tar -czf - -C /var/lib/calagopus . > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
