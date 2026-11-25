# wger

Workout and fitness manager.

## Before first deploy

`task/task-gen-directories.sh` and `task/task-set-permissions.sh` must run
before the stack comes up, otherwise `wger-web` hits a `PermissionError`
collecting static files on its first boot and the site serves with no
CSS/JS. Add both to the host's `komodo-stk.toml` `pre_deploy.command`, same
as `serv/actual` and `serv/linkace` already do there, see
`host/@host-sample/komodo-stk.toml` for the reference lines.

## Security: change the default admin password before going public

This image seeds a default `admin`/`adminadmin` account automatically on
first start, there's no env var in the official image to override or
disable it. Log in and change that password immediately after first
deploy.

Do this before this service's subdomain is made publicly reachable through
Caddy. Until then, reach it over an SSH tunnel to its own port instead:
```
ssh -L 5015:127.0.0.1:<WGER_WEB_HTTP> <host>
```
Then open `http://localhost:5015`, log in with `admin`/`adminadmin` and
change the password there.
