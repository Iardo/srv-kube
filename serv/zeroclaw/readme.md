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

## Model provider

It talks to any OpenAI-compatible server through a `custom` provider, set these in the host's `.env`.

- `ZEROCLAW_LLM_URI`, the server's `/v1` address
- `ZEROCLAW_LLM_MODEL`, the model name the server expects, only the first default, later changes are made in the dashboard
- `ZEROCLAW_LLM_API_KEY`, optional, `none` by default

The agent already uses `custom.default`, set by the compose file.

A request is cut after `ZEROCLAW_REQUEST_TIMEOUT` seconds, `600` by default, raise it for a slow model.

The dashboard's "Reload daemon" button works from another machine, because `allow_remote_admin` is on.
It still needs a paired browser, pairing is required by default, keep the service behind a trusted network.
