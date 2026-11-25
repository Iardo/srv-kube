#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="mumble-server"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds "/data", the SQLite file and the TLS certificate.
# The container is stopped first, writing over a SQLite file it still has open could corrupt it.
# The old "-wal" and "-shm" files are removed, they belong to the database being replaced.
# The trap below turns the container back on even if the restore fails partway.
trap 'docker start $container_server > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_server

echo "Restoring ..."
docker run --rm --volumes-from $container_server \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'find /data \( -name "*-wal" -o -name "*-shm" \) -delete && tar -xzf /restore.tar.gz -C /'

echo -e "\nRestore complete!\n"
