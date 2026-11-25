#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="calagopus-wings"
FOLDER_VOLUMES="/var/lib/calagopus-wings/volumes"
backup_archive=$(realpath $1)

# NOTE:
# The archive holds the game servers' files from "/var/lib/calagopus-wings/volumes".
# It is extracted over what is there, nothing is deleted first.
# The game servers keep running while this does, stop them in the Panel first.
# The extraction runs in a container as root, so the owners in the archive are kept.
# The trap below turns the container back on even if the restore fails partway.
trap 'docker start $container_web > /dev/null' EXIT

echo "File: $backup_archive"
echo "Stopping container ..."
docker stop $container_web

echo "Restoring ..."
docker run --rm \
  -v "$FOLDER_VOLUMES:/volumes" \
  -v $backup_archive:/restore.tar.gz \
  alpine tar -xzf /restore.tar.gz -C /volumes

echo -e "\nRestore complete!\n"
