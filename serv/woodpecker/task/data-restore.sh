#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="woodpecker-web"
data_archive=$(realpath $1)

# NOTE:
# No separate database container, Woodpecker's embedded sqlite database lives under "/var/lib/woodpecker".
# Leftover "-wal" and "-shm" files belong to the database being replaced, they are deleted first.
# The image ships no "tar", so the extraction runs in a throwaway alpine container.
# The container is stopped first so nothing writes to the files while they are replaced.
# The trap below turns it back on even if the restore fails partway.
# The dagger engine volume is not in the backup, so the restore leaves it as it is.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $data_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $data_archive:/restore.tar.gz \
  alpine sh -c 'find /var/lib/woodpecker \( -name "*-wal" -o -name "*-shm" \) -delete && tar -xzf /restore.tar.gz -C /var/lib/woodpecker'

echo -e "\nRestore complete!\n"
