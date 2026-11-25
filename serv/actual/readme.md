# Actual Budget

Personal finance / budgeting app.

## Security: claim the server password before going public

The first visitor to the web UI sets the one password that gates this
entire instance, there's no env var to pre-seed it (`ACTUAL_SERVER_PASSWORD`
doesn't exist in the official image, only `ACTUAL_LOGIN_METHOD=password`,
which just picks the login method, not the password itself).

Complete that bootstrap screen yourself right after first deploy, before
this service's subdomain is made publicly reachable through Caddy. Until
then, reach it over an SSH tunnel to its own port instead:
```
ssh -L 5006:127.0.0.1:<ACTUAL_WEB_HTTP> <host>
```
Then open `http://localhost:5006` and set the password there.
