#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="passbolt-web"
container_database="passbolt-database"
database_file=$(realpath $1)
gpg_archive="${database_file%-database.sql}-gpg.tar.gz"
jwt_archive="${database_file%-database.sql}-jwt.tar.gz"

# NOTE:
# Takes the "<timestamp>-database.sql" of a backup,
# the "-gpg.tar.gz" and "-jwt.tar.gz" next to it are found on their own.
# All three files are needed, without the GPG keys no stored password can be decrypted.
# The dump comes from "pg_dumpall -c", it drops and recreates the database,
# that fails while the web container still holds connections, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

[ -f "$gpg_archive" ] || { echo "Missing: $gpg_archive"; exit 1; }
[ -f "$jwt_archive" ] || { echo "Missing: $jwt_archive"; exit 1; }

echo "Files: $database_file, $gpg_archive, $jwt_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring the database ..."
docker exec -i $container_database psql -U passbolt -d postgres -q < $database_file > /dev/null

echo "Restoring the GPG keys ..."
docker run --rm --volumes-from $container_web \
  -v $gpg_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /etc/passbolt/gpg

echo "Restoring the JWT keys ..."
docker run --rm --volumes-from $container_web \
  -v $jwt_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /etc/passbolt/jwt

echo -e "\nRestore complete!\n"
