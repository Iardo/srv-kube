#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="passbolt-web"
container_database="passbolt-database"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web $container_database || exit 0

mkdir -p $folder_backups

echo "Generating: $timestamp-database.sql ..."
docker exec $container_database pg_dumpall -c -U passbolt > $folder_backups/$timestamp-database.sql

# NOTE:
# Losing the GPG keys breaks decryption of every password already stored,
# a database backup alone isn't enough to restore this service.
echo "Generating: $timestamp-gpg.tar.gz ..."
docker exec $container_web tar -czf - -C /etc/passbolt/gpg . \
  > $folder_backups/$timestamp-gpg.tar.gz

echo "Generating: $timestamp-jwt.tar.gz ..."
docker exec $container_web tar -czf - -C /etc/passbolt/jwt . \
  > $folder_backups/$timestamp-jwt.tar.gz

echo -e "\nBackup Complete!\n"
