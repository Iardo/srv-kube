#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="calagopus-wings"
fullpath=$(dirname "$0")
folder_backups="$fullpath/../data/backup"
folder_panel="/var/lib/calagopus-wings/backups"
timestamp=$(date +"%Y.%m.%d-%H.%M.%S")

# NOTE:
# Only the backups the Panel made in the last day are copied, older ones were already copied
# on an earlier run and live on in "/var/backups/srv-kube" and in restic.
days_recent=1

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

mkdir -p $folder_backups

# NOTE:
# The wings image may ship no "find" nor "ls", so the folder is copied to a temp dir
# and filtered here. "docker cp" keeps the file dates.
# Any regular file counts, the archive extension was not verified against a real backup.
folder_tmp=$(mktemp -d)
trap 'rm -rf "$folder_tmp"' EXIT

docker cp "$container_web:$folder_panel/." "$folder_tmp"

files=$(find "$folder_tmp" -maxdepth 1 -type f -mtime -$days_recent)

if [ -z "$files" ]; then
  echo "No recent Panel backups, nothing to copy."
  exit 0
fi

echo "Copying ..."
echo "$files" | while read -r file; do
  cp "$file" "$folder_backups/$timestamp-$(basename "$file")"
done

echo -e "\nBackup Complete!\n"
