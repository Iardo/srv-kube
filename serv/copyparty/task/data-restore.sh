#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="copyparty-web"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds "/cfg" and "/w", the config, the file index and the shared files.
# Files created after the backup stay where they are, the archive is only extracted over them.
# The container is stopped first so the file index is not written while it is replaced.
# The trap below turns the container back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm --volumes-from $container_web \
  -v $backup_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /

echo -e "\nRestore complete!\n"
