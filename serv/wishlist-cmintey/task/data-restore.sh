#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="wishlist-cmintey-web"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds the "data" and "uploads" folders.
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
  alpine sh -c 'rm -f /usr/src/app/data/*-wal /usr/src/app/data/*-shm && tar -xzf /restore.tar.gz -C /usr/src/app'

echo -e "\nRestore complete!\n"
