#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="authentik-web"
container_worker="authentik-worker"
container_database="authentik-database"
database_file=$(realpath $1)
media_archive="${database_file%-database.sql}-media.tar.gz"
templates_archive="${database_file%-database.sql}-templates.tar.gz"

# NOTE:
# Takes the "<timestamp>-database.sql" of a backup,
# the "-media.tar.gz" and "-templates.tar.gz" next to it are found on their own.
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web and worker still hold connections, so both are stopped first.
# The trap below turns them back on even if the restore fails partway.
# AUTHENTIK_SECRET_KEY is not in the archives, the host's current env must still hold the same one.
trap 'docker start $container_web $container_worker > /dev/null' EXIT

[ -f "$media_archive" ] || { echo "Missing: $media_archive"; exit 1; }
[ -f "$templates_archive" ] || { echo "Missing: $templates_archive"; exit 1; }

echo "Files: $database_file, $media_archive, $templates_archive"
echo "Stopping containers ..."
docker stop $container_web $container_worker

echo "Restoring the database ..."
docker exec -i $container_database psql -U authentik -d postgres -q < $database_file > /dev/null

echo "Restoring the media ..."
docker run --rm --volumes-from $container_web \
  -v $media_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /media

echo "Restoring the templates ..."
docker run --rm --volumes-from $container_web \
  -v $templates_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /templates

echo -e "\nRestore complete!\n"
