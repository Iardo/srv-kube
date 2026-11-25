# ZeroClaw

Personal AI-agent runtime with a web dashboard (chat, memory, cron, config).

## Security

Pairing auth (`gateway.require_pairing`, on by default) is not disabled here.
Verified live against this exact config (`gateway__host=0.0.0.0`, no
`allow_public_bind` override): every real endpoint (`/webhook`, `/api/*`)
still returns 401 without a bearer token obtained via the one-time pairing
code the container prints on first start. Only `/health` and the dashboard's
static shell are reachable without pairing, neither exposes any data.

Get the pairing code from this container's logs on first start:

```
docker logs zeroclaw-web
```
