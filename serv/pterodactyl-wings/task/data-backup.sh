#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="pterodactyl-wings"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
folder_volumes="/var/lib/pterodactyl/volumes"
file_exclude="$fullpath/../../../host/$SRV_HOST/pterodactyl-wings/backup-exclude.txt"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# The Panel's own backups are not used, restic already covers this.
# "volumes" holds one folder per game server, the files are archived while the
# servers may be running, so a file written at that moment can be inconsistent.
# The Wings .sftp and .trash folders are skipped, any other path to skip goes in
# host/<host>/pterodactyl-wings/backup-exclude.txt, one tar pattern per line, it is optional.
# SRV_HOST is set by backup.py --host.
if [ -z "$(ls -A "$folder_volumes" 2>/dev/null)" ]; then
  echo "No game server data, nothing to copy."
  exit 0
fi

mkdir -p $folder_backups

echo "Generating: $timestamp-volumes.tar.gz ..."
tar_args=(--exclude='./.sftp' --exclude='./*/.sftp' --exclude='./*/.trash')
[ -n "$SRV_HOST" ] && [ -f "$file_exclude" ] && tar_args+=(--exclude-from="$file_exclude")
tar -czf "$folder_backups/$timestamp-volumes.tar.gz" -C "$folder_volumes" "${tar_args[@]}" .

echo -e "\nBackup Complete!\n"
