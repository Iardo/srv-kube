#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="infisical-web"
container_database="infisical-database"
database_file=$(realpath $1)

# NOTE:
# Takes the "<timestamp>-database.sql" of a backup, it is the only file a backup writes.
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web container still holds connections, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
# ENCRYPTION_KEY and AUTH_SECRET are not in the dump, the host's current env must still hold the same values.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $database_file"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker exec -i $container_database psql -U infisical -d postgres -q < $database_file > /dev/null

echo -e "\nRestore complete!\n"
