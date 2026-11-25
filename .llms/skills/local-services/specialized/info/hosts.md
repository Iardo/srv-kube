# Hosts

- Each host that runs `llama-cpp` and/or `comfyui` today does so natively, none currently opt into the containerized, GPU-passthrough compose files, this is a per-host fact, not a general rule, check the table below before assuming a new host should follow either one of them
- `iardo-desktop-game-win` and `iardo-desktop-game-gnu` are the same physical machine, dual-booted between Windows and Linux, split into two separate hosts so each OS gets its own independent config (`.env`, `komodo-dpl.yml`, etc.) rather than sharing one that would only ever be half-true depending on which OS is currently booted
  - Their `komodo-srv.toml` files are the one exception, both keep the same `address = "http://iardo-desktop-game:9120"` (no `-win`/`-gnu` suffix), since only one OS can ever be booted at a time on shared hardware, there is only ever one Komodo periphery agent actually listening at that address, whichever OS is currently up

Hosts running `llama-cpp` / `comfyui` natively:

| Host                          | GPU                   | Platform | Install method |
|-------------------------------|-----------------------|----------|----------------|
| `host/iardo-macmini`          | Apple Silicon (Metal) | MacOS    | Native         |
| `host/iardo-desktop-game-win` | NVIDIA                | Windows  | Native         |
| `host/iardo-desktop-game-gnu` | NVIDIA                | Linux    | Native         |
