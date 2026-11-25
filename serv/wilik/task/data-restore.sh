#!/bin/bash
set -e
set -o pipefail

# Globals
container_backend="wilik-backend"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds "/app/instance", the SQLite file.
# The container is stopped first, writing over a SQLite file it still has open could corrupt it.
# The old "-wal" and "-shm" files are removed, they belong to the database being replaced.
# The trap below turns the container back on even if the restore fails partway.
trap 'docker start $container_backend > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_backend

echo "Restoring ..."
docker run --rm --volumes-from $container_backend \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'find /app/instance \( -name "*-wal" -o -name "*-shm" \) -delete && tar -xzf /restore.tar.gz -C /app'

echo -e "\nRestore complete!\n"
