#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="memos-web"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds the whole "/var/opt/memos" folder.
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
  alpine sh -c 'find /var/opt/memos \( -name "*.db-wal" -o -name "*.db-shm" \) -delete && tar -xzf /restore.tar.gz -C /var/opt/memos'

echo -e "\nRestore complete!\n"
