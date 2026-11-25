# Tinyauth

Lightweight login page, used by `source/caddy.py` as the `forward_auth`
backend for any route a host protects, see `serv/caddy/readme.md` for the
mechanism. One shared login covers every protected route on that host,
there's no separate account per service.

## Setup

Set `TINYAUTH_APPURL` in this host's `.env` (Override section) to this
host's own generated route, e.g. `TINYAUTH_APPURL=https://tinyauth.example.com`
(same domain the other routes use, see the root readme's "Wildcard Domains
(Caddy)" section). Needed so Tinyauth knows its own public URL, it sets its
session cookie against that URL's domain, letting it cover every subdomain
on this host in one login.

The single admin account's password is a generated secret,
`TINYAUTH_ADMIN_PASSWORD` in `.env-secrets.local`, same as any other secret
in this repo. `TINYAUTH_ADMIN_PASSWORD_HASH` holds a bcrypt hash of that
password, computed by `utils/task/task-fill-secrets.sh`, that's the one
actually sent to the container.
