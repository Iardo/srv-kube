#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="termix-web"
backup_archive=$(realpath $1)

# NOTE:
# The archive also holds the generated ".env" with Termix's JWT, encryption and database keys.
# Restoring it keeps the restored data readable, the "backup" folder is never touched.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $backup_archive:/restore.tar.gz \
  alpine sh -c 'rm -f /app/data/*-wal /app/data/*-shm && tar -xzf /restore.tar.gz -C /app/data'

echo -e "\nRestore complete!\n"
