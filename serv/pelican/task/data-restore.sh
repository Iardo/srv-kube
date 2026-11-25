#!/bin/bash
set -e
set -o pipefail

# Globals
container_panel="pelican-panel"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds the whole "/pelican-data" folder, the SQLite database and the ".env" with the APP_KEY.
# The container is stopped first, writing over a SQLite file it still has open could corrupt it.
# The old "-wal" and "-shm" files are removed, they belong to the database being replaced.
# The trap below turns the container back on even if the restore fails partway.
trap 'docker start $container_panel > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_panel

echo "Restoring ..."
docker run --rm --volumes-from $container_panel \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'find /pelican-data \( -name "*-wal" -o -name "*-shm" \) -delete && tar -xzf /restore.tar.gz -C /pelican-data'

echo -e "\nRestore complete!\n"
