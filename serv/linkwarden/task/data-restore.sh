#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="linkwarden-web"
container_database="linkwarden-database"
database_file=$(realpath $1)
archives_file="${database_file%-database.sql}-archives.tar.gz"

# NOTE:
# Takes the "<timestamp>-database.sql" of a backup,
# the "-archives.tar.gz" next to it is found on its own.
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web container still holds connections, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

[ -f "$archives_file" ] || { echo "Missing: $archives_file"; exit 1; }

echo "Files: $database_file, $archives_file"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring the database ..."
docker exec -i $container_database psql -U linkwarden -d postgres -q < $database_file > /dev/null

echo "Restoring the archives ..."
docker run --rm --volumes-from $container_web \
  -v $archives_file:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /data/data/archives

echo -e "\nRestore complete!\n"
