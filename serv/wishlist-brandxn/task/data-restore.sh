#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="wishlist-brandxn-web"
backup_archive=$(realpath $1)

# NOTE:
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
  alpine sh -c 'rm -rf /data/wishlist.db /data/wishlist.db-wal /data/wishlist.db-shm /data/images \
    && tar -xzf /restore.tar.gz -C /data && chown -R 1000:1000 /data'

echo -e "\nRestore complete!\n"
