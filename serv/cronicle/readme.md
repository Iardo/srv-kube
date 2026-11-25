# Cronicle: Change the Default Password

Cronicle's default login is `admin`/`admin`. There's no env var or config
file this repo can use to set a different password at deploy time,
the account is created by its own `control.sh setup` step on first boot,
checked against upstream's docs and its Docker image's own entrypoint.

Cronicle lets logged-in users schedule arbitrary shell-command jobs,
so leaving the default password is equivalent to no auth at all.

## Change it now

1. Log in at `https://<this host's cronicle domain>` with `admin`/`admin`.
2. Go to **My Account**.
3. Set a new password, then save.

Do this right after first deploy, before anyone else can reach the URL.
