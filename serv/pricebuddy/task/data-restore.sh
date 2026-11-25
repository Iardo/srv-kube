#!/bin/bash
set -e
set -o pipefail

# Globals
container_database="pricebuddy-database"
database_file=$(realpath $1)

# NOTE:
# The dump has "DROP TABLE IF EXISTS" for every table, so it replaces the current data.
# Single quotes on purpose,
# the variables expand inside the container, not on the host.
echo "File: $database_file"
echo "Restoring ..."
docker exec -i $container_database sh -c 'mysql -u root -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE"' < $database_file

echo -e "\nRestore complete!\n"
