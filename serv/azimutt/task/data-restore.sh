#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="azimutt-web"
container_database="azimutt-database"
database_file=$(realpath $1)

# NOTE:
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web container still holds connections, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $database_file"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring the database ..."
docker exec -i $container_database psql -U azimutt -d postgres -q < $database_file > /dev/null

echo -e "\nRestore complete!\n"
