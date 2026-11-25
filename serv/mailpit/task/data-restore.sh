#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="mailpit-web"
backup_archive=$(realpath $1)

# NOTE:
# The "backup" folder lives inside the bind-mounted "data" folder and is never touched,
# the archive only overwrites the files it holds.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'rm -f /data/*-wal /data/*-shm && tar -xzf /restore.tar.gz -C /data'

echo -e "\nRestore complete!\n"
