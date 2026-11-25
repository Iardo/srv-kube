# Guacamole

## First-run setup

Before the first deploy, run once (idempotent, safe to re-run):

```
bash serv/guacamole/task/task-gen-directories.sh
bash serv/guacamole/task/task-init-db.sh
```

`task-init-db.sh` generates `init/initdb.sql` from the exact pinned image,
read by the database container on its first boot only (empty volume).

## Security: change the default admin password immediately after first login

```
username: guacadmin
password: guacadmin
```

This one comes baked into Guacamole's own schema init script, there's no
env var to seed a different value, the official image has no lever for
this at all.
Log in once, then go to the user menu (top right) > Settings > Users >
guacadmin > change the password there, before this host is reachable from
the public internet.
