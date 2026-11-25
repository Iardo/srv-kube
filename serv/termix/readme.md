# Termix

SSH client / terminal manager.

## Security: claim the admin account before going public

Registration is open by default, the first signup becomes the admin.
There's no env var in this image to pre-seed it or close it off.

Complete that signup yourself right after first deploy, before this
service's subdomain is made publicly reachable through Caddy. Until then,
reach it over an SSH tunnel to its own port instead:
```
ssh -L 5012:127.0.0.1:<TERMIX_WEB_HTTP> <host>
```
Then open `http://localhost:5012` and sign up there.
