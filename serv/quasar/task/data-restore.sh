#!/bin/bash
set -e
set -o pipefail

# Globals
container_control="quasar-control-plane"
container_database="quasar-postgres"
database_file=$(realpath $1)

# NOTE:
# The dump comes from "pg_dumpall" without "-c", it only creates things, so the user databases are dropped first.
# The control plane holds the database connections while it runs, so it is stopped first.
# The trap below turns it back on even if the restore fails partway.
# Errors about roles that already exist are expected, they do not stop the restore.
trap 'docker start $container_control > /dev/null' EXIT

[ -s "$database_file" ] || { echo "Empty or missing: $database_file"; exit 1; }

echo "File: $database_file"
echo "Stopping container ..."
docker stop $container_control

echo "Dropping the user databases ..."
docker exec -i $container_database sh -c 'psql -q -U "${POSTGRES_USER:-postgres}" -d postgres' <<'SQL'
SELECT format('DROP DATABASE %I', datname) FROM pg_database WHERE NOT datistemplate AND datname <> 'postgres' \gexec
SQL

echo "Restoring the database ..."
docker exec -i $container_database sh -c 'psql -q -U "${POSTGRES_USER:-postgres}" -d postgres' < $database_file > /dev/null

echo -e "\nRestore complete!\n"
