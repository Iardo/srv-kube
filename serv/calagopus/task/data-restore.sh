#!/bin/bash
set -e
set -o pipefail

# Globals
container_database="calagopus-database"
container_panel="calagopus-panel"
database_file=$(realpath $1)
data_archive="${database_file%-database.sql}-data.tar.gz"

# NOTE:
# Takes the "<timestamp>-database.sql" of a backup,
# the "<timestamp>-data.tar.gz" next to it is found on its own.
# The dump is a plain "pg_dump" of the "panel" database, without drop statements,
# so that database is dropped and created again first.
# Dropping it fails while the panel still holds connections, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_panel > /dev/null' EXIT

[ -s "$database_file" ] || { echo "Empty or missing: $database_file"; exit 1; }
[ -f "$data_archive" ] || { echo "Missing: $data_archive"; exit 1; }

echo "Files: $database_file, $data_archive"
echo "Stopping container ..."
docker stop $container_panel

echo "Recreating the database ..."
docker exec $container_database sh -c 'dropdb -U "$POSTGRES_USER" --if-exists "$POSTGRES_DB" && createdb -U "$POSTGRES_USER" "$POSTGRES_DB"'

echo "Restoring the database ..."
docker exec -i $container_database sh -c 'psql -q -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < $database_file > /dev/null

echo "Restoring the data ..."
docker run --rm --volumes-from $container_panel \
  -v $data_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /var/lib/calagopus

echo -e "\nRestore complete!\n"
