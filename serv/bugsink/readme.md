# Bugsink: First Login

`BUGSINK_CREATE_SUPERUSER` only creates the initial admin account while the
user table is empty. Bugsink refuses to touch it again once any user
exists, so changing that value in `.env-secrets.local` after the first
deploy does nothing.

## Before first deploy

Set `BUGSINK_CREATE_SUPERUSER` in this host's `.env-secrets.local`,
in `email:password` format, with a real email you control and a strong
password you choose:

```
BUGSINK_CREATE_SUPERUSER=you@example.com:a-strong-password-you-pick
```

This var is required, the container refuses to start until it's set.
There's no committed default to log in with, you pick both values
yourself from the start, so there's no window where a stale public
credential works.

## Changing the password later

Bugsink only reads `BUGSINK_CREATE_SUPERUSER` once, while the user table
is empty. To change the password afterward, use its own CLI instead:

```bash
docker exec -it bugsink-web bugsink-manage changepassword <your-email>
```

Prompts twice for the new password (typing is hidden, that's normal).

## Inviting more users

`SINGLE_USER=false` / `USER_REGISTRATION=CB_ADMINS` (see `.env`) are already
set, so this isn't single-user-only. There's no standalone "create user"
page though: go to **Teams** → pick (or create) a team → **Members** → add
someone by email. If that email has no account yet, this both creates and
invites it.
