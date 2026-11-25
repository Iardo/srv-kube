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

# NOTE:
# The real secrets only exist in this host's ".env-secrets.local", git does not have them.
# A restored database is useless without the keys it was encrypted with, so they travel with the backups.
# "install" gives the copy a new modified time, so the cleanup below never removes it.
secrets_dest="$dest/secrets"
for secrets_file in "$repo_root"/host/*/.env-secrets.local; do
  [ -f "$secrets_file" ] || continue
  host_name=$(basename "$(dirname "$secrets_file")")
  install -D -m 600 "$secrets_file" "$secrets_dest/$host_name/.env-secrets.local"
  chmod 700 "$secrets_dest" "$secrets_dest/$host_name"
done

# Old backups are removed after 14 days, ".mutagen" is a marker file of a Mutagen sync
# that may point at this folder, it must never be deleted.
find "$dest" -type f -mtime +14 ! -name ".mutagen*" -delete
find "$dest" -mindepth 1 -type d -empty -delete
