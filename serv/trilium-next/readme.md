# Trilium Next

Note-taking app.

## Security: claim the shared password before going public

Trilium Next uses a single shared password, not per-user accounts, set
through the first-visit setup wizard. Until that wizard runs, the fresh
instance has no auth at all, anyone who reaches it gets full access.

Complete the setup wizard yourself right after first deploy, before this
service's subdomain is made publicly reachable through Caddy. Until then,
reach it over an SSH tunnel to its own port instead:
```
ssh -L 5013:127.0.0.1:<TRILIUM_NEXT_WEB_HTTP> <host>
```
Then open `http://localhost:5013` and finish the wizard there.
