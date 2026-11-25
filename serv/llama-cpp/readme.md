# llama.cpp

Local LLM inference server, its own web UI and OpenAI-compatible API.

## Security

llama.cpp's server has no login of its own. Optionally put it behind
Caddy's own basic auth instead, set `LLAMA_CPP_CADDY_AUTH_USER` in this
host's `.env` (Override section) to a username of your choice, e.g.
`LLAMA_CPP_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`LLAMA_CPP_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
