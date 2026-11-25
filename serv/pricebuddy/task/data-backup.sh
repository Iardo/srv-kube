#!/bin/bash
set -e
set -o pipefail

# Globals
container_database="pricebuddy-database"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_database || exit 0

mkdir -p $folder_backups

# Single quotes on purpose,
# the variables expand inside the container, not on the host.
echo "Generating: $timestamp-database.sql ..."
docker exec $container_database sh -c 'mysqldump --single-transaction -u root -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE"' > $folder_backups/$timestamp-database.sql

echo -e "\nBackup Complete!\n"
