#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="ntfy-web"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds "/var/lib/ntfy", the SQLite users and tokens live there.
# The archive is extracted from "/" into the same path.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_server > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_server

echo "Restoring ..."
docker run --rm --volumes-from $container_server \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'rm -f /var/lib/ntfy/*-wal /var/lib/ntfy/*-shm && tar -xzf /restore.tar.gz -C /'

echo -e "\nRestore complete!\n"
