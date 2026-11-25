#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="umami-web"
container_database="umami-database"
database_file=$(realpath $1)

# NOTE:
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web container still holds connections, so it is stopped first.
# The dump does not hold APP_SECRET or TWO_FACTOR_ENCRYPTION_KEY from ".env-secrets".
# Restore with the same values the backup was taken with, the 2FA secrets depend on them.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $database_file"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker exec -i $container_database psql -U umami -d postgres -q < $database_file > /dev/null

echo -e "\nRestore complete!\n"
