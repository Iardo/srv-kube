#!/bin/bash
set -e
set -o pipefail

# Globals
container_server="sealskin"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds "/config", the users, keys and certificates.
# "/storage" is not in the backup, so it is not touched here.
# The container is stopped first, so it does not write over the restored files.
# The trap below turns the container back on even if the restore fails partway.
trap 'docker start $container_server > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_server

echo "Restoring ..."
docker run --rm --volumes-from $container_server \
  -v $backup_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /

echo -e "\nRestore complete!\n"
