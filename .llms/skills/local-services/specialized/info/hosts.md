# Hosts

- Each host that runs `llamacpp` and/or `comfyui` today does so natively, none currently opt into the containerized, GPU-passthrough compose files, this is a per-host fact, not a general rule, check the table below before assuming a new host should follow either one of them
- `iardo-desktop-game-win` and `iardo-desktop-game-gnu` are the same physical machine, dual-booted between Windows and Linux, split into two separate hosts so each OS gets its own independent config (`.env`, `komodo-dpl.yml`, etc.) rather than sharing one that would only ever be half-true depending on which OS is currently booted
  - Both `komodo-srv.toml` files stay `enabled = true`, each OS has its own Core and they must both survive a fetch from either one
    - They use the same host name but a different port: Windows keeps `9120`, Linux publishes Periphery on `9121` (`KOMODO_PERIPHERY=9121` in the host `.env`, `address` ending in `:9121`)
    - With the same address, the two Servers of one Core fight for the single Periphery connection and a Deploy fails with `Cannot send command when Server is unreachable or disabled`
    - The Server of the OS that is not booted just stays unreachable, with `send_unreachable_alerts = false` it raises no alert

- `iardo-macmini` is an Apple Silicon host, Docker runs in Colima and Periphery runs natively, see `macos.md`

Hosts running `llamacpp` / `comfyui` natively:

| Host                          | GPU                   | Platform | Install method |
|-------------------------------|-----------------------|----------|----------------|
| `host/iardo-macmini`          | Apple Silicon (Metal) | MacOS    | Native         |
| `host/iardo-desktop-game-win` | NVIDIA                | Windows  | Native         |
| `host/iardo-desktop-game-gnu` | NVIDIA                | Linux    | Native         |
