#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="hoard-server"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds "/var/lib/hoard" (SQLite and every save version) and "/etc/hoard" (config).
# Both are volumes, so the archive is extracted from "/" into the same paths.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_server > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_server

echo "Restoring ..."
docker run --rm --volumes-from $container_server \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'rm -f /var/lib/hoard/*-wal /var/lib/hoard/*-shm && tar -xzf /restore.tar.gz -C /'

echo -e "\nRestore complete!\n"
