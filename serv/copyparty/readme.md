# Copyparty

File server with a web UI, uploads that resume, search, thumbnails and WebDAV, FTP and SMB in the same process.
One Python process, no database container.

## Setup

- Fill in `COPYPARTY_ADMIN_USER` and `COPYPARTY_ADMIN_PASS` in the host's `.env-secrets`.
  - The password is generated, the user is yours to pick.
- Deploy, the task scripts create `data/cfg` and `data/w`, write `data/cfg/copyparty.conf` and fix the owner.
- The config file is written once, delete it to have it generated again.

## Notes

- Everything is private, only the admin account gets in.
  - More accounts and folders go in `conf/copyparty.example.conf`, then delete `data/cfg/copyparty.conf`.
- Files live in `data/w`, the file index and thumbnails in `data/cfg`.
- `task/data-backup.sh` archives `data/cfg` and `data/w`, and `task/data-restore.sh` puts them back.
  - The shared files have no size limit, so check the size of `data/w` before keeping the backup on a host with big uploads.
