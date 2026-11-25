#!/bin/bash
set -e
set -o pipefail

# Materializes this repo's "data/backup/" symlink hub (see "source/struct/backup.py") into a fixed,
# real-files folder outside the repo, so "serv/restic" only ever has to mount that one folder,
# not this repo's own "serv/" tree. Run this after "python3 backup.py",
# before "restic backup", see readme.md.

fullpath=$(cd "$(dirname "$0")" && pwd)
repo_root=$(cd "$fullpath/../../.." && pwd)
source="$repo_root/data/backup"
dest="/var/backups/srv-kube"

mkdir -p "$source" "$dest"
# NOTE:
# No "--delete": "$dest" keeps older backups as the emergency history,
# "$source" only ever holds the latest one.
rsync -aL "$source/" "$dest/"

# Old backups are removed after 14 days, ".mutagen" is a marker file of a Mutagen sync
# that may point at this folder, it must never be deleted.
find "$dest" -type f -mtime +14 ! -name ".mutagen*" -delete
find "$dest" -mindepth 1 -type d -empty -delete
