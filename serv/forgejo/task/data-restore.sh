#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="forgejo-web"
data_archive=$(realpath $1)

# NOTE:
# Forgejo uses sqlite3, the database file, repos and SSH host keys all sit under "/data".
# Leftover "-wal" and "-shm" files belong to the database being replaced, they are deleted first.
# The container is stopped first so nothing writes to the files while they are replaced.
# The trap below turns it back on even if the restore fails partway.
# SECRET_KEY is not in the archive, the host's current env must still hold the same one.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $data_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $data_archive:/restore.tar.gz \
  alpine sh -c 'find /data \( -name "*-wal" -o -name "*-shm" \) -delete && tar -xzf /restore.tar.gz -C /data'

echo -e "\nRestore complete!\n"
