# Dozzle

Docker container log viewer.

## Login

`dozzle-init` generates `users.yml` from the generated password on first deploy,
then exits, `dozzle-web` reads it and enforces a login before showing any logs.

Username: `admin`.
Password: `DOZZLE_ADMIN_PASSWORD`, in this host's `.env-secrets.local`.

Rotating the password: blank `DOZZLE_ADMIN_PASSWORD` in `.env-secrets.local`,
remove the stopped `dozzle-init` container so it reruns, then redeploy.
