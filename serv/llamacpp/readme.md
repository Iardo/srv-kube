# llama.cpp

Local LLM inference server, its own web UI and OpenAI-compatible API.

## Security

llama.cpp's server has no login of its own. Optionally put it behind
Tinyauth instead, set `LLAMACPP_TINYAUTH` in this
host's `.env` (Override section) to `true`, e.g. `LLAMACPP_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.

## macOS

On Apple Silicon `install.sh` hands over to `install-macos.sh`, which installs a prebuilt llama.cpp (Metal) and `llama-swap` under `~/llms`, with pinned versions and checksums.
`llama-swap` serves one OpenAI-compatible endpoint and loads the requested model on demand, so only one model sits in memory.
Its config and LaunchDaemon plist belong in the host's own folder.
