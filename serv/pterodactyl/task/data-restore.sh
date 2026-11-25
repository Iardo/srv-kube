#!/bin/bash
set -e
set -o pipefail

# Globals
container_database="pterodactyl-database"
container_panel="pterodactyl-panel"
database_file=$(realpath $1)
var_archive="${database_file%-database.sql}-var.tar.gz"

# NOTE:
# Takes the "<timestamp>-database.sql" of a backup,
# the "<timestamp>-var.tar.gz" next to it is found on its own.
# The dump has no "CREATE DATABASE", it drops and recreates each table it holds.
# The app user cannot create or drop the database itself, so it is restored into the existing one.
# Tables that exist now but were not in the backup stay as they are.
# The panel is stopped first, it holds the database open.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_panel > /dev/null' EXIT

[ -f "$var_archive" ] || { echo "Missing: $var_archive"; exit 1; }

echo "Files: $database_file, $var_archive"
echo "Stopping container ..."
docker stop $container_panel

echo "Restoring the database ..."
docker exec -i $container_database sh -c 'mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' < $database_file

echo "Restoring the var folder ..."
docker run --rm --volumes-from $container_panel \
  -v $var_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /app

echo -e "\nRestore complete!\n"
