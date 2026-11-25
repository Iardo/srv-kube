# TimeTagger: Login Setup

TimeTagger expects `TIMETAGGER_CREDENTIALS` as a precomputed hash, not a
plain password, so this repo can't auto-generate it the way it does for
most other secrets. Set it yourself in this host's `.env-secrets.local`
before first deploy, the container refuses to start until it's set.

Format: `username:bcrypt-hash`.

Two ways to generate the hash:
1. Use https://timetagger.app/cred.
2. Use `htpasswd` from the `apache2-utils`/`httpd-tools` package:
   ```bash
   htpasswd -bnBC 8 <user> <pass>
   ```
   This prints `user:hash`, copy that whole line.

In `.env-secrets.local`, escape every `$` as `$$`, Docker Compose
otherwise tries to interpolate it as a variable:
```
TIMETAGGER_CREDENTIALS=<user>:$$2a$$08$$<rest-of-the-hash>
```

A missing escape here doesn't fail loudly at that step, Compose silently
drops the single `$` sequences instead, so the symptom only shows up later,
inside the container, as TimeTagger's own `Could not get token: ValueError
in request handler: Invalid salt`. That error means the hash was mangled on
the way in, not that the hash itself is wrong, re-check the escaping first.
