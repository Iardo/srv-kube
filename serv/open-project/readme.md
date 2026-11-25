# OpenProject

Project management / work tracking suite.

## First login

Log in as `admin` with the password from this host's
`.env-secrets`/`.env-secrets.local`, `OPEN_PROJECT_SEED_ADMIN_PASSWORD`
(auto-generated, not literally `admin`). OpenProject forces a password
reset immediately on that first login
(`OPENPROJECT_SEED_ADMIN_USER_PASSWORD_RESET=true`), so this seeded
password is only usable once.
