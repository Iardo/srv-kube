# n8n

Workflow automation tool.

## Security: complete the owner setup before going public

n8n 2.50.1 (the version pinned here) has no basic-auth mechanism at all,
`N8N_BASIC_AUTH_USER`/`N8N_BASIC_AUTH_PASSWORD` used to exist in this
service's `.env` but were removed, they did nothing on this version. Real
auth is n8n's own "owner account" setup wizard, shown on first visit to
the web UI.

Until that wizard is completed, it's a race, whoever visits first gets to
claim the owner account. Complete it yourself right after first deploy,
before this service's subdomain is made publicly reachable through Caddy.
Until then, reach it over an SSH tunnel to its own port instead:
```
ssh -L 5016:127.0.0.1:<N8N_WEB_HTTP> <host>
```
Then open `http://localhost:5016` and complete the owner setup there.
