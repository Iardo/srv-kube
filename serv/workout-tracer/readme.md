# Workout Tracer

Workout tracking.

## Security: change the default admin password before going public

On first run with an empty database, the app auto-creates a default
`admin`/`admin` account, this isn't documented anywhere in the compose
file. Log in and change that password immediately after first deploy.

Do this before this service's subdomain is made publicly reachable through
Caddy. Until then, reach it over an SSH tunnel to its own port instead:
```
ssh -L 5014:127.0.0.1:<WORKOUT_TRACER_WEB_HTTP> <host>
```
Then open `http://localhost:5014`, log in with `admin`/`admin` and change
the password there.

Note: new, non-admin signups stay inactive until an admin manually
activates them.
