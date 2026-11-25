# Termix

SSH client / terminal manager.

## Security: claim the admin account before going public

Registration is closed by default (`ALLOW_REGISTRATION=false`), but there's
no env var in this image to pre-seed the admin account, so the first one
still has to be signed up by hand.

Set `TERMIX_ALLOW_REGISTRATION=true` for the first deploy, reach the
service over an SSH tunnel to its own port instead of its public subdomain,
and sign up there:
```
ssh -L 5012:127.0.0.1:<TERMIX_WEB_HTTP> <host>
```
Then open `http://localhost:5012`, sign up as the admin, and set
`TERMIX_ALLOW_REGISTRATION` back to `false` (or remove it, that's the
default) before this service's subdomain is made publicly reachable
through Caddy.
