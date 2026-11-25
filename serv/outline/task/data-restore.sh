#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="outline-web"
container_database="outline-database"
database_file=$(realpath $1)
storage_archive="${database_file%-database.sql}-storage.tar.gz"

# NOTE:
# Takes the "<timestamp>-database.sql" of a backup,
# the "<timestamp>-storage.tar.gz" next to it is found on its own.
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web container still holds connections, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

[ -f "$storage_archive" ] || { echo "Missing: $storage_archive"; exit 1; }

echo "Files: $database_file, $storage_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring the database ..."
docker exec -i $container_database psql -U outline -d postgres -q < $database_file > /dev/null

echo "Restoring the storage ..."
docker run --rm --volumes-from $container_web \
  -v $storage_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /var/lib/outline/data

echo -e "\nRestore complete!\n"
