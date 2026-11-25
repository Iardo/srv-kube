# Turnstone

Runs tool-using LLM agents (shell, files, web) on your own host.

## Security

- The agents' shell tool runs commands as the container's own user, with no sandbox.
  It can read every env var and file the `turnstone-server` container has.
- Never set `SKIP_PERMISSIONS` on `turnstone-server`, it auto-approves every tool call.
- No docker socket is mounted, keep it that way.

## First admin

No user exists on first start, create one before this service's subdomain is made
publicly reachable through Caddy:
```
docker exec turnstone-server turnstone-admin create-admin --username admin --name "Admin"
```
Then add a model backend from the console's `Models` tab.
