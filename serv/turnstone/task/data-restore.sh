#!/bin/bash
set -e
set -o pipefail

# Globals
container_console="turnstone-console"
container_database="turnstone-database"
container_server="turnstone-server"
database_file=$(realpath $1)

# NOTE:
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the console and the server still hold connections, so both are stopped first.
# Only the database is in the backup, the "turnstone-data" and "turnstone-workspace" volumes are not restored.
# The trap below turns them back on even if the restore fails partway.
trap 'docker start $container_console $container_server > /dev/null' EXIT

echo "File: $database_file"
echo "Stopping containers ..."
docker stop $container_console $container_server

echo "Restoring the database ..."
docker exec -i $container_database sh -c 'psql -q -U "$POSTGRES_USER" -d postgres' < $database_file > /dev/null

echo -e "\nRestore complete!\n"
