# DocuSeal

Document signing.

## Security: claim the admin account before going public

`/users/sign_up` is open to anyone who reaches the web UI, whoever gets
there first claims the admin account. There's no env var in this image to
pre-seed it.

Complete that sign-up yourself right after first deploy, before this
service's subdomain is made publicly reachable through Caddy. Until then,
reach it over an SSH tunnel to its own port instead:
```
ssh -L 5010:127.0.0.1:<DOCUSEAL_WEB_HTTP> <host>
```
Then open `http://localhost:5010` and sign up there.
