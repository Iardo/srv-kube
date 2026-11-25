#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="termix-web"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# "backup" is excluded, it is this same bind-mounted folder (see "data/backup"),
# without it every run would include all the previous backups and the file being written.
# "/app/data" also holds the auto-generated ".env" with Termix's own
# JWT/encryption/database keys, not just the SQLite database itself.
mkdir -p $folder_backups

echo "Exporting ..."
docker exec $container_web tar -czf - --exclude=./backup -C /app/data . \
  > $folder_backups/$timestamp-data.tar.gz

echo -e "\nBackup Complete!\n"
