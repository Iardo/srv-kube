#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="kaneo-web"
container_database="kaneo-database"
database_file=$(realpath $1)

# NOTE:
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web container still holds connections, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
# Uploaded files live in Silo, restore those from serv/silo.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $database_file"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker exec -i $container_database psql -U kaneo -d postgres -q < $database_file > /dev/null

echo -e "\nRestore complete!\n"
