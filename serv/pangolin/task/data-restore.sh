#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="pangolin-web"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds the whole "/app/config" folder.
# The container is stopped first,
# writing over a SQLite file it still has open could corrupt it.
# The old "-wal" and "-shm" files are removed, they belong to the database being replaced.
# The trap below turns the container back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'find /app/config \( -name "*.sqlite-wal" -o -name "*.sqlite-shm" -o -name "*.db-wal" -o -name "*.db-shm" \) -delete && tar -xzf /restore.tar.gz -C /app/config'

echo -e "\nRestore complete!\n"
