#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="silo"
data_archive=$(realpath $1)

# NOTE:
# The image ships no "tar", so the extraction runs in a throwaway alpine container.
# It mounts the same volumes, the same way the backup streams them out with "docker cp".
# The container is stopped first so it does not write while the files are replaced.
# The trap below turns it back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $data_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $data_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /data

echo -e "\nRestore complete!\n"
