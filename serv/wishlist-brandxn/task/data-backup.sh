#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="wishlist-brandxn-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# Wishlist has no database container,
# "/data" holds the SQLite file and the downloaded images.
# The database runs in WAL mode, so copying the file while the app is up can miss the latest writes.
# "VACUUM INTO" writes a consistent snapshot, that snapshot is what goes in the archive.
mkdir -p $folder_backups

echo "Generating: $timestamp-data.tar.gz ..."
docker exec $container_web node --disable-warning=ExperimentalWarning -e "
  const { DatabaseSync } = require('node:sqlite');
  new DatabaseSync('/data/wishlist.db').exec(\"VACUUM INTO '/tmp/snapshot.db'\");"
docker exec $container_web sh -c '
  rm -rf /tmp/snap && mkdir /tmp/snap
  mv /tmp/snapshot.db /tmp/snap/wishlist.db
  cp -r /data/images /tmp/snap/images
  tar -czf - -C /tmp/snap .
  rm -rf /tmp/snap' > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
