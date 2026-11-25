#!/bin/bash
set -e
set -o pipefail

# Globals
container_database="pterodactyl-database"
container_panel="pterodactyl-panel"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_database || exit 0

mkdir -p $folder_backups

# Single quotes on purpose,
# the variables expand inside the container, not on the host.
echo "Generating: $timestamp-database.sql ..."
docker exec $container_database sh -c 'mariadb-dump --single-transaction -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' > $folder_backups/$timestamp-database.sql

# NOTE:
# "/app/var" holds the ".env" with the APP_KEY, the database is useless without it.
echo "Generating: $timestamp-var.tar.gz ..."
docker exec $container_panel tar -czf - -C /app var > $folder_backups/$timestamp-var.tar.gz

echo -e "\nBackup Complete!\n"
