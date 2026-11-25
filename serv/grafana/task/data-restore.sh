#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="grafana-web"
backup_archive=$(realpath $1)

# NOTE:
# Grafana keeps its SQLite database in this folder,
# stale "-wal" and "-shm" files would be replayed over the restored one.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'rm -f /var/lib/grafana/*-wal /var/lib/grafana/*-shm && tar -xzf /restore.tar.gz -C /var/lib/grafana'

echo -e "\nRestore complete!\n"
