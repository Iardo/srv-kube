# llama.cpp

Local LLM inference server, its own web UI and OpenAI-compatible API.

## Security

llama.cpp's server has no login of its own. Optionally put it behind
Tinyauth instead, set `LLAMA_CPP_TINYAUTH` in this
host's `.env` (Override section) to `true`, e.g. `LLAMA_CPP_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
