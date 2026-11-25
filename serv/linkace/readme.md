# LinkAce

Bookmark manager.

## Security: claim the admin account before going public

The first user created through the setup wizard becomes the admin, whoever
opens the URL first gets it. There's no env var or CLI step in this image
to pre-seed an account.

Complete the setup wizard yourself right after first deploy, before this
service's subdomain is made publicly reachable through Caddy. Until then,
reach it over an SSH tunnel to its own port instead:
```
ssh -L 8080:127.0.0.1:<LINKACE_WEB_HTTP> <host>
```
Then open `http://localhost:8080` and finish the wizard there.
